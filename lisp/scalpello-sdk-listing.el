;;; scalpello-sdk-listing.el --- compiled by bottega from listing.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit listing.rkt and compile it again with
;;   racket -l bottega/elisp -- listing.rkt scalpello-sdk-listing
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   only-the-open-one-shows-more : (≡ (captions (listing same-name plain-row one-detail (:: "a" (:: "b" (:: "c" nil))) (just "b"))) "\na\nb\n  more about b\nc")
;;   open-then-close : (≡ (toggle "b" (toggle "b" nothing)) nothing)
;;   one-at-a-time : (≡ (toggle "c" (toggle "b" nothing)) (just "c"))

;;; Code:

(defun scalpello-sdk-listing-toggle (a_1 a_2)
  (cond
    ((null a_2) (let* ((s_3 a_1)) (list s_3)))
    ((consp a_2)
      (let* ((s_4 a_1) (s_5 (car a_2)))
        (if (scalpello-sdk-listing--same? s_5 s_4) nil (list s_4))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-sdk-listing-opened? (a_6 a_7)
  (cond
    ((null a_7) nil)
    ((consp a_7) (let* ((s_9 a_6) (s_10 (car a_7))) (scalpello-sdk-listing--same? s_10 s_9)))
    (t (error "bottega: opened? has no case for these arguments"))))

(defun scalpello-sdk-listing-pad (a_11 a_12)
  (let* ((s_13 a_11) (s_14 a_12))
    (scalpello-sdk-listing--concat
      s_13
      (scalpello-sdk-listing--substring
        "                                        "
        0
        (scalpello-sdk-listing--∸ s_14 (scalpello-sdk-listing--string-length s_13))))))

(defun scalpello-sdk-listing-details-if (a_15 a_16)
  (cond
    (a_15 (let* ((s_18 a_16)) s_18))
    ((not a_15) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-sdk-listing-listing (a_21 a_22 a_23 a_24 a_25)
  (cond
    ((null a_24) nil)
    ((consp a_24)
      (let* ((s_34 a_21) (s_35 a_22) (s_36 a_23) (s_37 (car a_24)) (s_38 (cdr a_24)) (s_39 a_25))
        (cons
          (funcall s_35 s_37)
          (scalpello-sdk-listing--++
            (scalpello-sdk-listing-details-if
              (scalpello-sdk-listing-opened? (funcall s_34 s_37) s_39)
              (funcall s_36 s_37))
            (scalpello-sdk-listing-listing s_34 s_35 s_36 s_38 s_39)))))
    (t (error "bottega: listing has no case for these arguments"))))

(defun scalpello-sdk-listing-same-name (a_40) (let* ((s_41 a_40)) s_41))

(defun scalpello-sdk-listing-plain-row (a_42) (let* ((s_43 a_42)) (list 'row s_43 s_43 nil)))

(defun scalpello-sdk-listing-one-detail (a_44)
  (let* ((s_45 a_44))
    (cons
      (list
        'row
        (scalpello-sdk-listing--concat s_45 "/more")
        (scalpello-sdk-listing--concat "  more about " s_45)
        nil)
      nil)))

(defun scalpello-sdk-listing--same? (a_46 a_47)
  (let* ((s_48 a_46) (s_49 a_47))
    (scalpello-sdk-listing--not (scalpello-sdk-listing--distinct? s_48 s_49))))

(defun scalpello-sdk-listing--string-length (s) (length s))

(defun scalpello-sdk-listing--∸ (a_51 a_52) (max 0 (- a_51 a_52)))

(defun scalpello-sdk-listing--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-sdk-listing--concat (a b) (concat a b))

(defun scalpello-sdk-listing--++ (a_58 a_59)
  (cond
    ((null a_58) (let* ((s_61 a_59)) s_61))
    ((consp a_58)
      (let* ((s_63 (car a_58)) (s_64 (cdr a_58)) (s_65 a_59))
        (cons s_63 (scalpello-sdk-listing--++ s_64 s_65))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-sdk-listing--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-listing--not (a_68)
  (cond (a_68 nil) ((not a_68) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-listing)
;;; scalpello-sdk-listing.el ends here
