;;; scalpello-emacs-app.el --- compiled by bottega from app.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit app.rkt and compile it again with
;;   racket -l bottega/elisp -- app.rkt scalpello-emacs-app
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-emacs-app-app-avvio (a_1)
  (let* ((s_4 a_1)) (scalpello-emacs-app-App.avvio s_4)))

(defun scalpello-emacs-app-app-premuto (a_5 a_6 a_7)
  (let* ((s_10 a_5) (s_11 a_6) (s_12 a_7))
    (funcall (funcall (scalpello-emacs-app-App.aggiorna s_10) s_11) s_12)))

(defun scalpello-emacs-app-app-risposta (a_13 a_14 a_15 a_16)
  (let* ((s_19 a_13) (s_20 a_14) (s_21 a_15) (s_22 a_16))
    (funcall
      (funcall (scalpello-emacs-app-App.aggiorna s_19) s_20)
      (funcall (funcall (scalpello-emacs-app-App.dal-mondo s_19) s_21) s_22))))

(defun scalpello-emacs-app-app-schermo (a_23 a_24)
  (let* ((s_27 a_23) (s_28 a_24)) (funcall (scalpello-emacs-app-App.mostra s_27) s_28)))

(defun scalpello-emacs-app-scritte (a_29)
  (cond
    ((null a_29) "")
    ((consp a_29)
      (let* ((s_32 (car a_29)) (s_33 (cdr a_29)))
        (scalpello-emacs-app--concat
          "\n"
          (scalpello-emacs-app--concat
            (scalpello-emacs-app-Riga.scritta s_32)
            (scalpello-emacs-app-scritte s_33)))))
    (t (error "bottega: scritte has no case for these arguments"))))

(defun scalpello-emacs-app-testo-dello-schermo (a_34)
  (let* ((s_36 a_34))
    (scalpello-emacs-app--concat
      (scalpello-emacs-app-Schermo.titolo s_36)
      (scalpello-emacs-app-scritte (scalpello-emacs-app-Schermo.righe s_36)))))

(defun scalpello-emacs-app-App.aggiorna (a_37)
  (cond
    ((and (consp a_37) (eq (car a_37) 'app)) (let* ((s_41 (nth 2 a_37))) s_41))
    (t (error "bottega: App.aggiorna has no case for these arguments"))))

(defun scalpello-emacs-app-App.avvio (a_44)
  (cond
    ((and (consp a_44) (eq (car a_44) 'app)) (let* ((s_47 (nth 1 a_44))) s_47))
    (t (error "bottega: App.avvio has no case for these arguments"))))

(defun scalpello-emacs-app-App.dal-mondo (a_51)
  (cond
    ((and (consp a_51) (eq (car a_51) 'app)) (let* ((s_57 (nth 4 a_51))) s_57))
    (t (error "bottega: App.dal-mondo has no case for these arguments"))))

(defun scalpello-emacs-app-App.mostra (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'app)) (let* ((s_63 (nth 3 a_58))) s_63))
    (t (error "bottega: App.mostra has no case for these arguments"))))

(defun scalpello-emacs-app-Azione.manda (a_65)
  (cond
    ((and (consp a_65) (eq (car a_65) 'azione)) (let* ((s_69 (nth 3 a_65))) s_69))
    (t (error "bottega: Azione.manda has no case for these arguments"))))

(defun scalpello-emacs-app-Azione.nome (a_70)
  (cond
    ((and (consp a_70) (eq (car a_70) 'azione)) (let* ((s_73 (nth 2 a_70))) s_73))
    (t (error "bottega: Azione.nome has no case for these arguments"))))

(defun scalpello-emacs-app-Azione.tasto (a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'azione)) (let* ((s_77 (nth 1 a_75))) s_77))
    (t (error "bottega: Azione.tasto has no case for these arguments"))))

(defun scalpello-emacs-app-Passo.modello (a_80)
  (cond
    ((and (consp a_80) (eq (car a_80) 'passo)) (let* ((s_82 (nth 1 a_80))) s_82))
    (t (error "bottega: Passo.modello has no case for these arguments"))))

(defun scalpello-emacs-app-Passo.richieste (a_84)
  (cond
    ((and (consp a_84) (eq (car a_84) 'passo)) (let* ((s_87 (nth 2 a_84))) s_87))
    (t (error "bottega: Passo.richieste has no case for these arguments"))))

(defun scalpello-emacs-app-Riga.azioni (a_88)
  (cond
    ((and (consp a_88) (eq (car a_88) 'riga)) (let* ((s_92 (nth 3 a_88))) s_92))
    (t (error "bottega: Riga.azioni has no case for these arguments"))))

(defun scalpello-emacs-app-Riga.chiave (a_93)
  (cond
    ((and (consp a_93) (eq (car a_93) 'riga)) (let* ((s_95 (nth 1 a_93))) s_95))
    (t (error "bottega: Riga.chiave has no case for these arguments"))))

(defun scalpello-emacs-app-Riga.scritta (a_98)
  (cond
    ((and (consp a_98) (eq (car a_98) 'riga)) (let* ((s_101 (nth 2 a_98))) s_101))
    (t (error "bottega: Riga.scritta has no case for these arguments"))))

(defun scalpello-emacs-app-Schermo.ovunque (a_103)
  (cond
    ((and (consp a_103) (eq (car a_103) 'schermo)) (let* ((s_107 (nth 3 a_103))) s_107))
    (t (error "bottega: Schermo.ovunque has no case for these arguments"))))

(defun scalpello-emacs-app-Schermo.righe (a_108)
  (cond
    ((and (consp a_108) (eq (car a_108) 'schermo)) (let* ((s_111 (nth 2 a_108))) s_111))
    (t (error "bottega: Schermo.righe has no case for these arguments"))))

(defun scalpello-emacs-app-Schermo.titolo (a_113)
  (cond
    ((and (consp a_113) (eq (car a_113) 'schermo)) (let* ((s_115 (nth 1 a_113))) s_115))
    (t (error "bottega: Schermo.titolo has no case for these arguments"))))

(defun scalpello-emacs-app--concat (a b) (concat a b))

(provide 'scalpello-emacs-app)
;;; scalpello-emacs-app.el ends here
