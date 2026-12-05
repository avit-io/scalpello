;;; scalpello-emacs-tasti.el --- compiled by bottega from tasti.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit tasti.rkt and compile it again with
;;   racket -l bottega/elisp -- tasti.rkt scalpello-emacs-tasti
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   or-scambia : (Π ((x Bool)) (Π ((y Bool)) (≡ (or x y) (or y x))))
;;   conflitto-simmetrico : (Π ((a (List Tasto))) (Π ((b (List Tasto))) (≡ (in-conflitto? a b) (in-conflitto? b a))))
;;   Mappa.coerente : (Π ((%r Mappa)) (≡ (urti (Mappa.legami %r)) nil))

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

(defun scalpello-emacs-tasti-se-urta (a_34 a_35 a_36)
  (cond
    (a_34 (let* ((s_37 a_35) (s_38 a_36)) (cons s_37 s_38)))
    ((not a_34) (let* ((s_40 a_36)) s_40))
    (t (error "bottega: se-urta has no case for these arguments"))))

(defun scalpello-emacs-tasti-urti-di (a_41 a_42)
  (cond
    ((null a_42) nil)
    ((consp a_42)
      (let* ((s_44 a_41) (s_45 (car a_42)) (s_46 (cdr a_42)))
        (scalpello-emacs-tasti-se-urta
          (scalpello-emacs-tasti-in-conflitto?
            (scalpello-emacs-tasti-Legame.tasti s_44)
            (scalpello-emacs-tasti-Legame.tasti s_45))
          (scalpello-emacs-tasti--concat
            (scalpello-emacs-tasti-descrivi-sequenza (scalpello-emacs-tasti-Legame.tasti s_44))
            (scalpello-emacs-tasti--concat
              " urta "
              (scalpello-emacs-tasti-descrivi-sequenza
                (scalpello-emacs-tasti-Legame.tasti s_45))))
          (scalpello-emacs-tasti-urti-di s_44 s_46))))
    (t (error "bottega: urti-di has no case for these arguments"))))

(defun scalpello-emacs-tasti-urti (a_47)
  (cond
    ((null a_47) nil)
    ((consp a_47)
      (let* ((s_48 (car a_47)) (s_49 (cdr a_47)))
        (scalpello-emacs-tasti--++
          (scalpello-emacs-tasti-urti-di s_48 s_49)
          (scalpello-emacs-tasti-urti s_49))))
    (t (error "bottega: urti has no case for these arguments"))))

(defun scalpello-emacs-tasti-lega (a_50 a_51)
  (let* ((s_52 a_50) (s_53 a_51)) (list 'legame s_52 s_53)))

(defun scalpello-emacs-tasti-cz (a_54)
  (let* ((s_55 a_54))
    (cons (scalpello-emacs-tasti-ctrl "z") (cons (scalpello-emacs-tasti-semplice s_55) nil))))

(defun scalpello-emacs-tasti-czp (a_56)
  (let* ((s_57 a_56))
    (cons
      (scalpello-emacs-tasti-ctrl "z")
      (cons
        (scalpello-emacs-tasti-semplice "p")
        (cons (scalpello-emacs-tasti-semplice s_57) nil)))))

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
                                          (scalpello-emacs-tasti-cz "(")
                                          "scalpello-avvolgi")
                                        (cons
                                          (scalpello-emacs-tasti-lega
                                            (scalpello-emacs-tasti-cz ";")
                                            "scalpello-commenta-riga")
                                          (cons
                                            (scalpello-emacs-tasti-lega
                                              (scalpello-emacs-tasti-cz "i")
                                              "scalpello-jira")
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
                                                      (cons
                                                        (scalpello-emacs-tasti-meta "4")
                                                        nil)
                                                      "scalpello-arpione-vai-4")
                                                    (cons
                                                      (scalpello-emacs-tasti-lega
                                                        (cons
                                                          (scalpello-emacs-tasti-ctrl "x")
                                                          (cons
                                                            (scalpello-emacs-tasti-ctrl "b")
                                                            nil))
                                                        "ibuffer")
                                                      (cons
                                                        (scalpello-emacs-tasti-lega
                                                          (cons
                                                            (scalpello-emacs-tasti-ctrl "x")
                                                            (cons
                                                              (scalpello-emacs-tasti-semplice
                                                                "b")
                                                              nil))
                                                          "consult-buffer")
                                                        (cons
                                                          (scalpello-emacs-tasti-lega
                                                            (cons
                                                              (scalpello-emacs-tasti-meta "y")
                                                              nil)
                                                            "consult-yank-pop")
                                                          nil)))))))))))))))))))))))))))
    (list 'refl nil)))

(defun scalpello-emacs-tasti-Legame.comando (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'legame)) (let* ((s_60 (nth 2 a_58))) s_60))
    (t (error "bottega: Legame.comando has no case for these arguments"))))

(defun scalpello-emacs-tasti-Legame.tasti (a_61)
  (cond
    ((and (consp a_61) (eq (car a_61) 'legame)) (let* ((s_62 (nth 1 a_61))) s_62))
    (t (error "bottega: Legame.tasti has no case for these arguments"))))

(defun scalpello-emacs-tasti-Mappa.legami (a_64)
  (cond
    ((and (consp a_64) (eq (car a_64) 'mappa)) (let* ((s_65 (nth 1 a_64))) s_65))
    (t (error "bottega: Mappa.legami has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.ctrl (a_67)
  (cond
    ((and (consp a_67) (eq (car a_67) 'tasto)) (let* ((s_68 (nth 1 a_67))) s_68))
    (t (error "bottega: Tasto.ctrl has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.lettera (a_71)
  (cond
    ((and (consp a_71) (eq (car a_71) 'tasto)) (let* ((s_74 (nth 3 a_71))) s_74))
    (t (error "bottega: Tasto.lettera has no case for these arguments"))))

(defun scalpello-emacs-tasti-Tasto.meta (a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'tasto)) (let* ((s_77 (nth 2 a_75))) s_77))
    (t (error "bottega: Tasto.meta has no case for these arguments"))))

(defun scalpello-emacs-tasti--concat (a b) (concat a b))

(defun scalpello-emacs-tasti--same? (a_81 a_82)
  (let* ((s_83 a_81) (s_84 a_82))
    (scalpello-emacs-tasti--not (scalpello-emacs-tasti--distinct? s_83 s_84))))

(defun scalpello-emacs-tasti--and (a_85 a_86)
  (cond
    (a_85 (let* ((s_87 a_86)) s_87))
    ((not a_85) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-emacs-tasti--or (a_89 a_90)
  (cond
    (a_89 t)
    ((not a_89) (let* ((s_92 a_90)) s_92))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-emacs-tasti--++ (a_93 a_94)
  (cond
    ((null a_93) (let* ((s_96 a_94)) s_96))
    ((consp a_93)
      (let* ((s_98 (car a_93)) (s_99 (cdr a_93)) (s_100 a_94))
        (cons s_98 (scalpello-emacs-tasti--++ s_99 s_100))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-emacs-tasti--distinct? (a b) (not (string= a b)))

(defun scalpello-emacs-tasti--not (a_103)
  (cond (a_103 nil) ((not a_103) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-emacs-tasti)
;;; scalpello-emacs-tasti.el ends here
