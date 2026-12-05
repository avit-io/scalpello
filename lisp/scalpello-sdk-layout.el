;;; scalpello-sdk-layout.el --- compiled by bottega from layout.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit layout.rkt and compile it again with
;;   racket -l bottega/elisp -- layout.rkt scalpello-sdk-layout
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   columns-follow-the-widest : (≡ (page-text (lay-out (small-table nothing))) "Two entries\nservice                         condition  why\napi                             fine       all good\ndefault-checkout-80@kubernetes  suffering  errors")
;;   details-are-their-own-table : (≡ (page-text (lay-out (small-table (just "api")))) "Two entries\nservice                         condition  why\napi                             fine       all good\n    first       1\n    the second  2\ndefault-checkout-80@kubernetes  suffering  errors")
;;   open-then-close : (≡ (toggle "b" (toggle "b" nothing)) nothing)
;;   one-at-a-time : (≡ (toggle "c" (toggle "b" nothing)) (just "c"))

;;; Code:

(defun scalpello-sdk-layout-plain (a_1) (let* ((s_2 a_1)) (list 'span (list 'neutral) s_2)))

(defun scalpello-sdk-layout-toned (a_3 a_4) (let* ((s_5 a_3) (s_6 a_4)) (list 'span s_5 s_6)))

(defun scalpello-sdk-layout-toggle (a_7 a_8)
  (cond
    ((null a_8) (let* ((s_9 a_7)) (list s_9)))
    ((consp a_8)
      (let* ((s_10 a_7) (s_11 (car a_8)))
        (if (scalpello-sdk-layout--same? s_11 s_10) nil (list s_10))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-sdk-layout-larger (a_12 a_13)
  (let* ((s_14 a_12) (s_15 a_13)) (if (scalpello-sdk-layout--≤? s_14 s_15) s_15 s_14)))

(defun scalpello-sdk-layout-lengths (a_16)
  (cond
    ((null a_16) nil)
    ((consp a_16)
      (let* ((s_17 (car a_16)) (s_18 (cdr a_16)))
        (cons
          (scalpello-sdk-layout--string-length (scalpello-sdk-layout--Span.text s_17))
          (scalpello-sdk-layout-lengths s_18))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-sdk-layout-widen (a_19 a_20)
  (cond
    ((null a_19) (let* ((s_21 a_20)) s_21))
    ((and (consp a_19) (null a_20))
      (let* ((s_22 (car a_19)) (s_23 (cdr a_19))) (cons s_22 s_23)))
    ((and (consp a_19) (consp a_20))
      (let* ((s_24 (car a_19)) (s_25 (cdr a_19)) (s_26 (car a_20)) (s_27 (cdr a_20)))
        (cons (scalpello-sdk-layout-larger s_24 s_26) (scalpello-sdk-layout-widen s_25 s_27))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-sdk-layout-widths (a_28)
  (cond
    ((null a_28) nil)
    ((consp a_28)
      (let* ((s_31 (car a_28)) (s_32 (cdr a_28)))
        (scalpello-sdk-layout-widen
          (scalpello-sdk-layout-widths s_32)
          (scalpello-sdk-layout-lengths (scalpello-sdk-layout-Item.cells s_31)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-sdk-layout-spaces (a_33)
  (cond
    ((eql a_33 0) "")
    ((> a_33 0)
      (let* ((s_34 (1- a_33)))
        (scalpello-sdk-layout--concat " " (scalpello-sdk-layout-spaces s_34))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-sdk-layout-gap () 2)

(defun scalpello-sdk-layout-none-left? (a_35)
  (cond
    ((null a_35) t)
    ((consp a_35) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-sdk-layout-first-width (a_38)
  (cond
    ((null a_38) 0)
    ((consp a_38) (let* ((s_39 (car a_38))) s_39))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-sdk-layout-other-widths (a_41)
  (cond
    ((null a_41) nil)
    ((consp a_41) (let* ((s_43 (cdr a_41))) s_43))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-sdk-layout-filled (a_44 a_45 a_46)
  (cond
    (a_44 (let* ((s_48 a_46)) s_48))
    ((not a_44)
      (let* ((s_49 a_45) (s_50 a_46))
        (list
          'span
          (scalpello-sdk-layout--Span.tone s_50)
          (scalpello-sdk-layout--concat
            (scalpello-sdk-layout--Span.text s_50)
            (scalpello-sdk-layout-spaces
              (scalpello-sdk-layout--+
                (scalpello-sdk-layout-gap)
                (scalpello-sdk-layout--∸
                  s_49
                  (scalpello-sdk-layout--string-length (scalpello-sdk-layout--Span.text s_50)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-sdk-layout-fill (a_51 a_52)
  (cond
    ((null a_52) nil)
    ((consp a_52)
      (let* ((s_54 a_51) (s_55 (car a_52)) (s_56 (cdr a_52)))
        (cons
          (scalpello-sdk-layout-filled
            (scalpello-sdk-layout-none-left? s_56)
            (scalpello-sdk-layout-first-width s_54)
            s_55)
          (scalpello-sdk-layout-fill (scalpello-sdk-layout-other-widths s_54) s_56))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-sdk-layout-indent () (list 'span (list 'neutral) "    "))

(defun scalpello-sdk-layout-lay-details (a_57 a_58)
  (cond
    ((null a_58) nil)
    ((consp a_58)
      (let* ((s_62 a_57) (s_63 (car a_58)) (s_64 (cdr a_58)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-sdk-layout-Item.id s_63))
            (cons
              (scalpello-sdk-layout-indent)
              (scalpello-sdk-layout-fill s_62 (scalpello-sdk-layout-Item.cells s_63)))
            (scalpello-sdk-layout-Item.actions s_63))
          (scalpello-sdk-layout-lay-details s_62 s_64))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-sdk-layout-open? (a_65 a_66)
  (cond
    ((null a_66) nil)
    ((consp a_66)
      (let* ((s_68 a_65) (s_69 (car a_66))) (scalpello-sdk-layout--same? s_69 s_68)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-sdk-layout-details-if (a_70 a_71)
  (cond
    (a_70
      (let* ((s_73 a_71))
        (scalpello-sdk-layout-lay-details (scalpello-sdk-layout-widths s_73) s_73)))
    ((not a_70) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-sdk-layout-items-of (a_76)
  (cond
    ((null a_76) nil)
    ((consp a_76)
      (let* ((s_79 (car a_76)) (s_80 (cdr a_76)))
        (cons (scalpello-sdk-layout-Entry.item s_79) (scalpello-sdk-layout-items-of s_80))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-entries (a_81 a_82 a_83)
  (cond
    ((null a_83) nil)
    ((consp a_83)
      (let* ((s_88 a_81) (s_89 a_82) (s_90 (car a_83)) (s_91 (cdr a_83)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-sdk-layout-Item.id (scalpello-sdk-layout-Entry.item s_90)))
            (scalpello-sdk-layout-fill
              s_88
              (scalpello-sdk-layout-Item.cells (scalpello-sdk-layout-Entry.item s_90)))
            (scalpello-sdk-layout-Item.actions (scalpello-sdk-layout-Entry.item s_90)))
          (scalpello-sdk-layout--++
            (scalpello-sdk-layout-details-if
              (scalpello-sdk-layout-open?
                (scalpello-sdk-layout-Item.id (scalpello-sdk-layout-Entry.item s_90))
                s_89)
              (scalpello-sdk-layout-Entry.details s_90))
            (scalpello-sdk-layout-lay-entries s_88 s_89 s_91)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-sdk-layout-header-if (a_92 a_93)
  (cond
    (a_92 nil)
    ((not a_92) (let* ((s_97 a_93)) (cons (list 'laid (list 'header-line) nil s_97 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-block (a_98)
  (cond
    ((and (consp a_98) (eq (car a_98) 'heading))
      (let* ((s_100 (nth 1 a_98)))
        (cons (list 'laid (list 'heading-line) nil (cons s_100 nil) nil) nil)))
    ((and (consp a_98) (eq (car a_98) 'note))
      (let* ((s_102 (nth 1 a_98)))
        (cons (list 'laid (list 'note-line) nil (cons s_102 nil) nil) nil)))
    ((and (consp a_98) (eq (car a_98) 'table))
      (let* ((s_104 (nth 1 a_98)) (s_105 (nth 2 a_98)) (s_106 (nth 3 a_98)))
        (scalpello-sdk-layout--++
          (scalpello-sdk-layout-header-if
            (scalpello-sdk-layout-none-left? s_104)
            (scalpello-sdk-layout-fill
              (scalpello-sdk-layout-widen
                (scalpello-sdk-layout-widths (scalpello-sdk-layout-items-of s_105))
                (scalpello-sdk-layout-lengths s_104))
              s_104))
          (scalpello-sdk-layout-lay-entries
            (scalpello-sdk-layout-widen
              (scalpello-sdk-layout-widths (scalpello-sdk-layout-items-of s_105))
              (scalpello-sdk-layout-lengths s_104))
            s_106
            s_105))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-blocks (a_107)
  (cond
    ((null a_107) nil)
    ((consp a_107)
      (let* ((s_110 (car a_107)) (s_111 (cdr a_107)))
        (scalpello-sdk-layout--++
          (scalpello-sdk-layout-lay-block s_110)
          (scalpello-sdk-layout-lay-blocks s_111))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-sdk-layout-lay-out (a_112)
  (let* ((s_114 a_112))
    (list
      'page
      (scalpello-sdk-layout-lay-blocks (scalpello-sdk-layout-Layout.blocks s_114))
      (scalpello-sdk-layout-Layout.anywhere s_114))))

(defun scalpello-sdk-layout-entry-of (a_115 a_116 a_117)
  (let* ((s_118 a_115) (s_119 a_116) (s_120 a_117))
    (list
      'entry
      (list
        'item
        s_118
        (cons
          (scalpello-sdk-layout-plain s_118)
          (cons
            (scalpello-sdk-layout-plain s_119)
            (cons (scalpello-sdk-layout-plain s_120) nil)))
        nil)
      (cons
        (list
          'item
          (scalpello-sdk-layout--concat s_118 "/1")
          (cons
            (scalpello-sdk-layout-plain "first")
            (cons (scalpello-sdk-layout-plain "1") nil))
          nil)
        (cons
          (list
            'item
            (scalpello-sdk-layout--concat s_118 "/2")
            (cons
              (scalpello-sdk-layout-plain "the second")
              (cons (scalpello-sdk-layout-plain "2") nil))
            nil)
          nil)))))

(defun scalpello-sdk-layout-small-table (a_121)
  (let* ((s_122 a_121))
    (list
      'layout
      (cons
        (list 'heading (scalpello-sdk-layout-plain "Two entries"))
        (cons
          (list
            'table
            (cons
              (scalpello-sdk-layout-toned (list 'muted) "service")
              (cons
                (scalpello-sdk-layout-toned (list 'muted) "condition")
                (cons (scalpello-sdk-layout-toned (list 'muted) "why") nil)))
            (cons
              (scalpello-sdk-layout-entry-of "api" "fine" "all good")
              (cons
                (scalpello-sdk-layout-entry-of
                  "default-checkout-80@kubernetes"
                  "suffering"
                  "errors")
                nil))
            s_122)
          nil))
      nil)))

(defun scalpello-sdk-layout-Entry.details (a_123)
  (cond
    ((and (consp a_123) (eq (car a_123) 'entry)) (let* ((s_126 (nth 2 a_123))) s_126))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-sdk-layout-Entry.item (a_127)
  (cond
    ((and (consp a_127) (eq (car a_127) 'entry)) (let* ((s_129 (nth 1 a_127))) s_129))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.actions (a_131)
  (cond
    ((and (consp a_131) (eq (car a_131) 'item)) (let* ((s_135 (nth 3 a_131))) s_135))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.cells (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'item)) (let* ((s_139 (nth 2 a_136))) s_139))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-sdk-layout-Item.id (a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'item)) (let* ((s_143 (nth 1 a_141))) s_143))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-sdk-layout-Layout.anywhere (a_146)
  (cond
    ((and (consp a_146) (eq (car a_146) 'layout)) (let* ((s_149 (nth 2 a_146))) s_149))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-sdk-layout-Layout.blocks (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'layout)) (let* ((s_152 (nth 1 a_150))) s_152))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-sdk-layout--same? (a_154 a_155)
  (let* ((s_156 a_154) (s_157 a_155))
    (scalpello-sdk-layout--not (scalpello-sdk-layout--distinct? s_156 s_157))))

(defun scalpello-sdk-layout--≤? (a_158 a_159) (<= a_158 a_159))

(defun scalpello-sdk-layout--Span.text (a_160)
  (cond
    ((and (consp a_160) (eq (car a_160) 'span)) (let* ((s_162 (nth 2 a_160))) s_162))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-sdk-layout--string-length (s) (length s))

(defun scalpello-sdk-layout--concat (a b) (concat a b))

(defun scalpello-sdk-layout--Span.tone (a_166)
  (cond
    ((and (consp a_166) (eq (car a_166) 'span)) (let* ((s_167 (nth 1 a_166))) s_167))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-sdk-layout--∸ (a_169 a_170) (max 0 (- a_169 a_170)))

(defun scalpello-sdk-layout--+ (a_171 a_172) (+ a_171 a_172))

(defun scalpello-sdk-layout--++ (a_173 a_174)
  (cond
    ((null a_173) (let* ((s_176 a_174)) s_176))
    ((consp a_173)
      (let* ((s_178 (car a_173)) (s_179 (cdr a_173)) (s_180 a_174))
        (cons s_178 (scalpello-sdk-layout--++ s_179 s_180))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-sdk-layout--distinct? (a b) (not (string= a b)))

(defun scalpello-sdk-layout--not (a_183)
  (cond (a_183 nil) ((not a_183) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-sdk-layout)
;;; scalpello-sdk-layout.el ends here
