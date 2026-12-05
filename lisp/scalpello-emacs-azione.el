;;; scalpello-emacs-azione.el --- compiled by bottega from azione.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit azione.rkt and compile it again with
;;   racket -l bottega/elisp -- azione.rkt scalpello-emacs-azione
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   conserva : (∀ ((n Nat)) (∀ ((m Nat)) (Π ((p (Piano n m))) (≡ (length (appiattisci p)) (quante p)))))

;;; Code:

(defun scalpello-emacs-azione-ciao-in-testa ()
  (list
    'poi
    10
    10
    15
    (list 'vai-a 10 (scalpello-emacs-azione--inizio 10))
    (list 'poi 10 15 15 (list 'inserisci 10 "ciao\n") (list 'fatto 15))))

(defun scalpello-emacs-azione-grezza (a_1 a_2 a_3)
  (cond
    ((and (consp a_3) (eq (car a_3) 'vai-a))
      (let* ((s_4 a_2) (s_5 (nth 2 a_3)))
        (list 'vai (scalpello-emacs-azione--Pos.scarto s_4 s_5))))
    ((and (consp a_3) (eq (car a_3) 'segna))
      (let* ((s_6 a_2) (s_7 (nth 2 a_3)))
        (list 'segno-a (scalpello-emacs-azione--Pos.scarto s_6 s_7))))
    ((and (consp a_3) (eq (car a_3) 'inserisci)) (let* ((s_9 (nth 2 a_3))) (list 'scrivi s_9)))
    ((and (consp a_3) (eq (car a_3) 'cancella))
      (let* ((s_10 a_1) (s_11 (nth 2 a_3)))
        (list
          'togli
          (scalpello-emacs-azione--Pos.scarto
            s_10
            (scalpello-emacs-azione--Regione.da s_10 s_11))
          (scalpello-emacs-azione--Pos.scarto
            s_10
            (scalpello-emacs-azione--Regione.a s_10 s_11)))))
    (t (error "bottega: grezza has no case for these arguments"))))

(defun scalpello-emacs-azione-appiattisci (a_12 a_13 a_14)
  (cond
    ((and (consp a_14) (eq (car a_14) 'fatto)) nil)
    ((and (consp a_14) (eq (car a_14) 'poi))
      (let* ((s_16 a_12) (s_17 a_13) (s_18 (nth 2 a_14)) (s_19 (nth 4 a_14)) (s_20 (nth 5 a_14)))
        (cons
          (scalpello-emacs-azione-grezza s_16 s_18 s_19)
          (scalpello-emacs-azione-appiattisci s_18 s_17 s_20))))
    (t (error "bottega: appiattisci has no case for these arguments"))))

(defun scalpello-emacs-azione-esito-grezzo (a_21 a_22)
  (cond
    ((and (consp a_22) (eq (car a_22) 'modifica))
      (let* ((s_23 a_21) (s_24 (nth 2 a_22)) (s_25 (nth 3 a_22)))
        (scalpello-emacs-azione-appiattisci s_23 s_24 s_25)))
    ((and (consp a_22) (eq (car a_22) 'apri))
      (let* ((s_27 (nth 2 a_22))) (cons (list 'apri-file s_27) nil)))
    ((and (consp a_22) (eq (car a_22) 'di))
      (let* ((s_29 (nth 2 a_22))) (cons (list 'messaggio s_29) nil)))
    (t (error "bottega: esito-grezzo has no case for these arguments"))))

(defun scalpello-emacs-azione-quante (_a_30 a_31 a_32)
  (cond
    ((and (consp a_32) (eq (car a_32) 'fatto)) 0)
    ((and (consp a_32) (eq (car a_32) 'poi))
      (let* ((s_35 a_31) (s_36 (nth 2 a_32)) (s_38 (nth 5 a_32)))
        (1+ (scalpello-emacs-azione-quante s_36 s_35 s_38))))
    (t (error "bottega: quante has no case for these arguments"))))

(defun scalpello-emacs-azione-intesta (a_39 a_40)
  (let* ((s_41 a_39) (s_42 a_40))
    (list
      'modifica
      (scalpello-emacs-azione--Buffer.taglia s_42)
      (scalpello-emacs-azione--+
        (scalpello-emacs-azione--Buffer.taglia s_42)
        (scalpello-emacs-azione--string-length (scalpello-emacs-azione--concat s_41 "\n")))
      (list
        'poi
        (scalpello-emacs-azione--Buffer.taglia s_42)
        (scalpello-emacs-azione--Buffer.taglia s_42)
        (scalpello-emacs-azione--+
          (scalpello-emacs-azione--Buffer.taglia s_42)
          (scalpello-emacs-azione--string-length (scalpello-emacs-azione--concat s_41 "\n")))
        (list
          'vai-a
          (scalpello-emacs-azione--Buffer.taglia s_42)
          (scalpello-emacs-azione--inizio (scalpello-emacs-azione--Buffer.taglia s_42)))
        (list
          'poi
          (scalpello-emacs-azione--Buffer.taglia s_42)
          (scalpello-emacs-azione--+
            (scalpello-emacs-azione--Buffer.taglia s_42)
            (scalpello-emacs-azione--string-length (scalpello-emacs-azione--concat s_41 "\n")))
          (scalpello-emacs-azione--+
            (scalpello-emacs-azione--Buffer.taglia s_42)
            (scalpello-emacs-azione--string-length (scalpello-emacs-azione--concat s_41 "\n")))
          (list
            'inserisci
            (scalpello-emacs-azione--Buffer.taglia s_42)
            (scalpello-emacs-azione--concat s_41 "\n"))
          (list
            'fatto
            (scalpello-emacs-azione--+
              (scalpello-emacs-azione--Buffer.taglia s_42)
              (scalpello-emacs-azione--string-length (scalpello-emacs-azione--concat s_41 "\n")))))))))

(defun scalpello-emacs-azione-cancella-regione (a_43)
  (let* ((s_44 a_43))
    (scalpello-emacs-azione--cancella-regione/match1652
      s_44
      (scalpello-emacs-azione--regione-di s_44))))

(defun scalpello-emacs-azione-esegui (a_45 a_46)
  (let* ((s_47 a_45) (s_48 a_46))
    (scalpello-emacs-azione-esito-grezzo
      (scalpello-emacs-azione--Buffer.taglia s_48)
      (funcall s_47 s_48))))

(defun scalpello-emacs-azione--inizio (a_49) (let* ((s_50 a_49)) (list 'pos s_50 0 (list 'tt))))

(defun scalpello-emacs-azione--Pos.scarto (_a_51 a_52)
  (cond
    ((and (consp a_52) (eq (car a_52) 'pos)) (let* ((s_54 (nth 2 a_52))) s_54))
    (t (error "bottega: Pos.scarto has no case for these arguments"))))

(defun scalpello-emacs-azione--Regione.da (_a_56 a_57)
  (cond
    ((and (consp a_57) (eq (car a_57) 'regione)) (let* ((s_59 (nth 2 a_57))) s_59))
    (t (error "bottega: Regione.da has no case for these arguments"))))

(defun scalpello-emacs-azione--Regione.a (_a_62 a_63)
  (cond
    ((and (consp a_63) (eq (car a_63) 'regione)) (let* ((s_66 (nth 3 a_63))) s_66))
    (t (error "bottega: Regione.a has no case for these arguments"))))

(defun scalpello-emacs-azione--Buffer.taglia (a_68)
  (cond
    ((and (consp a_68) (eq (car a_68) 'buffer)) (let* ((s_70 (nth 2 a_68))) s_70))
    (t (error "bottega: Buffer.taglia has no case for these arguments"))))

(defun scalpello-emacs-azione--concat (a b) (concat a b))

(defun scalpello-emacs-azione--string-length (s) (length s))

(defun scalpello-emacs-azione--+ (a_79 a_80) (+ a_79 a_80))

(defun scalpello-emacs-azione--regione-di (a_81)
  (let* ((s_82 a_81))
    (scalpello-emacs-azione--regione-di/match1185
      s_82
      (scalpello-emacs-azione--Buffer.segno s_82))))

(defun scalpello-emacs-azione--cancella-regione/match1652 (a_83 a_84)
  (cond
    ((null a_84)
      (let* ((s_85 a_83))
        (list
          'di
          (scalpello-emacs-azione--Buffer.taglia s_85)
          "Nessuna regione: manca il segno")))
    ((consp a_84)
      (let* ((s_86 a_83) (s_87 (car a_84)))
        (list
          'modifica
          (scalpello-emacs-azione--Buffer.taglia s_86)
          (scalpello-emacs-azione--∸
            (scalpello-emacs-azione--Buffer.taglia s_86)
            (scalpello-emacs-azione--∸
              (scalpello-emacs-azione--Pos.scarto
                (scalpello-emacs-azione--Buffer.taglia s_86)
                (scalpello-emacs-azione--Regione.a
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  s_87))
              (scalpello-emacs-azione--Pos.scarto
                (scalpello-emacs-azione--Buffer.taglia s_86)
                (scalpello-emacs-azione--Regione.da
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  s_87))))
          (list
            'poi
            (scalpello-emacs-azione--Buffer.taglia s_86)
            (scalpello-emacs-azione--∸
              (scalpello-emacs-azione--Buffer.taglia s_86)
              (scalpello-emacs-azione--∸
                (scalpello-emacs-azione--Pos.scarto
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  (scalpello-emacs-azione--Regione.a
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    s_87))
                (scalpello-emacs-azione--Pos.scarto
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  (scalpello-emacs-azione--Regione.da
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    s_87))))
            (scalpello-emacs-azione--∸
              (scalpello-emacs-azione--Buffer.taglia s_86)
              (scalpello-emacs-azione--∸
                (scalpello-emacs-azione--Pos.scarto
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  (scalpello-emacs-azione--Regione.a
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    s_87))
                (scalpello-emacs-azione--Pos.scarto
                  (scalpello-emacs-azione--Buffer.taglia s_86)
                  (scalpello-emacs-azione--Regione.da
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    s_87))))
            (list 'cancella (scalpello-emacs-azione--Buffer.taglia s_86) s_87)
            (list
              'fatto
              (scalpello-emacs-azione--∸
                (scalpello-emacs-azione--Buffer.taglia s_86)
                (scalpello-emacs-azione--∸
                  (scalpello-emacs-azione--Pos.scarto
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    (scalpello-emacs-azione--Regione.a
                      (scalpello-emacs-azione--Buffer.taglia s_86)
                      s_87))
                  (scalpello-emacs-azione--Pos.scarto
                    (scalpello-emacs-azione--Buffer.taglia s_86)
                    (scalpello-emacs-azione--Regione.da
                      (scalpello-emacs-azione--Buffer.taglia s_86)
                      s_87)))))))))
    (t (error "bottega: cancella-regione/match1652 has no case for these arguments"))))

(defun scalpello-emacs-azione--Buffer.segno (a_88)
  (cond
    ((and (consp a_88) (eq (car a_88) 'buffer)) (let* ((s_92 (nth 4 a_88))) s_92))
    (t (error "bottega: Buffer.segno has no case for these arguments"))))

(defun scalpello-emacs-azione--regione-di/match1185 (a_96 a_97)
  (cond
    ((null a_97) nil)
    ((consp a_97)
      (let* ((s_99 a_96) (s_100 (car a_97)))
        (list
          (scalpello-emacs-azione--regione-fra
            (scalpello-emacs-azione--Buffer.taglia s_99)
            s_100
            (scalpello-emacs-azione--Buffer.punto s_99)))))
    (t (error "bottega: regione-di/match1185 has no case for these arguments"))))

(defun scalpello-emacs-azione--∸ (a_101 a_102) (max 0 (- a_101 a_102)))

(defun scalpello-emacs-azione--Buffer.punto (a_103)
  (cond
    ((and (consp a_103) (eq (car a_103) 'buffer)) (let* ((s_106 (nth 3 a_103))) s_106))
    (t (error "bottega: Buffer.punto has no case for these arguments"))))

(defun scalpello-emacs-azione--regione-fra (a_111 a_112 a_113)
  (let* ((s_114 a_111) (s_115 a_112) (s_116 a_113))
    (scalpello-emacs-azione--decidi
      (scalpello-emacs-azione--≤?
        (scalpello-emacs-azione--Pos.scarto s_114 s_115)
        (scalpello-emacs-azione--Pos.scarto s_114 s_116))
      (lambda (o_117) (list 'regione s_114 s_115 s_116 o_117))
      (lambda (no_118)
        (list
          'regione
          s_114
          s_116
          s_115
          (scalpello-emacs-azione--≤?-totale
            (scalpello-emacs-azione--Pos.scarto s_114 s_115)
            (scalpello-emacs-azione--Pos.scarto s_114 s_116)
            no_118))))))

(defun scalpello-emacs-azione--≤? (a_119 a_120) (<= a_119 a_120))

(defun scalpello-emacs-azione--≤?-totale (a_121 a_122 a_123)
  (cond
    ((and (> a_121 0) (eql a_122 0)) (list 'tt))
    ((and (> a_121 0) (> a_122 0))
      (let* ((s_126 (1- a_121)) (s_127 (1- a_122)) (s_128 a_123))
        (scalpello-emacs-azione--≤?-totale s_126 s_127 s_128)))
    (t (error "bottega: ≤?-totale has no case for these arguments"))))

(defun scalpello-emacs-azione--decidi (a_129 a_130 a_131)
  (cond
    (a_129 (let* ((s_133 a_130)) (funcall s_133 (list 'tt))))
    ((not a_129) (let* ((s_137 a_131)) (funcall s_137 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(provide 'scalpello-emacs-azione)
;;; scalpello-emacs-azione.el ends here
