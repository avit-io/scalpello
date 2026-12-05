;;; scalpello-opere.el --- Le opere sui cluster: leggere, e cambiare ciò che è dichiarato  -*- lexical-binding: t; -*-

;;; Commentary:
;; Il modello è in cuore/opere.rkt, in bottega: opere, componenti,
;; dichiarato e osservato, le regole, le capacità, le facoltà di un
;; adattatore.  Qui c'è ciò che tocca il mondo, e che per il modello è
;; opaco:
;;
;; - il lettore dei cluster: chiede a kubectl i Deployment di un cluster
;;   e ne ricava, per ogni componente, che cosa gli è stato chiesto e che
;;   cosa si osserva.  Legge soltanto: da qui un cluster non si scrive.
;; - l'adattatore del repository: sa come sono fatti i file che ArgoCD
;;   legge.  Questo è il primo e il più semplice: una cartella per
;;   cluster, un file JSON per componente, la manifest così com'è.
;;   Dichiara le sue facoltà (immagine, copie e pausa per servizi e
;;   worker; niente per i job), legge e scrive quei file.
;;
;; Cambiare vuol dire: far giudicare il cambio al modello (le regole, e
;; ciò che l'adattatore sa esprimere); scrivere; rileggere ciò che si è
;; scritto e confrontarlo con ciò che si voleva; e solo allora fare il
;; commit.  A portare il commit sui cluster pensa ArgoCD.
;;
;; Le convenzioni che il lettore si aspetta sulle manifest:
;;   app.kubernetes.io/part-of     l'opera
;;   app.kubernetes.io/component   il genere: servizio o worker
;;   scalpello.avit.io/pausa       la ragione della pausa (con zero copie)
;;
;; Per chi comincia — che cosa si impara leggendo questo file:
;;
;; - `json-parse-string' trasforma un testo JSON in valori di Emacs: qui
;;   gli oggetti diventano tabelle hash con chiavi stringa, gli elenchi
;;   vettori.  `gethash' legge una chiave, `aref' un posto del vettore.
;; - `call-process' lancia un programma e ne raccoglie l'uscita: è così
;;   che Emacs parla con kubectl e con git, senza rifarli.
;; - Una variabile che contiene una funzione
;;   (`scalpello-opere-kubectl-funzione') permette ai test di mettere al
;;   posto di kubectl un cluster finto.

;;; Code:

(require 'cl-lib)
(require 'subr-x)
(require 'json)
(require 'scalpello-app)                ; per tradurre i valori di Emacs in Dato
(require 'scalpello-opere-cuore)

(defconst scalpello-opere-pausa "scalpello.avit.io/pausa"
  "L'annotazione che porta la ragione di una pausa dichiarata.")

(defvar scalpello-opere-kubectl-funzione #'scalpello-opere--kubectl
  "Funzione che chiama kubectl: (CONTESTO &rest ARGOMENTI) → ciò che scrive.")

(defun scalpello-opere--kubectl (contesto &rest argomenti)
  "Chiama kubectl sul CONTESTO con ARGOMENTI; restituisce ciò che scrive."
  (let ((errori (make-temp-file "kubectl-errori")))
    (unwind-protect
        (with-temp-buffer
          (let ((codice (apply #'call-process "kubectl" nil (list t errori) nil
                               "--context" contesto argomenti)))
            (unless (eql codice 0)
              (error "kubectl %s: %s" (string-join argomenti " ")
                     (with-temp-buffer (insert-file-contents errori) (string-trim (buffer-string)))))
            (buffer-string)))
      (delete-file errori))))

;;;; JSON: leggere e scrivere senza perdere niente

(defun scalpello-opere--json (testo)
  "TESTO JSON come valori di Emacs: tabelle hash, vettori, :null, :false."
  (json-parse-string testo :object-type 'hash-table :array-type 'array
                     :null-object :null :false-object :false))

(defun scalpello-opere--leggi-file (file)
  "L'oggetto JSON scritto in FILE."
  (with-temp-buffer
    (insert-file-contents file)
    (scalpello-opere--json (buffer-string))))

(defun scalpello-opere--scrivi-file (file oggetto)
  "Scrive OGGETTO in FILE come JSON, una chiave per riga."
  (with-temp-file file
    (insert (json-serialize oggetto :null-object :null :false-object :false))
    (json-pretty-print-buffer)
    (goto-char (point-max))
    (insert "\n")))

(defun scalpello-opere--in (oggetto &rest strada)
  "Scende in OGGETTO lungo STRADA: chiavi (stringhe) e posti (numeri).
Restituisce nil se un passo manca."
  (dolist (passo strada oggetto)
    (setq oggetto
          (cond ((and (hash-table-p oggetto) (stringp passo)) (gethash passo oggetto))
                ((and (vectorp oggetto) (integerp passo) (< passo (length oggetto))) (aref oggetto passo))
                (t nil)))))

;;;; Dalla manifest alla forma che il modello legge

(defun scalpello-opere--chiesto (oggetto)
  "Ciò che OGGETTO, un Deployment, chiede.
È (IMMAGINE COPIE), oppure (IMMAGINE RAGIONE) se è in pausa."
  (let ((immagine (scalpello-opere--in oggetto "spec" "template" "spec" "containers" 0 "image"))
        (copie (let ((n (scalpello-opere--in oggetto "spec" "replicas"))) (if (integerp n) n 1)))
        (pausa (scalpello-opere--in oggetto "metadata" "annotations" scalpello-opere-pausa)))
    (if (and (stringp pausa) (eql copie 0))
        (list immagine pausa)
      (list immagine copie))))

(defun scalpello-opere--osservato (oggetto)
  "Ciò che si osserva di OGGETTO, un Deployment vivo: (PRONTE IMMAGINE)."
  (let* ((numero (lambda (&rest strada)
                   (let ((n (apply #'scalpello-opere--in oggetto strada))) (if (integerp n) n 0))))
         (copie (funcall numero "spec" "replicas"))
         (a-posto (and (eql (funcall numero "status" "updatedReplicas") copie)
                       (eql (funcall numero "status" "observedGeneration")
                            (funcall numero "metadata" "generation")))))
    (list (funcall numero "status" "readyReplicas")
          (if a-posto
              (scalpello-opere--in oggetto "spec" "template" "spec" "containers" 0 "image")
            "(in aggiornamento)"))))

(defun scalpello-opere--nome (oggetto) (scalpello-opere--in oggetto "metadata" "name"))
(defun scalpello-opere--etichetta (oggetto quale)
  (scalpello-opere--in oggetto "metadata" "labels" (concat "app.kubernetes.io/" quale)))

;;;; Il lettore dei cluster

(defun scalpello-opere--vivi (cluster)
  "I Deployment di CLUSTER che appartengono a un'opera: alist NOME → oggetto."
  (let ((uscita (funcall scalpello-opere-kubectl-funzione cluster
                         "get" "deployments" "--all-namespaces"
                         "-l" "app.kubernetes.io/part-of" "-o" "json")))
    (mapcar (lambda (o) (cons (scalpello-opere--nome o) o))
            (scalpello-opere--in (scalpello-opere--json uscita) "items"))))

;;;; L'adattatore del repository: una cartella per cluster, un file JSON per componente

(defun scalpello-opere-facoltà ()
  "Ciò che questo adattatore sa scrivere, genere per genere."
  (scalpello-opere-cuore-facoltà-di '("immagine" "copie" "pausa")
                                    '("immagine" "copie" "pausa")
                                    '()))

(defun scalpello-opere--file (repo cluster nome)
  (expand-file-name (concat nome ".json") (expand-file-name cluster repo)))

(defun scalpello-opere--dichiarati (repo cluster)
  "Le manifest che REPO dichiara per CLUSTER, in ordine di nome."
  (mapcar #'scalpello-opere--leggi-file
          (directory-files (expand-file-name cluster repo) t "\\.json\\'")))

(defun scalpello-opere--scrivi (file nuovo)
  "Porta nella manifest di FILE il dichiarato NUOVO."
  (let* ((oggetto (scalpello-opere--leggi-file file))
         (metadati (gethash "metadata" oggetto))
         (annotazioni (or (gethash "annotations" metadati)
                          (puthash "annotations" (make-hash-table :test 'equal) metadati))))
    (puthash "image" (nth 0 nuovo)
             (scalpello-opere--in oggetto "spec" "template" "spec" "containers" 0))
    (if (stringp (nth 1 nuovo))
        (progn (puthash "replicas" 0 (gethash "spec" oggetto))
               (puthash scalpello-opere-pausa (nth 1 nuovo) annotazioni))
      (puthash "replicas" (nth 1 nuovo) (gethash "spec" oggetto))
      (remhash scalpello-opere-pausa annotazioni))
    (when (zerop (hash-table-count annotazioni))
      (remhash "annotations" metadati))
    (scalpello-opere--scrivi-file file oggetto)))

(defun scalpello-opere--git (repo &rest argomenti)
  "Chiama git in REPO; restituisce ciò che scrive, o segnala l'errore."
  (with-temp-buffer
    (let ((codice (apply #'call-process "git" nil t nil "-C" (expand-file-name repo) argomenti)))
      (unless (eql codice 0)
        (error "git %s: %s" (string-join argomenti " ") (string-trim (buffer-string))))
      (string-trim (buffer-string)))))

;;;; Ciò che il repository dice di sé: i cluster, e che cosa promettono le opere

(defun scalpello-opere--carta (repo)
  "La carta di REPO, scritta in opere.eld.
Dice i cluster, ciascuno con il suo ambiente, e che cosa promettono le opere."
  (with-temp-buffer
    (insert-file-contents (expand-file-name "opere.eld" repo))
    (read (current-buffer))))

(defun scalpello-opere-cluster (repo)
  "I cluster di REPO: alist NOME → AMBIENTE."
  (plist-get (scalpello-opere--carta repo) :cluster))

;;;; Leggere: git e cluster insieme, nel modello

(defun scalpello-opere-componenti (repo cluster)
  "I componenti di CLUSTER: una lista di coppie (OPERA . COMPONENTE).
Ogni componente mette insieme ciò che REPO dichiara, ciò che al
cluster è stato chiesto e ciò che si osserva."
  (let ((vivi (scalpello-opere--vivi cluster)))
    (mapcar
     (lambda (manifest)
       (let* ((nome (scalpello-opere--nome manifest))
              (vivo (cdr (assoc nome vivi)))
              (dichiarato (scalpello-opere--chiesto manifest))
              ;; ponytail: un componente che sul cluster non c'è ancora si legge come zero copie
              (chiesto (if vivo (scalpello-opere--chiesto vivo) (list (car dichiarato) 0)))
              (osservato (if vivo (scalpello-opere--osservato vivo) (list 0 "(assente)"))))
         (pcase (scalpello-opere-cuore-leggi-componente
                 nome (or (scalpello-opere--etichetta manifest "component") "")
                 (scalpello-app--dato dichiarato)
                 (scalpello-app--dato chiesto)
                 (scalpello-app--dato osservato))
           (`(letto ,componente) (cons (scalpello-opere--etichetta manifest "part-of") componente))
           (`(illeggibile ,perché) (user-error "%s: %s" cluster perché)))))
     (scalpello-opere--dichiarati repo cluster))))

(defun scalpello-opere-salute (repo cluster)
  "La salute di ogni componente di CLUSTER: alist NOME → parola."
  (mapcar (lambda (c) (cons (scalpello-opere-cuore-Componente.nome (cdr c))
                            (scalpello-opere-cuore-salute-in-parole (cdr c))))
          (scalpello-opere-componenti repo cluster)))

(defun scalpello-opere-avvisi (repo)
  "Ciò che le opere di REPO non garantiscono: alist OPERA → lista di avvisi.
Ogni opera è guardata su tutti i cluster insieme."
  (let* ((carta (scalpello-opere--carta repo))
         (per-cluster (mapcar (lambda (c) (list (car c) (cdr c) (scalpello-opere-componenti repo (car c))))
                              (plist-get carta :cluster))))
    (mapcar
     (lambda (opera)
       (pcase-let ((`(,nome . ,promesse) opera))
         (cons nome
               (scalpello-opere-cuore-avvisi
                (scalpello-opere-cuore-opera-di
                 nome
                 (mapcar (lambda (p) (scalpello-opere-cuore-promessa-di (car p) (cdr p))) promesse)
                 (mapcar (lambda (c)
                           (pcase-let ((`(,cluster ,ambiente ,componenti) c))
                             (scalpello-opere-cuore-in-cluster
                              cluster ambiente
                              (mapcar #'cdr (cl-remove-if-not (lambda (x) (equal (car x) nome))
                                                              componenti)))))
                         per-cluster))))))
     (plist-get carta :opere))))

;;;; Cambiare: giudicare, scrivere, rileggere, e solo allora il commit

(defun scalpello-opere--a-parole (nuovo)
  (if (stringp (nth 1 nuovo))
      (format "in pausa (%s)" (nth 1 nuovo))
    (format "%d copie di %s" (nth 1 nuovo) (nth 0 nuovo))))

(defun scalpello-opere-cambia (repo cluster nome nuovo)
  "Dichiara in REPO che su CLUSTER il componente NOME deve essere NUOVO.
NUOVO è (IMMAGINE COPIE) oppure (IMMAGINE RAGIONE-DELLA-PAUSA).  Il
modello giudica il cambio; se non passa, non si scrive niente e
l'errore dice la regola, o l'aspetto che questo repository non sa
esprimere.  Se passa: si scrive, si rilegge ciò che si è scritto, e
se è ciò che si voleva si fa il commit.  Restituisce il messaggio del
commit."
  (let* ((file (scalpello-opere--file repo cluster nome))
         (manifest (scalpello-opere--leggi-file file))
         (vecchio (scalpello-opere--chiesto manifest))
         (ambiente (or (cdr (assoc cluster (scalpello-opere-cluster repo))) "prova")))
    (pcase (scalpello-opere-cuore-giudica-i-dati
            (scalpello-opere-facoltà) ambiente
            (or (scalpello-opere--etichetta manifest "component") "")
            (scalpello-app--dato vecchio) (scalpello-app--dato nuovo))
      (`(si-può)
       (if (equal vecchio nuovo)
           (user-error "%s su %s è già così" nome cluster)
         (scalpello-opere--scrivi file nuovo)
         ;; l'adattatore è opaco: non gli si crede, si rilegge
         (let ((riletto (scalpello-opere--chiesto (scalpello-opere--leggi-file file))))
           (unless (equal riletto nuovo)
             (scalpello-opere--git repo "checkout" "--" file)
             (error "Scritto %S, riletto %S: l'adattatore non ha scritto ciò che si voleva"
                    nuovo riletto)))
         (let ((messaggio (format "%s/%s: %s" cluster nome (scalpello-opere--a-parole nuovo))))
           (scalpello-opere--git repo "add" "--" file)
           (scalpello-opere--git repo "commit" "-q" "-m" messaggio)
           messaggio)))
      (`(vietato ,perché) (user-error "Vietato: %s" perché))
      (`(non-esprimibile ,perché) (user-error "Non si può scrivere: %s" perché)))))

(provide 'scalpello-opere)
;;; scalpello-opere.el ends here
