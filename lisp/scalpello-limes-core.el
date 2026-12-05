;;; scalpello-limes-core.el --- compiled by bottega from limes.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit limes.rkt and compile it again with
;;   racket -l bottega/elisp -- limes.rkt scalpello-limes-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   kept-if : (Π ((c Bool)) (Π ((x Reading)) (Π ((e Reading)) (Π ((rest (List Reading))) (Π ((ins (List Reading))) (→ (≡ (length ins) (add1 (length rest))) (≡ (length (if c (:: x (:: e rest)) (:: e ins))) (add1 (add1 (length rest))))))))))
;;   insert-keeps : (Π ((o Objective)) (Π ((x Reading)) (Π ((rs (List Reading))) (≡ (length (insert-by-rank o x rs)) (add1 (length rs))))))
;;   nothing-lost : (Π ((o Objective)) (Π ((rs (List Reading))) (≡ (length (worst-first o rs)) (length rs))))
;;   all-is-well : (≡ (session watch quiet-evening nil) "All is well: 3 services within their objectives\napi               fine       errors 0.1%, p95 120ms, rate 720/min\ncheckout          fine       errors 0.0%, p95 210ms, rate 90/min\nsearch            fine       errors 0.2%, p95 95ms, rate 300/min")
;;   where-it-hurts : (≡ (session watch bad-night nil) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min")
;;   one-opened : (≡ (session watch bad-night (:: (open "checkout") nil)) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout          suffering  errors 7.2%, limit 1.0%, and 1 more\n    rate    90/min\n    errors  7.2%      limit 1.0%      beyond\n    p95     840ms     limit 500ms     beyond\nreports           silent     no request reaches it\nqueue             blind      no probe measures its errors or its duration\nsearch            strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi               fine       errors 0.1%, p95 120ms, rate 720/min")
;;   not-reachable : (≡ (session watch no-prometheus nil) "The limes cannot be read: connection refused\n» the limes cannot be read: connection refused")
;;   Finding.beyond : (Π ((%r Finding)) (So (<? (Finding.limit %r) (Finding.value %r))))

;;; Code:

(defun scalpello-limes-core-finding-of (a_1 a_2 a_3)
  (cond
    ((null a_3) nil)
    ((consp a_3)
      (let* ((s_6 a_1) (s_7 a_2) (s_8 (car a_3)))
        (scalpello-limes-core--decide
          (scalpello-limes-core--<? s_7 s_8)
          (lambda (b_9) (cons (list 'finding s_6 s_8 s_7 b_9) nil))
          (lambda (_x_10) nil))))
    (t (error "bottega: finding-of has no case for these arguments"))))

(defun scalpello-limes-core-near? (a_11 a_12)
  (let* ((s_13 a_11) (s_14 a_12))
    (scalpello-limes-core--≤? (scalpello-limes-core--* 4 s_13) (scalpello-limes-core--* 5 s_14))))

(defun scalpello-limes-core-near (a_15 a_16 a_17)
  (cond
    ((null a_17) nil)
    ((consp a_17)
      (let* ((s_20 a_15) (s_21 a_16) (s_22 (car a_17)))
        (if (scalpello-limes-core-near? s_21 s_22) (cons s_20 nil) nil)))
    (t (error "bottega: near has no case for these arguments"))))

(defun scalpello-limes-core-no-traffic? (a_23)
  (cond
    ((null a_23) nil)
    ((consp a_23) (let* ((s_24 (car a_23))) (scalpello-limes-core--nat=? s_24 0)))
    (t (error "bottega: no-traffic? has no case for these arguments"))))

(defun scalpello-limes-core-unmeasured? (a_25 a_26)
  (cond ((and (null a_25) (null a_26)) t) (t nil)))

(defun scalpello-limes-core-calm (a_29 a_30)
  (cond
    (a_29 (list 'blind))
    ((and (not a_29) (consp a_30))
      (let* ((s_32 (car a_30)) (s_33 (cdr a_30))) (list 'strained s_32 s_33)))
    ((and (not a_29) (null a_30)) (list 'fine))
    (t (error "bottega: calm has no case for these arguments"))))

(defun scalpello-limes-core-condition-from (a_34 a_35 a_36 a_37)
  (cond
    ((consp a_36) (let* ((s_40 (car a_36)) (s_41 (cdr a_36))) (list 'suffering s_40 s_41)))
    ((and a_34 (null a_36)) (list 'silent))
    ((and (not a_34) (null a_36))
      (let* ((s_45 a_35) (s_46 a_37)) (scalpello-limes-core-calm s_45 s_46)))
    (t (error "bottega: condition-from has no case for these arguments"))))

(defun scalpello-limes-core-judge (a_47 a_48)
  (let* ((s_49 a_47) (s_50 a_48))
    (scalpello-limes-core-condition-from
      (scalpello-limes-core-no-traffic? (scalpello-limes-core-Reading.rate s_50))
      (scalpello-limes-core-unmeasured?
        (scalpello-limes-core-Reading.errors s_50)
        (scalpello-limes-core-Reading.duration s_50))
      (scalpello-limes-core--++
        (scalpello-limes-core-finding-of
          (list 'the-errors)
          (scalpello-limes-core-Objective.max-errors s_49)
          (scalpello-limes-core-Reading.errors s_50))
        (scalpello-limes-core-finding-of
          (list 'the-duration)
          (scalpello-limes-core-Objective.max-duration s_49)
          (scalpello-limes-core-Reading.duration s_50)))
      (scalpello-limes-core--++
        (scalpello-limes-core-near
          (list 'the-errors)
          (scalpello-limes-core-Objective.max-errors s_49)
          (scalpello-limes-core-Reading.errors s_50))
        (scalpello-limes-core-near
          (list 'the-duration)
          (scalpello-limes-core-Objective.max-duration s_49)
          (scalpello-limes-core-Reading.duration s_50))))))

(defun scalpello-limes-core-rank-of (a_51)
  (cond
    ((and (consp a_51) (eq (car a_51) 'suffering)) 0)
    ((and (consp a_51) (eq (car a_51) 'silent)) 1)
    ((and (consp a_51) (eq (car a_51) 'blind)) 2)
    ((and (consp a_51) (eq (car a_51) 'strained)) 3)
    ((and (consp a_51) (eq (car a_51) 'fine)) 4)
    (t (error "bottega: rank-of has no case for these arguments"))))

(defun scalpello-limes-core-rank (a_56 a_57)
  (let* ((s_58 a_56) (s_59 a_57))
    (scalpello-limes-core-rank-of (scalpello-limes-core-judge s_58 s_59))))

(defun scalpello-limes-core-insert-by-rank (a_60 a_61 a_62)
  (cond
    ((null a_62) (let* ((s_64 a_61)) (cons s_64 nil)))
    ((consp a_62)
      (let* ((s_65 a_60) (s_66 a_61) (s_67 (car a_62)) (s_68 (cdr a_62)))
        (if (scalpello-limes-core--≤? (scalpello-limes-core-rank s_65 s_66) (scalpello-limes-core-rank s_65 s_67))
          (cons s_66 (cons s_67 s_68))
          (cons s_67 (scalpello-limes-core-insert-by-rank s_65 s_66 s_68)))))
    (t (error "bottega: insert-by-rank has no case for these arguments"))))

(defun scalpello-limes-core-worst-first (a_69 a_70)
  (cond
    ((null a_70) nil)
    ((consp a_70)
      (let* ((s_72 a_69) (s_73 (car a_70)) (s_74 (cdr a_70)))
        (scalpello-limes-core-insert-by-rank
          s_72
          s_73
          (scalpello-limes-core-worst-first s_72 s_74))))
    (t (error "bottega: worst-first has no case for these arguments"))))

(defun scalpello-limes-core-reading-with (a_75 a_76 a_77 a_78)
  (cond
    ((and (consp a_76) (consp a_77) (consp a_78))
      (let* ((s_79 a_75) (s_80 (car a_76)) (s_81 (car a_77)) (s_82 (car a_78)))
        (list (list 'reading s_79 s_80 s_81 s_82))))
    (t nil)))

(defun scalpello-limes-core-reading-from (a_87)
  (cond
    ((and (consp a_87) (eq (car a_87) 'cell) (consp (nth 1 a_87)) (eq (car (nth 1 a_87)) 'text) (consp (nth 2 a_87)) (eq (car (nth 2 a_87)) 'cell) (consp (nth 2 (nth 2 a_87))) (eq (car (nth 2 (nth 2 a_87))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_87)))) (eq (car (nth 2 (nth 2 (nth 2 a_87)))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_87))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_87))))) 'none))
      (let* ((s_88 (nth 1 (nth 1 a_87))) (s_89 (nth 1 (nth 2 a_87))) (s_90 (nth 1 (nth 2 (nth 2 a_87)))) (s_91 (nth 1 (nth 2 (nth 2 (nth 2 a_87))))))
        (scalpello-limes-core-reading-with
          s_88
          (scalpello-limes-core--optional
            (lambda (a_92) (scalpello-limes-core--number-from a_92))
            s_89)
          (scalpello-limes-core--optional
            (lambda (a_93) (scalpello-limes-core--number-from a_93))
            s_90)
          (scalpello-limes-core--optional
            (lambda (a_94) (scalpello-limes-core--number-from a_94))
            s_91))))
    (t nil)))

(defun scalpello-limes-core-from-readings (a_96)
  (let* ((s_97 a_96))
    (scalpello-limes-core--from-readings/match3675
      s_97
      (scalpello-limes-core--all-of
        (lambda (a_98) (scalpello-limes-core-reading-from a_98))
        s_97))))

(defun scalpello-limes-core-from-world (_a_99 a_100)
  (cond
    ((and (consp a_100) (eq (car a_100) 'text))
      (let* ((s_102 (nth 1 a_100))) (list 'unreachable s_102)))
    (t (let* ((s_104 a_100)) (scalpello-limes-core-from-readings s_104)))))

(defun scalpello-limes-core-read-again () (list 'call "readings" "limes/read" nil))

(defun scalpello-limes-core-update (a_105 a_106)
  (cond
    ((and (consp a_106) (eq (car a_106) 'arrived))
      (let* ((s_107 a_105) (s_108 (nth 1 a_106)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_107)
            (list s_108)
            nil
            (scalpello-limes-core-Model.opened s_107))
          nil)))
    ((and (consp a_106) (eq (car a_106) 'unreachable))
      (let* ((s_109 a_105) (s_110 (nth 1 a_106)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_109)
            (scalpello-limes-core-Model.readings s_109)
            (list s_110)
            (scalpello-limes-core-Model.opened s_109))
          (cons
            (list 'say (scalpello-limes-core--concat "the limes cannot be read: " s_110))
            nil))))
    ((and (consp a_106) (eq (car a_106) 'not-understood))
      (let* ((s_111 a_105))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_111)
            (scalpello-limes-core-Model.readings s_111)
            (list "the answer does not have the shape of a list of readings")
            (scalpello-limes-core-Model.opened s_111))
          (cons (list 'say "did not understand the readings") nil))))
    ((and (consp a_106) (eq (car a_106) 'open))
      (let* ((s_112 a_105) (s_113 (nth 1 a_106)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_112)
            (scalpello-limes-core-Model.readings s_112)
            (scalpello-limes-core-Model.trouble s_112)
            (scalpello-limes-core--toggle s_113 (scalpello-limes-core-Model.opened s_112)))
          nil)))
    ((and (consp a_106) (eq (car a_106) 'reload))
      (let* ((s_114 a_105)) (list 'step s_114 (cons (scalpello-limes-core-read-again) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-limes-core-signal-name (a_115)
  (cond
    ((and (consp a_115) (eq (car a_115) 'the-rate)) "rate")
    ((and (consp a_115) (eq (car a_115) 'the-errors)) "errors")
    ((and (consp a_115) (eq (car a_115) 'the-duration)) "p95")
    (t (error "bottega: signal-name has no case for these arguments"))))

(defun scalpello-limes-core-percent (a_116)
  (let* ((s_117 a_116))
    (if (scalpello-limes-core--<? s_117 10)
      (scalpello-limes-core--concat
        "0."
        (scalpello-limes-core--concat (scalpello-limes-core--show s_117) "%"))
      (scalpello-limes-core--concat
        (scalpello-limes-core--substring
          (scalpello-limes-core--show s_117)
          0
          (scalpello-limes-core--∸
            (scalpello-limes-core--string-length (scalpello-limes-core--show s_117))
            1))
        (scalpello-limes-core--concat
          "."
          (scalpello-limes-core--concat
            (scalpello-limes-core--substring
              (scalpello-limes-core--show s_117)
              (scalpello-limes-core--∸
                (scalpello-limes-core--string-length (scalpello-limes-core--show s_117))
                1)
              (scalpello-limes-core--string-length (scalpello-limes-core--show s_117)))
            "%"))))))

(defun scalpello-limes-core-value-text (a_118 a_119)
  (cond
    ((and (consp a_118) (eq (car a_118) 'the-rate))
      (let* ((s_120 a_119))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_120) "/min")))
    ((and (consp a_118) (eq (car a_118) 'the-errors))
      (let* ((s_121 a_119)) (scalpello-limes-core-percent s_121)))
    ((and (consp a_118) (eq (car a_118) 'the-duration))
      (let* ((s_122 a_119))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_122) "ms")))
    (t (error "bottega: value-text has no case for these arguments"))))

(defun scalpello-limes-core-measured (a_123 a_124)
  (cond
    ((null a_124) nil)
    ((consp a_124)
      (let* ((s_126 a_123) (s_127 (car a_124)))
        (cons
          (scalpello-limes-core--concat
            (scalpello-limes-core-signal-name s_126)
            (scalpello-limes-core--concat " " (scalpello-limes-core-value-text s_126 s_127)))
          nil)))
    (t (error "bottega: measured has no case for these arguments"))))

(defun scalpello-limes-core-join-rest (a_128 a_129)
  (cond
    ((null a_129) "")
    ((consp a_129)
      (let* ((s_131 a_128) (s_132 (car a_129)) (s_133 (cdr a_129)))
        (scalpello-limes-core--concat
          s_131
          (scalpello-limes-core--concat s_132 (scalpello-limes-core-join-rest s_131 s_133)))))
    (t (error "bottega: join-rest has no case for these arguments"))))

(defun scalpello-limes-core-join-with (a_134 a_135)
  (cond
    ((null a_135) "")
    ((consp a_135)
      (let* ((s_137 a_134) (s_138 (car a_135)) (s_139 (cdr a_135)))
        (scalpello-limes-core--concat s_138 (scalpello-limes-core-join-rest s_137 s_139))))
    (t (error "bottega: join-with has no case for these arguments"))))

(defun scalpello-limes-core-finding-text (a_140)
  (let* ((s_141 a_140))
    (scalpello-limes-core--concat
      (scalpello-limes-core-signal-name (scalpello-limes-core-Finding.signal s_141))
      (scalpello-limes-core--concat
        " "
        (scalpello-limes-core--concat
          (scalpello-limes-core-value-text
            (scalpello-limes-core-Finding.signal s_141)
            (scalpello-limes-core-Finding.value s_141))
          (scalpello-limes-core--concat
            ", limit "
            (scalpello-limes-core-value-text
              (scalpello-limes-core-Finding.signal s_141)
              (scalpello-limes-core-Finding.limit s_141))))))))

(defun scalpello-limes-core-and-more (a_142)
  (cond
    ((null a_142) "")
    ((consp a_142)
      (let* ((s_143 (car a_142)) (s_144 (cdr a_142)))
        (scalpello-limes-core--concat
          ", and "
          (scalpello-limes-core--concat
            (scalpello-limes-core--show (scalpello-limes-core--length (cons s_143 s_144)))
            " more"))))
    (t (error "bottega: and-more has no case for these arguments"))))

(defun scalpello-limes-core-all-measures (a_145)
  (let* ((s_146 a_145))
    (scalpello-limes-core-join-with
      ", "
      (scalpello-limes-core--++
        (scalpello-limes-core-measured
          (list 'the-errors)
          (scalpello-limes-core-Reading.errors s_146))
        (scalpello-limes-core--++
          (scalpello-limes-core-measured
            (list 'the-duration)
            (scalpello-limes-core-Reading.duration s_146))
          (scalpello-limes-core-measured
            (list 'the-rate)
            (scalpello-limes-core-Reading.rate s_146)))))))

(defun scalpello-limes-core-condition-word (a_147)
  (cond
    ((and (consp a_147) (eq (car a_147) 'suffering)) "suffering")
    ((and (consp a_147) (eq (car a_147) 'silent)) "silent")
    ((and (consp a_147) (eq (car a_147) 'blind)) "blind")
    ((and (consp a_147) (eq (car a_147) 'strained)) "strained")
    ((and (consp a_147) (eq (car a_147) 'fine)) "fine")
    (t (error "bottega: condition-word has no case for these arguments"))))

(defun scalpello-limes-core-reason (a_152 a_153)
  (cond
    ((and (consp a_152) (eq (car a_152) 'suffering))
      (let* ((s_154 (nth 1 a_152)) (s_155 (nth 2 a_152)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-finding-text s_154)
          (scalpello-limes-core-and-more s_155))))
    ((and (consp a_152) (eq (car a_152) 'silent)) "no request reaches it")
    ((and (consp a_152) (eq (car a_152) 'blind)) "no probe measures its errors or its duration")
    ((and (consp a_152) (eq (car a_152) 'strained))
      (let* ((s_161 a_153))
        (scalpello-limes-core--concat
          "near the limit: "
          (scalpello-limes-core-all-measures s_161))))
    ((and (consp a_152) (eq (car a_152) 'fine))
      (let* ((s_162 a_153)) (scalpello-limes-core-all-measures s_162)))
    (t (error "bottega: reason has no case for these arguments"))))

(defun scalpello-limes-core-against (a_163 a_164)
  (let* ((s_165 a_163) (s_166 a_164))
    (if (scalpello-limes-core--<? s_165 s_166)
      "beyond"
      (if (scalpello-limes-core-near? s_165 s_166) "near" "within"))))

(defun scalpello-limes-core-signal-line (a_167 a_168 a_169)
  (let* ((s_170 a_167) (s_171 a_168) (s_172 a_169))
    (scalpello-limes-core--concat
      "    "
      (scalpello-limes-core--concat
        (scalpello-limes-core--pad (scalpello-limes-core-signal-name s_170) 8)
        (scalpello-limes-core--signal-line/match3918 s_170 s_171 s_172 s_172 s_171)))))

(defun scalpello-limes-core-detail-rows (a_173 a_174)
  (let* ((s_175 a_173) (s_176 a_174))
    (cons
      (list
        'row
        (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_176) "/rate")
        (scalpello-limes-core-signal-line
          (list 'the-rate)
          nil
          (scalpello-limes-core-Reading.rate s_176))
        nil)
      (cons
        (list
          'row
          (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_176) "/errors")
          (scalpello-limes-core-signal-line
            (list 'the-errors)
            (list (scalpello-limes-core-Objective.max-errors s_175))
            (scalpello-limes-core-Reading.errors s_176))
          nil)
        (cons
          (list
            'row
            (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_176) "/p95")
            (scalpello-limes-core-signal-line
              (list 'the-duration)
              (list (scalpello-limes-core-Objective.max-duration s_175))
              (scalpello-limes-core-Reading.duration s_176))
            nil)
          nil)))))

(defun scalpello-limes-core-reading-row (a_177 a_178)
  (let* ((s_179 a_177) (s_180 a_178))
    (list
      'row
      (scalpello-limes-core-Reading.service s_180)
      (scalpello-limes-core--concat
        (scalpello-limes-core--pad (scalpello-limes-core-Reading.service s_180) 18)
        (scalpello-limes-core--concat
          (scalpello-limes-core--pad
            (scalpello-limes-core-condition-word (scalpello-limes-core-judge s_179 s_180))
            11)
          (scalpello-limes-core-reason (scalpello-limes-core-judge s_179 s_180) s_180)))
      (cons
        (list 'action "RET" "signals" (list 'open (scalpello-limes-core-Reading.service s_180)))
        nil))))

(defun scalpello-limes-core-reading-id (a_181)
  (let* ((s_182 a_181)) (scalpello-limes-core-Reading.service s_182)))

(defun scalpello-limes-core-ranked? (a_183 a_184 a_185)
  (let* ((s_186 a_183) (s_187 a_184) (s_188 a_185))
    (scalpello-limes-core--nat=? (scalpello-limes-core-rank s_186 s_188) s_187)))

(defun scalpello-limes-core-count (a_189 a_190 a_191)
  (let* ((s_192 a_189) (s_193 a_190) (s_194 a_191))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_195) (scalpello-limes-core-ranked? s_192 s_193 a_195))
        s_194))))

(defun scalpello-limes-core-part (a_196 a_197)
  (let* ((s_198 a_196) (s_199 a_197))
    (if (scalpello-limes-core--nat=? s_198 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_198)
          (scalpello-limes-core--concat " " s_199))
        nil))))

(defun scalpello-limes-core-summary (a_200 a_201)
  (cond
    ((null a_201)
      (let* ((s_202 a_200))
        (if (scalpello-limes-core--nat=? s_202 0)
          "The limes is empty: no service was read"
          (scalpello-limes-core--concat
            "All is well: "
            (scalpello-limes-core--concat
              (scalpello-limes-core--show s_202)
              " services within their objectives")))))
    ((consp a_201)
      (let* ((s_203 a_200) (s_204 (car a_201)) (s_205 (cdr a_201)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-join-with ", " (cons s_204 s_205))
          (scalpello-limes-core--concat
            ", of "
            (scalpello-limes-core--concat (scalpello-limes-core--show s_203) " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-limes-core-headline-of (a_206 a_207)
  (let* ((s_208 a_206) (s_209 a_207))
    (scalpello-limes-core-summary
      (scalpello-limes-core--length s_209)
      (scalpello-limes-core--++
        (scalpello-limes-core-part (scalpello-limes-core-count s_208 0 s_209) "suffering")
        (scalpello-limes-core--++
          (scalpello-limes-core-part (scalpello-limes-core-count s_208 1 s_209) "silent")
          (scalpello-limes-core--++
            (scalpello-limes-core-part (scalpello-limes-core-count s_208 2 s_209) "blind")
            (scalpello-limes-core-part (scalpello-limes-core-count s_208 3 s_209) "strained")))))))

(defun scalpello-limes-core-headline (a_210)
  (let* ((s_211 a_210))
    (scalpello-limes-core--headline/match4164
      s_211
      (scalpello-limes-core-Model.readings s_211)
      (scalpello-limes-core-Model.trouble s_211))))

(defun scalpello-limes-core-readings-or-none (a_212)
  (cond
    ((null a_212) nil)
    ((consp a_212) (let* ((s_213 (car a_212))) s_213))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-limes-core-render (a_214)
  (let* ((s_215 a_214))
    (list
      'screen
      (scalpello-limes-core-headline s_215)
      (scalpello-limes-core--listing
        (lambda (a_216) (scalpello-limes-core-reading-id a_216))
        (let ((p_217 (scalpello-limes-core-Model.objective s_215)))
          (lambda (a_218) (scalpello-limes-core-reading-row p_217 a_218)))
        (let ((p_219 (scalpello-limes-core-Model.objective s_215)))
          (lambda (a_220) (scalpello-limes-core-detail-rows p_219 a_220)))
        (scalpello-limes-core-worst-first
          (scalpello-limes-core-Model.objective s_215)
          (scalpello-limes-core-readings-or-none (scalpello-limes-core-Model.readings s_215)))
        (scalpello-limes-core-Model.opened s_215))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-limes-core-limes (a_221 a_222)
  (let* ((s_223 a_221) (s_224 a_222))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_223 s_224) nil nil nil)
        (cons (scalpello-limes-core-read-again) nil))
      (lambda (a_225) (lambda (a_226) (scalpello-limes-core-update a_225 a_226)))
      (lambda (a_227) (scalpello-limes-core-render a_227))
      (lambda (a_228) (lambda (a_229) (scalpello-limes-core-from-world a_228 a_229))))))

(defun scalpello-limes-core-measure (a_230)
  (cond
    ((null a_230) (list 'none))
    ((consp a_230) (let* ((s_231 (car a_230))) (list 'number s_231)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-limes-core-entry (a_232 a_233 a_234 a_235)
  (let* ((s_236 a_232) (s_237 a_233) (s_238 a_234) (s_239 a_235))
    (list
      'cell
      (list 'text s_236)
      (list
        'cell
        (scalpello-limes-core-measure s_237)
        (list
          'cell
          (scalpello-limes-core-measure s_238)
          (list 'cell (scalpello-limes-core-measure s_239) (list 'none)))))))

(defun scalpello-limes-core-answering (a_240 a_241)
  (cond
    ((and (consp a_241) (eq (car a_241) 'call)) (let* ((s_242 a_240)) (list s_242)))
    (t nil)))

(defun scalpello-limes-core-quiet-evening (a_248)
  (let* ((s_249 a_248))
    (scalpello-limes-core-answering
      (list
        'cell
        (scalpello-limes-core-entry "api" (list 720) (list 1) (list 120))
        (list
          'cell
          (scalpello-limes-core-entry "checkout" (list 90) (list 0) (list 210))
          (list
            'cell
            (scalpello-limes-core-entry "search" (list 300) (list 2) (list 95))
            (list 'none))))
      s_249)))

(defun scalpello-limes-core-bad-night (a_250)
  (let* ((s_251 a_250))
    (scalpello-limes-core-answering
      (list
        'cell
        (scalpello-limes-core-entry "api" (list 720) (list 1) (list 120))
        (list
          'cell
          (scalpello-limes-core-entry "checkout" (list 90) (list 72) (list 840))
          (list
            'cell
            (scalpello-limes-core-entry "queue" (list 40) nil nil)
            (list
              'cell
              (scalpello-limes-core-entry "reports" (list 0) nil nil)
              (list
                'cell
                (scalpello-limes-core-entry "search" (list 300) (list 2) (list 450))
                (list 'none))))))
      s_251)))

(defun scalpello-limes-core-no-prometheus (a_252)
  (let* ((s_253 a_252))
    (scalpello-limes-core-answering (list 'text "connection refused") s_253)))

(defun scalpello-limes-core-watch () (scalpello-limes-core-limes 10 500))

(defun scalpello-limes-core-Finding.limit (a_254)
  (cond
    ((and (consp a_254) (eq (car a_254) 'finding)) (let* ((s_257 (nth 3 a_254))) s_257))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-limes-core-Finding.signal (a_259)
  (cond
    ((and (consp a_259) (eq (car a_259) 'finding)) (let* ((s_260 (nth 1 a_259))) s_260))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-limes-core-Finding.value (a_264)
  (cond
    ((and (consp a_264) (eq (car a_264) 'finding)) (let* ((s_266 (nth 2 a_264))) s_266))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-limes-core-Model.objective (a_269)
  (cond
    ((and (consp a_269) (eq (car a_269) 'model)) (let* ((s_270 (nth 1 a_269))) s_270))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-limes-core-Model.opened (a_274)
  (cond
    ((and (consp a_274) (eq (car a_274) 'model)) (let* ((s_278 (nth 4 a_274))) s_278))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-limes-core-Model.readings (a_279)
  (cond
    ((and (consp a_279) (eq (car a_279) 'model)) (let* ((s_281 (nth 2 a_279))) s_281))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-limes-core-Model.trouble (a_284)
  (cond
    ((and (consp a_284) (eq (car a_284) 'model)) (let* ((s_287 (nth 3 a_284))) s_287))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-duration (a_289)
  (cond
    ((and (consp a_289) (eq (car a_289) 'objective)) (let* ((s_291 (nth 2 a_289))) s_291))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-errors (a_292)
  (cond
    ((and (consp a_292) (eq (car a_292) 'objective)) (let* ((s_293 (nth 1 a_292))) s_293))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.duration (a_295)
  (cond
    ((and (consp a_295) (eq (car a_295) 'reading)) (let* ((s_299 (nth 4 a_295))) s_299))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-limes-core-Reading.errors (a_300)
  (cond
    ((and (consp a_300) (eq (car a_300) 'reading)) (let* ((s_303 (nth 3 a_300))) s_303))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.rate (a_305)
  (cond
    ((and (consp a_305) (eq (car a_305) 'reading)) (let* ((s_307 (nth 2 a_305))) s_307))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-limes-core-Reading.service (a_310)
  (cond
    ((and (consp a_310) (eq (car a_310) 'reading)) (let* ((s_311 (nth 1 a_310))) s_311))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-limes-core-Signal.name (a_315)
  (cond
    ((and (consp a_315) (eq (car a_315) 'the-rate)) "the-rate")
    ((and (consp a_315) (eq (car a_315) 'the-errors)) "the-errors")
    ((and (consp a_315) (eq (car a_315) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-limes-core--<? (a_316 a_317) (< a_316 a_317))

(defun scalpello-limes-core--decide (a_318 a_319 a_320)
  (cond
    (a_318 (let* ((s_322 a_319)) (funcall s_322 (list 'tt))))
    ((not a_318) (let* ((s_326 a_320)) (funcall s_326 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-limes-core--* (a_327 a_328) (* a_327 a_328))

(defun scalpello-limes-core--≤? (a_329 a_330) (<= a_329 a_330))

(defun scalpello-limes-core--nat=? (a_331 a_332) (= a_331 a_332))

(defun scalpello-limes-core--++ (a_333 a_334)
  (cond
    ((null a_333) (let* ((s_336 a_334)) s_336))
    ((consp a_333)
      (let* ((s_338 (car a_333)) (s_339 (cdr a_333)) (s_340 a_334))
        (cons s_338 (scalpello-limes-core--++ s_339 s_340))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-limes-core--number-from (a_341)
  (cond
    ((and (consp a_341) (eq (car a_341) 'number)) (let* ((s_342 (nth 1 a_341))) (list s_342)))
    (t nil)))

(defun scalpello-limes-core--optional (a_344 a_345)
  (cond
    ((and (consp a_345) (eq (car a_345) 'none)) (list nil))
    (t
      (let* ((s_349 a_344) (s_350 a_345)) (scalpello-limes-core--present (funcall s_349 s_350))))))

(defun scalpello-limes-core--all-of (a_351 a_352)
  (cond
    ((and (consp a_352) (eq (car a_352) 'none)) (list nil))
    ((and (consp a_352) (eq (car a_352) 'cell))
      (let* ((s_356 a_351) (s_357 (nth 1 a_352)) (s_358 (nth 2 a_352)))
        (scalpello-limes-core--together
          (funcall s_356 s_357)
          (scalpello-limes-core--all-of s_356 s_358))))
    (t nil)))

(defun scalpello-limes-core--from-readings/match3675 (_a_362 a_363)
  (cond
    ((null a_363) (list 'not-understood))
    ((consp a_363) (let* ((s_366 (car a_363))) (list 'arrived s_366)))
    (t (error "bottega: from-readings/match3675 has no case for these arguments"))))

(defun scalpello-limes-core--concat (a b) (concat a b))

(defun scalpello-limes-core--toggle (a_369 a_370)
  (cond
    ((null a_370) (let* ((s_371 a_369)) (list s_371)))
    ((consp a_370)
      (let* ((s_372 a_369) (s_373 (car a_370)))
        (if (scalpello-limes-core--same? s_373 s_372) nil (list s_372))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-limes-core--show (n) (number-to-string n))

(defun scalpello-limes-core--string-length (s) (length s))

(defun scalpello-limes-core--∸ (a_376 a_377) (max 0 (- a_376 a_377)))

(defun scalpello-limes-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-limes-core--length (a_381)
  (cond
    ((null a_381) 0)
    ((consp a_381)
      (let* ((s_385 (cdr a_381)))
        (scalpello-limes-core--+ 1 (scalpello-limes-core--length s_385))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-limes-core--pad (a_386 a_387)
  (let* ((s_388 a_386) (s_389 a_387))
    (scalpello-limes-core--concat
      s_388
      (scalpello-limes-core--substring
        "                                        "
        0
        (scalpello-limes-core--∸ s_389 (scalpello-limes-core--string-length s_388))))))

(defun scalpello-limes-core--signal-line/match3918 (a_390 _a_391 _a_392 a_393 a_394)
  (cond
    ((null a_393) "not measured")
    ((and (consp a_393) (null a_394))
      (let* ((s_399 a_390) (s_402 (car a_393))) (scalpello-limes-core-value-text s_399 s_402)))
    ((and (consp a_393) (consp a_394))
      (let* ((s_403 a_390) (s_406 (car a_393)) (s_407 (car a_394)))
        (scalpello-limes-core--concat
          (scalpello-limes-core--pad (scalpello-limes-core-value-text s_403 s_406) 10)
          (scalpello-limes-core--concat
            (scalpello-limes-core--pad
              (scalpello-limes-core--concat
                "limit "
                (scalpello-limes-core-value-text s_403 s_407))
              16)
            (scalpello-limes-core-against s_407 s_406)))))
    (t (error "bottega: signal-line/match3918 has no case for these arguments"))))

(defun scalpello-limes-core--filter (a_408 a_409)
  (cond
    ((null a_409) nil)
    ((consp a_409)
      (let* ((s_413 a_408) (s_414 (car a_409)) (s_415 (cdr a_409)))
        (if (funcall s_413 s_414)
          (cons s_414 (scalpello-limes-core--filter s_413 s_415))
          (scalpello-limes-core--filter s_413 s_415))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-limes-core--headline/match4164 (a_416 a_417 a_418)
  (cond
    ((and (null a_417) (null a_418)) "Limes: reading...")
    ((and (null a_417) (consp a_418))
      (let* ((s_421 (car a_418)))
        (scalpello-limes-core--concat "The limes cannot be read: " s_421)))
    ((and (consp a_417) (null a_418))
      (let* ((s_422 a_416) (s_423 (car a_417)))
        (scalpello-limes-core-headline-of (scalpello-limes-core-Model.objective s_422) s_423)))
    ((and (consp a_417) (consp a_418))
      (let* ((s_424 a_416) (s_425 (car a_417)) (s_426 (car a_418)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-headline-of (scalpello-limes-core-Model.objective s_424) s_425)
          (scalpello-limes-core--concat " (stale: " (scalpello-limes-core--concat s_426 ")")))))
    (t (error "bottega: headline/match4164 has no case for these arguments"))))

(defun scalpello-limes-core--listing (a_427 a_428 a_429 a_430 a_431)
  (cond
    ((null a_430) nil)
    ((consp a_430)
      (let* ((s_440 a_427) (s_441 a_428) (s_442 a_429) (s_443 (car a_430)) (s_444 (cdr a_430)) (s_445 a_431))
        (cons
          (funcall s_441 s_443)
          (scalpello-limes-core--++
            (scalpello-limes-core--details-if
              (scalpello-limes-core--opened? (funcall s_440 s_443) s_445)
              (funcall s_442 s_443))
            (scalpello-limes-core--listing s_440 s_441 s_442 s_444 s_445)))))
    (t (error "bottega: listing has no case for these arguments"))))

(defun scalpello-limes-core--present (a_446)
  (cond
    ((null a_446) nil)
    ((consp a_446) (let* ((s_449 (car a_446))) (list (list s_449))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core--together (a_450 a_451)
  (cond
    ((and (consp a_450) (consp a_451))
      (let* ((s_453 (car a_450)) (s_454 (car a_451))) (list (cons s_453 s_454))))
    (t nil)))

(defun scalpello-limes-core--same? (a_458 a_459)
  (let* ((s_460 a_458) (s_461 a_459))
    (scalpello-limes-core--not (scalpello-limes-core--distinct? s_460 s_461))))

(defun scalpello-limes-core--+ (a_462 a_463) (+ a_462 a_463))

(defun scalpello-limes-core--opened? (a_464 a_465)
  (cond
    ((null a_465) nil)
    ((consp a_465)
      (let* ((s_467 a_464) (s_468 (car a_465))) (scalpello-limes-core--same? s_468 s_467)))
    (t (error "bottega: opened? has no case for these arguments"))))

(defun scalpello-limes-core--details-if (a_469 a_470)
  (cond
    (a_469 (let* ((s_472 a_470)) s_472))
    ((not a_469) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-limes-core--distinct? (a b) (not (string= a b)))

(defun scalpello-limes-core--not (a_477)
  (cond (a_477 nil) ((not a_477) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
