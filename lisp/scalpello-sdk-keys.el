;;; scalpello-sdk-keys.el --- compiled by bottega from keys.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit keys.rkt and compile it again with
;;   racket -l bottega/elisp -- keys.rkt scalpello-sdk-keys
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   or-commutes : (Π ((x Bool)) (Π ((y Bool)) (≡ (or x y) (or y x))))
;;   conflict-symmetric : (Π ((a (List Key))) (Π ((b (List Key))) (≡ (conflict? a b) (conflict? b a))))
;;   Keymap.coherent : (Π ((%r Keymap)) (≡ (clashes (Keymap.bindings %r)) nil))

;;; Code:

(defun scalpello-sdk-keys-plain (a_1) (let* ((s_2 a_1)) (list 'key nil nil s_2)))

(defun scalpello-sdk-keys-ctrl (a_3) (let* ((s_4 a_3)) (list 'key t nil s_4)))

(defun scalpello-sdk-keys-meta (a_5) (let* ((s_6 a_5)) (list 'key nil t s_6)))

(defun scalpello-sdk-keys-describe (a_7)
  (let* ((s_8 a_7))
    (scalpello-sdk-keys--concat
      (if (scalpello-sdk-keys-Key.ctrl s_8) "C-" "")
      (scalpello-sdk-keys--concat
        (if (scalpello-sdk-keys-Key.meta s_8) "M-" "")
        (scalpello-sdk-keys-Key.letter s_8)))))

(defun scalpello-sdk-keys-describe-sequence (a_9)
  (cond
    ((null a_9) "")
    ((and (consp a_9) (null (cdr a_9)))
      (let* ((s_10 (car a_9))) (scalpello-sdk-keys-describe s_10)))
    ((consp a_9)
      (let* ((s_11 (car a_9)) (s_12 (cdr a_9)))
        (scalpello-sdk-keys--concat
          (scalpello-sdk-keys-describe s_11)
          (scalpello-sdk-keys--concat " " (scalpello-sdk-keys-describe-sequence s_12)))))
    (t (error "bottega: describe-sequence has no case for these arguments"))))

(defun scalpello-sdk-keys-same-bool? (a_13 a_14)
  (cond ((and a_13 a_14) t) ((and (not a_13) (not a_14)) t) (t nil)))

(defun scalpello-sdk-keys-same-key? (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-sdk-keys--and
      (scalpello-sdk-keys-same-bool?
        (scalpello-sdk-keys-Key.ctrl s_19)
        (scalpello-sdk-keys-Key.ctrl s_20))
      (scalpello-sdk-keys--and
        (scalpello-sdk-keys-same-bool?
          (scalpello-sdk-keys-Key.meta s_19)
          (scalpello-sdk-keys-Key.meta s_20))
        (scalpello-sdk-keys--same?
          (scalpello-sdk-keys-Key.letter s_19)
          (scalpello-sdk-keys-Key.letter s_20))))))

(defun scalpello-sdk-keys-prefix? (a_21 a_22)
  (cond
    ((null a_21) t)
    ((and (consp a_21) (null a_22)) nil)
    ((and (consp a_21) (consp a_22))
      (let* ((s_26 (car a_21)) (s_27 (cdr a_21)) (s_28 (car a_22)) (s_29 (cdr a_22)))
        (scalpello-sdk-keys--and
          (scalpello-sdk-keys-same-key? s_26 s_28)
          (scalpello-sdk-keys-prefix? s_27 s_29))))
    (t (error "bottega: prefix? has no case for these arguments"))))

(defun scalpello-sdk-keys-conflict? (a_30 a_31)
  (let* ((s_32 a_30) (s_33 a_31))
    (scalpello-sdk-keys--or
      (scalpello-sdk-keys-prefix? s_32 s_33)
      (scalpello-sdk-keys-prefix? s_33 s_32))))

(defun scalpello-sdk-keys-if-clash (a_34 a_35 a_36)
  (cond
    (a_34 (let* ((s_37 a_35) (s_38 a_36)) (cons s_37 s_38)))
    ((not a_34) (let* ((s_40 a_36)) s_40))
    (t (error "bottega: if-clash has no case for these arguments"))))

(defun scalpello-sdk-keys-clashes-of (a_41 a_42)
  (cond
    ((null a_42) nil)
    ((consp a_42)
      (let* ((s_44 a_41) (s_45 (car a_42)) (s_46 (cdr a_42)))
        (scalpello-sdk-keys-if-clash
          (scalpello-sdk-keys-conflict?
            (scalpello-sdk-keys-Binding.keys s_44)
            (scalpello-sdk-keys-Binding.keys s_45))
          (scalpello-sdk-keys--concat
            (scalpello-sdk-keys-describe-sequence (scalpello-sdk-keys-Binding.keys s_44))
            (scalpello-sdk-keys--concat
              " clashes with "
              (scalpello-sdk-keys-describe-sequence (scalpello-sdk-keys-Binding.keys s_45))))
          (scalpello-sdk-keys-clashes-of s_44 s_46))))
    (t (error "bottega: clashes-of has no case for these arguments"))))

(defun scalpello-sdk-keys-clashes (a_47)
  (cond
    ((null a_47) nil)
    ((consp a_47)
      (let* ((s_48 (car a_47)) (s_49 (cdr a_47)))
        (scalpello-sdk-keys--++
          (scalpello-sdk-keys-clashes-of s_48 s_49)
          (scalpello-sdk-keys-clashes s_49))))
    (t (error "bottega: clashes has no case for these arguments"))))

(defun scalpello-sdk-keys-bind (a_50 a_51)
  (let* ((s_52 a_50) (s_53 a_51)) (list 'binding s_52 s_53)))

(defun scalpello-sdk-keys-cz (a_54)
  (let* ((s_55 a_54))
    (cons (scalpello-sdk-keys-ctrl "z") (cons (scalpello-sdk-keys-plain s_55) nil))))

(defun scalpello-sdk-keys-czp (a_56)
  (let* ((s_57 a_56))
    (cons
      (scalpello-sdk-keys-ctrl "z")
      (cons (scalpello-sdk-keys-plain "p") (cons (scalpello-sdk-keys-plain s_57) nil)))))

(defun scalpello-sdk-keys-scalpello ()
  (list
    'keymap
    (cons
      (scalpello-sdk-keys-bind (scalpello-sdk-keys-czp "f") "project-find-file")
      (cons
        (scalpello-sdk-keys-bind (scalpello-sdk-keys-czp "s") "consult-ripgrep")
        (cons
          (scalpello-sdk-keys-bind (scalpello-sdk-keys-czp "v") "dired-jump")
          (cons
            (scalpello-sdk-keys-bind (scalpello-sdk-keys-czp "b") "consult-project-buffer")
            (cons
              (scalpello-sdk-keys-bind (scalpello-sdk-keys-czp "c") "project-compile")
              (cons
                (scalpello-sdk-keys-bind (scalpello-sdk-keys-cz "a") "scalpello-harpoon-add")
                (cons
                  (scalpello-sdk-keys-bind (scalpello-sdk-keys-cz "e") "scalpello-harpoon-menu")
                  (cons
                    (scalpello-sdk-keys-bind
                      (scalpello-sdk-keys-cz "f")
                      "scalpello-tmux-sessionizer")
                    (cons
                      (scalpello-sdk-keys-bind
                        (scalpello-sdk-keys-cz "t")
                        "scalpello-tmux-window")
                      (cons
                        (scalpello-sdk-keys-bind
                          (scalpello-sdk-keys-cz "s")
                          "scalpello-tmux-send")
                        (cons
                          (scalpello-sdk-keys-bind
                            (scalpello-sdk-keys-cz "r")
                            "scalpello-bench-recipe")
                          (cons
                            (scalpello-sdk-keys-bind (scalpello-sdk-keys-cz "R") "recompile")
                            (cons
                              (scalpello-sdk-keys-bind
                                (scalpello-sdk-keys-cz "q")
                                "scalpello-bench-notebook")
                              (cons
                                (scalpello-sdk-keys-bind
                                  (scalpello-sdk-keys-cz "o")
                                  "scalpello-ocra-toggle")
                                (cons
                                  (scalpello-sdk-keys-bind (scalpello-sdk-keys-cz "u") "vundo")
                                  (cons
                                    (scalpello-sdk-keys-bind
                                      (scalpello-sdk-keys-cz "g")
                                      "magit-status")
                                    (cons
                                      (scalpello-sdk-keys-bind
                                        (scalpello-sdk-keys-cz "b")
                                        "consult-buffer")
                                      (cons
                                        (scalpello-sdk-keys-bind
                                          (scalpello-sdk-keys-cz "(")
                                          "scalpello-wrap")
                                        (cons
                                          (scalpello-sdk-keys-bind
                                            (scalpello-sdk-keys-cz ";")
                                            "scalpello-comment-line")
                                          (cons
                                            (scalpello-sdk-keys-bind
                                              (scalpello-sdk-keys-cz "k")
                                              "scalpello-stacks")
                                            (cons
                                              (scalpello-sdk-keys-bind
                                                (scalpello-sdk-keys-cz "w")
                                                "scalpello-limes")
                                              (cons
                                                (scalpello-sdk-keys-bind
                                                  (scalpello-sdk-keys-cz "i")
                                                  "scalpello-jira")
                                                (cons
                                                  (scalpello-sdk-keys-bind
                                                    (scalpello-sdk-keys-cz "m")
                                                    "scalpello-mail")
                                                  (cons
                                                    (scalpello-sdk-keys-bind
                                                      (cons (scalpello-sdk-keys-meta "1") nil)
                                                      "scalpello-harpoon-go-1")
                                                    (cons
                                                      (scalpello-sdk-keys-bind
                                                        (cons (scalpello-sdk-keys-meta "2") nil)
                                                        "scalpello-harpoon-go-2")
                                                      (cons
                                                        (scalpello-sdk-keys-bind
                                                          (cons
                                                            (scalpello-sdk-keys-meta "3")
                                                            nil)
                                                          "scalpello-harpoon-go-3")
                                                        (cons
                                                          (scalpello-sdk-keys-bind
                                                            (cons
                                                              (scalpello-sdk-keys-meta "4")
                                                              nil)
                                                            "scalpello-harpoon-go-4")
                                                          (cons
                                                            (scalpello-sdk-keys-bind
                                                              (cons
                                                                (scalpello-sdk-keys-ctrl "x")
                                                                (cons
                                                                  (scalpello-sdk-keys-ctrl "b")
                                                                  nil))
                                                              "ibuffer")
                                                            (cons
                                                              (scalpello-sdk-keys-bind
                                                                (cons
                                                                  (scalpello-sdk-keys-ctrl "x")
                                                                  (cons
                                                                    (scalpello-sdk-keys-plain
                                                                      "b")
                                                                    nil))
                                                                "consult-buffer")
                                                              (cons
                                                                (scalpello-sdk-keys-bind
                                                                  (cons
                                                                    (scalpello-sdk-keys-meta
                                                                      "y")
                                                                    nil)
                                                                  "consult-yank-pop")
                                                                nil))))))))))))))))))))))))))))))
    (list 'refl 'prova)))

(defun scalpello-sdk-keys-Binding.command (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'binding)) (let* ((s_60 (nth 2 a_58))) s_60))
    (t (error "bottega: Binding.command has no case for these arguments"))))

(defun scalpello-sdk-keys-Binding.keys (a_61)
  (cond
    ((and (consp a_61) (eq (car a_61) 'binding)) (let* ((s_62 (nth 1 a_61))) s_62))
    (t (error "bottega: Binding.keys has no case for these arguments"))))

(defun scalpello-sdk-keys-Key.ctrl (a_64)
  (cond
    ((and (consp a_64) (eq (car a_64) 'key)) (let* ((s_65 (nth 1 a_64))) s_65))
    (t (error "bottega: Key.ctrl has no case for these arguments"))))

(defun scalpello-sdk-keys-Key.letter (a_68)
  (cond
    ((and (consp a_68) (eq (car a_68) 'key)) (let* ((s_71 (nth 3 a_68))) s_71))
    (t (error "bottega: Key.letter has no case for these arguments"))))

(defun scalpello-sdk-keys-Key.meta (a_72)
  (cond
    ((and (consp a_72) (eq (car a_72) 'key)) (let* ((s_74 (nth 2 a_72))) s_74))
    (t (error "bottega: Key.meta has no case for these arguments"))))

(defun scalpello-sdk-keys-Keymap.bindings (a_76)
  (cond
    ((and (consp a_76) (eq (car a_76) 'keymap)) (let* ((s_77 (nth 1 a_76))) s_77))
    (t (error "bottega: Keymap.bindings has no case for these arguments"))))

(defun scalpello-sdk-keys--concat (a b) (concat a b))

(defun scalpello-sdk-keys--same? (a_81 a_82)
  (let* ((s_83 a_81) (s_84 a_82))
    (scalpello-sdk-keys--not (scalpello-sdk-keys--distinct? s_83 s_84))))

(defun scalpello-sdk-keys--and (a_85 a_86)
  (cond
    (a_85 (let* ((s_87 a_86)) s_87))
    ((not a_85) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-sdk-keys--or (a_89 a_90)
  (cond
    (a_89 t)
    ((not a_89) (let* ((s_92 a_90)) s_92))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-sdk-keys--++ (a_93 a_94)
  (cond
    ((null a_93) (let* ((s_96 a_94)) s_96))
    ((consp a_93)
      (let* ((s_98 (car a_93)) (s_99 (cdr a_93)) (s_100 a_94))
        (cons s_98 (scalpello-sdk-keys--++ s_99 s_100))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-sdk-keys--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-keys--not (a_103)
  (cond (a_103 nil) ((not a_103) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-keys)
;;; scalpello-sdk-keys.el ends here
