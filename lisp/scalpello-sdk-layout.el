;;; scalpello-sdk-layout.el --- compiled by bottega from layout.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit layout.rkt and compile it again with
;;   racket -l bottega/elisp -- layout.rkt scalpello-sdk-layout
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   columns-follow-the-widest : (≡ (page-text (lay-out (small-table nothing))) "Two entries\napi                             fine       all good\ndefault-checkout-80@kubernetes  suffering  errors")
;;   details-are-their-own-table : (≡ (page-text (lay-out (small-table (just "api")))) "Two entries\napi                             fine       all good\n    first       1\n    the second  2\ndefault-checkout-80@kubernetes  suffering  errors")

;;; Code:

(defun scalpello-sdk-layout-plain (a_1) (let* ((s_2 a_1)) (list 'span (list 'neutral) s_2)))

(defun scalpello-sdk-layout-toned (a_3 a_4) (let* ((s_5 a_3) (s_6 a_4)) (list 'span s_5 s_6)))

(defun scalpello-sdk-layout-larger (a_7 a_8)
  (let* ((s_9 a_7) (s_10 a_8)) (if (scalpello-sdk-layout--≤? s_9 s_10) s_10 s_9)))

(defun scalpello-sdk-layout-lengths (a_11)
  (cond
    ((null a_11) nil)
    ((consp a_11)
      (let* ((s_12 (car a_11)) (s_13 (cdr a_11)))
        (cons
          (scalpello-sdk-layout--string-length (scalpello-sdk-layout--Span.text s_12))
          (scalpello-sdk-layout-lengths s_13))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-sdk-layout-widen (a_14 a_15)
  (cond
    ((null a_14) (let* ((s_16 a_15)) s_16))
    ((and (consp a_14) (null a_15))
      (let* ((s_17 (car a_14)) (s_18 (cdr a_14))) (cons s_17 s_18)))
    ((and (consp a_14) (consp a_15))
      (let* ((s_19 (car a_14)) (s_20 (cdr a_14)) (s_21 (car a_15)) (s_22 (cdr a_15)))
        (cons (scalpello-sdk-layout-larger s_19 s_21) (scalpello-sdk-layout-widen s_20 s_22))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-sdk-layout-widths (a_23)
  (cond
    ((null a_23) nil)
    ((consp a_23)
      (let* ((s_26 (car a_23)) (s_27 (cdr a_23)))
        (scalpello-sdk-layout-widen
          (scalpello-sdk-layout-widths s_27)
          (scalpello-sdk-layout-lengths (scalpello-sdk-layout-Item.cells s_26)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-sdk-layout-spaces (a_28)
  (cond
    ((eql a_28 0) "")
    ((> a_28 0)
      (let* ((s_29 (1- a_28)))
        (scalpello-sdk-layout--concat " " (scalpello-sdk-layout-spaces s_29))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-sdk-layout-gap () 2)

(defun scalpello-sdk-layout-none-left? (a_30)
  (cond
    ((null a_30) t)
    ((consp a_30) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-sdk-layout-first-width (a_33)
  (cond
    ((null a_33) 0)
    ((consp a_33) (let* ((s_34 (car a_33))) s_34))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-sdk-layout-other-widths (a_36)
  (cond
    ((null a_36) nil)
    ((consp a_36) (let* ((s_38 (cdr a_36))) s_38))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-sdk-layout-filled (a_39 a_40 a_41)
  (cond
    (a_39 (let* ((s_43 a_41)) s_43))
    ((not a_39)
      (let* ((s_44 a_40) (s_45 a_41))
        (list
          'span
          (scalpello-sdk-layout--Span.tone s_45)
          (scalpello-sdk-layout--concat
            (scalpello-sdk-layout--Span.text s_45)
            (scalpello-sdk-layout-spaces
              (scalpello-sdk-layout--+
                (scalpello-sdk-layout-gap)
                (scalpello-sdk-layout--∸
                  s_44
                  (scalpello-sdk-layout--string-length (scalpello-sdk-layout--Span.text s_45)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-sdk-layout-fill (a_46 a_47)
  (cond
    ((null a_47) nil)
    ((consp a_47)
      (let* ((s_49 a_46) (s_50 (car a_47)) (s_51 (cdr a_47)))
        (cons
          (scalpello-sdk-layout-filled
            (scalpello-sdk-layout-none-left? s_51)
            (scalpello-sdk-layout-first-width s_49)
            s_50)
          (scalpello-sdk-layout-fill (scalpello-sdk-layout-other-widths s_49) s_51))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-sdk-layout-indent () (list 'span (list 'neutral) "    "))

(defun scalpello-sdk-layout-lay-details (a_52 a_53)
  (cond
    ((null a_53) nil)
    ((consp a_53)
      (let* ((s_57 a_52) (s_58 (car a_53)) (s_59 (cdr a_53)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-sdk-layout-Item.id s_58))
            (cons
              (scalpello-sdk-layout-indent)
              (scalpello-sdk-layout-fill s_57 (scalpello-sdk-layout-Item.cells s_58)))
            (scalpello-sdk-layout-Item.actions s_58))
          (scalpello-sdk-layout-lay-details s_57 s_59))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-sdk-layout-open? (a_60 a_61)
  (cond
    ((null a_61) nil)
    ((consp a_61)
      (let* ((s_63 a_60) (s_64 (car a_61))) (scalpello-sdk-layout--same? s_64 s_63)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-sdk-layout-details-if (a_65 a_66)
  (cond
    (a_65
      (let* ((s_68 a_66))
        (scalpello-sdk-layout-lay-details (scalpello-sdk-layout-widths s_68) s_68)))
    ((not a_65) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-sdk-layout-items-of (a_71)
  (cond
    ((null a_71) nil)
    ((consp a_71)
      (let* ((s_74 (car a_71)) (s_75 (cdr a_71)))
        (cons (scalpello-sdk-layout-Entry.item s_74) (scalpello-sdk-layout-items-of s_75))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-entries (a_76 a_77 a_78)
  (cond
    ((null a_78) nil)
    ((consp a_78)
      (let* ((s_83 a_76) (s_84 a_77) (s_85 (car a_78)) (s_86 (cdr a_78)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-sdk-layout-Item.id (scalpello-sdk-layout-Entry.item s_85)))
            (scalpello-sdk-layout-fill
              s_83
              (scalpello-sdk-layout-Item.cells (scalpello-sdk-layout-Entry.item s_85)))
            (scalpello-sdk-layout-Item.actions (scalpello-sdk-layout-Entry.item s_85)))
          (scalpello-sdk-layout--++
            (scalpello-sdk-layout-details-if
              (scalpello-sdk-layout-open?
                (scalpello-sdk-layout-Item.id (scalpello-sdk-layout-Entry.item s_85))
                s_84)
              (scalpello-sdk-layout-Entry.details s_85))
            (scalpello-sdk-layout-lay-entries s_83 s_84 s_86)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-block (a_87)
  (cond
    ((and (consp a_87) (eq (car a_87) 'heading))
      (let* ((s_89 (nth 1 a_87)))
        (cons (list 'laid (list 'heading-line) nil (cons s_89 nil) nil) nil)))
    ((and (consp a_87) (eq (car a_87) 'note))
      (let* ((s_91 (nth 1 a_87)))
        (cons (list 'laid (list 'note-line) nil (cons s_91 nil) nil) nil)))
    ((and (consp a_87) (eq (car a_87) 'table))
      (let* ((s_93 (nth 1 a_87)) (s_94 (nth 2 a_87)))
        (scalpello-sdk-layout-lay-entries
          (scalpello-sdk-layout-widths (scalpello-sdk-layout-items-of s_93))
          s_94
          s_93)))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-blocks (a_95)
  (cond
    ((null a_95) nil)
    ((consp a_95)
      (let* ((s_98 (car a_95)) (s_99 (cdr a_95)))
        (scalpello-sdk-layout--++
          (scalpello-sdk-layout-lay-block s_98)
          (scalpello-sdk-layout-lay-blocks s_99))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-out (a_100)
  (let* ((s_102 a_100))
    (list
      'page
      (scalpello-sdk-layout-lay-blocks (scalpello-sdk-layout-Layout.blocks s_102))
      (scalpello-sdk-layout-Layout.anywhere s_102))))

(defun scalpello-sdk-layout-entry-of (a_103 a_104 a_105)
  (let* ((s_106 a_103) (s_107 a_104) (s_108 a_105))
    (list
      'entry
      (list
        'item
        s_106
        (cons
          (scalpello-sdk-layout-plain s_106)
          (cons
            (scalpello-sdk-layout-plain s_107)
            (cons (scalpello-sdk-layout-plain s_108) nil)))
        nil)
      (cons
        (list
          'item
          (scalpello-sdk-layout--concat s_106 "/1")
          (cons
            (scalpello-sdk-layout-plain "first")
            (cons (scalpello-sdk-layout-plain "1") nil))
          nil)
        (cons
          (list
            'item
            (scalpello-sdk-layout--concat s_106 "/2")
            (cons
              (scalpello-sdk-layout-plain "the second")
              (cons (scalpello-sdk-layout-plain "2") nil))
            nil)
          nil)))))

(defun scalpello-sdk-layout-small-table (a_109)
  (let* ((s_110 a_109))
    (list
      'layout
      (cons
        (list 'heading (scalpello-sdk-layout-plain "Two entries"))
        (cons
          (list
            'table
            (cons
              (scalpello-sdk-layout-entry-of "api" "fine" "all good")
              (cons
                (scalpello-sdk-layout-entry-of
                  "default-checkout-80@kubernetes"
                  "suffering"
                  "errors")
                nil))
            s_110)
          nil))
      nil)))

(defun scalpello-sdk-layout-Entry.details (a_111)
  (cond
    ((and (consp a_111) (eq (car a_111) 'entry)) (let* ((s_114 (nth 2 a_111))) s_114))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-sdk-layout-Entry.item (a_115)
  (cond
    ((and (consp a_115) (eq (car a_115) 'entry)) (let* ((s_117 (nth 1 a_115))) s_117))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.actions (a_119)
  (cond
    ((and (consp a_119) (eq (car a_119) 'item)) (let* ((s_123 (nth 3 a_119))) s_123))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.cells (a_124)
  (cond
    ((and (consp a_124) (eq (car a_124) 'item)) (let* ((s_127 (nth 2 a_124))) s_127))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.id (a_129)
  (cond
    ((and (consp a_129) (eq (car a_129) 'item)) (let* ((s_131 (nth 1 a_129))) s_131))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-sdk-layout-Layout.anywhere (a_134)
  (cond
    ((and (consp a_134) (eq (car a_134) 'layout)) (let* ((s_137 (nth 2 a_134))) s_137))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-sdk-layout-Layout.blocks (a_138)
  (cond
    ((and (consp a_138) (eq (car a_138) 'layout)) (let* ((s_140 (nth 1 a_138))) s_140))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-sdk-layout--≤? (a_142 a_143) (<= a_142 a_143))

(defun scalpello-sdk-layout--Span.text (a_144)
  (cond
    ((and (consp a_144) (eq (car a_144) 'span)) (let* ((s_146 (nth 2 a_144))) s_146))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-sdk-layout--string-length (s) (length s))

(defun scalpello-sdk-layout--concat (a b) (concat a b))

(defun scalpello-sdk-layout--Span.tone (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'span)) (let* ((s_151 (nth 1 a_150))) s_151))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-sdk-layout--∸ (a_153 a_154) (max 0 (- a_153 a_154)))

(defun scalpello-sdk-layout--+ (a_155 a_156) (+ a_155 a_156))

(defun scalpello-sdk-layout--same? (a_157 a_158)
  (let* ((s_159 a_157) (s_160 a_158))
    (scalpello-sdk-layout--not (scalpello-sdk-layout--distinct? s_159 s_160))))

(defun scalpello-sdk-layout--++ (a_161 a_162)
  (cond
    ((null a_161) (let* ((s_164 a_162)) s_164))
    ((consp a_161)
      (let* ((s_166 (car a_161)) (s_167 (cdr a_161)) (s_168 a_162))
        (cons s_166 (scalpello-sdk-layout--++ s_167 s_168))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-sdk-layout--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-layout--not (a_171)
  (cond (a_171 nil) ((not a_171) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-layout)
;;; scalpello-sdk-layout.el ends here
