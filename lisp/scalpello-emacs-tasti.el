;;; scalpello-emacs-tasti.el --- compiled by bottega from tasti.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit tasti.rkt and compile it again with
;;   racket -l bottega/elisp -- tasti.rkt scalpello-emacs-tasti
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   or-scambia : (Π ((x Bool)) (Π ((y Bool)) (≡ (or x y) (or y x))))
;;   conflitto-simmetrico : (Π ((a (List Tasto))) (Π ((b (List Tasto))) (≡ (in-conflitto? a b) (in-conflitto? b a))))
;;   Mappa.coerente : (Π ((%r Mappa)) (So (senza-conflitti? (Mappa.legami %r))))

;;; Code:

(defun scalpello-emacs-tasti-semplice (a_1) (let* ((s_2 a_1)) (list 'tasto nil nil s_2)))

(defun scalpello-emacs-tasti-ctrl (a_3) (let* ((s_4 a_3)) (list 'tasto t nil s_4)))

(defun scalpello-emacs-tasti-meta (a_5) (let* ((s_6 a_5)) (list 'tasto nil t s_6)))

(defun scalpello-emacs-tasti-descrivi (a_7)
  (let* ((s_8 a_7))
    (scalpello-emacs-tasti--concat
      (if (scalpello-emacs-tasti-Tasto.ctrl s_8) "C-" "")
      (scalpello-emacs-tasti--concat
        (if (scalpello-emacs-tasti-Tasto.meta s_8) "M-" "")
        (scalpello-emacs-tasti-Tasto.lettera s_8)))))

(defun scalpello-emacs-tasti-descrivi-sequenza (a_9)
  (cond
    ((null a_9) "")
    ((and (consp a_9) (null (cdr a_9)))
      (let* ((s_10 (car a_9))) (scalpello-emacs-tasti-descrivi s_10)))
    ((consp a_9)
      (let* ((s_11 (car a_9)) (s_12 (cdr a_9)))
        (scalpello-emacs-tasti--concat
          (scalpello-emacs-tasti-descrivi s_11)
          (scalpello-emacs-tasti--concat " " (scalpello-emacs-tasti-descrivi-sequenza s_12)))))
    (t (error "bottega: descrivi-sequenza has no case for these arguments"))))

(defun scalpello-emacs-tasti-stesso-bool? (a_13 a_14)
  (cond ((and a_13 a_14) t) ((and (not a_13) (not a_14)) t) (t nil)))

(defun scalpello-emacs-tasti-stesso-tasto? (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-emacs-tasti--and
      (scalpello-emacs-tasti-stesso-bool?
        (scalpello-emacs-tasti-Tasto.ctrl s_19)
        (scalpello-emacs-tasti-Tasto.ctrl s_20))
      (scalpello-emacs-tasti--and
        (scalpello-emacs-tasti-stesso-bool?
          (scalpello-emacs-tasti-Tasto.meta s_19)
          (scalpello-emacs-tasti-Tasto.meta s_20))
        (scalpello-emacs-tasti--same?
          (scalpello-emacs-tasti-Tasto.lettera s_19)
          (scalpello-emacs-tasti-Tasto.lettera s_20))))))

(defun scalpello-emacs-tasti-prefisso? (a_21 a_22)
  (cond
    ((null a_21) t)
    ((and (consp a_21) (null a_22)) nil)
    ((and (consp a_21) (consp a_22))
      (let* ((s_26 (car a_21)) (s_27 (cdr a_21)) (s_28 (car a_22)) (s_29 (cdr a_22)))
        (scalpello-emacs-tasti--and
          (scalpello-emacs-tasti-stesso-tasto? s_26 s_28)
          (scalpello-emacs-tasti-prefisso? s_27 s_29))))
    (t (error "bottega: prefisso? has no case for these arguments"))))

(defun scalpello-emacs-tasti-in-conflitto? (a_30 a_31)
  (let* ((s_32 a_30) (s_33 a_31))
    (scalpello-emacs-tasti--or
      (scalpello-emacs-tasti-prefisso? s_32 s_33)
      (scalpello-emacs-tasti-prefisso? s_33 s_32))))

(defun scalpello-emacs-tasti-urta-qualcuno? (a_34 a_35)
  (cond
    ((null a_35) nil)
    ((consp a_35)
      (let* ((s_37 a_34) (s_38 (car a_35)) (s_39 (cdr a_35)))
        (scalpello-emacs-tasti--or
          (scalpello-emacs-tasti-in-conflitto? s_37 (scalpello-emacs-tasti-Legame.tasti s_38))
          (scalpello-emacs-tasti-urta-qualcuno? s_37 s_39))))
    (t (error "bottega: urta-qualcuno? has no case for these arguments"))))

(defun scalpello-emacs-tasti-senza-conflitti? (a_40)
  (cond
    ((null a_40) t)
    ((consp a_40)
      (let* ((s_41 (car a_40)) (s_42 (cdr a_40)))
        (scalpello-emacs-tasti--and
          (scalpello-emacs-tasti--not
            (scalpello-emacs-tasti-urta-qualcuno?
              (scalpello-emacs-tasti-Legame.tasti s_41)
              s_42))
          (scalpello-emacs-tasti-senza-conflitti? s_42))))
    (t (error "bottega: senza-conflitti? has no case for these arguments"))))

(defun scalpello-emacs-tasti-lega (a_43 a_44)
  (let* ((s_45 a_43) (s_46 a_44)) (list 'legame s_45 s_46)))

(defun scalpello-emacs-tasti-cz (a_47)
  (let* ((s_48 a_47))
    (cons (scalpello-emacs-tasti-ctrl "z") (cons (scalpello-emacs-tasti-semplice s_48) nil))))

(defun scalpello-emacs-tasti-czp (a_49)
  (let* ((s_50 a_49))
    (cons
      (scalpello-emacs-tasti-ctrl "z")
      (cons
        (scalpello-emacs-tasti-semplice "p")
        (cons (scalpello-emacs-tasti-semplice s_50) nil)))))

(defun scalpello-emacs-tasti-scalpello ()
  (list
    'mappa
    (cons
      (scalpello-emacs-tasti-lega (scalpello-emacs-tasti-czp "f") "project-find-file")
      (cons
        (scalpello-emacs-tasti-lega (scalpello-emacs-tasti-czp "s") "consult-ripgrep")
        (cons
          (scalpello-emacs-tasti-lega (scalpello-emacs-tasti-czp "v") "dired-jump")
          (cons
            (scalpello-emacs-tasti-lega
              (scalpello-emacs-tasti-czp "b")
              "consult-project-buffer")
            (cons
              (scalpello-emacs-tasti-lega (scalpello-emacs-tasti-czp "c") "project-compile")
              (cons
                (scalpello-emacs-tasti-lega
                  (scalpello-emacs-tasti-cz "a")
                  "scalpello-arpione-aggiungi")
                (cons
                  (scalpello-emacs-tasti-lega
                    (scalpello-emacs-tasti-cz "e")
                    "scalpello-arpione-menu")
                  (cons
                    (scalpello-emacs-tasti-lega
                      (scalpello-emacs-tasti-cz "f")
                      "scalpello-tmux-sessionizer")
                    (cons
                      (scalpello-emacs-tasti-lega
                        (scalpello-emacs-tasti-cz "t")
                        "scalpello-tmux-finestra")
                      (cons
                        (scalpello-emacs-tasti-lega
                          (scalpello-emacs-tasti-cz "s")
                          "scalpello-tmux-invia")
                        (cons
                          (scalpello-emacs-tasti-lega
                            (scalpello-emacs-tasti-cz "r")
                            "scalpello-banco-ricetta")
                          (cons
                            (scalpello-emacs-tasti-lega
                              (scalpello-emacs-tasti-cz "R")
                              "recompile")
                            (cons
                              (scalpello-emacs-tasti-lega
                                (scalpello-emacs-tasti-cz "q")
                                "scalpello-banco-quaderno")
                              (cons
                                (scalpello-emacs-tasti-lega
                                  (scalpello-emacs-tasti-cz "o")
                                  "scalpello-ocra-alterna")
                                (cons
                                  (scalpello-emacs-tasti-lega
                                    (scalpello-emacs-tasti-cz "u")
                                    "vundo")
                                  (cons
                                    (scalpello-emacs-tasti-lega
                                      (scalpello-emacs-tasti-cz "g")
                                      "magit-status")
                                    (cons
                                      (scalpello-emacs-tasti-lega
                                        (scalpello-emacs-tasti-cz "b")
                                        "consult-buffer")
                                      (cons
                                        (scalpello-emacs-tasti-lega
                                          (cons (scalpello-emacs-tasti-meta "1") nil)
                                          "scalpello-arpione-vai-1")
                                        (cons
                                          (scalpello-emacs-tasti-lega
                                            (cons (scalpello-emacs-tasti-meta "2") nil)
                                            "scalpello-arpione-vai-2")
                                          (cons
                                            (scalpello-emacs-tasti-lega
                                              (cons (scalpello-emacs-tasti-meta "3") nil)
                                              "scalpello-arpione-vai-3")
                                            (cons
                                              (scalpello-emacs-tasti-lega
                                                (cons (scalpello-emacs-tasti-meta "4") nil)
                                                "scalpello-arpione-vai-4")
                                              (cons
                                                (scalpello-emacs-tasti-lega
                                                  (cons
                                                    (scalpello-emacs-tasti-ctrl "x")
                                                    (cons (scalpello-emacs-tasti-ctrl "b") nil))
                                                  "ibuffer")
                                                (cons
                                                  (scalpello-emacs-tasti-lega
                                                    (cons
                                                      (scalpello-emacs-tasti-ctrl "x")
                                                      (cons
                                                        (scalpello-emacs-tasti-semplice "b")
                                                        nil))
                                                    "consult-buffer")
                                                  (cons
                                                    (scalpello-emacs-tasti-lega
                                                      (cons
                                                        (scalpello-emacs-tasti-meta "y")
                                                        nil)
                                                      "consult-yank-pop")
                                                    nil))))))))))))))))))))))))
    (list 'tt)))

(defun scalpello-emacs-tasti-Legame.comando (a_51)
  (cond
    ((and (consp a_51) (eq (car a_51) 'legame)) (let* ((s_53 (nth 2 a_51))) s_53))
    (t (error "bottega: Legame.comando has no case for these arguments"))))

(defun scalpello-emacs-tasti-Legame.tasti (a_54)
  (cond
    ((and (consp a_54) (eq (car a_54) 'legame)) (let* ((s_55 (nth 1 a_54))) s_55))
    (t (error "bottega: Legame.tasti has no case for these arguments"))))

(defun scalpello-emacs-tasti-Mappa.legami (a_57)
  (cond
    ((and (consp a_57) (eq (car a_57) 'mappa)) (let* ((s_58 (nth 1 a_57))) s_58))
    (t (error "bottega: Mappa.legami has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.ctrl (a_60)
  (cond
    ((and (consp a_60) (eq (car a_60) 'tasto)) (let* ((s_61 (nth 1 a_60))) s_61))
    (t (error "bottega: Tasto.ctrl has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.lettera (a_64)
  (cond
    ((and (consp a_64) (eq (car a_64) 'tasto)) (let* ((s_67 (nth 3 a_64))) s_67))
    (t (error "bottega: Tasto.lettera has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.meta (a_68)
  (cond
    ((and (consp a_68) (eq (car a_68) 'tasto)) (let* ((s_70 (nth 2 a_68))) s_70))
    (t (error "bottega: Tasto.meta has no case for these arguments"))))

(defun scalpello-emacs-tasti--concat (a b) (concat a b))

(defun scalpello-emacs-tasti--same? (a_74 a_75)
  (let* ((s_76 a_74) (s_77 a_75))
    (scalpello-emacs-tasti--not (scalpello-emacs-tasti--distinct? s_76 s_77))))

(defun scalpello-emacs-tasti--and (a_78 a_79)
  (cond
    (a_78 (let* ((s_80 a_79)) s_80))
    ((not a_78) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-emacs-tasti--or (a_82 a_83)
  (cond
    (a_82 t)
    ((not a_82) (let* ((s_85 a_83)) s_85))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-emacs-tasti--not (a_86)
  (cond (a_86 nil) ((not a_86) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-emacs-tasti--distinct? (a b) (not (string= a b)))

(provide 'scalpello-emacs-tasti)
;;; scalpello-emacs-tasti.el ends here
