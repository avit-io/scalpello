;;; scalpello-perimeter-core.el --- compiled by bottega from perimeter.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit perimeter.rkt and compile it again with
;;   racket -l bottega/elisp -- perimeter.rkt scalpello-perimeter-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   kept-if : (Π ((c Bool)) (Π ((x Reading)) (Π ((e Reading)) (Π ((rest (List Reading))) (Π ((ins (List Reading))) (→ (≡ (length ins) (add1 (length rest))) (≡ (length (if c (:: x (:: e rest)) (:: e ins))) (add1 (add1 (length rest))))))))))
;;   insert-keeps : (Π ((o Objective)) (Π ((x Reading)) (Π ((rs (List Reading))) (≡ (length (insert-by-rank o x rs)) (add1 (length rs))))))
;;   nothing-lost : (Π ((o Objective)) (Π ((rs (List Reading))) (≡ (length (worst-first o rs)) (length rs))))
;;   all-is-well : (≡ (session watch quiet-evening nil) "All is well: 3 services within their objectives\napi               fine       errors 0.1%, p95 120ms, rate 720/min\ncheckout          fine       errors 0.0%, p95 210ms, rate 90/min\nsearch            fine       errors 0.2%, p95 95ms, rate 300/min")
;;   where-it-hurts : (≡ (session watch bad-night nil) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min")
;;   one-opened : (≡ (session watch bad-night (:: (open "checkout") nil)) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\n    rate    90/min\n    errors  7.2%      limit 1.0%      beyond\n    p95     840ms     limit 500ms     beyond\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min")
;;   not-reachable : (≡ (session watch no-prometheus nil) "The perimeter cannot be read: connection refused\n» the perimeter cannot be read: connection refused")
;;   Finding.beyond : (Π ((%r Finding)) (So (<? (Finding.limit %r) (Finding.value %r))))

;;; Code:

(defun scalpello-perimeter-core-finding-of (a_1 a_2 a_3)
  (cond
    ((null a_3) nil)
    ((consp a_3)
      (let* ((s_6 a_1) (s_7 a_2) (s_8 (car a_3)))
        (scalpello-perimeter-core--decide
          (scalpello-perimeter-core--<? s_7 s_8)
          (lambda (b_9) (cons (list 'finding s_6 s_8 s_7 b_9) nil))
          (lambda (_x_10) nil))))
    (t (error "bottega: finding-of has no case for these arguments"))))

(defun scalpello-perimeter-core-near? (a_11 a_12)
  (let* ((s_13 a_11) (s_14 a_12))
    (scalpello-perimeter-core--≤?
      (scalpello-perimeter-core--* 4 s_13)
      (scalpello-perimeter-core--* 5 s_14))))

(defun scalpello-perimeter-core-near (a_15 a_16 a_17)
  (cond
    ((null a_17) nil)
    ((consp a_17)
      (let* ((s_20 a_15) (s_21 a_16) (s_22 (car a_17)))
        (if (scalpello-perimeter-core-near? s_21 s_22) (cons s_20 nil) nil)))
    (t (error "bottega: near has no case for these arguments"))))

(defun scalpello-perimeter-core-no-traffic? (a_23)
  (cond
    ((null a_23) nil)
    ((consp a_23) (let* ((s_24 (car a_23))) (scalpello-perimeter-core--nat=? s_24 0)))
    (t (error "bottega: no-traffic? has no case for these arguments"))))

(defun scalpello-perimeter-core-unmeasured? (a_25 a_26)
  (cond ((and (null a_25) (null a_26)) t) (t nil)))

(defun scalpello-perimeter-core-calm (a_29 a_30)
  (cond
    (a_29 (list 'blind))
    ((and (not a_29) (consp a_30))
      (let* ((s_32 (car a_30)) (s_33 (cdr a_30))) (list 'strained s_32 s_33)))
    ((and (not a_29) (null a_30)) (list 'fine))
    (t (error "bottega: calm has no case for these arguments"))))

(defun scalpello-perimeter-core-condition-from (a_34 a_35 a_36 a_37)
  (cond
    ((consp a_36) (let* ((s_40 (car a_36)) (s_41 (cdr a_36))) (list 'suffering s_40 s_41)))
    ((and a_34 (null a_36)) (list 'silent))
    ((and (not a_34) (null a_36))
      (let* ((s_45 a_35) (s_46 a_37)) (scalpello-perimeter-core-calm s_45 s_46)))
    (t (error "bottega: condition-from has no case for these arguments"))))

(defun scalpello-perimeter-core-judge (a_47 a_48)
  (let* ((s_49 a_47) (s_50 a_48))
    (scalpello-perimeter-core-condition-from
      (scalpello-perimeter-core-no-traffic? (scalpello-perimeter-core-Reading.rate s_50))
      (scalpello-perimeter-core-unmeasured?
        (scalpello-perimeter-core-Reading.errors s_50)
        (scalpello-perimeter-core-Reading.duration s_50))
      (scalpello-perimeter-core--++
        (scalpello-perimeter-core-finding-of
          (list 'the-errors)
          (scalpello-perimeter-core-Objective.max-errors s_49)
          (scalpello-perimeter-core-Reading.errors s_50))
        (scalpello-perimeter-core-finding-of
          (list 'the-duration)
          (scalpello-perimeter-core-Objective.max-duration s_49)
          (scalpello-perimeter-core-Reading.duration s_50)))
      (scalpello-perimeter-core--++
        (scalpello-perimeter-core-near
          (list 'the-errors)
          (scalpello-perimeter-core-Objective.max-errors s_49)
          (scalpello-perimeter-core-Reading.errors s_50))
        (scalpello-perimeter-core-near
          (list 'the-duration)
          (scalpello-perimeter-core-Objective.max-duration s_49)
          (scalpello-perimeter-core-Reading.duration s_50))))))

(defun scalpello-perimeter-core-rank-of (a_51)
  (cond
    ((and (consp a_51) (eq (car a_51) 'suffering)) 0)
    ((and (consp a_51) (eq (car a_51) 'silent)) 1)
    ((and (consp a_51) (eq (car a_51) 'blind)) 2)
    ((and (consp a_51) (eq (car a_51) 'strained)) 3)
    ((and (consp a_51) (eq (car a_51) 'fine)) 4)
    (t (error "bottega: rank-of has no case for these arguments"))))

(defun scalpello-perimeter-core-rank (a_56 a_57)
  (let* ((s_58 a_56) (s_59 a_57))
    (scalpello-perimeter-core-rank-of (scalpello-perimeter-core-judge s_58 s_59))))

(defun scalpello-perimeter-core-insert-by-rank (a_60 a_61 a_62)
  (cond
    ((null a_62) (let* ((s_64 a_61)) (cons s_64 nil)))
    ((consp a_62)
      (let* ((s_65 a_60) (s_66 a_61) (s_67 (car a_62)) (s_68 (cdr a_62)))
        (if (scalpello-perimeter-core--≤? (scalpello-perimeter-core-rank s_65 s_66) (scalpello-perimeter-core-rank s_65 s_67))
          (cons s_66 (cons s_67 s_68))
          (cons s_67 (scalpello-perimeter-core-insert-by-rank s_65 s_66 s_68)))))
    (t (error "bottega: insert-by-rank has no case for these arguments"))))

(defun scalpello-perimeter-core-worst-first (a_69 a_70)
  (cond
    ((null a_70) nil)
    ((consp a_70)
      (let* ((s_72 a_69) (s_73 (car a_70)) (s_74 (cdr a_70)))
        (scalpello-perimeter-core-insert-by-rank
          s_72
          s_73
          (scalpello-perimeter-core-worst-first s_72 s_74))))
    (t (error "bottega: worst-first has no case for these arguments"))))

(defun scalpello-perimeter-core-measure-from (a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'none)) (list nil))
    ((and (consp a_75) (eq (car a_75) 'number)) (let* ((s_76 (nth 1 a_75))) (list (list s_76))))
    (t nil)))

(defun scalpello-perimeter-core-reading-with (a_78 a_79 a_80 a_81)
  (cond
    ((and (consp a_79) (consp a_80) (consp a_81))
      (let* ((s_82 a_78) (s_83 (car a_79)) (s_84 (car a_80)) (s_85 (car a_81)))
        (list (list 'reading s_82 s_83 s_84 s_85))))
    (t nil)))

(defun scalpello-perimeter-core-reading-from (a_90)
  (cond
    ((and (consp a_90) (eq (car a_90) 'cell) (consp (nth 1 a_90)) (eq (car (nth 1 a_90)) 'text) (consp (nth 2 a_90)) (eq (car (nth 2 a_90)) 'cell) (consp (nth 2 (nth 2 a_90))) (eq (car (nth 2 (nth 2 a_90))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_90)))) (eq (car (nth 2 (nth 2 (nth 2 a_90)))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_90))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_90))))) 'none))
      (let* ((s_91 (nth 1 (nth 1 a_90))) (s_92 (nth 1 (nth 2 a_90))) (s_93 (nth 1 (nth 2 (nth 2 a_90)))) (s_94 (nth 1 (nth 2 (nth 2 (nth 2 a_90))))))
        (scalpello-perimeter-core-reading-with
          s_91
          (scalpello-perimeter-core-measure-from s_92)
          (scalpello-perimeter-core-measure-from s_93)
          (scalpello-perimeter-core-measure-from s_94))))
    (t nil)))

(defun scalpello-perimeter-core-together (a_96 a_97)
  (cond
    ((and (consp a_96) (consp a_97))
      (let* ((s_98 (car a_96)) (s_99 (car a_97))) (list (cons s_98 s_99))))
    (t nil)))

(defun scalpello-perimeter-core-list-from (a_102)
  (cond
    ((and (consp a_102) (eq (car a_102) 'none)) (list nil))
    ((and (consp a_102) (eq (car a_102) 'cell))
      (let* ((s_103 (nth 1 a_102)) (s_104 (nth 2 a_102)))
        (scalpello-perimeter-core-together
          (scalpello-perimeter-core-reading-from s_103)
          (scalpello-perimeter-core-list-from s_104))))
    (t nil)))

(defun scalpello-perimeter-core-from-readings (a_106)
  (let* ((s_107 a_106))
    (scalpello-perimeter-core--from-readings/match3251
      s_107
      (scalpello-perimeter-core-list-from s_107))))

(defun scalpello-perimeter-core-from-world (_a_108 a_109)
  (cond
    ((and (consp a_109) (eq (car a_109) 'text))
      (let* ((s_111 (nth 1 a_109))) (list 'unreachable s_111)))
    (t (let* ((s_113 a_109)) (scalpello-perimeter-core-from-readings s_113)))))

(defun scalpello-perimeter-core-toggle (a_114 a_115)
  (cond
    ((null a_115) (let* ((s_116 a_114)) (list s_116)))
    ((consp a_115)
      (let* ((s_117 a_114) (s_118 (car a_115)))
        (if (scalpello-perimeter-core--same? s_118 s_117) nil (list s_117))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-perimeter-core-read-again () (list 'call "readings" "perimeter/read" nil))

(defun scalpello-perimeter-core-update (a_119 a_120)
  (cond
    ((and (consp a_120) (eq (car a_120) 'arrived))
      (let* ((s_121 a_119) (s_122 (nth 1 a_120)))
        (list
          'step
          (list
            'model
            (scalpello-perimeter-core-Model.objective s_121)
            (list s_122)
            nil
            (scalpello-perimeter-core-Model.opened s_121))
          nil)))
    ((and (consp a_120) (eq (car a_120) 'unreachable))
      (let* ((s_123 a_119) (s_124 (nth 1 a_120)))
        (list
          'step
          (list
            'model
            (scalpello-perimeter-core-Model.objective s_123)
            (scalpello-perimeter-core-Model.readings s_123)
            (list s_124)
            (scalpello-perimeter-core-Model.opened s_123))
          (cons
            (list
              'say
              (scalpello-perimeter-core--concat "the perimeter cannot be read: " s_124))
            nil))))
    ((and (consp a_120) (eq (car a_120) 'not-understood))
      (let* ((s_125 a_119))
        (list
          'step
          (list
            'model
            (scalpello-perimeter-core-Model.objective s_125)
            (scalpello-perimeter-core-Model.readings s_125)
            (list "the answer does not have the shape of a list of readings")
            (scalpello-perimeter-core-Model.opened s_125))
          (cons (list 'say "did not understand the readings") nil))))
    ((and (consp a_120) (eq (car a_120) 'open))
      (let* ((s_126 a_119) (s_127 (nth 1 a_120)))
        (list
          'step
          (list
            'model
            (scalpello-perimeter-core-Model.objective s_126)
            (scalpello-perimeter-core-Model.readings s_126)
            (scalpello-perimeter-core-Model.trouble s_126)
            (scalpello-perimeter-core-toggle
              s_127
              (scalpello-perimeter-core-Model.opened s_126)))
          nil)))
    ((and (consp a_120) (eq (car a_120) 'reload))
      (let* ((s_128 a_119)) (list 'step s_128 (cons (scalpello-perimeter-core-read-again) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-perimeter-core-signal-name (a_129)
  (cond
    ((and (consp a_129) (eq (car a_129) 'the-rate)) "rate")
    ((and (consp a_129) (eq (car a_129) 'the-errors)) "errors")
    ((and (consp a_129) (eq (car a_129) 'the-duration)) "p95")
    (t (error "bottega: signal-name has no case for these arguments"))))

(defun scalpello-perimeter-core-percent (a_130)
  (let* ((s_131 a_130))
    (if (scalpello-perimeter-core--<? s_131 10)
      (scalpello-perimeter-core--concat
        "0."
        (scalpello-perimeter-core--concat (scalpello-perimeter-core--show s_131) "%"))
      (scalpello-perimeter-core--concat
        (scalpello-perimeter-core--substring
          (scalpello-perimeter-core--show s_131)
          0
          (scalpello-perimeter-core--∸
            (scalpello-perimeter-core--string-length (scalpello-perimeter-core--show s_131))
            1))
        (scalpello-perimeter-core--concat
          "."
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core--substring
              (scalpello-perimeter-core--show s_131)
              (scalpello-perimeter-core--∸
                (scalpello-perimeter-core--string-length (scalpello-perimeter-core--show s_131))
                1)
              (scalpello-perimeter-core--string-length (scalpello-perimeter-core--show s_131)))
            "%"))))))

(defun scalpello-perimeter-core-value-text (a_132 a_133)
  (cond
    ((and (consp a_132) (eq (car a_132) 'the-rate))
      (let* ((s_134 a_133))
        (scalpello-perimeter-core--concat (scalpello-perimeter-core--show s_134) "/min")))
    ((and (consp a_132) (eq (car a_132) 'the-errors))
      (let* ((s_135 a_133)) (scalpello-perimeter-core-percent s_135)))
    ((and (consp a_132) (eq (car a_132) 'the-duration))
      (let* ((s_136 a_133))
        (scalpello-perimeter-core--concat (scalpello-perimeter-core--show s_136) "ms")))
    (t (error "bottega: value-text has no case for these arguments"))))

(defun scalpello-perimeter-core-measured (a_137 a_138)
  (cond
    ((null a_138) nil)
    ((consp a_138)
      (let* ((s_140 a_137) (s_141 (car a_138)))
        (cons
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core-signal-name s_140)
            (scalpello-perimeter-core--concat
              " "
              (scalpello-perimeter-core-value-text s_140 s_141)))
          nil)))
    (t (error "bottega: measured has no case for these arguments"))))

(defun scalpello-perimeter-core-join-rest (a_142 a_143)
  (cond
    ((null a_143) "")
    ((consp a_143)
      (let* ((s_145 a_142) (s_146 (car a_143)) (s_147 (cdr a_143)))
        (scalpello-perimeter-core--concat
          s_145
          (scalpello-perimeter-core--concat
            s_146
            (scalpello-perimeter-core-join-rest s_145 s_147)))))
    (t (error "bottega: join-rest has no case for these arguments"))))

(defun scalpello-perimeter-core-join-with (a_148 a_149)
  (cond
    ((null a_149) "")
    ((consp a_149)
      (let* ((s_151 a_148) (s_152 (car a_149)) (s_153 (cdr a_149)))
        (scalpello-perimeter-core--concat
          s_152
          (scalpello-perimeter-core-join-rest s_151 s_153))))
    (t (error "bottega: join-with has no case for these arguments"))))

(defun scalpello-perimeter-core-finding-text (a_154)
  (let* ((s_155 a_154))
    (scalpello-perimeter-core--concat
      (scalpello-perimeter-core-signal-name (scalpello-perimeter-core-Finding.signal s_155))
      (scalpello-perimeter-core--concat
        " "
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-value-text
            (scalpello-perimeter-core-Finding.signal s_155)
            (scalpello-perimeter-core-Finding.value s_155))
          (scalpello-perimeter-core--concat
            ", limit "
            (scalpello-perimeter-core-value-text
              (scalpello-perimeter-core-Finding.signal s_155)
              (scalpello-perimeter-core-Finding.limit s_155))))))))

(defun scalpello-perimeter-core-and-more (a_156)
  (cond
    ((null a_156) "")
    ((consp a_156)
      (let* ((s_157 (car a_156)) (s_158 (cdr a_156)))
        (scalpello-perimeter-core--concat
          ", and "
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core--show
              (scalpello-perimeter-core--length (cons s_157 s_158)))
            " more"))))
    (t (error "bottega: and-more has no case for these arguments"))))

(defun scalpello-perimeter-core-all-measures (a_159)
  (let* ((s_160 a_159))
    (scalpello-perimeter-core-join-with
      ", "
      (scalpello-perimeter-core--++
        (scalpello-perimeter-core-measured
          (list 'the-errors)
          (scalpello-perimeter-core-Reading.errors s_160))
        (scalpello-perimeter-core--++
          (scalpello-perimeter-core-measured
            (list 'the-duration)
            (scalpello-perimeter-core-Reading.duration s_160))
          (scalpello-perimeter-core-measured
            (list 'the-rate)
            (scalpello-perimeter-core-Reading.rate s_160)))))))

(defun scalpello-perimeter-core-condition-word (a_161)
  (cond
    ((and (consp a_161) (eq (car a_161) 'suffering)) "suffering")
    ((and (consp a_161) (eq (car a_161) 'silent)) "silent")
    ((and (consp a_161) (eq (car a_161) 'blind)) "blind")
    ((and (consp a_161) (eq (car a_161) 'strained)) "strained")
    ((and (consp a_161) (eq (car a_161) 'fine)) "fine")
    (t (error "bottega: condition-word has no case for these arguments"))))

(defun scalpello-perimeter-core-reason (a_166 a_167)
  (cond
    ((and (consp a_166) (eq (car a_166) 'suffering))
      (let* ((s_168 (nth 1 a_166)) (s_169 (nth 2 a_166)))
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-finding-text s_168)
          (scalpello-perimeter-core-and-more s_169))))
    ((and (consp a_166) (eq (car a_166) 'silent)) "no request reaches it")
    ((and (consp a_166) (eq (car a_166) 'blind)) "no probe measures its errors or its duration")
    ((and (consp a_166) (eq (car a_166) 'strained))
      (let* ((s_175 a_167))
        (scalpello-perimeter-core--concat
          "near the limit: "
          (scalpello-perimeter-core-all-measures s_175))))
    ((and (consp a_166) (eq (car a_166) 'fine))
      (let* ((s_176 a_167)) (scalpello-perimeter-core-all-measures s_176)))
    (t (error "bottega: reason has no case for these arguments"))))

(defun scalpello-perimeter-core-pad (a_177 a_178)
  (let* ((s_179 a_177) (s_180 a_178))
    (scalpello-perimeter-core--concat
      s_179
      (scalpello-perimeter-core--substring
        "                        "
        0
        (scalpello-perimeter-core--∸ s_180 (scalpello-perimeter-core--string-length s_179))))))

(defun scalpello-perimeter-core-against (a_181 a_182)
  (let* ((s_183 a_181) (s_184 a_182))
    (if (scalpello-perimeter-core--<? s_183 s_184)
      "beyond"
      (if (scalpello-perimeter-core-near? s_183 s_184) "near" "within"))))

(defun scalpello-perimeter-core-signal-line (a_185 a_186 a_187)
  (let* ((s_188 a_185) (s_189 a_186) (s_190 a_187))
    (scalpello-perimeter-core--concat
      "    "
      (scalpello-perimeter-core--concat
        (scalpello-perimeter-core-pad (scalpello-perimeter-core-signal-name s_188) 8)
        (scalpello-perimeter-core--signal-line/match3523 s_188 s_189 s_190 s_190 s_189)))))

(defun scalpello-perimeter-core-detail-rows (a_191 a_192)
  (let* ((s_193 a_191) (s_194 a_192))
    (cons
      (list
        'row
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-Reading.service s_194)
          "/rate")
        (scalpello-perimeter-core-signal-line
          (list 'the-rate)
          nil
          (scalpello-perimeter-core-Reading.rate s_194))
        nil)
      (cons
        (list
          'row
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core-Reading.service s_194)
            "/errors")
          (scalpello-perimeter-core-signal-line
            (list 'the-errors)
            (list (scalpello-perimeter-core-Objective.max-errors s_193))
            (scalpello-perimeter-core-Reading.errors s_194))
          nil)
        (cons
          (list
            'row
            (scalpello-perimeter-core--concat
              (scalpello-perimeter-core-Reading.service s_194)
              "/p95")
            (scalpello-perimeter-core-signal-line
              (list 'the-duration)
              (list (scalpello-perimeter-core-Objective.max-duration s_193))
              (scalpello-perimeter-core-Reading.duration s_194))
            nil)
          nil)))))

(defun scalpello-perimeter-core-rows-of-reading (a_195 a_196 a_197)
  (let* ((s_198 a_195) (s_199 a_196) (s_200 a_197))
    (cons
      (list
        'row
        (scalpello-perimeter-core-Reading.service s_199)
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-pad (scalpello-perimeter-core-Reading.service s_199) 18)
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core-pad
              (scalpello-perimeter-core-condition-word
                (scalpello-perimeter-core-judge s_198 s_199))
              11)
            (scalpello-perimeter-core-reason (scalpello-perimeter-core-judge s_198 s_199) s_199)))
        (cons
          (list
            'action
            "RET"
            "signals"
            (list 'open (scalpello-perimeter-core-Reading.service s_199)))
          nil))
      (scalpello-perimeter-core--rows-of-reading/match3658 s_198 s_199 s_200 s_200))))

(defun scalpello-perimeter-core-rows-of (a_201 a_202 a_203)
  (cond
    ((null a_202) nil)
    ((consp a_202)
      (let* ((s_206 a_201) (s_207 (car a_202)) (s_208 (cdr a_202)) (s_209 a_203))
        (scalpello-perimeter-core--++
          (scalpello-perimeter-core-rows-of-reading s_206 s_207 s_209)
          (scalpello-perimeter-core-rows-of s_206 s_208 s_209))))
    (t (error "bottega: rows-of has no case for these arguments"))))

(defun scalpello-perimeter-core-ranked? (a_210 a_211 a_212)
  (let* ((s_213 a_210) (s_214 a_211) (s_215 a_212))
    (scalpello-perimeter-core--nat=? (scalpello-perimeter-core-rank s_213 s_215) s_214)))

(defun scalpello-perimeter-core-count (a_216 a_217 a_218)
  (let* ((s_219 a_216) (s_220 a_217) (s_221 a_218))
    (scalpello-perimeter-core--length
      (scalpello-perimeter-core--filter
        (lambda (a_222) (scalpello-perimeter-core-ranked? s_219 s_220 a_222))
        s_221))))

(defun scalpello-perimeter-core-part (a_223 a_224)
  (let* ((s_225 a_223) (s_226 a_224))
    (if (scalpello-perimeter-core--nat=? s_225 0)
      nil
      (cons
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core--show s_225)
          (scalpello-perimeter-core--concat " " s_226))
        nil))))

(defun scalpello-perimeter-core-summary (a_227 a_228)
  (cond
    ((null a_228)
      (let* ((s_229 a_227))
        (if (scalpello-perimeter-core--nat=? s_229 0)
          "The perimeter is empty: no service was read"
          (scalpello-perimeter-core--concat
            "All is well: "
            (scalpello-perimeter-core--concat
              (scalpello-perimeter-core--show s_229)
              " services within their objectives")))))
    ((consp a_228)
      (let* ((s_230 a_227) (s_231 (car a_228)) (s_232 (cdr a_228)))
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-join-with ", " (cons s_231 s_232))
          (scalpello-perimeter-core--concat
            ", of "
            (scalpello-perimeter-core--concat
              (scalpello-perimeter-core--show s_230)
              " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-perimeter-core-headline-of (a_233 a_234)
  (let* ((s_235 a_233) (s_236 a_234))
    (scalpello-perimeter-core-summary
      (scalpello-perimeter-core--length s_236)
      (scalpello-perimeter-core--++
        (scalpello-perimeter-core-part
          (scalpello-perimeter-core-count s_235 0 s_236)
          "suffering")
        (scalpello-perimeter-core--++
          (scalpello-perimeter-core-part
            (scalpello-perimeter-core-count s_235 1 s_236)
            "silent")
          (scalpello-perimeter-core--++
            (scalpello-perimeter-core-part
              (scalpello-perimeter-core-count s_235 2 s_236)
              "blind")
            (scalpello-perimeter-core-part
              (scalpello-perimeter-core-count s_235 3 s_236)
              "strained")))))))

(defun scalpello-perimeter-core-headline (a_237)
  (let* ((s_238 a_237))
    (scalpello-perimeter-core--headline/match3871
      s_238
      (scalpello-perimeter-core-Model.readings s_238)
      (scalpello-perimeter-core-Model.trouble s_238))))

(defun scalpello-perimeter-core-readings-or-none (a_239)
  (cond
    ((null a_239) nil)
    ((consp a_239) (let* ((s_240 (car a_239))) s_240))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-perimeter-core-render (a_241)
  (let* ((s_242 a_241))
    (list
      'screen
      (scalpello-perimeter-core-headline s_242)
      (scalpello-perimeter-core-rows-of
        (scalpello-perimeter-core-Model.objective s_242)
        (scalpello-perimeter-core-worst-first
          (scalpello-perimeter-core-Model.objective s_242)
          (scalpello-perimeter-core-readings-or-none
            (scalpello-perimeter-core-Model.readings s_242)))
        (scalpello-perimeter-core-Model.opened s_242))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-perimeter-core-perimeter (a_243 a_244)
  (let* ((s_245 a_243) (s_246 a_244))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_245 s_246) nil nil nil)
        (cons (scalpello-perimeter-core-read-again) nil))
      (lambda (a_247) (lambda (a_248) (scalpello-perimeter-core-update a_247 a_248)))
      (lambda (a_249) (scalpello-perimeter-core-render a_249))
      (lambda (a_250) (lambda (a_251) (scalpello-perimeter-core-from-world a_250 a_251))))))

(defun scalpello-perimeter-core-measure (a_252)
  (cond
    ((null a_252) (list 'none))
    ((consp a_252) (let* ((s_253 (car a_252))) (list 'number s_253)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-perimeter-core-entry (a_254 a_255 a_256 a_257)
  (let* ((s_258 a_254) (s_259 a_255) (s_260 a_256) (s_261 a_257))
    (list
      'cell
      (list 'text s_258)
      (list
        'cell
        (scalpello-perimeter-core-measure s_259)
        (list
          'cell
          (scalpello-perimeter-core-measure s_260)
          (list 'cell (scalpello-perimeter-core-measure s_261) (list 'none)))))))

(defun scalpello-perimeter-core-answering (a_262 a_263)
  (cond
    ((and (consp a_263) (eq (car a_263) 'call)) (let* ((s_264 a_262)) (list s_264)))
    (t nil)))

(defun scalpello-perimeter-core-quiet-evening (a_270)
  (let* ((s_271 a_270))
    (scalpello-perimeter-core-answering
      (list
        'cell
        (scalpello-perimeter-core-entry "api" (list 720) (list 1) (list 120))
        (list
          'cell
          (scalpello-perimeter-core-entry "checkout" (list 90) (list 0) (list 210))
          (list
            'cell
            (scalpello-perimeter-core-entry "search" (list 300) (list 2) (list 95))
            (list 'none))))
      s_271)))

(defun scalpello-perimeter-core-bad-night (a_272)
  (let* ((s_273 a_272))
    (scalpello-perimeter-core-answering
      (list
        'cell
        (scalpello-perimeter-core-entry "api" (list 720) (list 1) (list 120))
        (list
          'cell
          (scalpello-perimeter-core-entry "checkout" (list 90) (list 72) (list 840))
          (list
            'cell
            (scalpello-perimeter-core-entry "queue" (list 40) nil nil)
            (list
              'cell
              (scalpello-perimeter-core-entry "reports" (list 0) nil nil)
              (list
                'cell
                (scalpello-perimeter-core-entry "search" (list 300) (list 2) (list 450))
                (list 'none))))))
      s_273)))

(defun scalpello-perimeter-core-no-prometheus (a_274)
  (let* ((s_275 a_274))
    (scalpello-perimeter-core-answering (list 'text "connection refused") s_275)))

(defun scalpello-perimeter-core-watch () (scalpello-perimeter-core-perimeter 10 500))

(defun scalpello-perimeter-core-Finding.limit (a_276)
  (cond
    ((and (consp a_276) (eq (car a_276) 'finding)) (let* ((s_279 (nth 3 a_276))) s_279))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-perimeter-core-Finding.signal (a_281)
  (cond
    ((and (consp a_281) (eq (car a_281) 'finding)) (let* ((s_282 (nth 1 a_281))) s_282))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-perimeter-core-Finding.value (a_286)
  (cond
    ((and (consp a_286) (eq (car a_286) 'finding)) (let* ((s_288 (nth 2 a_286))) s_288))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-perimeter-core-Model.objective (a_291)
  (cond
    ((and (consp a_291) (eq (car a_291) 'model)) (let* ((s_292 (nth 1 a_291))) s_292))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-perimeter-core-Model.opened (a_296)
  (cond
    ((and (consp a_296) (eq (car a_296) 'model)) (let* ((s_300 (nth 4 a_296))) s_300))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-perimeter-core-Model.readings (a_301)
  (cond
    ((and (consp a_301) (eq (car a_301) 'model)) (let* ((s_303 (nth 2 a_301))) s_303))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-perimeter-core-Model.trouble (a_306)
  (cond
    ((and (consp a_306) (eq (car a_306) 'model)) (let* ((s_309 (nth 3 a_306))) s_309))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-perimeter-core-Objective.max-duration (a_311)
  (cond
    ((and (consp a_311) (eq (car a_311) 'objective)) (let* ((s_313 (nth 2 a_311))) s_313))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-perimeter-core-Objective.max-errors (a_314)
  (cond
    ((and (consp a_314) (eq (car a_314) 'objective)) (let* ((s_315 (nth 1 a_314))) s_315))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-perimeter-core-Reading.duration (a_317)
  (cond
    ((and (consp a_317) (eq (car a_317) 'reading)) (let* ((s_321 (nth 4 a_317))) s_321))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-perimeter-core-Reading.errors (a_322)
  (cond
    ((and (consp a_322) (eq (car a_322) 'reading)) (let* ((s_325 (nth 3 a_322))) s_325))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-perimeter-core-Reading.rate (a_327)
  (cond
    ((and (consp a_327) (eq (car a_327) 'reading)) (let* ((s_329 (nth 2 a_327))) s_329))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-perimeter-core-Reading.service (a_332)
  (cond
    ((and (consp a_332) (eq (car a_332) 'reading)) (let* ((s_333 (nth 1 a_332))) s_333))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-perimeter-core-Signal.name (a_337)
  (cond
    ((and (consp a_337) (eq (car a_337) 'the-rate)) "the-rate")
    ((and (consp a_337) (eq (car a_337) 'the-errors)) "the-errors")
    ((and (consp a_337) (eq (car a_337) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-perimeter-core--<? (a_338 a_339) (< a_338 a_339))

(defun scalpello-perimeter-core--decide (a_340 a_341 a_342)
  (cond
    (a_340 (let* ((s_344 a_341)) (funcall s_344 (list 'tt))))
    ((not a_340) (let* ((s_348 a_342)) (funcall s_348 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-perimeter-core--* (a_349 a_350) (* a_349 a_350))

(defun scalpello-perimeter-core--≤? (a_351 a_352) (<= a_351 a_352))

(defun scalpello-perimeter-core--nat=? (a_353 a_354) (= a_353 a_354))

(defun scalpello-perimeter-core--++ (a_355 a_356)
  (cond
    ((null a_355) (let* ((s_358 a_356)) s_358))
    ((consp a_355)
      (let* ((s_360 (car a_355)) (s_361 (cdr a_355)) (s_362 a_356))
        (cons s_360 (scalpello-perimeter-core--++ s_361 s_362))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-perimeter-core--from-readings/match3251 (_a_363 a_364)
  (cond
    ((null a_364) (list 'not-understood))
    ((consp a_364) (let* ((s_367 (car a_364))) (list 'arrived s_367)))
    (t (error "bottega: from-readings/match3251 has no case for these arguments"))))

(defun scalpello-perimeter-core--same? (a_368 a_369)
  (let* ((s_370 a_368) (s_371 a_369))
    (scalpello-perimeter-core--not (scalpello-perimeter-core--distinct? s_370 s_371))))

(defun scalpello-perimeter-core--concat (a b) (concat a b))

(defun scalpello-perimeter-core--show (n) (number-to-string n))

(defun scalpello-perimeter-core--string-length (s) (length s))

(defun scalpello-perimeter-core--∸ (a_376 a_377) (max 0 (- a_376 a_377)))

(defun scalpello-perimeter-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-perimeter-core--length (a_381)
  (cond
    ((null a_381) 0)
    ((consp a_381)
      (let* ((s_385 (cdr a_381)))
        (scalpello-perimeter-core--+ 1 (scalpello-perimeter-core--length s_385))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-perimeter-core--signal-line/match3523 (a_386 _a_387 _a_388 a_389 a_390)
  (cond
    ((null a_389) "not measured")
    ((and (consp a_389) (null a_390))
      (let* ((s_395 a_386) (s_398 (car a_389)))
        (scalpello-perimeter-core-value-text s_395 s_398)))
    ((and (consp a_389) (consp a_390))
      (let* ((s_399 a_386) (s_402 (car a_389)) (s_403 (car a_390)))
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-pad (scalpello-perimeter-core-value-text s_399 s_402) 10)
          (scalpello-perimeter-core--concat
            (scalpello-perimeter-core-pad
              (scalpello-perimeter-core--concat
                "limit "
                (scalpello-perimeter-core-value-text s_399 s_403))
              16)
            (scalpello-perimeter-core-against s_403 s_402)))))
    (t (error "bottega: signal-line/match3523 has no case for these arguments"))))

(defun scalpello-perimeter-core--rows-of-reading/match3658 (a_404 a_405 _a_406 a_407)
  (cond
    ((null a_407) nil)
    ((consp a_407)
      (let* ((s_411 a_404) (s_412 a_405) (s_414 (car a_407)))
        (if (scalpello-perimeter-core--same? s_414 (scalpello-perimeter-core-Reading.service s_412))
          (scalpello-perimeter-core-detail-rows s_411 s_412)
          nil)))
    (t (error "bottega: rows-of-reading/match3658 has no case for these arguments"))))

(defun scalpello-perimeter-core--filter (a_415 a_416)
  (cond
    ((null a_416) nil)
    ((consp a_416)
      (let* ((s_420 a_415) (s_421 (car a_416)) (s_422 (cdr a_416)))
        (if (funcall s_420 s_421)
          (cons s_421 (scalpello-perimeter-core--filter s_420 s_422))
          (scalpello-perimeter-core--filter s_420 s_422))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-perimeter-core--headline/match3871 (a_423 a_424 a_425)
  (cond
    ((and (null a_424) (null a_425)) "The perimeter: reading...")
    ((and (null a_424) (consp a_425))
      (let* ((s_428 (car a_425)))
        (scalpello-perimeter-core--concat "The perimeter cannot be read: " s_428)))
    ((and (consp a_424) (null a_425))
      (let* ((s_429 a_423) (s_430 (car a_424)))
        (scalpello-perimeter-core-headline-of
          (scalpello-perimeter-core-Model.objective s_429)
          s_430)))
    ((and (consp a_424) (consp a_425))
      (let* ((s_431 a_423) (s_432 (car a_424)) (s_433 (car a_425)))
        (scalpello-perimeter-core--concat
          (scalpello-perimeter-core-headline-of
            (scalpello-perimeter-core-Model.objective s_431)
            s_432)
          (scalpello-perimeter-core--concat
            " (stale: "
            (scalpello-perimeter-core--concat s_433 ")")))))
    (t (error "bottega: headline/match3871 has no case for these arguments"))))

(defun scalpello-perimeter-core--distinct? (a b) (not (string= a b)))

(defun scalpello-perimeter-core--not (a_436)
  (cond (a_436 nil) ((not a_436) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-perimeter-core--+ (a_437 a_438) (+ a_437 a_438))

(provide 'scalpello-perimeter-core)
;;; scalpello-perimeter-core.el ends here
