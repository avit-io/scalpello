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
;;   what-is-at-stake : (≡ (session guard bad-night nil) "2 pledges at risk, 1 pledge unvouched, 1 suffering, 1 silent, 1 blind, 1 strained, of 5 services\n«sell» is at risk: checkout suffering\n«report» is at risk: reports silent\n«archive» cannot be vouched for: vault is not at the edge\n«find» holds\ncheckout  suffering  errors 7.2%, limit 1.0%, and 1 more\nreports   silent     no request reaches it\nqueue     blind      no probe measures its errors or its duration\nsearch    strained   near the limit: errors 0.2%, p95 450ms, rate 300/min\napi       fine       errors 0.1%, p95 120ms, rate 720/min")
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
    (scalpello-limes-core--from-readings/match5869
      s_97
      (scalpello-limes-core--all-of
        (lambda (a_98) (scalpello-limes-core-reading-from a_98))
        s_97))))

(defun scalpello-limes-core-heard (_a_99 _a_100) (list 'reload))

(defun scalpello-limes-core-listening (_a_103)
  (cons (scalpello-limes-core--on-revert "reload") nil))

(defun scalpello-limes-core-read-again ()
  (scalpello-limes-core--asking
    (list 'ask (list 'call "limes/read" nil))
    (lambda (a_105) (scalpello-limes-core-from-readings a_105))
    (lambda (a_106) (list 'unreachable a_106))))

(defun scalpello-limes-core-update (a_107 a_108)
  (cond
    ((and (consp a_108) (eq (car a_108) 'arrived))
      (let* ((s_109 a_107) (s_110 (nth 1 a_108)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_109)
            (scalpello-limes-core-Model.pledges s_109)
            (list s_110)
            nil
            (scalpello-limes-core-Model.opened s_109))
          nil)))
    ((and (consp a_108) (eq (car a_108) 'unreachable))
      (let* ((s_111 a_107) (s_112 (nth 1 a_108)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_111)
            (scalpello-limes-core-Model.pledges s_111)
            (scalpello-limes-core-Model.readings s_111)
            (list s_112)
            (scalpello-limes-core-Model.opened s_111))
          (cons
            (list 'say (scalpello-limes-core--concat "the limes cannot be read: " s_112))
            nil))))
    ((and (consp a_108) (eq (car a_108) 'not-understood))
      (let* ((s_113 a_107))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_113)
            (scalpello-limes-core-Model.pledges s_113)
            (scalpello-limes-core-Model.readings s_113)
            (list "the answer does not have the shape of a list of readings")
            (scalpello-limes-core-Model.opened s_113))
          (cons (list 'say "did not understand the readings") nil))))
    ((and (consp a_108) (eq (car a_108) 'open))
      (let* ((s_114 a_107) (s_115 (nth 1 a_108)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_114)
            (scalpello-limes-core-Model.pledges s_114)
            (scalpello-limes-core-Model.readings s_114)
            (scalpello-limes-core-Model.trouble s_114)
            (scalpello-limes-core--toggle s_115 (scalpello-limes-core-Model.opened s_114)))
          nil)))
    ((and (consp a_108) (eq (car a_108) 'reload))
      (let* ((s_116 a_107)) (list 'step s_116 (cons (scalpello-limes-core-read-again) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-limes-core-signal-name (a_117)
  (cond
    ((and (consp a_117) (eq (car a_117) 'the-rate)) "rate")
    ((and (consp a_117) (eq (car a_117) 'the-errors)) "errors")
    ((and (consp a_117) (eq (car a_117) 'the-duration)) "p95")
    (t (error "bottega: signal-name has no case for these arguments"))))

(defun scalpello-limes-core-percent (a_118)
  (let* ((s_119 a_118))
    (if (scalpello-limes-core--<? s_119 10)
      (scalpello-limes-core--concat
        "0."
        (scalpello-limes-core--concat (scalpello-limes-core--show s_119) "%"))
      (scalpello-limes-core--concat
        (scalpello-limes-core--substring
          (scalpello-limes-core--show s_119)
          0
          (scalpello-limes-core--∸
            (scalpello-limes-core--string-length (scalpello-limes-core--show s_119))
            1))
        (scalpello-limes-core--concat
          "."
          (scalpello-limes-core--concat
            (scalpello-limes-core--substring
              (scalpello-limes-core--show s_119)
              (scalpello-limes-core--∸
                (scalpello-limes-core--string-length (scalpello-limes-core--show s_119))
                1)
              (scalpello-limes-core--string-length (scalpello-limes-core--show s_119)))
            "%"))))))

(defun scalpello-limes-core-value-text (a_120 a_121)
  (cond
    ((and (consp a_120) (eq (car a_120) 'the-rate))
      (let* ((s_122 a_121))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_122) "/min")))
    ((and (consp a_120) (eq (car a_120) 'the-errors))
      (let* ((s_123 a_121)) (scalpello-limes-core-percent s_123)))
    ((and (consp a_120) (eq (car a_120) 'the-duration))
      (let* ((s_124 a_121))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_124) "ms")))
    (t (error "bottega: value-text has no case for these arguments"))))

(defun scalpello-limes-core-measured (a_125 a_126)
  (cond
    ((null a_126) nil)
    ((consp a_126)
      (let* ((s_128 a_125) (s_129 (car a_126)))
        (cons
          (scalpello-limes-core--concat
            (scalpello-limes-core-signal-name s_128)
            (scalpello-limes-core--concat " " (scalpello-limes-core-value-text s_128 s_129)))
          nil)))
    (t (error "bottega: measured has no case for these arguments"))))

(defun scalpello-limes-core-join-rest (a_130 a_131)
  (cond
    ((null a_131) "")
    ((consp a_131)
      (let* ((s_133 a_130) (s_134 (car a_131)) (s_135 (cdr a_131)))
        (scalpello-limes-core--concat
          s_133
          (scalpello-limes-core--concat s_134 (scalpello-limes-core-join-rest s_133 s_135)))))
    (t (error "bottega: join-rest has no case for these arguments"))))

(defun scalpello-limes-core-join-with (a_136 a_137)
  (cond
    ((null a_137) "")
    ((consp a_137)
      (let* ((s_139 a_136) (s_140 (car a_137)) (s_141 (cdr a_137)))
        (scalpello-limes-core--concat s_140 (scalpello-limes-core-join-rest s_139 s_141))))
    (t (error "bottega: join-with has no case for these arguments"))))

(defun scalpello-limes-core-finding-text (a_142)
  (let* ((s_143 a_142))
    (scalpello-limes-core--concat
      (scalpello-limes-core-signal-name (scalpello-limes-core-Finding.signal s_143))
      (scalpello-limes-core--concat
        " "
        (scalpello-limes-core--concat
          (scalpello-limes-core-value-text
            (scalpello-limes-core-Finding.signal s_143)
            (scalpello-limes-core-Finding.value s_143))
          (scalpello-limes-core--concat
            ", limit "
            (scalpello-limes-core-value-text
              (scalpello-limes-core-Finding.signal s_143)
              (scalpello-limes-core-Finding.limit s_143))))))))

(defun scalpello-limes-core-and-more (a_144)
  (cond
    ((null a_144) "")
    ((consp a_144)
      (let* ((s_145 (car a_144)) (s_146 (cdr a_144)))
        (scalpello-limes-core--concat
          ", and "
          (scalpello-limes-core--concat
            (scalpello-limes-core--show (scalpello-limes-core--length (cons s_145 s_146)))
            " more"))))
    (t (error "bottega: and-more has no case for these arguments"))))

(defun scalpello-limes-core-all-measures (a_147)
  (let* ((s_148 a_147))
    (scalpello-limes-core-join-with
      ", "
      (scalpello-limes-core--++
        (scalpello-limes-core-measured
          (list 'the-errors)
          (scalpello-limes-core-Reading.errors s_148))
        (scalpello-limes-core--++
          (scalpello-limes-core-measured
            (list 'the-duration)
            (scalpello-limes-core-Reading.duration s_148))
          (scalpello-limes-core-measured
            (list 'the-rate)
            (scalpello-limes-core-Reading.rate s_148)))))))

(defun scalpello-limes-core-condition-word (a_149)
  (cond
    ((and (consp a_149) (eq (car a_149) 'suffering)) "suffering")
    ((and (consp a_149) (eq (car a_149) 'silent)) "silent")
    ((and (consp a_149) (eq (car a_149) 'blind)) "blind")
    ((and (consp a_149) (eq (car a_149) 'strained)) "strained")
    ((and (consp a_149) (eq (car a_149) 'fine)) "fine")
    (t (error "bottega: condition-word has no case for these arguments"))))

(defun scalpello-limes-core-reason (a_154 a_155)
  (cond
    ((and (consp a_154) (eq (car a_154) 'suffering))
      (let* ((s_156 (nth 1 a_154)) (s_157 (nth 2 a_154)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-finding-text s_156)
          (scalpello-limes-core-and-more s_157))))
    ((and (consp a_154) (eq (car a_154) 'silent)) "no request reaches it")
    ((and (consp a_154) (eq (car a_154) 'blind)) "no probe measures its errors or its duration")
    ((and (consp a_154) (eq (car a_154) 'strained))
      (let* ((s_163 a_155))
        (scalpello-limes-core--concat
          "near the limit: "
          (scalpello-limes-core-all-measures s_163))))
    ((and (consp a_154) (eq (car a_154) 'fine))
      (let* ((s_164 a_155)) (scalpello-limes-core-all-measures s_164)))
    (t (error "bottega: reason has no case for these arguments"))))

(defun scalpello-limes-core-tone-of (a_165)
  (cond
    ((and (consp a_165) (eq (car a_165) 'suffering)) (list 'bad))
    ((and (consp a_165) (eq (car a_165) 'silent)) (list 'caution))
    ((and (consp a_165) (eq (car a_165) 'blind)) (list 'muted))
    ((and (consp a_165) (eq (car a_165) 'strained)) (list 'caution))
    ((and (consp a_165) (eq (car a_165) 'fine)) (list 'good))
    (t (error "bottega: tone-of has no case for these arguments"))))

(defun scalpello-limes-core-against (a_170 a_171)
  (let* ((s_172 a_170) (s_173 a_171))
    (if (scalpello-limes-core--<? s_172 s_173)
      (scalpello-limes-core--toned (list 'bad) "beyond")
      (if (scalpello-limes-core-near? s_172 s_173)
        (scalpello-limes-core--toned (list 'caution) "near")
        (scalpello-limes-core--toned (list 'good) "within")))))

(defun scalpello-limes-core-signal-cells (a_174 a_175 a_176)
  (let* ((s_177 a_174) (s_178 a_175) (s_179 a_176))
    (cons
      (scalpello-limes-core--plain (scalpello-limes-core-signal-name s_177))
      (scalpello-limes-core--signal-cells/match6192 s_177 s_178 s_179 s_179 s_178))))

(defun scalpello-limes-core-signal-items (a_180 a_181)
  (let* ((s_182 a_180) (s_183 a_181))
    (cons
      (list
        'item
        (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_183) "/rate")
        (scalpello-limes-core-signal-cells
          (list 'the-rate)
          nil
          (scalpello-limes-core-Reading.rate s_183))
        nil)
      (cons
        (list
          'item
          (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_183) "/errors")
          (scalpello-limes-core-signal-cells
            (list 'the-errors)
            (list (scalpello-limes-core-Objective.max-errors s_182))
            (scalpello-limes-core-Reading.errors s_183))
          nil)
        (cons
          (list
            'item
            (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_183) "/p95")
            (scalpello-limes-core-signal-cells
              (list 'the-duration)
              (list (scalpello-limes-core-Objective.max-duration s_182))
              (scalpello-limes-core-Reading.duration s_183))
            nil)
          nil)))))

(defun scalpello-limes-core-reading-entry (a_184 a_185)
  (let* ((s_186 a_184) (s_187 a_185))
    (list
      'entry
      (list
        'item
        (scalpello-limes-core-Reading.service s_187)
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-Reading.service s_187))
          (cons
            (scalpello-limes-core--toned
              (scalpello-limes-core-tone-of (scalpello-limes-core-judge s_186 s_187))
              (scalpello-limes-core-condition-word (scalpello-limes-core-judge s_186 s_187)))
            (cons
              (scalpello-limes-core--plain
                (scalpello-limes-core-reason (scalpello-limes-core-judge s_186 s_187) s_187))
              nil)))
        (cons
          (list
            'action
            "RET"
            "signals"
            (list 'open (scalpello-limes-core-Reading.service s_187)))
          nil))
      (scalpello-limes-core-signal-items s_186 s_187))))

(defun scalpello-limes-core-find-reading (a_188 a_189)
  (cond
    ((null a_189) nil)
    ((consp a_189)
      (let* ((s_191 a_188) (s_192 (car a_189)) (s_193 (cdr a_189)))
        (if (scalpello-limes-core--same? s_191 (scalpello-limes-core-Reading.service s_192))
          (list s_192)
          (scalpello-limes-core-find-reading s_191 s_193))))
    (t (error "bottega: find-reading has no case for these arguments"))))

(defun scalpello-limes-core-sight-of (a_194 a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'suffering))
      (let* ((s_196 a_194)) (list 'endangers (scalpello-limes-core--concat s_196 " suffering"))))
    ((and (consp a_195) (eq (car a_195) 'silent))
      (let* ((s_199 a_194)) (list 'endangers (scalpello-limes-core--concat s_199 " silent"))))
    ((and (consp a_195) (eq (car a_195) 'blind))
      (let* ((s_200 a_194)) (list 'hides (scalpello-limes-core--concat s_200 " is blind"))))
    (t (list 'vouches))))

(defun scalpello-limes-core-sight (a_203 a_204 a_205)
  (cond
    ((null a_205)
      (let* ((s_207 a_204))
        (list 'hides (scalpello-limes-core--concat s_207 " is not at the edge"))))
    ((consp a_205)
      (let* ((s_208 a_203) (s_209 a_204) (s_210 (car a_205)))
        (scalpello-limes-core-sight-of s_209 (scalpello-limes-core-judge s_208 s_210))))
    (t (error "bottega: sight has no case for these arguments"))))

(defun scalpello-limes-core-if-danger (a_211 a_212)
  (cond
    ((and (consp a_211) (eq (car a_211) 'endangers))
      (let* ((s_213 (nth 1 a_211)) (s_214 a_212)) (cons s_213 s_214)))
    (t (let* ((s_216 a_212)) s_216))))

(defun scalpello-limes-core-dangers (a_217 a_218 a_219)
  (cond
    ((null a_218) nil)
    ((consp a_218)
      (let* ((s_222 a_217) (s_223 (car a_218)) (s_224 (cdr a_218)) (s_225 a_219))
        (scalpello-limes-core-if-danger
          (scalpello-limes-core-sight
            s_222
            s_223
            (scalpello-limes-core-find-reading s_223 s_225))
          (scalpello-limes-core-dangers s_222 s_224 s_225))))
    (t (error "bottega: dangers has no case for these arguments"))))

(defun scalpello-limes-core-if-hidden (a_226 a_227)
  (cond
    ((and (consp a_226) (eq (car a_226) 'hides))
      (let* ((s_228 (nth 1 a_226)) (s_229 a_227)) (cons s_228 s_229)))
    (t (let* ((s_231 a_227)) s_231))))

(defun scalpello-limes-core-blind-spots (a_232 a_233 a_234)
  (cond
    ((null a_233) nil)
    ((consp a_233)
      (let* ((s_237 a_232) (s_238 (car a_233)) (s_239 (cdr a_233)) (s_240 a_234))
        (scalpello-limes-core-if-hidden
          (scalpello-limes-core-sight
            s_237
            s_238
            (scalpello-limes-core-find-reading s_238 s_240))
          (scalpello-limes-core-blind-spots s_237 s_239 s_240))))
    (t (error "bottega: blind-spots has no case for these arguments"))))

(defun scalpello-limes-core-standing-from (a_241 a_242 a_243)
  (cond
    ((consp a_242)
      (let* ((s_244 a_241) (s_245 (car a_242)) (s_246 (cdr a_242)))
        (list 'at-risk s_244 s_245 s_246)))
    ((and (null a_242) (consp a_243))
      (let* ((s_248 a_241) (s_249 (car a_243)) (s_250 (cdr a_243)))
        (list 'unvouched s_248 s_249 s_250)))
    ((and (null a_242) (null a_243)) (let* ((s_251 a_241)) (list 'kept s_251)))
    (t (error "bottega: standing-from has no case for these arguments"))))

(defun scalpello-limes-core-standing (a_252 a_253 a_254)
  (let* ((s_255 a_252) (s_256 a_253) (s_257 a_254))
    (scalpello-limes-core-standing-from
      (scalpello-limes-core--Pledge.name s_257)
      (scalpello-limes-core-dangers s_255 (scalpello-limes-core--Pledge.requires s_257) s_256)
      (scalpello-limes-core-blind-spots
        s_255
        (scalpello-limes-core--Pledge.requires s_257)
        s_256))))

(defun scalpello-limes-core-standing-note (a_258)
  (cond
    ((and (consp a_258) (eq (car a_258) 'at-risk))
      (let* ((s_259 (nth 1 a_258)) (s_260 (nth 2 a_258)) (s_261 (nth 3 a_258)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_259
              (scalpello-limes-core--concat
                "» is at risk: "
                (scalpello-limes-core-join-with ", " (cons s_260 s_261))))))))
    ((and (consp a_258) (eq (car a_258) 'unvouched))
      (let* ((s_262 (nth 1 a_258)) (s_263 (nth 2 a_258)) (s_264 (nth 3 a_258)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_262
              (scalpello-limes-core--concat
                "» cannot be vouched for: "
                (scalpello-limes-core-join-with ", " (cons s_263 s_264))))))))
    ((and (consp a_258) (eq (car a_258) 'kept))
      (let* ((s_265 (nth 1 a_258)))
        (scalpello-limes-core--toned
          (list 'good)
          (scalpello-limes-core--concat "«" (scalpello-limes-core--concat s_265 "» holds")))))
    (t (error "bottega: standing-note has no case for these arguments"))))

(defun scalpello-limes-core-standing-rank (a_266)
  (cond
    ((and (consp a_266) (eq (car a_266) 'at-risk)) 0)
    ((and (consp a_266) (eq (car a_266) 'unvouched)) 1)
    ((and (consp a_266) (eq (car a_266) 'kept)) 2)
    (t (error "bottega: standing-rank has no case for these arguments"))))

(defun scalpello-limes-core-standings (a_274 a_275 a_276)
  (cond
    ((null a_276) nil)
    ((consp a_276)
      (let* ((s_279 a_274) (s_280 a_275) (s_281 (car a_276)) (s_282 (cdr a_276)))
        (cons
          (scalpello-limes-core-standing s_279 s_280 s_281)
          (scalpello-limes-core-standings s_279 s_280 s_282))))
    (t (error "bottega: standings has no case for these arguments"))))

(defun scalpello-limes-core-standing-ranked? (a_283 a_284)
  (let* ((s_285 a_283) (s_286 a_284))
    (scalpello-limes-core--nat=? (scalpello-limes-core-standing-rank s_286) s_285)))

(defun scalpello-limes-core-count-standing (a_287 a_288)
  (let* ((s_289 a_287) (s_290 a_288))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_291) (scalpello-limes-core-standing-ranked? s_289 a_291))
        s_290))))

(defun scalpello-limes-core-ranked? (a_292 a_293 a_294)
  (let* ((s_295 a_292) (s_296 a_293) (s_297 a_294))
    (scalpello-limes-core--nat=? (scalpello-limes-core-rank s_295 s_297) s_296)))

(defun scalpello-limes-core-count (a_298 a_299 a_300)
  (let* ((s_301 a_298) (s_302 a_299) (s_303 a_300))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_304) (scalpello-limes-core-ranked? s_301 s_302 a_304))
        s_303))))

(defun scalpello-limes-core-part (a_305 a_306)
  (let* ((s_307 a_305) (s_308 a_306))
    (if (scalpello-limes-core--nat=? s_307 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_307)
          (scalpello-limes-core--concat " " s_308))
        nil))))

(defun scalpello-limes-core-summary (a_309 a_310)
  (cond
    ((null a_310)
      (let* ((s_311 a_309))
        (if (scalpello-limes-core--nat=? s_311 0)
          "The limes is empty: no service was read"
          (scalpello-limes-core--concat
            "All is well: "
            (scalpello-limes-core--concat
              (scalpello-limes-core--show s_311)
              " services within their objectives")))))
    ((consp a_310)
      (let* ((s_312 a_309) (s_313 (car a_310)) (s_314 (cdr a_310)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-join-with ", " (cons s_313 s_314))
          (scalpello-limes-core--concat
            ", of "
            (scalpello-limes-core--concat (scalpello-limes-core--show s_312) " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-limes-core-pledge-part (a_315 a_316)
  (let* ((s_317 a_315) (s_318 a_316))
    (if (scalpello-limes-core--nat=? s_317 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_317)
          (scalpello-limes-core--concat
            (if (scalpello-limes-core--nat=? s_317 1) " pledge " " pledges ")
            s_318))
        nil))))

(defun scalpello-limes-core-headline-of (a_319 a_320 a_321)
  (let* ((s_322 a_319) (s_323 a_320) (s_324 a_321))
    (scalpello-limes-core-summary
      (scalpello-limes-core--length s_324)
      (scalpello-limes-core--++
        (scalpello-limes-core-pledge-part
          (scalpello-limes-core-count-standing 0 s_323)
          "at risk")
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-part
            (scalpello-limes-core-count-standing 1 s_323)
            "unvouched")
          (scalpello-limes-core--++
            (scalpello-limes-core-part (scalpello-limes-core-count s_322 0 s_324) "suffering")
            (scalpello-limes-core--++
              (scalpello-limes-core-part (scalpello-limes-core-count s_322 1 s_324) "silent")
              (scalpello-limes-core--++
                (scalpello-limes-core-part (scalpello-limes-core-count s_322 2 s_324) "blind")
                (scalpello-limes-core-part
                  (scalpello-limes-core-count s_322 3 s_324)
                  "strained")))))))))

(defun scalpello-limes-core-worst-tone (a_325 a_326 a_327)
  (let* ((s_328 a_325) (s_329 a_326) (s_330 a_327))
    (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count s_328 0 s_330) (scalpello-limes-core-count-standing 0 s_329)) 0)
      (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count-standing 1 s_329) (scalpello-limes-core--+ (scalpello-limes-core-count s_328 1 s_330) (scalpello-limes-core--+ (scalpello-limes-core-count s_328 2 s_330) (scalpello-limes-core-count s_328 3 s_330)))) 0)
        (list 'good)
        (list 'caution))
      (list 'bad))))

(defun scalpello-limes-core-standings-of (a_331 a_332)
  (let* ((s_333 a_331) (s_334 a_332))
    (scalpello-limes-core-standings
      (scalpello-limes-core-Model.objective s_333)
      s_334
      (scalpello-limes-core-Model.pledges s_333))))

(defun scalpello-limes-core-headline (a_335)
  (let* ((s_336 a_335))
    (scalpello-limes-core--headline/match6907
      s_336
      (scalpello-limes-core-Model.readings s_336)
      (scalpello-limes-core-Model.trouble s_336))))

(defun scalpello-limes-core-readings-or-none (a_337)
  (cond
    ((null a_337) nil)
    ((consp a_337) (let* ((s_338 (car a_337))) s_338))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-limes-core-entries-of (a_339 a_340)
  (cond
    ((null a_340) nil)
    ((consp a_340)
      (let* ((s_342 a_339) (s_343 (car a_340)) (s_344 (cdr a_340)))
        (cons
          (scalpello-limes-core-reading-entry s_342 s_343)
          (scalpello-limes-core-entries-of s_342 s_344))))
    (t (error "bottega: entries-of has no case for these arguments"))))

(defun scalpello-limes-core-urgent-first (a_345)
  (let* ((s_346 a_345))
    (scalpello-limes-core--++
      (scalpello-limes-core--filter
        (let ((p_347 0)) (lambda (a_348) (scalpello-limes-core-standing-ranked? p_347 a_348)))
        s_346)
      (scalpello-limes-core--++
        (scalpello-limes-core--filter
          (let ((p_349 1)) (lambda (a_350) (scalpello-limes-core-standing-ranked? p_349 a_350)))
          s_346)
        (scalpello-limes-core--filter
          (let ((p_351 2)) (lambda (a_352) (scalpello-limes-core-standing-ranked? p_351 a_352)))
          s_346)))))

(defun scalpello-limes-core-pledge-notes (a_353)
  (cond
    ((null a_353) nil)
    ((consp a_353)
      (let* ((s_354 (car a_353)) (s_355 (cdr a_353)))
        (cons
          (list 'note (scalpello-limes-core-standing-note s_354))
          (scalpello-limes-core-pledge-notes s_355))))
    (t (error "bottega: pledge-notes has no case for these arguments"))))

(defun scalpello-limes-core-view (a_356)
  (let* ((s_357 a_356))
    (list
      'layout
      (cons
        (list 'heading (scalpello-limes-core-headline s_357))
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-notes
            (scalpello-limes-core-urgent-first
              (scalpello-limes-core-standings-of
                s_357
                (scalpello-limes-core-readings-or-none
                  (scalpello-limes-core-Model.readings s_357)))))
          (cons
            (list
              'table
              nil
              (scalpello-limes-core-entries-of
                (scalpello-limes-core-Model.objective s_357)
                (scalpello-limes-core-worst-first
                  (scalpello-limes-core-Model.objective s_357)
                  (scalpello-limes-core-readings-or-none
                    (scalpello-limes-core-Model.readings s_357))))
              (scalpello-limes-core-Model.opened s_357))
            nil)))
      nil)))

(defun scalpello-limes-core-render (a_358)
  (let* ((s_359 a_358)) (scalpello-limes-core--lay-out (scalpello-limes-core-view s_359))))

(defun scalpello-limes-core-limes (a_360 a_361 a_362)
  (let* ((s_363 a_360) (s_364 a_361) (s_365 a_362))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_363 s_364) s_365 nil nil nil)
        (cons (scalpello-limes-core-read-again) nil))
      (lambda (a_366) (lambda (a_367) (scalpello-limes-core-update a_366 a_367)))
      (lambda (a_368) (scalpello-limes-core-render a_368))
      (lambda (a_369) (lambda (a_370) (scalpello-limes-core-heard a_369 a_370)))
      (lambda (a_371) (scalpello-limes-core-listening a_371)))))

(defun scalpello-limes-core-measure (a_372)
  (cond
    ((null a_372) (list 'none))
    ((consp a_372) (let* ((s_373 (car a_372))) (list 'number s_373)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-limes-core-entry (a_374 a_375 a_376 a_377)
  (let* ((s_378 a_374) (s_379 a_375) (s_380 a_376) (s_381 a_377))
    (list
      'cell
      (list 'text s_378)
      (list
        'cell
        (scalpello-limes-core-measure s_379)
        (list
          'cell
          (scalpello-limes-core-measure s_380)
          (list 'cell (scalpello-limes-core-measure s_381) (list 'none)))))))

(defun scalpello-limes-core-answering (a_382 a_383)
  (cond
    ((and (consp a_383) (eq (car a_383) 'call))
      (let* ((s_384 a_382)) (list (list 'gives s_384))))
    (t nil)))

(defun scalpello-limes-core-quiet-evening (a_389)
  (let* ((s_390 a_389))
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
      s_390)))

(defun scalpello-limes-core-bad-night (a_391)
  (let* ((s_392 a_391))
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
      s_392)))

(defun scalpello-limes-core-no-prometheus (_a_393) (list (list 'refuses "connection refused")))

(defun scalpello-limes-core-pledge-named (a_395 a_396)
  (let* ((s_397 a_395) (s_398 a_396)) (list 'pledge s_397 s_398)))

(defun scalpello-limes-core-watch () (scalpello-limes-core-limes 10 500 nil))

(defun scalpello-limes-core-guard ()
  (scalpello-limes-core-limes
    10
    500
    (cons
      (list 'pledge "sell" (cons "api" (cons "checkout" nil)))
      (cons
        (list 'pledge "find" (cons "search" nil))
        (cons
          (list 'pledge "report" (cons "reports" (cons "queue" nil)))
          (cons (list 'pledge "archive" (cons "api" (cons "vault" nil))) nil))))))

(defun scalpello-limes-core-Finding.limit (a_399)
  (cond
    ((and (consp a_399) (eq (car a_399) 'finding)) (let* ((s_402 (nth 3 a_399))) s_402))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-limes-core-Finding.signal (a_404)
  (cond
    ((and (consp a_404) (eq (car a_404) 'finding)) (let* ((s_405 (nth 1 a_404))) s_405))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-limes-core-Finding.value (a_409)
  (cond
    ((and (consp a_409) (eq (car a_409) 'finding)) (let* ((s_411 (nth 2 a_409))) s_411))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-limes-core-Model.objective (a_414)
  (cond
    ((and (consp a_414) (eq (car a_414) 'model)) (let* ((s_415 (nth 1 a_414))) s_415))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-limes-core-Model.opened (a_420)
  (cond
    ((and (consp a_420) (eq (car a_420) 'model)) (let* ((s_425 (nth 5 a_420))) s_425))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-limes-core-Model.pledges (a_426)
  (cond
    ((and (consp a_426) (eq (car a_426) 'model)) (let* ((s_428 (nth 2 a_426))) s_428))
    (t (error "bottega: Model.pledges has no case for these arguments"))))

(defun scalpello-limes-core-Model.readings (a_432)
  (cond
    ((and (consp a_432) (eq (car a_432) 'model)) (let* ((s_435 (nth 3 a_432))) s_435))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-limes-core-Model.trouble (a_438)
  (cond
    ((and (consp a_438) (eq (car a_438) 'model)) (let* ((s_442 (nth 4 a_438))) s_442))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-duration (a_444)
  (cond
    ((and (consp a_444) (eq (car a_444) 'objective)) (let* ((s_446 (nth 2 a_444))) s_446))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-errors (a_447)
  (cond
    ((and (consp a_447) (eq (car a_447) 'objective)) (let* ((s_448 (nth 1 a_447))) s_448))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.duration (a_450)
  (cond
    ((and (consp a_450) (eq (car a_450) 'reading)) (let* ((s_454 (nth 4 a_450))) s_454))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-limes-core-Reading.errors (a_455)
  (cond
    ((and (consp a_455) (eq (car a_455) 'reading)) (let* ((s_458 (nth 3 a_455))) s_458))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.rate (a_460)
  (cond
    ((and (consp a_460) (eq (car a_460) 'reading)) (let* ((s_462 (nth 2 a_460))) s_462))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-limes-core-Reading.service (a_465)
  (cond
    ((and (consp a_465) (eq (car a_465) 'reading)) (let* ((s_466 (nth 1 a_465))) s_466))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-limes-core-Signal.name (a_470)
  (cond
    ((and (consp a_470) (eq (car a_470) 'the-rate)) "the-rate")
    ((and (consp a_470) (eq (car a_470) 'the-errors)) "the-errors")
    ((and (consp a_470) (eq (car a_470) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-limes-core--<? (a_471 a_472) (< a_471 a_472))

(defun scalpello-limes-core--decide (a_473 a_474 a_475)
  (cond
    (a_473 (let* ((s_477 a_474)) (funcall s_477 (list 'tt))))
    ((not a_473) (let* ((s_481 a_475)) (funcall s_481 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-limes-core--* (a_482 a_483) (* a_482 a_483))

(defun scalpello-limes-core--≤? (a_484 a_485) (<= a_484 a_485))

(defun scalpello-limes-core--nat=? (a_486 a_487) (= a_486 a_487))

(defun scalpello-limes-core--++ (a_488 a_489)
  (cond
    ((null a_488) (let* ((s_491 a_489)) s_491))
    ((consp a_488)
      (let* ((s_493 (car a_488)) (s_494 (cdr a_488)) (s_495 a_489))
        (cons s_493 (scalpello-limes-core--++ s_494 s_495))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-limes-core--number-from (a_496)
  (cond
    ((and (consp a_496) (eq (car a_496) 'number)) (let* ((s_497 (nth 1 a_496))) (list s_497)))
    (t nil)))

(defun scalpello-limes-core--optional (a_499 a_500)
  (cond
    ((and (consp a_500) (eq (car a_500) 'none)) (list nil))
    (t
      (let* ((s_504 a_499) (s_505 a_500)) (scalpello-limes-core--present (funcall s_504 s_505))))))

(defun scalpello-limes-core--all-of (a_506 a_507)
  (cond
    ((and (consp a_507) (eq (car a_507) 'none)) (list nil))
    ((and (consp a_507) (eq (car a_507) 'cell))
      (let* ((s_511 a_506) (s_512 (nth 1 a_507)) (s_513 (nth 2 a_507)))
        (scalpello-limes-core--together
          (funcall s_511 s_512)
          (scalpello-limes-core--all-of s_511 s_513))))
    (t nil)))

(defun scalpello-limes-core--from-readings/match5869 (_a_517 a_518)
  (cond
    ((null a_518) (list 'not-understood))
    ((consp a_518) (let* ((s_521 (car a_518))) (list 'arrived s_521)))
    (t (error "bottega: from-readings/match5869 has no case for these arguments"))))

(defun scalpello-limes-core--on-revert (a_522)
  (let* ((s_523 a_522)) (list 'listen s_523 "emacs/revert" nil)))

(defun scalpello-limes-core--asking (a_524 a_525 a_526)
  (let* ((s_529 a_524) (s_530 a_525) (s_531 a_526))
    (list
      'perform
      (list
        'recover
        (scalpello-limes-core--as s_530 s_529)
        (lambda (why_532) (list 'ret (funcall s_531 why_532)))))))

(defun scalpello-limes-core--concat (a b) (concat a b))

(defun scalpello-limes-core--toggle (a_535 a_536)
  (cond
    ((null a_536) (let* ((s_537 a_535)) (list s_537)))
    ((consp a_536)
      (let* ((s_538 a_535) (s_539 (car a_536)))
        (if (scalpello-limes-core--same? s_539 s_538) nil (list s_538))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-limes-core--show (n) (number-to-string n))

(defun scalpello-limes-core--string-length (s) (length s))

(defun scalpello-limes-core--∸ (a_542 a_543) (max 0 (- a_542 a_543)))

(defun scalpello-limes-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-limes-core--length (a_547)
  (cond
    ((null a_547) 0)
    ((consp a_547)
      (let* ((s_551 (cdr a_547)))
        (scalpello-limes-core--+ 1 (scalpello-limes-core--length s_551))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-limes-core--toned (a_552 a_553)
  (let* ((s_554 a_552) (s_555 a_553)) (list 'span s_554 s_555)))

(defun scalpello-limes-core--plain (a_556)
  (let* ((s_557 a_556)) (list 'span (list 'neutral) s_557)))

(defun scalpello-limes-core--signal-cells/match6192 (a_558 _a_559 _a_560 a_561 a_562)
  (cond
    ((null a_561) (cons (scalpello-limes-core--toned (list 'muted) "not measured") nil))
    ((and (consp a_561) (null a_562))
      (let* ((s_567 a_558) (s_570 (car a_561)))
        (cons (scalpello-limes-core--plain (scalpello-limes-core-value-text s_567 s_570)) nil)))
    ((and (consp a_561) (consp a_562))
      (let* ((s_571 a_558) (s_574 (car a_561)) (s_575 (car a_562)))
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-value-text s_571 s_574))
          (cons
            (scalpello-limes-core--plain
              (scalpello-limes-core--concat
                "limit "
                (scalpello-limes-core-value-text s_571 s_575)))
            (cons (scalpello-limes-core-against s_575 s_574) nil)))))
    (t (error "bottega: signal-cells/match6192 has no case for these arguments"))))

(defun scalpello-limes-core--same? (a_576 a_577)
  (let* ((s_578 a_576) (s_579 a_577))
    (scalpello-limes-core--not (scalpello-limes-core--distinct? s_578 s_579))))

(defun scalpello-limes-core--Pledge.name (a_580)
  (cond
    ((and (consp a_580) (eq (car a_580) 'pledge)) (let* ((s_581 (nth 1 a_580))) s_581))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-limes-core--Pledge.requires (a_583)
  (cond
    ((and (consp a_583) (eq (car a_583) 'pledge)) (let* ((s_585 (nth 2 a_583))) s_585))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-limes-core--filter (a_586 a_587)
  (cond
    ((null a_587) nil)
    ((consp a_587)
      (let* ((s_591 a_586) (s_592 (car a_587)) (s_593 (cdr a_587)))
        (if (funcall s_591 s_592)
          (cons s_592 (scalpello-limes-core--filter s_591 s_593))
          (scalpello-limes-core--filter s_591 s_593))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-limes-core--+ (a_594 a_595) (+ a_594 a_595))

(defun scalpello-limes-core--headline/match6907 (a_596 a_597 a_598)
  (cond
    ((and (null a_597) (null a_598))
      (scalpello-limes-core--toned (list 'muted) "Limes: reading..."))
    ((and (null a_597) (consp a_598))
      (let* ((s_601 (car a_598)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat "The limes cannot be read: " s_601))))
    ((and (consp a_597) (null a_598))
      (let* ((s_602 a_596) (s_603 (car a_597)))
        (scalpello-limes-core--toned
          (scalpello-limes-core-worst-tone
            (scalpello-limes-core-Model.objective s_602)
            (scalpello-limes-core-standings-of s_602 s_603)
            s_603)
          (scalpello-limes-core-headline-of
            (scalpello-limes-core-Model.objective s_602)
            (scalpello-limes-core-standings-of s_602 s_603)
            s_603))))
    ((and (consp a_597) (consp a_598))
      (let* ((s_604 a_596) (s_605 (car a_597)) (s_606 (car a_598)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            (scalpello-limes-core-headline-of
              (scalpello-limes-core-Model.objective s_604)
              (scalpello-limes-core-standings-of s_604 s_605)
              s_605)
            (scalpello-limes-core--concat " (stale: " (scalpello-limes-core--concat s_606 ")"))))))
    (t (error "bottega: headline/match6907 has no case for these arguments"))))

(defun scalpello-limes-core--lay-out (a_607)
  (let* ((s_609 a_607))
    (list
      'page
      (scalpello-limes-core--lay-blocks (scalpello-limes-core--Layout.blocks s_609))
      (scalpello-limes-core--Layout.anywhere s_609))))

(defun scalpello-limes-core--present (a_610)
  (cond
    ((null a_610) nil)
    ((consp a_610) (let* ((s_613 (car a_610))) (list (list s_613))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core--together (a_614 a_615)
  (cond
    ((and (consp a_614) (consp a_615))
      (let* ((s_617 (car a_614)) (s_618 (car a_615))) (list (cons s_617 s_618))))
    (t nil)))

(defun scalpello-limes-core--as (a_622 a_623)
  (let* ((s_626 a_622) (s_627 a_623))
    (list 'bind s_627 (lambda (a_628) (list 'ret (funcall s_626 a_628))))))

(defun scalpello-limes-core--distinct? (a b) (not (string= a b)))

(defun scalpello-limes-core--not (a_631)
  (cond (a_631 nil) ((not a_631) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-limes-core--Layout.blocks (a_632)
  (cond
    ((and (consp a_632) (eq (car a_632) 'layout)) (let* ((s_634 (nth 1 a_632))) s_634))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-limes-core--lay-blocks (a_636)
  (cond
    ((null a_636) nil)
    ((consp a_636)
      (let* ((s_639 (car a_636)) (s_640 (cdr a_636)))
        (scalpello-limes-core--++
          (scalpello-limes-core--lay-block s_639)
          (scalpello-limes-core--lay-blocks s_640))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-limes-core--Layout.anywhere (a_641)
  (cond
    ((and (consp a_641) (eq (car a_641) 'layout)) (let* ((s_644 (nth 2 a_641))) s_644))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-limes-core--lay-block (a_645)
  (cond
    ((and (consp a_645) (eq (car a_645) 'heading))
      (let* ((s_647 (nth 1 a_645)))
        (cons (list 'laid (list 'heading-line) nil (cons s_647 nil) nil) nil)))
    ((and (consp a_645) (eq (car a_645) 'note))
      (let* ((s_649 (nth 1 a_645)))
        (cons (list 'laid (list 'note-line) nil (cons s_649 nil) nil) nil)))
    ((and (consp a_645) (eq (car a_645) 'table))
      (let* ((s_651 (nth 1 a_645)) (s_652 (nth 2 a_645)) (s_653 (nth 3 a_645)))
        (scalpello-limes-core--++
          (scalpello-limes-core--header-if
            (scalpello-limes-core--none-left? s_651)
            (scalpello-limes-core--fill
              (scalpello-limes-core--widen
                (scalpello-limes-core--widths (scalpello-limes-core--items-of s_652))
                (scalpello-limes-core--lengths s_651))
              s_651))
          (scalpello-limes-core--lay-entries
            (scalpello-limes-core--widen
              (scalpello-limes-core--widths (scalpello-limes-core--items-of s_652))
              (scalpello-limes-core--lengths s_651))
            s_653
            s_652))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-limes-core--none-left? (a_654)
  (cond
    ((null a_654) t)
    ((consp a_654) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-limes-core--items-of (a_657)
  (cond
    ((null a_657) nil)
    ((consp a_657)
      (let* ((s_660 (car a_657)) (s_661 (cdr a_657)))
        (cons (scalpello-limes-core--Entry.item s_660) (scalpello-limes-core--items-of s_661))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-limes-core--widths (a_662)
  (cond
    ((null a_662) nil)
    ((consp a_662)
      (let* ((s_665 (car a_662)) (s_666 (cdr a_662)))
        (scalpello-limes-core--widen
          (scalpello-limes-core--widths s_666)
          (scalpello-limes-core--lengths (scalpello-limes-core--Item.cells s_665)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-limes-core--lengths (a_667)
  (cond
    ((null a_667) nil)
    ((consp a_667)
      (let* ((s_668 (car a_667)) (s_669 (cdr a_667)))
        (cons
          (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_668))
          (scalpello-limes-core--lengths s_669))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-limes-core--widen (a_670 a_671)
  (cond
    ((null a_670) (let* ((s_672 a_671)) s_672))
    ((and (consp a_670) (null a_671))
      (let* ((s_673 (car a_670)) (s_674 (cdr a_670))) (cons s_673 s_674)))
    ((and (consp a_670) (consp a_671))
      (let* ((s_675 (car a_670)) (s_676 (cdr a_670)) (s_677 (car a_671)) (s_678 (cdr a_671)))
        (cons
          (scalpello-limes-core--larger s_675 s_677)
          (scalpello-limes-core--widen s_676 s_678))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-limes-core--fill (a_679 a_680)
  (cond
    ((null a_680) nil)
    ((consp a_680)
      (let* ((s_682 a_679) (s_683 (car a_680)) (s_684 (cdr a_680)))
        (cons
          (scalpello-limes-core--filled
            (scalpello-limes-core--none-left? s_684)
            (scalpello-limes-core--first-width s_682)
            s_683)
          (scalpello-limes-core--fill (scalpello-limes-core--other-widths s_682) s_684))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-limes-core--header-if (a_685 a_686)
  (cond
    (a_685 nil)
    ((not a_685)
      (let* ((s_690 a_686)) (cons (list 'laid (list 'header-line) nil s_690 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-limes-core--lay-entries (a_691 a_692 a_693)
  (cond
    ((null a_693) nil)
    ((consp a_693)
      (let* ((s_698 a_691) (s_699 a_692) (s_700 (car a_693)) (s_701 (cdr a_693)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_700)))
            (scalpello-limes-core--fill
              s_698
              (scalpello-limes-core--Item.cells (scalpello-limes-core--Entry.item s_700)))
            (scalpello-limes-core--Item.actions (scalpello-limes-core--Entry.item s_700)))
          (scalpello-limes-core--++
            (scalpello-limes-core--details-if
              (scalpello-limes-core--open?
                (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_700))
                s_699)
              (scalpello-limes-core--Entry.details s_700))
            (scalpello-limes-core--lay-entries s_698 s_699 s_701)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-limes-core--Entry.item (a_702)
  (cond
    ((and (consp a_702) (eq (car a_702) 'entry)) (let* ((s_704 (nth 1 a_702))) s_704))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-limes-core--Item.cells (a_706)
  (cond
    ((and (consp a_706) (eq (car a_706) 'item)) (let* ((s_709 (nth 2 a_706))) s_709))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-limes-core--Span.text (a_711)
  (cond
    ((and (consp a_711) (eq (car a_711) 'span)) (let* ((s_713 (nth 2 a_711))) s_713))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-limes-core--larger (a_714 a_715)
  (let* ((s_716 a_714) (s_717 a_715)) (if (scalpello-limes-core--≤? s_716 s_717) s_717 s_716)))

(defun scalpello-limes-core--first-width (a_718)
  (cond
    ((null a_718) 0)
    ((consp a_718) (let* ((s_719 (car a_718))) s_719))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-limes-core--filled (a_721 a_722 a_723)
  (cond
    (a_721 (let* ((s_725 a_723)) s_725))
    ((not a_721)
      (let* ((s_726 a_722) (s_727 a_723))
        (list
          'span
          (scalpello-limes-core--Span.tone s_727)
          (scalpello-limes-core--concat
            (scalpello-limes-core--Span.text s_727)
            (scalpello-limes-core--spaces
              (scalpello-limes-core--+
                (scalpello-limes-core--gap)
                (scalpello-limes-core--∸
                  s_726
                  (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_727)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-limes-core--other-widths (a_728)
  (cond
    ((null a_728) nil)
    ((consp a_728) (let* ((s_730 (cdr a_728))) s_730))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-limes-core--Item.id (a_731)
  (cond
    ((and (consp a_731) (eq (car a_731) 'item)) (let* ((s_733 (nth 1 a_731))) s_733))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-limes-core--Item.actions (a_736)
  (cond
    ((and (consp a_736) (eq (car a_736) 'item)) (let* ((s_740 (nth 3 a_736))) s_740))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-limes-core--open? (a_741 a_742)
  (cond
    ((null a_742) nil)
    ((consp a_742)
      (let* ((s_744 a_741) (s_745 (car a_742))) (scalpello-limes-core--same? s_745 s_744)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-limes-core--Entry.details (a_746)
  (cond
    ((and (consp a_746) (eq (car a_746) 'entry)) (let* ((s_749 (nth 2 a_746))) s_749))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-limes-core--details-if (a_750 a_751)
  (cond
    (a_750
      (let* ((s_753 a_751))
        (scalpello-limes-core--lay-details (scalpello-limes-core--widths s_753) s_753)))
    ((not a_750) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-limes-core--Span.tone (a_756)
  (cond
    ((and (consp a_756) (eq (car a_756) 'span)) (let* ((s_757 (nth 1 a_756))) s_757))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-limes-core--gap () 2)

(defun scalpello-limes-core--spaces (a_759)
  (cond
    ((eql a_759 0) "")
    ((> a_759 0)
      (let* ((s_760 (1- a_759)))
        (scalpello-limes-core--concat " " (scalpello-limes-core--spaces s_760))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-limes-core--lay-details (a_761 a_762)
  (cond
    ((null a_762) nil)
    ((consp a_762)
      (let* ((s_766 a_761) (s_767 (car a_762)) (s_768 (cdr a_762)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-limes-core--Item.id s_767))
            (cons
              (scalpello-limes-core--indent)
              (scalpello-limes-core--fill s_766 (scalpello-limes-core--Item.cells s_767)))
            (scalpello-limes-core--Item.actions s_767))
          (scalpello-limes-core--lay-details s_766 s_768))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-limes-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
