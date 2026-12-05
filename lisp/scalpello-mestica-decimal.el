;;; scalpello-mestica-decimal.el --- compiled by bottega from decimal.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit decimal.rkt and compile it again with
;;   racket -l bottega/elisp -- decimal.rkt scalpello-mestica-decimal
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   two-thirds : (≡ (decimal-from "0.6666") (just (decimal #:digits 6666 #:scale 4 #:unit 10000)))
;;   per-minute : (≡ (times-up 60 (decimal #:digits 6666 #:scale 4 #:unit 10000)) 40)
;;   milliseconds : (≡ (times-round 1000 (decimal #:digits 84 #:scale 2 #:unit 100)) 840)
;;   per-thousand : (≡ (ratio-round 1000 (decimal #:digits 108 #:scale 3 #:unit 1000) (decimal #:digits 15 #:scale 1 #:unit 10)) 72)
;;   small : (≡ (decimal-from "1.6e-05") (just (decimal #:digits 16 #:scale 6 #:unit 1000000)))
;;   not-a-number : (≡ (decimal-from "NaN") nothing)
;;   not-a-measure : (≡ (decimal-from "+Inf") nothing)
;;   a-half-goes-up : (≡ (times-round 1 (decimal #:digits 5 #:scale 1 #:unit 10)) 1)
;;   divided : (≡ (div-floor 1000 7) 142)

;;; Code:

(defun scalpello-mestica-decimal-pow10 (a_1)
  (cond
    ((eql a_1 0) 1)
    ((> a_1 0)
      (let* ((s_2 (1- a_1)))
        (scalpello-mestica-decimal--* (scalpello-mestica-decimal-pow10 s_2) 10)))
    (t (error "bottega: pow10 has no case for these arguments"))))

(defun scalpello-mestica-decimal-digit (a_3)
  (let* ((s_4 a_3))
    (if (scalpello-mestica-decimal--same? s_4 "0")
      (list 0)
      (if (scalpello-mestica-decimal--same? s_4 "1")
        (list 1)
        (if (scalpello-mestica-decimal--same? s_4 "2")
          (list 2)
          (if (scalpello-mestica-decimal--same? s_4 "3")
            (list 3)
            (if (scalpello-mestica-decimal--same? s_4 "4")
              (list 4)
              (if (scalpello-mestica-decimal--same? s_4 "5")
                (list 5)
                (if (scalpello-mestica-decimal--same? s_4 "6")
                  (list 6)
                  (if (scalpello-mestica-decimal--same? s_4 "7")
                    (list 7)
                    (if (scalpello-mestica-decimal--same? s_4 "8")
                      (list 8)
                      (if (scalpello-mestica-decimal--same? s_4 "9") (list 9) nil))))))))))))

(defun scalpello-mestica-decimal-after-digit (a_5 a_6)
  (let* ((s_7 a_5) (s_8 a_6))
    (list
      'scanning
      (scalpello-mestica-decimal--+
        (scalpello-mestica-decimal--* (scalpello-mestica-decimal-Scanning.acc s_7) 10)
        s_8)
      (scalpello-mestica-decimal-Scanning.dot s_7)
      (if (scalpello-mestica-decimal-Scanning.dot s_7)
        (1+ (scalpello-mestica-decimal-Scanning.scale s_7))
        (scalpello-mestica-decimal-Scanning.scale s_7))
      t)))

(defun scalpello-mestica-decimal-next-char (a_9 a_10)
  (let* ((s_11 a_9) (s_12 a_10))
    (if (scalpello-mestica-decimal--same? s_11 ".")
      (if (scalpello-mestica-decimal-Scanning.dot s_12)
        nil
        (list
          (list
            'scanning
            (scalpello-mestica-decimal-Scanning.acc s_12)
            t
            (scalpello-mestica-decimal-Scanning.scale s_12)
            (scalpello-mestica-decimal-Scanning.any s_12))))
      (scalpello-mestica-decimal--next-char/match1068
        s_11
        s_12
        (scalpello-mestica-decimal-digit s_11)))))

(defun scalpello-mestica-decimal-finish (a_13)
  (let* ((s_14 a_13))
    (if (scalpello-mestica-decimal-Scanning.any s_14)
      (list
        (list
          'decimal
          (scalpello-mestica-decimal-Scanning.acc s_14)
          (scalpello-mestica-decimal-Scanning.scale s_14)
          (scalpello-mestica-decimal-pow10 (scalpello-mestica-decimal-Scanning.scale s_14))))
      nil)))

(defun scalpello-mestica-decimal-scan (a_15 a_16 a_17 a_18)
  (cond
    ((null a_18) nil)
    ((and (eql a_15 0) (consp a_18))
      (let* ((s_24 (car a_18))) (scalpello-mestica-decimal-finish s_24)))
    ((and (> a_15 0) (consp a_18))
      (let* ((s_25 (1- a_15)) (s_26 a_16) (s_27 a_17) (s_28 (car a_18)))
        (scalpello-mestica-decimal-scan
          s_25
          s_26
          (1+ s_27)
          (scalpello-mestica-decimal-next-char
            (scalpello-mestica-decimal--substring s_26 s_27 (1+ s_27))
            s_28))))
    (t (error "bottega: scan has no case for these arguments"))))

(defun scalpello-mestica-decimal-plain-decimal (a_29)
  (let* ((s_30 a_29))
    (scalpello-mestica-decimal-scan
      (scalpello-mestica-decimal--string-length s_30)
      s_30
      0
      (list (list 'scanning 0 nil 0 nil)))))

(defun scalpello-mestica-decimal-shifted (a_31 a_32 a_33)
  (let* ((s_34 a_31) (s_35 a_32) (s_36 a_33))
    (if s_35
      (list
        'decimal
        (scalpello-mestica-decimal-Decimal.digits s_34)
        (scalpello-mestica-decimal--+ (scalpello-mestica-decimal-Decimal.scale s_34) s_36)
        (scalpello-mestica-decimal--*
          (scalpello-mestica-decimal-Decimal.unit s_34)
          (scalpello-mestica-decimal-pow10 s_36)))
      (list
        'decimal
        (scalpello-mestica-decimal--*
          (scalpello-mestica-decimal-Decimal.digits s_34)
          (scalpello-mestica-decimal-pow10 s_36))
        (scalpello-mestica-decimal-Decimal.scale s_34)
        (scalpello-mestica-decimal-Decimal.unit s_34)))))

(defun scalpello-mestica-decimal-with-exponent (a_37 a_38)
  (let* ((s_39 a_37) (s_40 a_38))
    (scalpello-mestica-decimal--with-exponent/match1212
      s_39
      s_40
      s_39
      (scalpello-mestica-decimal-plain-decimal
        (if (scalpello-mestica-decimal--same? (scalpello-mestica-decimal--substring s_40 0 1) "-")
          (scalpello-mestica-decimal--substring
            s_40
            1
            (scalpello-mestica-decimal--string-length s_40))
          (if (scalpello-mestica-decimal--same? (scalpello-mestica-decimal--substring s_40 0 1) "+")
            (scalpello-mestica-decimal--substring
              s_40
              1
              (scalpello-mestica-decimal--string-length s_40))
            s_40))))))

(defun scalpello-mestica-decimal-decimal-from (a_41)
  (let* ((s_42 a_41))
    (scalpello-mestica-decimal--decimal-from/match1266
      s_42
      (scalpello-mestica-decimal--split s_42 "e"))))

(defun scalpello-mestica-decimal-two-to (a_43)
  (cond
    ((eql a_43 0) 1)
    ((> a_43 0)
      (let* ((s_44 (1- a_43)))
        (scalpello-mestica-decimal--* (scalpello-mestica-decimal-two-to s_44) 2)))
    (t (error "bottega: two-to has no case for these arguments"))))

(defun scalpello-mestica-decimal-div-from (a_45 a_46 a_47 a_48)
  (cond
    ((eql a_45 0)
      (let* ((s_49 a_46) (s_50 a_47) (s_51 a_48))
        (if (scalpello-mestica-decimal--≤? (scalpello-mestica-decimal--* (scalpello-mestica-decimal--+ s_51 1) s_50) s_49)
          (scalpello-mestica-decimal--+ s_51 1)
          s_51)))
    ((> a_45 0)
      (let* ((s_52 (1- a_45)) (s_53 a_46) (s_54 a_47) (s_55 a_48))
        (scalpello-mestica-decimal-div-from
          s_52
          s_53
          s_54
          (if (scalpello-mestica-decimal--≤? (scalpello-mestica-decimal--* (scalpello-mestica-decimal--+ s_55 (scalpello-mestica-decimal-two-to (1+ s_52))) s_54) s_53)
            (scalpello-mestica-decimal--+ s_55 (scalpello-mestica-decimal-two-to (1+ s_52)))
            s_55))))
    (t (error "bottega: div-from has no case for these arguments"))))

(defun scalpello-mestica-decimal-top-bit (a_56 a_57)
  (cond
    ((eql a_56 0) 0)
    ((> a_56 0)
      (let* ((s_59 (1- a_56)) (s_60 a_57))
        (if (scalpello-mestica-decimal--≤? (scalpello-mestica-decimal-two-to (1+ s_59)) s_60)
          (1+ s_59)
          (scalpello-mestica-decimal-top-bit s_59 s_60))))
    (t (error "bottega: top-bit has no case for these arguments"))))

(defun scalpello-mestica-decimal-div-floor (a_61 a_62)
  (let* ((s_63 a_61) (s_64 a_62))
    (if (scalpello-mestica-decimal--nat=? s_64 0)
      0
      (scalpello-mestica-decimal-div-from
        (scalpello-mestica-decimal-top-bit 160 s_63)
        s_63
        s_64
        0))))

(defun scalpello-mestica-decimal-div-ceiling (a_65 a_66)
  (let* ((s_67 a_65) (s_68 a_66))
    (scalpello-mestica-decimal-div-floor
      (scalpello-mestica-decimal--+ s_67 (scalpello-mestica-decimal--∸ s_68 1))
      s_68)))

(defun scalpello-mestica-decimal-div-round (a_69 a_70)
  (let* ((s_71 a_69) (s_72 a_70))
    (scalpello-mestica-decimal-div-floor
      (scalpello-mestica-decimal--+ (scalpello-mestica-decimal--* s_71 2) s_72)
      (scalpello-mestica-decimal--* s_72 2))))

(defun scalpello-mestica-decimal-times-up (a_73 a_74)
  (let* ((s_75 a_73) (s_76 a_74))
    (scalpello-mestica-decimal-div-ceiling
      (scalpello-mestica-decimal--* (scalpello-mestica-decimal-Decimal.digits s_76) s_75)
      (scalpello-mestica-decimal-Decimal.unit s_76))))

(defun scalpello-mestica-decimal-times-round (a_77 a_78)
  (let* ((s_79 a_77) (s_80 a_78))
    (scalpello-mestica-decimal-div-round
      (scalpello-mestica-decimal--* (scalpello-mestica-decimal-Decimal.digits s_80) s_79)
      (scalpello-mestica-decimal-Decimal.unit s_80))))

(defun scalpello-mestica-decimal-ratio-round (a_81 a_82 a_83)
  (let* ((s_84 a_81) (s_85 a_82) (s_86 a_83))
    (scalpello-mestica-decimal-div-round
      (scalpello-mestica-decimal--*
        (scalpello-mestica-decimal--*
          (scalpello-mestica-decimal-Decimal.digits s_85)
          (scalpello-mestica-decimal-Decimal.unit s_86))
        s_84)
      (scalpello-mestica-decimal--*
        (scalpello-mestica-decimal-Decimal.digits s_86)
        (scalpello-mestica-decimal-Decimal.unit s_85)))))

(defun scalpello-mestica-decimal-positive? (a_87)
  (let* ((s_88 a_87))
    (scalpello-mestica-decimal--not
      (scalpello-mestica-decimal--nat=? (scalpello-mestica-decimal-Decimal.digits s_88) 0))))

(defun scalpello-mestica-decimal-Decimal.digits (a_89)
  (cond
    ((and (consp a_89) (eq (car a_89) 'decimal)) (let* ((s_90 (nth 1 a_89))) s_90))
    (t (error "bottega: Decimal.digits has no case for these arguments"))))

(defun scalpello-mestica-decimal-Decimal.scale (a_93)
  (cond
    ((and (consp a_93) (eq (car a_93) 'decimal)) (let* ((s_95 (nth 2 a_93))) s_95))
    (t (error "bottega: Decimal.scale has no case for these arguments"))))

(defun scalpello-mestica-decimal-Decimal.unit (a_97)
  (cond
    ((and (consp a_97) (eq (car a_97) 'decimal)) (let* ((s_100 (nth 3 a_97))) s_100))
    (t (error "bottega: Decimal.unit has no case for these arguments"))))

(defun scalpello-mestica-decimal-Scanning.acc (a_101)
  (cond
    ((and (consp a_101) (eq (car a_101) 'scanning)) (let* ((s_102 (nth 1 a_101))) s_102))
    (t (error "bottega: Scanning.acc has no case for these arguments"))))

(defun scalpello-mestica-decimal-Scanning.any (a_106)
  (cond
    ((and (consp a_106) (eq (car a_106) 'scanning)) (let* ((s_110 (nth 4 a_106))) s_110))
    (t (error "bottega: Scanning.any has no case for these arguments"))))

(defun scalpello-mestica-decimal-Scanning.dot (a_111)
  (cond
    ((and (consp a_111) (eq (car a_111) 'scanning)) (let* ((s_113 (nth 2 a_111))) s_113))
    (t (error "bottega: Scanning.dot has no case for these arguments"))))

(defun scalpello-mestica-decimal-Scanning.scale (a_116)
  (cond
    ((and (consp a_116) (eq (car a_116) 'scanning)) (let* ((s_119 (nth 3 a_116))) s_119))
    (t (error "bottega: Scanning.scale has no case for these arguments"))))

(defun scalpello-mestica-decimal--* (a_121 a_122) (* a_121 a_122))

(defun scalpello-mestica-decimal--same? (a_123 a_124)
  (let* ((s_125 a_123) (s_126 a_124))
    (scalpello-mestica-decimal--not (scalpello-mestica-decimal--distinct? s_125 s_126))))

(defun scalpello-mestica-decimal--+ (a_127 a_128) (+ a_127 a_128))

(defun scalpello-mestica-decimal--next-char/match1068 (_a_129 a_130 a_131)
  (cond
    ((null a_131) nil)
    ((consp a_131)
      (let* ((s_135 a_130) (s_136 (car a_131)))
        (list (scalpello-mestica-decimal-after-digit s_135 s_136))))
    (t (error "bottega: next-char/match1068 has no case for these arguments"))))

(defun scalpello-mestica-decimal--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-mestica-decimal--string-length (s) (length s))

(defun scalpello-mestica-decimal--with-exponent/match1212 (_a_141 a_142 a_143 a_144)
  (cond
    ((and (consp a_143) (consp a_144))
      (let* ((s_146 a_142) (s_147 (car a_143)) (s_148 (car a_144)))
        (if (scalpello-mestica-decimal--nat=? (scalpello-mestica-decimal-Decimal.scale s_148) 0)
          (list
            (scalpello-mestica-decimal-shifted
              s_147
              (scalpello-mestica-decimal--same?
                (scalpello-mestica-decimal--substring s_146 0 1)
                "-")
              (scalpello-mestica-decimal-Decimal.digits s_148)))
          nil)))
    (t nil)))

(defun scalpello-mestica-decimal--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-mestica-decimal--decimal-from/match1266 (_a_155 a_156)
  (cond
    ((and (consp a_156) (null (cdr a_156)))
      (let* ((s_158 (car a_156))) (scalpello-mestica-decimal-plain-decimal s_158)))
    ((and (consp a_156) (consp (cdr a_156)) (null (cdr (cdr a_156))))
      (let* ((s_160 (car a_156)) (s_161 (car (cdr a_156))))
        (scalpello-mestica-decimal-with-exponent
          (scalpello-mestica-decimal-plain-decimal s_160)
          s_161)))
    (t nil)))

(defun scalpello-mestica-decimal--≤? (a_164 a_165) (<= a_164 a_165))

(defun scalpello-mestica-decimal--nat=? (a_166 a_167) (= a_166 a_167))

(defun scalpello-mestica-decimal--∸ (a_168 a_169) (max 0 (- a_168 a_169)))

(defun scalpello-mestica-decimal--not (a_170)
  (cond (a_170 nil) ((not a_170) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-mestica-decimal--distinct? (a b) (not (string= a b)))

(provide 'scalpello-mestica-decimal)
;;; scalpello-mestica-decimal.el ends here
