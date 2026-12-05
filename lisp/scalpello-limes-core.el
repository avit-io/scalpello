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
;;   all-is-well : (≡ (session watch quiet-evening nil) "All is well: 3 services within their objectives\napi       fine  errors 0.1%, p95 120ms, rate 720/min\ncheckout  fine  errors 0.0%, p95 210ms, rate 90/min\nsearch    fine  errors 0.2%, p95 95ms, rate 300/min")
;;   where-it-hurts : (≡ (session watch bad-night nil) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min")
;;   one-opened : (≡ (session watch bad-night (:: (open "checkout") nil)) "1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\n    rate    90/min\n    errors  7.2%    limit 1.0%   beyond\n    p95     840ms   limit 500ms  beyond\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min")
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
    (scalpello-limes-core--from-readings/match5076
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

(defun scalpello-limes-core-tone-of (a_163)
  (cond
    ((and (consp a_163) (eq (car a_163) 'suffering)) (list 'bad))
    ((and (consp a_163) (eq (car a_163) 'silent)) (list 'caution))
    ((and (consp a_163) (eq (car a_163) 'blind)) (list 'muted))
    ((and (consp a_163) (eq (car a_163) 'strained)) (list 'caution))
    ((and (consp a_163) (eq (car a_163) 'fine)) (list 'good))
    (t (error "bottega: tone-of has no case for these arguments"))))

(defun scalpello-limes-core-against (a_168 a_169)
  (let* ((s_170 a_168) (s_171 a_169))
    (if (scalpello-limes-core--<? s_170 s_171)
      (scalpello-limes-core--toned (list 'bad) "beyond")
      (if (scalpello-limes-core-near? s_170 s_171)
        (scalpello-limes-core--toned (list 'caution) "near")
        (scalpello-limes-core--toned (list 'good) "within")))))

(defun scalpello-limes-core-signal-cells (a_172 a_173 a_174)
  (let* ((s_175 a_172) (s_176 a_173) (s_177 a_174))
    (cons
      (scalpello-limes-core--plain (scalpello-limes-core-signal-name s_175))
      (scalpello-limes-core--signal-cells/match5345 s_175 s_176 s_177 s_177 s_176))))

(defun scalpello-limes-core-signal-items (a_178 a_179)
  (let* ((s_180 a_178) (s_181 a_179))
    (cons
      (list
        'item
        (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_181) "/rate")
        (scalpello-limes-core-signal-cells
          (list 'the-rate)
          nil
          (scalpello-limes-core-Reading.rate s_181))
        nil)
      (cons
        (list
          'item
          (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_181) "/errors")
          (scalpello-limes-core-signal-cells
            (list 'the-errors)
            (list (scalpello-limes-core-Objective.max-errors s_180))
            (scalpello-limes-core-Reading.errors s_181))
          nil)
        (cons
          (list
            'item
            (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_181) "/p95")
            (scalpello-limes-core-signal-cells
              (list 'the-duration)
              (list (scalpello-limes-core-Objective.max-duration s_180))
              (scalpello-limes-core-Reading.duration s_181))
            nil)
          nil)))))

(defun scalpello-limes-core-reading-entry (a_182 a_183)
  (let* ((s_184 a_182) (s_185 a_183))
    (list
      'entry
      (list
        'item
        (scalpello-limes-core-Reading.service s_185)
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-Reading.service s_185))
          (cons
            (scalpello-limes-core--toned
              (scalpello-limes-core-tone-of (scalpello-limes-core-judge s_184 s_185))
              (scalpello-limes-core-condition-word (scalpello-limes-core-judge s_184 s_185)))
            (cons
              (scalpello-limes-core--plain
                (scalpello-limes-core-reason (scalpello-limes-core-judge s_184 s_185) s_185))
              nil)))
        (cons
          (list
            'action
            "RET"
            "signals"
            (list 'open (scalpello-limes-core-Reading.service s_185)))
          nil))
      (scalpello-limes-core-signal-items s_184 s_185))))

(defun scalpello-limes-core-ranked? (a_186 a_187 a_188)
  (let* ((s_189 a_186) (s_190 a_187) (s_191 a_188))
    (scalpello-limes-core--nat=? (scalpello-limes-core-rank s_189 s_191) s_190)))

(defun scalpello-limes-core-count (a_192 a_193 a_194)
  (let* ((s_195 a_192) (s_196 a_193) (s_197 a_194))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_198) (scalpello-limes-core-ranked? s_195 s_196 a_198))
        s_197))))

(defun scalpello-limes-core-part (a_199 a_200)
  (let* ((s_201 a_199) (s_202 a_200))
    (if (scalpello-limes-core--nat=? s_201 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_201)
          (scalpello-limes-core--concat " " s_202))
        nil))))

(defun scalpello-limes-core-summary (a_203 a_204)
  (cond
    ((null a_204)
      (let* ((s_205 a_203))
        (if (scalpello-limes-core--nat=? s_205 0)
          "The limes is empty: no service was read"
          (scalpello-limes-core--concat
            "All is well: "
            (scalpello-limes-core--concat
              (scalpello-limes-core--show s_205)
              " services within their objectives")))))
    ((consp a_204)
      (let* ((s_206 a_203) (s_207 (car a_204)) (s_208 (cdr a_204)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-join-with ", " (cons s_207 s_208))
          (scalpello-limes-core--concat
            ", of "
            (scalpello-limes-core--concat (scalpello-limes-core--show s_206) " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-limes-core-headline-of (a_209 a_210)
  (let* ((s_211 a_209) (s_212 a_210))
    (scalpello-limes-core-summary
      (scalpello-limes-core--length s_212)
      (scalpello-limes-core--++
        (scalpello-limes-core-part (scalpello-limes-core-count s_211 0 s_212) "suffering")
        (scalpello-limes-core--++
          (scalpello-limes-core-part (scalpello-limes-core-count s_211 1 s_212) "silent")
          (scalpello-limes-core--++
            (scalpello-limes-core-part (scalpello-limes-core-count s_211 2 s_212) "blind")
            (scalpello-limes-core-part (scalpello-limes-core-count s_211 3 s_212) "strained")))))))

(defun scalpello-limes-core-worst-tone (a_213 a_214)
  (let* ((s_215 a_213) (s_216 a_214))
    (if (scalpello-limes-core--nat=? (scalpello-limes-core-count s_215 0 s_216) 0)
      (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count s_215 1 s_216) (scalpello-limes-core--+ (scalpello-limes-core-count s_215 2 s_216) (scalpello-limes-core-count s_215 3 s_216))) 0)
        (list 'good)
        (list 'caution))
      (list 'bad))))

(defun scalpello-limes-core-headline (a_217)
  (let* ((s_218 a_217))
    (scalpello-limes-core--headline/match5647
      s_218
      (scalpello-limes-core-Model.readings s_218)
      (scalpello-limes-core-Model.trouble s_218))))

(defun scalpello-limes-core-readings-or-none (a_219)
  (cond
    ((null a_219) nil)
    ((consp a_219) (let* ((s_220 (car a_219))) s_220))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-limes-core-entries-of (a_221 a_222)
  (cond
    ((null a_222) nil)
    ((consp a_222)
      (let* ((s_224 a_221) (s_225 (car a_222)) (s_226 (cdr a_222)))
        (cons
          (scalpello-limes-core-reading-entry s_224 s_225)
          (scalpello-limes-core-entries-of s_224 s_226))))
    (t (error "bottega: entries-of has no case for these arguments"))))

(defun scalpello-limes-core-view (a_227)
  (let* ((s_228 a_227))
    (list
      'layout
      (cons
        (list 'heading (scalpello-limes-core-headline s_228))
        (cons
          (list
            'table
            (scalpello-limes-core-entries-of
              (scalpello-limes-core-Model.objective s_228)
              (scalpello-limes-core-worst-first
                (scalpello-limes-core-Model.objective s_228)
                (scalpello-limes-core-readings-or-none
                  (scalpello-limes-core-Model.readings s_228))))
            (scalpello-limes-core-Model.opened s_228))
          nil))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-limes-core-render (a_229)
  (let* ((s_230 a_229)) (scalpello-limes-core--lay-out (scalpello-limes-core-view s_230))))

(defun scalpello-limes-core-limes (a_231 a_232)
  (let* ((s_233 a_231) (s_234 a_232))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_233 s_234) nil nil nil)
        (cons (scalpello-limes-core-read-again) nil))
      (lambda (a_235) (lambda (a_236) (scalpello-limes-core-update a_235 a_236)))
      (lambda (a_237) (scalpello-limes-core-render a_237))
      (lambda (a_238) (lambda (a_239) (scalpello-limes-core-from-world a_238 a_239))))))

(defun scalpello-limes-core-measure (a_240)
  (cond
    ((null a_240) (list 'none))
    ((consp a_240) (let* ((s_241 (car a_240))) (list 'number s_241)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-limes-core-entry (a_242 a_243 a_244 a_245)
  (let* ((s_246 a_242) (s_247 a_243) (s_248 a_244) (s_249 a_245))
    (list
      'cell
      (list 'text s_246)
      (list
        'cell
        (scalpello-limes-core-measure s_247)
        (list
          'cell
          (scalpello-limes-core-measure s_248)
          (list 'cell (scalpello-limes-core-measure s_249) (list 'none)))))))

(defun scalpello-limes-core-answering (a_250 a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'call)) (let* ((s_252 a_250)) (list s_252)))
    (t nil)))

(defun scalpello-limes-core-quiet-evening (a_258)
  (let* ((s_259 a_258))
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
      s_259)))

(defun scalpello-limes-core-bad-night (a_260)
  (let* ((s_261 a_260))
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
      s_261)))

(defun scalpello-limes-core-no-prometheus (a_262)
  (let* ((s_263 a_262))
    (scalpello-limes-core-answering (list 'text "connection refused") s_263)))

(defun scalpello-limes-core-watch () (scalpello-limes-core-limes 10 500))

(defun scalpello-limes-core-Finding.limit (a_264)
  (cond
    ((and (consp a_264) (eq (car a_264) 'finding)) (let* ((s_267 (nth 3 a_264))) s_267))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-limes-core-Finding.signal (a_269)
  (cond
    ((and (consp a_269) (eq (car a_269) 'finding)) (let* ((s_270 (nth 1 a_269))) s_270))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-limes-core-Finding.value (a_274)
  (cond
    ((and (consp a_274) (eq (car a_274) 'finding)) (let* ((s_276 (nth 2 a_274))) s_276))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-limes-core-Model.objective (a_279)
  (cond
    ((and (consp a_279) (eq (car a_279) 'model)) (let* ((s_280 (nth 1 a_279))) s_280))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-limes-core-Model.opened (a_284)
  (cond
    ((and (consp a_284) (eq (car a_284) 'model)) (let* ((s_288 (nth 4 a_284))) s_288))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-limes-core-Model.readings (a_289)
  (cond
    ((and (consp a_289) (eq (car a_289) 'model)) (let* ((s_291 (nth 2 a_289))) s_291))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-limes-core-Model.trouble (a_294)
  (cond
    ((and (consp a_294) (eq (car a_294) 'model)) (let* ((s_297 (nth 3 a_294))) s_297))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-duration (a_299)
  (cond
    ((and (consp a_299) (eq (car a_299) 'objective)) (let* ((s_301 (nth 2 a_299))) s_301))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-errors (a_302)
  (cond
    ((and (consp a_302) (eq (car a_302) 'objective)) (let* ((s_303 (nth 1 a_302))) s_303))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.duration (a_305)
  (cond
    ((and (consp a_305) (eq (car a_305) 'reading)) (let* ((s_309 (nth 4 a_305))) s_309))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-limes-core-Reading.errors (a_310)
  (cond
    ((and (consp a_310) (eq (car a_310) 'reading)) (let* ((s_313 (nth 3 a_310))) s_313))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.rate (a_315)
  (cond
    ((and (consp a_315) (eq (car a_315) 'reading)) (let* ((s_317 (nth 2 a_315))) s_317))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-limes-core-Reading.service (a_320)
  (cond
    ((and (consp a_320) (eq (car a_320) 'reading)) (let* ((s_321 (nth 1 a_320))) s_321))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-limes-core-Signal.name (a_325)
  (cond
    ((and (consp a_325) (eq (car a_325) 'the-rate)) "the-rate")
    ((and (consp a_325) (eq (car a_325) 'the-errors)) "the-errors")
    ((and (consp a_325) (eq (car a_325) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-limes-core--<? (a_326 a_327) (< a_326 a_327))

(defun scalpello-limes-core--decide (a_328 a_329 a_330)
  (cond
    (a_328 (let* ((s_332 a_329)) (funcall s_332 (list 'tt))))
    ((not a_328) (let* ((s_336 a_330)) (funcall s_336 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-limes-core--* (a_337 a_338) (* a_337 a_338))

(defun scalpello-limes-core--≤? (a_339 a_340) (<= a_339 a_340))

(defun scalpello-limes-core--nat=? (a_341 a_342) (= a_341 a_342))

(defun scalpello-limes-core--++ (a_343 a_344)
  (cond
    ((null a_343) (let* ((s_346 a_344)) s_346))
    ((consp a_343)
      (let* ((s_348 (car a_343)) (s_349 (cdr a_343)) (s_350 a_344))
        (cons s_348 (scalpello-limes-core--++ s_349 s_350))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-limes-core--number-from (a_351)
  (cond
    ((and (consp a_351) (eq (car a_351) 'number)) (let* ((s_352 (nth 1 a_351))) (list s_352)))
    (t nil)))

(defun scalpello-limes-core--optional (a_354 a_355)
  (cond
    ((and (consp a_355) (eq (car a_355) 'none)) (list nil))
    (t
      (let* ((s_359 a_354) (s_360 a_355)) (scalpello-limes-core--present (funcall s_359 s_360))))))

(defun scalpello-limes-core--all-of (a_361 a_362)
  (cond
    ((and (consp a_362) (eq (car a_362) 'none)) (list nil))
    ((and (consp a_362) (eq (car a_362) 'cell))
      (let* ((s_366 a_361) (s_367 (nth 1 a_362)) (s_368 (nth 2 a_362)))
        (scalpello-limes-core--together
          (funcall s_366 s_367)
          (scalpello-limes-core--all-of s_366 s_368))))
    (t nil)))

(defun scalpello-limes-core--from-readings/match5076 (_a_372 a_373)
  (cond
    ((null a_373) (list 'not-understood))
    ((consp a_373) (let* ((s_376 (car a_373))) (list 'arrived s_376)))
    (t (error "bottega: from-readings/match5076 has no case for these arguments"))))

(defun scalpello-limes-core--concat (a b) (concat a b))

(defun scalpello-limes-core--toggle (a_379 a_380)
  (cond
    ((null a_380) (let* ((s_381 a_379)) (list s_381)))
    ((consp a_380)
      (let* ((s_382 a_379) (s_383 (car a_380)))
        (if (scalpello-limes-core--same? s_383 s_382) nil (list s_382))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-limes-core--show (n) (number-to-string n))

(defun scalpello-limes-core--string-length (s) (length s))

(defun scalpello-limes-core--∸ (a_386 a_387) (max 0 (- a_386 a_387)))

(defun scalpello-limes-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-limes-core--length (a_391)
  (cond
    ((null a_391) 0)
    ((consp a_391)
      (let* ((s_395 (cdr a_391)))
        (scalpello-limes-core--+ 1 (scalpello-limes-core--length s_395))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-limes-core--toned (a_396 a_397)
  (let* ((s_398 a_396) (s_399 a_397)) (list 'span s_398 s_399)))

(defun scalpello-limes-core--plain (a_400)
  (let* ((s_401 a_400)) (list 'span (list 'neutral) s_401)))

(defun scalpello-limes-core--signal-cells/match5345 (a_402 _a_403 _a_404 a_405 a_406)
  (cond
    ((null a_405) (cons (scalpello-limes-core--toned (list 'muted) "not measured") nil))
    ((and (consp a_405) (null a_406))
      (let* ((s_411 a_402) (s_414 (car a_405)))
        (cons (scalpello-limes-core--plain (scalpello-limes-core-value-text s_411 s_414)) nil)))
    ((and (consp a_405) (consp a_406))
      (let* ((s_415 a_402) (s_418 (car a_405)) (s_419 (car a_406)))
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-value-text s_415 s_418))
          (cons
            (scalpello-limes-core--plain
              (scalpello-limes-core--concat
                "limit "
                (scalpello-limes-core-value-text s_415 s_419)))
            (cons (scalpello-limes-core-against s_419 s_418) nil)))))
    (t (error "bottega: signal-cells/match5345 has no case for these arguments"))))

(defun scalpello-limes-core--filter (a_420 a_421)
  (cond
    ((null a_421) nil)
    ((consp a_421)
      (let* ((s_425 a_420) (s_426 (car a_421)) (s_427 (cdr a_421)))
        (if (funcall s_425 s_426)
          (cons s_426 (scalpello-limes-core--filter s_425 s_427))
          (scalpello-limes-core--filter s_425 s_427))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-limes-core--+ (a_428 a_429) (+ a_428 a_429))

(defun scalpello-limes-core--headline/match5647 (a_430 a_431 a_432)
  (cond
    ((and (null a_431) (null a_432))
      (scalpello-limes-core--toned (list 'muted) "Limes: reading..."))
    ((and (null a_431) (consp a_432))
      (let* ((s_435 (car a_432)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat "The limes cannot be read: " s_435))))
    ((and (consp a_431) (null a_432))
      (let* ((s_436 a_430) (s_437 (car a_431)))
        (scalpello-limes-core--toned
          (scalpello-limes-core-worst-tone (scalpello-limes-core-Model.objective s_436) s_437)
          (scalpello-limes-core-headline-of (scalpello-limes-core-Model.objective s_436) s_437))))
    ((and (consp a_431) (consp a_432))
      (let* ((s_438 a_430) (s_439 (car a_431)) (s_440 (car a_432)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            (scalpello-limes-core-headline-of
              (scalpello-limes-core-Model.objective s_438)
              s_439)
            (scalpello-limes-core--concat " (stale: " (scalpello-limes-core--concat s_440 ")"))))))
    (t (error "bottega: headline/match5647 has no case for these arguments"))))

(defun scalpello-limes-core--lay-out (a_441)
  (let* ((s_443 a_441))
    (list
      'page
      (scalpello-limes-core--lay-blocks (scalpello-limes-core--Layout.blocks s_443))
      (scalpello-limes-core--Layout.anywhere s_443))))

(defun scalpello-limes-core--present (a_444)
  (cond
    ((null a_444) nil)
    ((consp a_444) (let* ((s_447 (car a_444))) (list (list s_447))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core--together (a_448 a_449)
  (cond
    ((and (consp a_448) (consp a_449))
      (let* ((s_451 (car a_448)) (s_452 (car a_449))) (list (cons s_451 s_452))))
    (t nil)))

(defun scalpello-limes-core--same? (a_456 a_457)
  (let* ((s_458 a_456) (s_459 a_457))
    (scalpello-limes-core--not (scalpello-limes-core--distinct? s_458 s_459))))

(defun scalpello-limes-core--Layout.blocks (a_460)
  (cond
    ((and (consp a_460) (eq (car a_460) 'layout)) (let* ((s_462 (nth 1 a_460))) s_462))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-limes-core--lay-blocks (a_464)
  (cond
    ((null a_464) nil)
    ((consp a_464)
      (let* ((s_467 (car a_464)) (s_468 (cdr a_464)))
        (scalpello-limes-core--++
          (scalpello-limes-core--lay-block s_467)
          (scalpello-limes-core--lay-blocks s_468))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-limes-core--Layout.anywhere (a_469)
  (cond
    ((and (consp a_469) (eq (car a_469) 'layout)) (let* ((s_472 (nth 2 a_469))) s_472))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-limes-core--distinct? (a b) (not (string= a b)))

(defun scalpello-limes-core--not (a_475)
  (cond (a_475 nil) ((not a_475) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-limes-core--lay-block (a_476)
  (cond
    ((and (consp a_476) (eq (car a_476) 'heading))
      (let* ((s_478 (nth 1 a_476)))
        (cons (list 'laid (list 'heading-line) nil (cons s_478 nil) nil) nil)))
    ((and (consp a_476) (eq (car a_476) 'note))
      (let* ((s_480 (nth 1 a_476)))
        (cons (list 'laid (list 'note-line) nil (cons s_480 nil) nil) nil)))
    ((and (consp a_476) (eq (car a_476) 'table))
      (let* ((s_482 (nth 1 a_476)) (s_483 (nth 2 a_476)))
        (scalpello-limes-core--lay-entries
          (scalpello-limes-core--widths (scalpello-limes-core--items-of s_482))
          s_483
          s_482)))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-limes-core--items-of (a_484)
  (cond
    ((null a_484) nil)
    ((consp a_484)
      (let* ((s_487 (car a_484)) (s_488 (cdr a_484)))
        (cons (scalpello-limes-core--Entry.item s_487) (scalpello-limes-core--items-of s_488))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-limes-core--widths (a_489)
  (cond
    ((null a_489) nil)
    ((consp a_489)
      (let* ((s_492 (car a_489)) (s_493 (cdr a_489)))
        (scalpello-limes-core--widen
          (scalpello-limes-core--widths s_493)
          (scalpello-limes-core--lengths (scalpello-limes-core--Item.cells s_492)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-limes-core--lay-entries (a_494 a_495 a_496)
  (cond
    ((null a_496) nil)
    ((consp a_496)
      (let* ((s_501 a_494) (s_502 a_495) (s_503 (car a_496)) (s_504 (cdr a_496)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_503)))
            (scalpello-limes-core--fill
              s_501
              (scalpello-limes-core--Item.cells (scalpello-limes-core--Entry.item s_503)))
            (scalpello-limes-core--Item.actions (scalpello-limes-core--Entry.item s_503)))
          (scalpello-limes-core--++
            (scalpello-limes-core--details-if
              (scalpello-limes-core--open?
                (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_503))
                s_502)
              (scalpello-limes-core--Entry.details s_503))
            (scalpello-limes-core--lay-entries s_501 s_502 s_504)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-limes-core--Entry.item (a_505)
  (cond
    ((and (consp a_505) (eq (car a_505) 'entry)) (let* ((s_507 (nth 1 a_505))) s_507))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-limes-core--Item.cells (a_509)
  (cond
    ((and (consp a_509) (eq (car a_509) 'item)) (let* ((s_512 (nth 2 a_509))) s_512))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-limes-core--lengths (a_514)
  (cond
    ((null a_514) nil)
    ((consp a_514)
      (let* ((s_515 (car a_514)) (s_516 (cdr a_514)))
        (cons
          (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_515))
          (scalpello-limes-core--lengths s_516))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-limes-core--widen (a_517 a_518)
  (cond
    ((null a_517) (let* ((s_519 a_518)) s_519))
    ((and (consp a_517) (null a_518))
      (let* ((s_520 (car a_517)) (s_521 (cdr a_517))) (cons s_520 s_521)))
    ((and (consp a_517) (consp a_518))
      (let* ((s_522 (car a_517)) (s_523 (cdr a_517)) (s_524 (car a_518)) (s_525 (cdr a_518)))
        (cons
          (scalpello-limes-core--larger s_522 s_524)
          (scalpello-limes-core--widen s_523 s_525))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-limes-core--Item.id (a_526)
  (cond
    ((and (consp a_526) (eq (car a_526) 'item)) (let* ((s_528 (nth 1 a_526))) s_528))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-limes-core--fill (a_531 a_532)
  (cond
    ((null a_532) nil)
    ((consp a_532)
      (let* ((s_534 a_531) (s_535 (car a_532)) (s_536 (cdr a_532)))
        (cons
          (scalpello-limes-core--filled
            (scalpello-limes-core--none-left? s_536)
            (scalpello-limes-core--first-width s_534)
            s_535)
          (scalpello-limes-core--fill (scalpello-limes-core--other-widths s_534) s_536))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-limes-core--Item.actions (a_537)
  (cond
    ((and (consp a_537) (eq (car a_537) 'item)) (let* ((s_541 (nth 3 a_537))) s_541))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-limes-core--open? (a_542 a_543)
  (cond
    ((null a_543) nil)
    ((consp a_543)
      (let* ((s_545 a_542) (s_546 (car a_543))) (scalpello-limes-core--same? s_546 s_545)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-limes-core--Entry.details (a_547)
  (cond
    ((and (consp a_547) (eq (car a_547) 'entry)) (let* ((s_550 (nth 2 a_547))) s_550))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-limes-core--details-if (a_551 a_552)
  (cond
    (a_551
      (let* ((s_554 a_552))
        (scalpello-limes-core--lay-details (scalpello-limes-core--widths s_554) s_554)))
    ((not a_551) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-limes-core--Span.text (a_557)
  (cond
    ((and (consp a_557) (eq (car a_557) 'span)) (let* ((s_559 (nth 2 a_557))) s_559))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-limes-core--larger (a_560 a_561)
  (let* ((s_562 a_560) (s_563 a_561)) (if (scalpello-limes-core--≤? s_562 s_563) s_563 s_562)))

(defun scalpello-limes-core--none-left? (a_564)
  (cond
    ((null a_564) t)
    ((consp a_564) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-limes-core--first-width (a_567)
  (cond
    ((null a_567) 0)
    ((consp a_567) (let* ((s_568 (car a_567))) s_568))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-limes-core--filled (a_570 a_571 a_572)
  (cond
    (a_570 (let* ((s_574 a_572)) s_574))
    ((not a_570)
      (let* ((s_575 a_571) (s_576 a_572))
        (list
          'span
          (scalpello-limes-core--Span.tone s_576)
          (scalpello-limes-core--concat
            (scalpello-limes-core--Span.text s_576)
            (scalpello-limes-core--spaces
              (scalpello-limes-core--+
                (scalpello-limes-core--gap)
                (scalpello-limes-core--∸
                  s_575
                  (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_576)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-limes-core--other-widths (a_577)
  (cond
    ((null a_577) nil)
    ((consp a_577) (let* ((s_579 (cdr a_577))) s_579))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-limes-core--lay-details (a_580 a_581)
  (cond
    ((null a_581) nil)
    ((consp a_581)
      (let* ((s_585 a_580) (s_586 (car a_581)) (s_587 (cdr a_581)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-limes-core--Item.id s_586))
            (cons
              (scalpello-limes-core--indent)
              (scalpello-limes-core--fill s_585 (scalpello-limes-core--Item.cells s_586)))
            (scalpello-limes-core--Item.actions s_586))
          (scalpello-limes-core--lay-details s_585 s_587))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-limes-core--Span.tone (a_588)
  (cond
    ((and (consp a_588) (eq (car a_588) 'span)) (let* ((s_589 (nth 1 a_588))) s_589))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-limes-core--gap () 2)

(defun scalpello-limes-core--spaces (a_591)
  (cond
    ((eql a_591 0) "")
    ((> a_591 0)
      (let* ((s_592 (1- a_591)))
        (scalpello-limes-core--concat " " (scalpello-limes-core--spaces s_592))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-limes-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
