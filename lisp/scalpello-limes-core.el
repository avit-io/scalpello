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
    (scalpello-limes-core--from-readings/match4728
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
            (scalpello-limes-core-Model.pledges s_107)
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
            (scalpello-limes-core-Model.pledges s_109)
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
            (scalpello-limes-core-Model.pledges s_111)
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
            (scalpello-limes-core-Model.pledges s_112)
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
      (scalpello-limes-core--signal-cells/match4997 s_175 s_176 s_177 s_177 s_176))))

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

(defun scalpello-limes-core-find-reading (a_186 a_187)
  (cond
    ((null a_187) nil)
    ((consp a_187)
      (let* ((s_189 a_186) (s_190 (car a_187)) (s_191 (cdr a_187)))
        (if (scalpello-limes-core--same? s_189 (scalpello-limes-core-Reading.service s_190))
          (list s_190)
          (scalpello-limes-core-find-reading s_189 s_191))))
    (t (error "bottega: find-reading has no case for these arguments"))))

(defun scalpello-limes-core-sight-of (a_192 a_193)
  (cond
    ((and (consp a_193) (eq (car a_193) 'suffering))
      (let* ((s_194 a_192)) (list 'endangers (scalpello-limes-core--concat s_194 " suffering"))))
    ((and (consp a_193) (eq (car a_193) 'silent))
      (let* ((s_197 a_192)) (list 'endangers (scalpello-limes-core--concat s_197 " silent"))))
    ((and (consp a_193) (eq (car a_193) 'blind))
      (let* ((s_198 a_192)) (list 'hides (scalpello-limes-core--concat s_198 " is blind"))))
    (t (list 'vouches))))

(defun scalpello-limes-core-sight (a_201 a_202 a_203)
  (cond
    ((null a_203)
      (let* ((s_205 a_202))
        (list 'hides (scalpello-limes-core--concat s_205 " is not at the edge"))))
    ((consp a_203)
      (let* ((s_206 a_201) (s_207 a_202) (s_208 (car a_203)))
        (scalpello-limes-core-sight-of s_207 (scalpello-limes-core-judge s_206 s_208))))
    (t (error "bottega: sight has no case for these arguments"))))

(defun scalpello-limes-core-if-danger (a_209 a_210)
  (cond
    ((and (consp a_209) (eq (car a_209) 'endangers))
      (let* ((s_211 (nth 1 a_209)) (s_212 a_210)) (cons s_211 s_212)))
    (t (let* ((s_214 a_210)) s_214))))

(defun scalpello-limes-core-dangers (a_215 a_216 a_217)
  (cond
    ((null a_216) nil)
    ((consp a_216)
      (let* ((s_220 a_215) (s_221 (car a_216)) (s_222 (cdr a_216)) (s_223 a_217))
        (scalpello-limes-core-if-danger
          (scalpello-limes-core-sight
            s_220
            s_221
            (scalpello-limes-core-find-reading s_221 s_223))
          (scalpello-limes-core-dangers s_220 s_222 s_223))))
    (t (error "bottega: dangers has no case for these arguments"))))

(defun scalpello-limes-core-if-hidden (a_224 a_225)
  (cond
    ((and (consp a_224) (eq (car a_224) 'hides))
      (let* ((s_226 (nth 1 a_224)) (s_227 a_225)) (cons s_226 s_227)))
    (t (let* ((s_229 a_225)) s_229))))

(defun scalpello-limes-core-blind-spots (a_230 a_231 a_232)
  (cond
    ((null a_231) nil)
    ((consp a_231)
      (let* ((s_235 a_230) (s_236 (car a_231)) (s_237 (cdr a_231)) (s_238 a_232))
        (scalpello-limes-core-if-hidden
          (scalpello-limes-core-sight
            s_235
            s_236
            (scalpello-limes-core-find-reading s_236 s_238))
          (scalpello-limes-core-blind-spots s_235 s_237 s_238))))
    (t (error "bottega: blind-spots has no case for these arguments"))))

(defun scalpello-limes-core-standing-from (a_239 a_240 a_241)
  (cond
    ((consp a_240)
      (let* ((s_242 a_239) (s_243 (car a_240)) (s_244 (cdr a_240)))
        (list 'at-risk s_242 s_243 s_244)))
    ((and (null a_240) (consp a_241))
      (let* ((s_246 a_239) (s_247 (car a_241)) (s_248 (cdr a_241)))
        (list 'unvouched s_246 s_247 s_248)))
    ((and (null a_240) (null a_241)) (let* ((s_249 a_239)) (list 'kept s_249)))
    (t (error "bottega: standing-from has no case for these arguments"))))

(defun scalpello-limes-core-standing (a_250 a_251 a_252)
  (let* ((s_253 a_250) (s_254 a_251) (s_255 a_252))
    (scalpello-limes-core-standing-from
      (scalpello-limes-core--Pledge.name s_255)
      (scalpello-limes-core-dangers s_253 (scalpello-limes-core--Pledge.requires s_255) s_254)
      (scalpello-limes-core-blind-spots
        s_253
        (scalpello-limes-core--Pledge.requires s_255)
        s_254))))

(defun scalpello-limes-core-standing-note (a_256)
  (cond
    ((and (consp a_256) (eq (car a_256) 'at-risk))
      (let* ((s_257 (nth 1 a_256)) (s_258 (nth 2 a_256)) (s_259 (nth 3 a_256)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_257
              (scalpello-limes-core--concat
                "» is at risk: "
                (scalpello-limes-core-join-with ", " (cons s_258 s_259))))))))
    ((and (consp a_256) (eq (car a_256) 'unvouched))
      (let* ((s_260 (nth 1 a_256)) (s_261 (nth 2 a_256)) (s_262 (nth 3 a_256)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_260
              (scalpello-limes-core--concat
                "» cannot be vouched for: "
                (scalpello-limes-core-join-with ", " (cons s_261 s_262))))))))
    ((and (consp a_256) (eq (car a_256) 'kept))
      (let* ((s_263 (nth 1 a_256)))
        (scalpello-limes-core--toned
          (list 'good)
          (scalpello-limes-core--concat "«" (scalpello-limes-core--concat s_263 "» holds")))))
    (t (error "bottega: standing-note has no case for these arguments"))))

(defun scalpello-limes-core-standing-rank (a_264)
  (cond
    ((and (consp a_264) (eq (car a_264) 'at-risk)) 0)
    ((and (consp a_264) (eq (car a_264) 'unvouched)) 1)
    ((and (consp a_264) (eq (car a_264) 'kept)) 2)
    (t (error "bottega: standing-rank has no case for these arguments"))))

(defun scalpello-limes-core-standings (a_272 a_273 a_274)
  (cond
    ((null a_274) nil)
    ((consp a_274)
      (let* ((s_277 a_272) (s_278 a_273) (s_279 (car a_274)) (s_280 (cdr a_274)))
        (cons
          (scalpello-limes-core-standing s_277 s_278 s_279)
          (scalpello-limes-core-standings s_277 s_278 s_280))))
    (t (error "bottega: standings has no case for these arguments"))))

(defun scalpello-limes-core-standing-ranked? (a_281 a_282)
  (let* ((s_283 a_281) (s_284 a_282))
    (scalpello-limes-core--nat=? (scalpello-limes-core-standing-rank s_284) s_283)))

(defun scalpello-limes-core-count-standing (a_285 a_286)
  (let* ((s_287 a_285) (s_288 a_286))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_289) (scalpello-limes-core-standing-ranked? s_287 a_289))
        s_288))))

(defun scalpello-limes-core-ranked? (a_290 a_291 a_292)
  (let* ((s_293 a_290) (s_294 a_291) (s_295 a_292))
    (scalpello-limes-core--nat=? (scalpello-limes-core-rank s_293 s_295) s_294)))

(defun scalpello-limes-core-count (a_296 a_297 a_298)
  (let* ((s_299 a_296) (s_300 a_297) (s_301 a_298))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_302) (scalpello-limes-core-ranked? s_299 s_300 a_302))
        s_301))))

(defun scalpello-limes-core-part (a_303 a_304)
  (let* ((s_305 a_303) (s_306 a_304))
    (if (scalpello-limes-core--nat=? s_305 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_305)
          (scalpello-limes-core--concat " " s_306))
        nil))))

(defun scalpello-limes-core-summary (a_307 a_308)
  (cond
    ((null a_308)
      (let* ((s_309 a_307))
        (if (scalpello-limes-core--nat=? s_309 0)
          "The limes is empty: no service was read"
          (scalpello-limes-core--concat
            "All is well: "
            (scalpello-limes-core--concat
              (scalpello-limes-core--show s_309)
              " services within their objectives")))))
    ((consp a_308)
      (let* ((s_310 a_307) (s_311 (car a_308)) (s_312 (cdr a_308)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-join-with ", " (cons s_311 s_312))
          (scalpello-limes-core--concat
            ", of "
            (scalpello-limes-core--concat (scalpello-limes-core--show s_310) " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-limes-core-pledge-part (a_313 a_314)
  (let* ((s_315 a_313) (s_316 a_314))
    (if (scalpello-limes-core--nat=? s_315 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_315)
          (scalpello-limes-core--concat
            (if (scalpello-limes-core--nat=? s_315 1) " pledge " " pledges ")
            s_316))
        nil))))

(defun scalpello-limes-core-headline-of (a_317 a_318 a_319)
  (let* ((s_320 a_317) (s_321 a_318) (s_322 a_319))
    (scalpello-limes-core-summary
      (scalpello-limes-core--length s_322)
      (scalpello-limes-core--++
        (scalpello-limes-core-pledge-part
          (scalpello-limes-core-count-standing 0 s_321)
          "at risk")
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-part
            (scalpello-limes-core-count-standing 1 s_321)
            "unvouched")
          (scalpello-limes-core--++
            (scalpello-limes-core-part (scalpello-limes-core-count s_320 0 s_322) "suffering")
            (scalpello-limes-core--++
              (scalpello-limes-core-part (scalpello-limes-core-count s_320 1 s_322) "silent")
              (scalpello-limes-core--++
                (scalpello-limes-core-part (scalpello-limes-core-count s_320 2 s_322) "blind")
                (scalpello-limes-core-part
                  (scalpello-limes-core-count s_320 3 s_322)
                  "strained")))))))))

(defun scalpello-limes-core-worst-tone (a_323 a_324 a_325)
  (let* ((s_326 a_323) (s_327 a_324) (s_328 a_325))
    (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count s_326 0 s_328) (scalpello-limes-core-count-standing 0 s_327)) 0)
      (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count-standing 1 s_327) (scalpello-limes-core--+ (scalpello-limes-core-count s_326 1 s_328) (scalpello-limes-core--+ (scalpello-limes-core-count s_326 2 s_328) (scalpello-limes-core-count s_326 3 s_328)))) 0)
        (list 'good)
        (list 'caution))
      (list 'bad))))

(defun scalpello-limes-core-standings-of (a_329 a_330)
  (let* ((s_331 a_329) (s_332 a_330))
    (scalpello-limes-core-standings
      (scalpello-limes-core-Model.objective s_331)
      s_332
      (scalpello-limes-core-Model.pledges s_331))))

(defun scalpello-limes-core-headline (a_333)
  (let* ((s_334 a_333))
    (scalpello-limes-core--headline/match5712
      s_334
      (scalpello-limes-core-Model.readings s_334)
      (scalpello-limes-core-Model.trouble s_334))))

(defun scalpello-limes-core-readings-or-none (a_335)
  (cond
    ((null a_335) nil)
    ((consp a_335) (let* ((s_336 (car a_335))) s_336))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-limes-core-entries-of (a_337 a_338)
  (cond
    ((null a_338) nil)
    ((consp a_338)
      (let* ((s_340 a_337) (s_341 (car a_338)) (s_342 (cdr a_338)))
        (cons
          (scalpello-limes-core-reading-entry s_340 s_341)
          (scalpello-limes-core-entries-of s_340 s_342))))
    (t (error "bottega: entries-of has no case for these arguments"))))

(defun scalpello-limes-core-urgent-first (a_343)
  (let* ((s_344 a_343))
    (scalpello-limes-core--++
      (scalpello-limes-core--filter
        (let ((p_345 0)) (lambda (a_346) (scalpello-limes-core-standing-ranked? p_345 a_346)))
        s_344)
      (scalpello-limes-core--++
        (scalpello-limes-core--filter
          (let ((p_347 1)) (lambda (a_348) (scalpello-limes-core-standing-ranked? p_347 a_348)))
          s_344)
        (scalpello-limes-core--filter
          (let ((p_349 2)) (lambda (a_350) (scalpello-limes-core-standing-ranked? p_349 a_350)))
          s_344)))))

(defun scalpello-limes-core-pledge-notes (a_351)
  (cond
    ((null a_351) nil)
    ((consp a_351)
      (let* ((s_352 (car a_351)) (s_353 (cdr a_351)))
        (cons
          (list 'note (scalpello-limes-core-standing-note s_352))
          (scalpello-limes-core-pledge-notes s_353))))
    (t (error "bottega: pledge-notes has no case for these arguments"))))

(defun scalpello-limes-core-view (a_354)
  (let* ((s_355 a_354))
    (list
      'layout
      (cons
        (list 'heading (scalpello-limes-core-headline s_355))
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-notes
            (scalpello-limes-core-urgent-first
              (scalpello-limes-core-standings-of
                s_355
                (scalpello-limes-core-readings-or-none
                  (scalpello-limes-core-Model.readings s_355)))))
          (cons
            (list
              'table
              nil
              (scalpello-limes-core-entries-of
                (scalpello-limes-core-Model.objective s_355)
                (scalpello-limes-core-worst-first
                  (scalpello-limes-core-Model.objective s_355)
                  (scalpello-limes-core-readings-or-none
                    (scalpello-limes-core-Model.readings s_355))))
              (scalpello-limes-core-Model.opened s_355))
            nil)))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-limes-core-render (a_356)
  (let* ((s_357 a_356)) (scalpello-limes-core--lay-out (scalpello-limes-core-view s_357))))

(defun scalpello-limes-core-limes (a_358 a_359 a_360)
  (let* ((s_361 a_358) (s_362 a_359) (s_363 a_360))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_361 s_362) s_363 nil nil nil)
        (cons (scalpello-limes-core-read-again) nil))
      (lambda (a_364) (lambda (a_365) (scalpello-limes-core-update a_364 a_365)))
      (lambda (a_366) (scalpello-limes-core-render a_366))
      (lambda (a_367) (lambda (a_368) (scalpello-limes-core-from-world a_367 a_368))))))

(defun scalpello-limes-core-measure (a_369)
  (cond
    ((null a_369) (list 'none))
    ((consp a_369) (let* ((s_370 (car a_369))) (list 'number s_370)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-limes-core-entry (a_371 a_372 a_373 a_374)
  (let* ((s_375 a_371) (s_376 a_372) (s_377 a_373) (s_378 a_374))
    (list
      'cell
      (list 'text s_375)
      (list
        'cell
        (scalpello-limes-core-measure s_376)
        (list
          'cell
          (scalpello-limes-core-measure s_377)
          (list 'cell (scalpello-limes-core-measure s_378) (list 'none)))))))

(defun scalpello-limes-core-answering (a_379 a_380)
  (cond
    ((and (consp a_380) (eq (car a_380) 'call)) (let* ((s_381 a_379)) (list s_381)))
    (t nil)))

(defun scalpello-limes-core-quiet-evening (a_387)
  (let* ((s_388 a_387))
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
      s_388)))

(defun scalpello-limes-core-bad-night (a_389)
  (let* ((s_390 a_389))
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
      s_390)))

(defun scalpello-limes-core-no-prometheus (a_391)
  (let* ((s_392 a_391))
    (scalpello-limes-core-answering (list 'text "connection refused") s_392)))

(defun scalpello-limes-core-pledge-named (a_393 a_394)
  (let* ((s_395 a_393) (s_396 a_394)) (list 'pledge s_395 s_396)))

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

(defun scalpello-limes-core-Finding.limit (a_397)
  (cond
    ((and (consp a_397) (eq (car a_397) 'finding)) (let* ((s_400 (nth 3 a_397))) s_400))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-limes-core-Finding.signal (a_402)
  (cond
    ((and (consp a_402) (eq (car a_402) 'finding)) (let* ((s_403 (nth 1 a_402))) s_403))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-limes-core-Finding.value (a_407)
  (cond
    ((and (consp a_407) (eq (car a_407) 'finding)) (let* ((s_409 (nth 2 a_407))) s_409))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-limes-core-Model.objective (a_412)
  (cond
    ((and (consp a_412) (eq (car a_412) 'model)) (let* ((s_413 (nth 1 a_412))) s_413))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-limes-core-Model.opened (a_418)
  (cond
    ((and (consp a_418) (eq (car a_418) 'model)) (let* ((s_423 (nth 5 a_418))) s_423))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-limes-core-Model.pledges (a_424)
  (cond
    ((and (consp a_424) (eq (car a_424) 'model)) (let* ((s_426 (nth 2 a_424))) s_426))
    (t (error "bottega: Model.pledges has no case for these arguments"))))

(defun scalpello-limes-core-Model.readings (a_430)
  (cond
    ((and (consp a_430) (eq (car a_430) 'model)) (let* ((s_433 (nth 3 a_430))) s_433))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-limes-core-Model.trouble (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'model)) (let* ((s_440 (nth 4 a_436))) s_440))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-duration (a_442)
  (cond
    ((and (consp a_442) (eq (car a_442) 'objective)) (let* ((s_444 (nth 2 a_442))) s_444))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-errors (a_445)
  (cond
    ((and (consp a_445) (eq (car a_445) 'objective)) (let* ((s_446 (nth 1 a_445))) s_446))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.duration (a_448)
  (cond
    ((and (consp a_448) (eq (car a_448) 'reading)) (let* ((s_452 (nth 4 a_448))) s_452))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-limes-core-Reading.errors (a_453)
  (cond
    ((and (consp a_453) (eq (car a_453) 'reading)) (let* ((s_456 (nth 3 a_453))) s_456))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.rate (a_458)
  (cond
    ((and (consp a_458) (eq (car a_458) 'reading)) (let* ((s_460 (nth 2 a_458))) s_460))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-limes-core-Reading.service (a_463)
  (cond
    ((and (consp a_463) (eq (car a_463) 'reading)) (let* ((s_464 (nth 1 a_463))) s_464))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-limes-core-Signal.name (a_468)
  (cond
    ((and (consp a_468) (eq (car a_468) 'the-rate)) "the-rate")
    ((and (consp a_468) (eq (car a_468) 'the-errors)) "the-errors")
    ((and (consp a_468) (eq (car a_468) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-limes-core--<? (a_469 a_470) (< a_469 a_470))

(defun scalpello-limes-core--decide (a_471 a_472 a_473)
  (cond
    (a_471 (let* ((s_475 a_472)) (funcall s_475 (list 'tt))))
    ((not a_471) (let* ((s_479 a_473)) (funcall s_479 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-limes-core--* (a_480 a_481) (* a_480 a_481))

(defun scalpello-limes-core--≤? (a_482 a_483) (<= a_482 a_483))

(defun scalpello-limes-core--nat=? (a_484 a_485) (= a_484 a_485))

(defun scalpello-limes-core--++ (a_486 a_487)
  (cond
    ((null a_486) (let* ((s_489 a_487)) s_489))
    ((consp a_486)
      (let* ((s_491 (car a_486)) (s_492 (cdr a_486)) (s_493 a_487))
        (cons s_491 (scalpello-limes-core--++ s_492 s_493))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-limes-core--number-from (a_494)
  (cond
    ((and (consp a_494) (eq (car a_494) 'number)) (let* ((s_495 (nth 1 a_494))) (list s_495)))
    (t nil)))

(defun scalpello-limes-core--optional (a_497 a_498)
  (cond
    ((and (consp a_498) (eq (car a_498) 'none)) (list nil))
    (t
      (let* ((s_502 a_497) (s_503 a_498)) (scalpello-limes-core--present (funcall s_502 s_503))))))

(defun scalpello-limes-core--all-of (a_504 a_505)
  (cond
    ((and (consp a_505) (eq (car a_505) 'none)) (list nil))
    ((and (consp a_505) (eq (car a_505) 'cell))
      (let* ((s_509 a_504) (s_510 (nth 1 a_505)) (s_511 (nth 2 a_505)))
        (scalpello-limes-core--together
          (funcall s_509 s_510)
          (scalpello-limes-core--all-of s_509 s_511))))
    (t nil)))

(defun scalpello-limes-core--from-readings/match4728 (_a_515 a_516)
  (cond
    ((null a_516) (list 'not-understood))
    ((consp a_516) (let* ((s_519 (car a_516))) (list 'arrived s_519)))
    (t (error "bottega: from-readings/match4728 has no case for these arguments"))))

(defun scalpello-limes-core--concat (a b) (concat a b))

(defun scalpello-limes-core--toggle (a_522 a_523)
  (cond
    ((null a_523) (let* ((s_524 a_522)) (list s_524)))
    ((consp a_523)
      (let* ((s_525 a_522) (s_526 (car a_523)))
        (if (scalpello-limes-core--same? s_526 s_525) nil (list s_525))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-limes-core--show (n) (number-to-string n))

(defun scalpello-limes-core--string-length (s) (length s))

(defun scalpello-limes-core--∸ (a_529 a_530) (max 0 (- a_529 a_530)))

(defun scalpello-limes-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-limes-core--length (a_534)
  (cond
    ((null a_534) 0)
    ((consp a_534)
      (let* ((s_538 (cdr a_534)))
        (scalpello-limes-core--+ 1 (scalpello-limes-core--length s_538))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-limes-core--toned (a_539 a_540)
  (let* ((s_541 a_539) (s_542 a_540)) (list 'span s_541 s_542)))

(defun scalpello-limes-core--plain (a_543)
  (let* ((s_544 a_543)) (list 'span (list 'neutral) s_544)))

(defun scalpello-limes-core--signal-cells/match4997 (a_545 _a_546 _a_547 a_548 a_549)
  (cond
    ((null a_548) (cons (scalpello-limes-core--toned (list 'muted) "not measured") nil))
    ((and (consp a_548) (null a_549))
      (let* ((s_554 a_545) (s_557 (car a_548)))
        (cons (scalpello-limes-core--plain (scalpello-limes-core-value-text s_554 s_557)) nil)))
    ((and (consp a_548) (consp a_549))
      (let* ((s_558 a_545) (s_561 (car a_548)) (s_562 (car a_549)))
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-value-text s_558 s_561))
          (cons
            (scalpello-limes-core--plain
              (scalpello-limes-core--concat
                "limit "
                (scalpello-limes-core-value-text s_558 s_562)))
            (cons (scalpello-limes-core-against s_562 s_561) nil)))))
    (t (error "bottega: signal-cells/match4997 has no case for these arguments"))))

(defun scalpello-limes-core--same? (a_563 a_564)
  (let* ((s_565 a_563) (s_566 a_564))
    (scalpello-limes-core--not (scalpello-limes-core--distinct? s_565 s_566))))

(defun scalpello-limes-core--Pledge.name (a_567)
  (cond
    ((and (consp a_567) (eq (car a_567) 'pledge)) (let* ((s_568 (nth 1 a_567))) s_568))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-limes-core--Pledge.requires (a_570)
  (cond
    ((and (consp a_570) (eq (car a_570) 'pledge)) (let* ((s_572 (nth 2 a_570))) s_572))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-limes-core--filter (a_573 a_574)
  (cond
    ((null a_574) nil)
    ((consp a_574)
      (let* ((s_578 a_573) (s_579 (car a_574)) (s_580 (cdr a_574)))
        (if (funcall s_578 s_579)
          (cons s_579 (scalpello-limes-core--filter s_578 s_580))
          (scalpello-limes-core--filter s_578 s_580))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-limes-core--+ (a_581 a_582) (+ a_581 a_582))

(defun scalpello-limes-core--headline/match5712 (a_583 a_584 a_585)
  (cond
    ((and (null a_584) (null a_585))
      (scalpello-limes-core--toned (list 'muted) "Limes: reading..."))
    ((and (null a_584) (consp a_585))
      (let* ((s_588 (car a_585)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat "The limes cannot be read: " s_588))))
    ((and (consp a_584) (null a_585))
      (let* ((s_589 a_583) (s_590 (car a_584)))
        (scalpello-limes-core--toned
          (scalpello-limes-core-worst-tone
            (scalpello-limes-core-Model.objective s_589)
            (scalpello-limes-core-standings-of s_589 s_590)
            s_590)
          (scalpello-limes-core-headline-of
            (scalpello-limes-core-Model.objective s_589)
            (scalpello-limes-core-standings-of s_589 s_590)
            s_590))))
    ((and (consp a_584) (consp a_585))
      (let* ((s_591 a_583) (s_592 (car a_584)) (s_593 (car a_585)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            (scalpello-limes-core-headline-of
              (scalpello-limes-core-Model.objective s_591)
              (scalpello-limes-core-standings-of s_591 s_592)
              s_592)
            (scalpello-limes-core--concat " (stale: " (scalpello-limes-core--concat s_593 ")"))))))
    (t (error "bottega: headline/match5712 has no case for these arguments"))))

(defun scalpello-limes-core--lay-out (a_594)
  (let* ((s_596 a_594))
    (list
      'page
      (scalpello-limes-core--lay-blocks (scalpello-limes-core--Layout.blocks s_596))
      (scalpello-limes-core--Layout.anywhere s_596))))

(defun scalpello-limes-core--present (a_597)
  (cond
    ((null a_597) nil)
    ((consp a_597) (let* ((s_600 (car a_597))) (list (list s_600))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core--together (a_601 a_602)
  (cond
    ((and (consp a_601) (consp a_602))
      (let* ((s_604 (car a_601)) (s_605 (car a_602))) (list (cons s_604 s_605))))
    (t nil)))

(defun scalpello-limes-core--distinct? (a b) (not (string= a b)))

(defun scalpello-limes-core--not (a_611)
  (cond (a_611 nil) ((not a_611) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-limes-core--Layout.blocks (a_612)
  (cond
    ((and (consp a_612) (eq (car a_612) 'layout)) (let* ((s_614 (nth 1 a_612))) s_614))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-limes-core--lay-blocks (a_616)
  (cond
    ((null a_616) nil)
    ((consp a_616)
      (let* ((s_619 (car a_616)) (s_620 (cdr a_616)))
        (scalpello-limes-core--++
          (scalpello-limes-core--lay-block s_619)
          (scalpello-limes-core--lay-blocks s_620))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-limes-core--Layout.anywhere (a_621)
  (cond
    ((and (consp a_621) (eq (car a_621) 'layout)) (let* ((s_624 (nth 2 a_621))) s_624))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-limes-core--lay-block (a_625)
  (cond
    ((and (consp a_625) (eq (car a_625) 'heading))
      (let* ((s_627 (nth 1 a_625)))
        (cons (list 'laid (list 'heading-line) nil (cons s_627 nil) nil) nil)))
    ((and (consp a_625) (eq (car a_625) 'note))
      (let* ((s_629 (nth 1 a_625)))
        (cons (list 'laid (list 'note-line) nil (cons s_629 nil) nil) nil)))
    ((and (consp a_625) (eq (car a_625) 'table))
      (let* ((s_631 (nth 1 a_625)) (s_632 (nth 2 a_625)) (s_633 (nth 3 a_625)))
        (scalpello-limes-core--++
          (scalpello-limes-core--header-if
            (scalpello-limes-core--none-left? s_631)
            (scalpello-limes-core--fill
              (scalpello-limes-core--widen
                (scalpello-limes-core--widths (scalpello-limes-core--items-of s_632))
                (scalpello-limes-core--lengths s_631))
              s_631))
          (scalpello-limes-core--lay-entries
            (scalpello-limes-core--widen
              (scalpello-limes-core--widths (scalpello-limes-core--items-of s_632))
              (scalpello-limes-core--lengths s_631))
            s_633
            s_632))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-limes-core--none-left? (a_634)
  (cond
    ((null a_634) t)
    ((consp a_634) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-limes-core--items-of (a_637)
  (cond
    ((null a_637) nil)
    ((consp a_637)
      (let* ((s_640 (car a_637)) (s_641 (cdr a_637)))
        (cons (scalpello-limes-core--Entry.item s_640) (scalpello-limes-core--items-of s_641))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-limes-core--widths (a_642)
  (cond
    ((null a_642) nil)
    ((consp a_642)
      (let* ((s_645 (car a_642)) (s_646 (cdr a_642)))
        (scalpello-limes-core--widen
          (scalpello-limes-core--widths s_646)
          (scalpello-limes-core--lengths (scalpello-limes-core--Item.cells s_645)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-limes-core--lengths (a_647)
  (cond
    ((null a_647) nil)
    ((consp a_647)
      (let* ((s_648 (car a_647)) (s_649 (cdr a_647)))
        (cons
          (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_648))
          (scalpello-limes-core--lengths s_649))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-limes-core--widen (a_650 a_651)
  (cond
    ((null a_650) (let* ((s_652 a_651)) s_652))
    ((and (consp a_650) (null a_651))
      (let* ((s_653 (car a_650)) (s_654 (cdr a_650))) (cons s_653 s_654)))
    ((and (consp a_650) (consp a_651))
      (let* ((s_655 (car a_650)) (s_656 (cdr a_650)) (s_657 (car a_651)) (s_658 (cdr a_651)))
        (cons
          (scalpello-limes-core--larger s_655 s_657)
          (scalpello-limes-core--widen s_656 s_658))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-limes-core--fill (a_659 a_660)
  (cond
    ((null a_660) nil)
    ((consp a_660)
      (let* ((s_662 a_659) (s_663 (car a_660)) (s_664 (cdr a_660)))
        (cons
          (scalpello-limes-core--filled
            (scalpello-limes-core--none-left? s_664)
            (scalpello-limes-core--first-width s_662)
            s_663)
          (scalpello-limes-core--fill (scalpello-limes-core--other-widths s_662) s_664))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-limes-core--header-if (a_665 a_666)
  (cond
    (a_665 nil)
    ((not a_665)
      (let* ((s_670 a_666)) (cons (list 'laid (list 'header-line) nil s_670 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-limes-core--lay-entries (a_671 a_672 a_673)
  (cond
    ((null a_673) nil)
    ((consp a_673)
      (let* ((s_678 a_671) (s_679 a_672) (s_680 (car a_673)) (s_681 (cdr a_673)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_680)))
            (scalpello-limes-core--fill
              s_678
              (scalpello-limes-core--Item.cells (scalpello-limes-core--Entry.item s_680)))
            (scalpello-limes-core--Item.actions (scalpello-limes-core--Entry.item s_680)))
          (scalpello-limes-core--++
            (scalpello-limes-core--details-if
              (scalpello-limes-core--open?
                (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_680))
                s_679)
              (scalpello-limes-core--Entry.details s_680))
            (scalpello-limes-core--lay-entries s_678 s_679 s_681)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-limes-core--Entry.item (a_682)
  (cond
    ((and (consp a_682) (eq (car a_682) 'entry)) (let* ((s_684 (nth 1 a_682))) s_684))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-limes-core--Item.cells (a_686)
  (cond
    ((and (consp a_686) (eq (car a_686) 'item)) (let* ((s_689 (nth 2 a_686))) s_689))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-limes-core--Span.text (a_691)
  (cond
    ((and (consp a_691) (eq (car a_691) 'span)) (let* ((s_693 (nth 2 a_691))) s_693))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-limes-core--larger (a_694 a_695)
  (let* ((s_696 a_694) (s_697 a_695)) (if (scalpello-limes-core--≤? s_696 s_697) s_697 s_696)))

(defun scalpello-limes-core--first-width (a_698)
  (cond
    ((null a_698) 0)
    ((consp a_698) (let* ((s_699 (car a_698))) s_699))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-limes-core--filled (a_701 a_702 a_703)
  (cond
    (a_701 (let* ((s_705 a_703)) s_705))
    ((not a_701)
      (let* ((s_706 a_702) (s_707 a_703))
        (list
          'span
          (scalpello-limes-core--Span.tone s_707)
          (scalpello-limes-core--concat
            (scalpello-limes-core--Span.text s_707)
            (scalpello-limes-core--spaces
              (scalpello-limes-core--+
                (scalpello-limes-core--gap)
                (scalpello-limes-core--∸
                  s_706
                  (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_707)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-limes-core--other-widths (a_708)
  (cond
    ((null a_708) nil)
    ((consp a_708) (let* ((s_710 (cdr a_708))) s_710))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-limes-core--Item.id (a_711)
  (cond
    ((and (consp a_711) (eq (car a_711) 'item)) (let* ((s_713 (nth 1 a_711))) s_713))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-limes-core--Item.actions (a_716)
  (cond
    ((and (consp a_716) (eq (car a_716) 'item)) (let* ((s_720 (nth 3 a_716))) s_720))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-limes-core--open? (a_721 a_722)
  (cond
    ((null a_722) nil)
    ((consp a_722)
      (let* ((s_724 a_721) (s_725 (car a_722))) (scalpello-limes-core--same? s_725 s_724)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-limes-core--Entry.details (a_726)
  (cond
    ((and (consp a_726) (eq (car a_726) 'entry)) (let* ((s_729 (nth 2 a_726))) s_729))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-limes-core--details-if (a_730 a_731)
  (cond
    (a_730
      (let* ((s_733 a_731))
        (scalpello-limes-core--lay-details (scalpello-limes-core--widths s_733) s_733)))
    ((not a_730) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-limes-core--Span.tone (a_736)
  (cond
    ((and (consp a_736) (eq (car a_736) 'span)) (let* ((s_737 (nth 1 a_736))) s_737))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-limes-core--gap () 2)

(defun scalpello-limes-core--spaces (a_739)
  (cond
    ((eql a_739 0) "")
    ((> a_739 0)
      (let* ((s_740 (1- a_739)))
        (scalpello-limes-core--concat " " (scalpello-limes-core--spaces s_740))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-limes-core--lay-details (a_741 a_742)
  (cond
    ((null a_742) nil)
    ((consp a_742)
      (let* ((s_746 a_741) (s_747 (car a_742)) (s_748 (cdr a_742)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-limes-core--Item.id s_747))
            (cons
              (scalpello-limes-core--indent)
              (scalpello-limes-core--fill s_746 (scalpello-limes-core--Item.cells s_747)))
            (scalpello-limes-core--Item.actions s_747))
          (scalpello-limes-core--lay-details s_746 s_748))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-limes-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
