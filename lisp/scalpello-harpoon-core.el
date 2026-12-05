;;; scalpello-harpoon-core.el --- compiled by bottega from harpoon.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit harpoon.rkt and compile it again with
;;   racket -l bottega/elisp -- harpoon.rkt scalpello-harpoon-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   first-slot : (Π ((f String)) (≡ (add f nil) (:: f nil)))
;;   ≤?-reflexive : (Π ((n Nat)) (So (≤? n n)))
;;   ≤?-one-more : (Π ((n Nat)) (So (≤? n (add1 n))))
;;   appended : (∀ ((A Type)) (Π ((xs (List A))) (Π ((f A)) (≡ (length (++ xs (:: f nil))) (add1 (length xs))))))
;;   at-most-one-if : (Π ((c Bool)) (Π ((fs (List String))) (Π ((f String)) (So (≤? (length (if c fs (++ fs (:: f nil)))) (add1 (length fs)))))))
;;   at-most-one : (Π ((f String)) (Π ((fs (List String))) (So (≤? (length (add f fs)) (add1 (length fs))))))
;;   already-there : (≡ (add "init.el" (:: "init.el" (:: "lisp/a.el" nil))) (:: "init.el" (:: "lisp/a.el" nil)))

;;; Code:

(defun scalpello-harpoon-core-contains? (a_1 a_2)
  (cond
    ((null a_2) nil)
    ((consp a_2)
      (let* ((s_4 a_1) (s_5 (car a_2)) (s_6 (cdr a_2)))
        (scalpello-harpoon-core--or
          (scalpello-harpoon-core--same? s_4 s_5)
          (scalpello-harpoon-core-contains? s_4 s_6))))
    (t (error "bottega: contains? has no case for these arguments"))))

(defun scalpello-harpoon-core-add (a_7 a_8)
  (let* ((s_9 a_7) (s_10 a_8))
    (if (scalpello-harpoon-core-contains? s_9 s_10)
      s_10
      (scalpello-harpoon-core--++ s_10 (cons s_9 nil)))))

(defun scalpello-harpoon-core-slot (a_11 a_12)
  (cond
    ((null a_12) nil)
    ((consp a_12)
      (let* ((s_14 a_11) (s_15 (car a_12)) (s_16 (cdr a_12)))
        (if (scalpello-harpoon-core--same? s_14 s_15)
          (list 1)
          (scalpello-harpoon-core--slot/match888
            s_14
            s_15
            s_16
            (cons s_15 s_16)
            (scalpello-harpoon-core-slot s_14 s_16)))))
    (t (error "bottega: slot has no case for these arguments"))))

(defun scalpello-harpoon-core--same? (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-harpoon-core--not (scalpello-harpoon-core--distinct? s_19 s_20))))

(defun scalpello-harpoon-core--or (a_21 a_22)
  (cond
    (a_21 t)
    ((not a_21) (let* ((s_24 a_22)) s_24))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-harpoon-core--++ (a_25 a_26)
  (cond
    ((null a_25) (let* ((s_28 a_26)) s_28))
    ((consp a_25)
      (let* ((s_30 (car a_25)) (s_31 (cdr a_25)) (s_32 a_26))
        (cons s_30 (scalpello-harpoon-core--++ s_31 s_32))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-harpoon-core--slot/match888 (_a_33 _a_34 _a_35 _a_36 a_37)
  (cond
    ((null a_37) nil)
    ((consp a_37) (let* ((s_46 (car a_37))) (list (1+ s_46))))
    (t (error "bottega: slot/match888 has no case for these arguments"))))

(defun scalpello-harpoon-core--distinct? (a b) (not (string= a b)))

(defun scalpello-harpoon-core--not (a_49)
  (cond (a_49 nil) ((not a_49) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-harpoon-core)
;;; scalpello-harpoon-core.el ends here
