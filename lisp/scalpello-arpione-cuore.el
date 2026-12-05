;;; scalpello-arpione-cuore.el --- compiled by bottega from arpione.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit arpione.rkt and compile it again with
;;   racket -l bottega/elisp -- arpione.rkt scalpello-arpione-cuore
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   primo-posto : (Π ((f String)) (≡ (aggiungi f nil) (:: f nil)))
;;   ≤?-riflessivo : (Π ((n Nat)) (So (≤? n n)))
;;   ≤?-uno-in-più : (Π ((n Nat)) (So (≤? n (add1 n))))
;;   in-coda : (∀ ((A Type)) (Π ((xs (List A))) (Π ((f A)) (≡ (length (++ xs (:: f nil))) (add1 (length xs))))))
;;   al-più-uno-se : (Π ((c Bool)) (Π ((fs (List String))) (Π ((f String)) (So (≤? (length (if c fs (++ fs (:: f nil)))) (add1 (length fs)))))))
;;   al-più-uno : (Π ((f String)) (Π ((fs (List String))) (So (≤? (length (aggiungi f fs)) (add1 (length fs))))))
;;   già-c-è : (≡ (aggiungi "init.el" (:: "init.el" (:: "lisp/a.el" nil))) (:: "init.el" (:: "lisp/a.el" nil)))

;;; Code:

(defun scalpello-arpione-cuore-contiene? (a_1 a_2)
  (cond
    ((null a_2) nil)
    ((consp a_2)
      (let* ((s_4 a_1) (s_5 (car a_2)) (s_6 (cdr a_2)))
        (scalpello-arpione-cuore--or
          (scalpello-arpione-cuore--same? s_4 s_5)
          (scalpello-arpione-cuore-contiene? s_4 s_6))))
    (t (error "bottega: contiene? has no case for these arguments"))))

(defun scalpello-arpione-cuore-aggiungi (a_7 a_8)
  (let* ((s_9 a_7) (s_10 a_8))
    (if (scalpello-arpione-cuore-contiene? s_9 s_10)
      s_10
      (scalpello-arpione-cuore--++ s_10 (cons s_9 nil)))))

(defun scalpello-arpione-cuore-posto (a_11 a_12)
  (cond
    ((null a_12) nil)
    ((consp a_12)
      (let* ((s_14 a_11) (s_15 (car a_12)) (s_16 (cdr a_12)))
        (if (scalpello-arpione-cuore--same? s_14 s_15)
          (list 1)
          (scalpello-arpione-cuore--posto/match877
            s_14
            s_15
            s_16
            (cons s_15 s_16)
            (scalpello-arpione-cuore-posto s_14 s_16)))))
    (t (error "bottega: posto has no case for these arguments"))))

(defun scalpello-arpione-cuore--same? (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-arpione-cuore--not (scalpello-arpione-cuore--distinct? s_19 s_20))))

(defun scalpello-arpione-cuore--or (a_21 a_22)
  (cond
    (a_21 t)
    ((not a_21) (let* ((s_24 a_22)) s_24))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-arpione-cuore--++ (a_25 a_26)
  (cond
    ((null a_25) (let* ((s_28 a_26)) s_28))
    ((consp a_25)
      (let* ((s_30 (car a_25)) (s_31 (cdr a_25)) (s_32 a_26))
        (cons s_30 (scalpello-arpione-cuore--++ s_31 s_32))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-arpione-cuore--posto/match877 (_a_33 _a_34 _a_35 _a_36 a_37)
  (cond
    ((null a_37) nil)
    ((consp a_37) (let* ((s_46 (car a_37))) (list (1+ s_46))))
    (t (error "bottega: posto/match877 has no case for these arguments"))))

(defun scalpello-arpione-cuore--distinct? (a b) (not (string= a b)))

(defun scalpello-arpione-cuore--not (a_49)
  (cond (a_49 nil) ((not a_49) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-arpione-cuore)
;;; scalpello-arpione-cuore.el ends here
