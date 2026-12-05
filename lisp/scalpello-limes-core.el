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
;;   not-reachable : (≡ (session watch no-prometheus nil) "The limes cannot be read: Prometheus does not answer at http://prometheus: connection refused\n» the limes cannot be read: Prometheus does not answer at http://prometheus: connection refused")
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
    (scalpello-limes-core--from-readings/match7737
      s_97
      (scalpello-limes-core--all-of
        (lambda (a_98) (scalpello-limes-core-reading-from a_98))
        s_97))))

(defun scalpello-limes-core-heard (_a_99 _a_100) (list 'reload))

(defun scalpello-limes-core-listening (_a_103)
  (cons (scalpello-limes-core--on-revert "reload") nil))

(defun scalpello-limes-core-joined-by (a_105 a_106)
  (cond
    ((null a_106) "")
    ((and (consp a_106) (null (cdr a_106))) (let* ((s_109 (car a_106))) s_109))
    ((consp a_106)
      (let* ((s_110 a_105) (s_111 (car a_106)) (s_112 (cdr a_106)))
        (scalpello-limes-core--concat
          s_111
          (scalpello-limes-core--concat s_110 (scalpello-limes-core-joined-by s_110 s_112)))))
    (t (error "bottega: joined-by has no case for these arguments"))))

(defun scalpello-limes-core-maybe-cons (a_113 a_114)
  (cond
    ((null a_113) (let* ((s_115 a_114)) s_115))
    ((consp a_113) (let* ((s_116 (car a_113)) (s_117 a_114)) (cons s_116 s_117)))
    (t (error "bottega: maybe-cons has no case for these arguments"))))

(defun scalpello-limes-core-present (a_118)
  (cond
    ((null a_118) nil)
    ((consp a_118)
      (let* ((s_119 (car a_118)) (s_120 (cdr a_118)))
        (scalpello-limes-core-maybe-cons s_119 (scalpello-limes-core-present s_120))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core-second-text (a_121)
  (cond
    ((and (consp a_121) (consp (car a_121)) (consp (cdr (car a_121))) (consp (car (cdr (car a_121)))) (eq (car (car (cdr (car a_121)))) 'text))
      (let* ((s_123 (nth 1 (car (cdr (car a_121)))))) (list s_123)))
    (t nil)))

(defun scalpello-limes-core-raw-with (a_126 a_127)
  (cond
    ((and (consp a_126) (consp (car a_126)) (eq (car (car a_126)) 'text) (consp a_127))
      (let* ((s_128 (nth 1 (car a_126))) (s_129 (car a_127))) (list (list 'raw s_128 s_129))))
    (t nil)))

(defun scalpello-limes-core-raw-from (a_132 a_133)
  (let* ((s_134 a_132) (s_135 a_133))
    (scalpello-limes-core-raw-with
      (scalpello-limes-core--path (cons "metric" (cons s_134 nil)) s_135)
      (scalpello-limes-core-second-text
        (scalpello-limes-core--raw-from/match8098
          s_134
          s_135
          (scalpello-limes-core--field "value" s_135))))))

(defun scalpello-limes-core-raw-cons (a_136 a_137)
  (cond
    ((null a_136) (let* ((s_138 a_137)) s_138))
    ((consp a_136) (let* ((s_139 (car a_136)) (s_140 a_137)) (cons s_139 s_140)))
    (t (error "bottega: raw-cons has no case for these arguments"))))

(defun scalpello-limes-core-raws (a_141 a_142)
  (cond
    ((null a_142) nil)
    ((consp a_142)
      (let* ((s_144 a_141) (s_145 (car a_142)) (s_146 (cdr a_142)))
        (scalpello-limes-core-raw-cons
          (scalpello-limes-core-raw-from s_144 s_145)
          (scalpello-limes-core-raws s_144 s_146))))
    (t (error "bottega: raws has no case for these arguments"))))

(defun scalpello-limes-core-named-by (a_147 a_148 a_149)
  (let* ((s_150 a_147) (s_151 a_148) (s_152 a_149))
    (if (scalpello-limes-core--same? (scalpello-limes-core-Probe.component s_150) "")
      (list 'ret (list (list 'sample (scalpello-limes-core-Raw.name s_151) s_152)))
      (scalpello-limes-core--as
        (lambda (g_153)
          (scalpello-limes-core--named-by/match8210 s_150 s_151 s_152 g_153 g_153))
        (scalpello-limes-core--matched
          (scalpello-limes-core-Probe.component s_150)
          (scalpello-limes-core-Raw.name s_151))))))

(defun scalpello-limes-core-sample-of (a_154 a_155)
  (let* ((s_156 a_154) (s_157 a_155))
    (scalpello-limes-core--sample-of/match8279
      s_156
      s_157
      (scalpello-limes-core--decimal-from (scalpello-limes-core-Raw.written s_157)))))

(defun scalpello-limes-core-error-of (a_158)
  (let* ((s_159 a_158))
    (scalpello-limes-core--error-of/match8312 s_159 (scalpello-limes-core--field "error" s_159))))

(defun scalpello-limes-core-result-of (a_160)
  (let* ((s_161 a_160))
    (scalpello-limes-core--result-of/match8347
      s_161
      (scalpello-limes-core--path (cons "data" (cons "result" nil)) s_161))))

(defun scalpello-limes-core-answered-vector (a_162 a_163)
  (let* ((s_164 a_162) (s_165 a_163))
    (if (scalpello-limes-core--same-datum? (scalpello-limes-core--answered-vector/match8392 s_164 s_165 (scalpello-limes-core--field "status" s_165)) (list 'text "success"))
      (scalpello-limes-core--answered-vector/match8410
        s_164
        s_165
        (scalpello-limes-core-result-of s_165))
      (list 'fail (scalpello-limes-core-error-of s_165)))))

(defun scalpello-limes-core-series (a_166 a_167 a_168 a_169)
  (let* ((s_170 a_166) (s_171 a_167) (s_172 a_168) (s_173 a_169))
    (if (scalpello-limes-core--same? s_173 "")
      (list 'ret nil)
      (list
        'bind
        (list
          'recover
          (scalpello-limes-core--fetched
            (scalpello-limes-core--concat (scalpello-limes-core-Edge.url s_170) "/api/v1/query")
            (cons
              (list
                'cell
                (list 'text "query")
                (list
                  'text
                  (scalpello-limes-core-joined-by
                    (scalpello-limes-core-Edge.window s_170)
                    (scalpello-limes-core--split s_173 "%w"))))
              (cons
                (list 'cell (list 'text "time") (list 'text (scalpello-limes-core--show s_171)))
                nil)))
          (lambda (why_174)
            (list
              'fail
              (scalpello-limes-core--concat
                "Prometheus does not answer at "
                (scalpello-limes-core--concat
                  (scalpello-limes-core-Edge.url s_170)
                  (scalpello-limes-core--concat ": " why_174))))))
        (lambda (body_175)
          (list
            'bind
            (scalpello-limes-core--json-in body_175)
            (lambda (a_176) (scalpello-limes-core-answered-vector s_172 a_176))))))))

(defun scalpello-limes-core-value-for (a_177 a_178)
  (cond
    ((null a_178) nil)
    ((consp a_178)
      (let* ((s_180 a_177) (s_181 (car a_178)) (s_182 (cdr a_178)))
        (if (scalpello-limes-core--same? s_180 (scalpello-limes-core-Sample.service s_181))
          (list (scalpello-limes-core-Sample.value s_181))
          (scalpello-limes-core-value-for s_180 s_182))))
    (t (error "bottega: value-for has no case for these arguments"))))

(defun scalpello-limes-core-member? (a_183 a_184)
  (cond
    ((null a_184) nil)
    ((consp a_184)
      (let* ((s_186 a_183) (s_187 (car a_184)) (s_188 (cdr a_184)))
        (if (scalpello-limes-core--same? s_186 s_187)
          t
          (scalpello-limes-core-member? s_186 s_188))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-limes-core-add-names (a_189 a_190)
  (cond
    ((null a_189) (let* ((s_191 a_190)) s_191))
    ((consp a_189)
      (let* ((s_192 (car a_189)) (s_193 (cdr a_189)) (s_194 a_190))
        (scalpello-limes-core-add-names
          s_193
          (if (scalpello-limes-core-member? (scalpello-limes-core-Sample.service s_192) s_194)
            s_194
            (scalpello-limes-core--++
              s_194
              (cons (scalpello-limes-core-Sample.service s_192) nil))))))
    (t (error "bottega: add-names has no case for these arguments"))))

(defun scalpello-limes-core-rate-of (a_195)
  (cond
    ((null a_195) nil)
    ((consp a_195)
      (let* ((s_196 (car a_195))) (list (scalpello-limes-core--times-up 60 s_196))))
    (t (error "bottega: rate-of has no case for these arguments"))))

(defun scalpello-limes-core-duration-of (a_197)
  (cond
    ((null a_197) nil)
    ((consp a_197)
      (let* ((s_198 (car a_197))) (list (scalpello-limes-core--times-round 1000 s_198))))
    (t (error "bottega: duration-of has no case for these arguments"))))

(defun scalpello-limes-core-errors-of (a_199 a_200 a_201)
  (cond
    ((null a_200) nil)
    ((consp a_200)
      (let* ((s_204 a_199) (s_205 (car a_200)) (s_206 a_201))
        (if (if s_204 (scalpello-limes-core--positive? s_205) nil)
          (list
            (scalpello-limes-core--ratio-round
              1000
              (scalpello-limes-core--errors-of/match8711 s_204 s_205 s_206 (list s_205) s_206)
              s_205))
          nil)))
    (t (error "bottega: errors-of has no case for these arguments"))))

(defun scalpello-limes-core-reading-for (a_207 a_208 a_209 a_210 a_211)
  (let* ((s_212 a_207) (s_213 a_208) (s_214 a_209) (s_215 a_210) (s_216 a_211))
    (list
      'reading
      s_216
      (scalpello-limes-core-rate-of (scalpello-limes-core-value-for s_216 s_213))
      (scalpello-limes-core-errors-of
        (scalpello-limes-core--not
          (scalpello-limes-core--same? (scalpello-limes-core-Probe.errors s_212) ""))
        (scalpello-limes-core-value-for s_216 s_213)
        (scalpello-limes-core-value-for s_216 s_214))
      (scalpello-limes-core-duration-of (scalpello-limes-core-value-for s_216 s_215)))))

(defun scalpello-limes-core-readings-of (a_217 a_218)
  (cond
    ((and (consp a_218) (consp (cdr a_218)) (consp (cdr (cdr a_218))) (null (cdr (cdr (cdr a_218)))))
      (let* ((s_219 a_217) (s_220 (car a_218)) (s_221 (car (cdr a_218))) (s_222 (car (cdr (cdr a_218)))))
        (scalpello-limes-core--map
          (lambda (a_223) (scalpello-limes-core-reading-for s_219 s_220 s_221 s_222 a_223))
          (scalpello-limes-core-add-names
            s_222
            (scalpello-limes-core-add-names s_221 (scalpello-limes-core-add-names s_220 nil))))))
    (t nil)))

(defun scalpello-limes-core-probe-readings (a_226 a_227 a_228)
  (let* ((s_229 a_226) (s_230 a_227) (s_231 a_228))
    (scalpello-limes-core--as
      (lambda (a_232) (scalpello-limes-core-readings-of s_231 a_232))
      (list
        'at-once
        (cons
          (scalpello-limes-core-series
            s_229
            s_230
            s_231
            (scalpello-limes-core-Probe.rate s_231))
          (cons
            (scalpello-limes-core-series
              s_229
              s_230
              s_231
              (scalpello-limes-core-Probe.errors s_231))
            (cons
              (scalpello-limes-core-series
                s_229
                s_230
                s_231
                (scalpello-limes-core-Probe.duration s_231))
              nil)))))))

(defun scalpello-limes-core-first-of-each (a_233 a_234)
  (cond
    ((null a_233) (let* ((s_235 a_234)) s_235))
    ((consp a_233)
      (let* ((s_236 (car a_233)) (s_237 (cdr a_233)) (s_238 a_234))
        (scalpello-limes-core-first-of-each
          s_237
          (if (scalpello-limes-core-member? (scalpello-limes-core-Reading.service s_236) (scalpello-limes-core--map (lambda (a_239) (scalpello-limes-core-Reading.service a_239)) s_238))
            s_238
            (scalpello-limes-core--++ s_238 (cons s_236 nil))))))
    (t (error "bottega: first-of-each has no case for these arguments"))))

(defun scalpello-limes-core-reading-named (a_240 a_241)
  (cond
    ((null a_241) nil)
    ((consp a_241)
      (let* ((s_243 a_240) (s_244 (car a_241)) (s_245 (cdr a_241)))
        (if (scalpello-limes-core--same? s_243 (scalpello-limes-core-Reading.service s_244))
          (list s_244)
          (scalpello-limes-core-reading-named s_243 s_245))))
    (t (error "bottega: reading-named has no case for these arguments"))))

(defun scalpello-limes-core-reading-cons (a_246 a_247)
  (cond
    ((null a_246) (let* ((s_248 a_247)) s_248))
    ((consp a_246) (let* ((s_249 (car a_246)) (s_250 a_247)) (cons s_249 s_250)))
    (t (error "bottega: reading-cons has no case for these arguments"))))

(defun scalpello-limes-core-in-order (a_251 a_252)
  (cond
    ((null a_251) nil)
    ((consp a_251)
      (let* ((s_254 (car a_251)) (s_255 (cdr a_251)) (s_256 a_252))
        (scalpello-limes-core-reading-cons
          (scalpello-limes-core-reading-named s_254 s_256)
          (scalpello-limes-core-in-order s_255 s_256))))
    (t (error "bottega: in-order has no case for these arguments"))))

(defun scalpello-limes-core-concat-lists (a_257)
  (cond
    ((null a_257) nil)
    ((consp a_257)
      (let* ((s_258 (car a_257)) (s_259 (cdr a_257)))
        (scalpello-limes-core--++ s_258 (scalpello-limes-core-concat-lists s_259))))
    (t (error "bottega: concat-lists has no case for these arguments"))))

(defun scalpello-limes-core-read-edge (a_260)
  (let* ((s_261 a_260))
    (list
      'bind
      (scalpello-limes-core--now-seconds)
      (lambda (t_262)
        (list
          'bind
          (list
            'at-once
            (scalpello-limes-core--map
              (lambda (a_263) (scalpello-limes-core-probe-readings s_261 t_262 a_263))
              (scalpello-limes-core-Edge.probes s_261)))
          (lambda (lists_264)
            (scalpello-limes-core--as
              (lambda (names_265)
                (scalpello-limes-core-in-order
                  names_265
                  (scalpello-limes-core-first-of-each
                    (scalpello-limes-core-concat-lists lists_264)
                    nil)))
              (scalpello-limes-core--sorted
                (scalpello-limes-core--map
                  (lambda (a_266) (scalpello-limes-core-Reading.service a_266))
                  (scalpello-limes-core-first-of-each
                    (scalpello-limes-core-concat-lists lists_264)
                    nil))))))))))

(defun scalpello-limes-core-read-again (a_267)
  (let* ((s_268 a_267))
    (scalpello-limes-core--asking
      (scalpello-limes-core-read-edge s_268)
      (lambda (a_269) (list 'arrived a_269))
      (lambda (a_270) (list 'unreachable a_270)))))

(defun scalpello-limes-core-update (a_271 a_272 a_273)
  (cond
    ((and (consp a_273) (eq (car a_273) 'arrived))
      (let* ((s_275 a_272) (s_276 (nth 1 a_273)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_275)
            (scalpello-limes-core-Model.pledges s_275)
            (list s_276)
            nil
            (scalpello-limes-core-Model.opened s_275))
          nil)))
    ((and (consp a_273) (eq (car a_273) 'unreachable))
      (let* ((s_278 a_272) (s_279 (nth 1 a_273)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_278)
            (scalpello-limes-core-Model.pledges s_278)
            (scalpello-limes-core-Model.readings s_278)
            (list s_279)
            (scalpello-limes-core-Model.opened s_278))
          (cons
            (list 'say (scalpello-limes-core--concat "the limes cannot be read: " s_279))
            nil))))
    ((and (consp a_273) (eq (car a_273) 'not-understood))
      (let* ((s_281 a_272))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_281)
            (scalpello-limes-core-Model.pledges s_281)
            (scalpello-limes-core-Model.readings s_281)
            (list "the answer does not have the shape of a list of readings")
            (scalpello-limes-core-Model.opened s_281))
          (cons (list 'say "did not understand the readings") nil))))
    ((and (consp a_273) (eq (car a_273) 'open))
      (let* ((s_283 a_272) (s_284 (nth 1 a_273)))
        (list
          'step
          (list
            'model
            (scalpello-limes-core-Model.objective s_283)
            (scalpello-limes-core-Model.pledges s_283)
            (scalpello-limes-core-Model.readings s_283)
            (scalpello-limes-core-Model.trouble s_283)
            (scalpello-limes-core--toggle s_284 (scalpello-limes-core-Model.opened s_283)))
          nil)))
    ((and (consp a_273) (eq (car a_273) 'reload))
      (let* ((s_285 a_271) (s_286 a_272))
        (list 'step s_286 (cons (scalpello-limes-core-read-again s_285) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-limes-core-signal-name (a_287)
  (cond
    ((and (consp a_287) (eq (car a_287) 'the-rate)) "rate")
    ((and (consp a_287) (eq (car a_287) 'the-errors)) "errors")
    ((and (consp a_287) (eq (car a_287) 'the-duration)) "p95")
    (t (error "bottega: signal-name has no case for these arguments"))))

(defun scalpello-limes-core-percent (a_288)
  (let* ((s_289 a_288))
    (if (scalpello-limes-core--<? s_289 10)
      (scalpello-limes-core--concat
        "0."
        (scalpello-limes-core--concat (scalpello-limes-core--show s_289) "%"))
      (scalpello-limes-core--concat
        (scalpello-limes-core--substring
          (scalpello-limes-core--show s_289)
          0
          (scalpello-limes-core--∸
            (scalpello-limes-core--string-length (scalpello-limes-core--show s_289))
            1))
        (scalpello-limes-core--concat
          "."
          (scalpello-limes-core--concat
            (scalpello-limes-core--substring
              (scalpello-limes-core--show s_289)
              (scalpello-limes-core--∸
                (scalpello-limes-core--string-length (scalpello-limes-core--show s_289))
                1)
              (scalpello-limes-core--string-length (scalpello-limes-core--show s_289)))
            "%"))))))

(defun scalpello-limes-core-value-text (a_290 a_291)
  (cond
    ((and (consp a_290) (eq (car a_290) 'the-rate))
      (let* ((s_292 a_291))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_292) "/min")))
    ((and (consp a_290) (eq (car a_290) 'the-errors))
      (let* ((s_293 a_291)) (scalpello-limes-core-percent s_293)))
    ((and (consp a_290) (eq (car a_290) 'the-duration))
      (let* ((s_294 a_291))
        (scalpello-limes-core--concat (scalpello-limes-core--show s_294) "ms")))
    (t (error "bottega: value-text has no case for these arguments"))))

(defun scalpello-limes-core-measured (a_295 a_296)
  (cond
    ((null a_296) nil)
    ((consp a_296)
      (let* ((s_298 a_295) (s_299 (car a_296)))
        (cons
          (scalpello-limes-core--concat
            (scalpello-limes-core-signal-name s_298)
            (scalpello-limes-core--concat " " (scalpello-limes-core-value-text s_298 s_299)))
          nil)))
    (t (error "bottega: measured has no case for these arguments"))))

(defun scalpello-limes-core-join-rest (a_300 a_301)
  (cond
    ((null a_301) "")
    ((consp a_301)
      (let* ((s_303 a_300) (s_304 (car a_301)) (s_305 (cdr a_301)))
        (scalpello-limes-core--concat
          s_303
          (scalpello-limes-core--concat s_304 (scalpello-limes-core-join-rest s_303 s_305)))))
    (t (error "bottega: join-rest has no case for these arguments"))))

(defun scalpello-limes-core-join-with (a_306 a_307)
  (cond
    ((null a_307) "")
    ((consp a_307)
      (let* ((s_309 a_306) (s_310 (car a_307)) (s_311 (cdr a_307)))
        (scalpello-limes-core--concat s_310 (scalpello-limes-core-join-rest s_309 s_311))))
    (t (error "bottega: join-with has no case for these arguments"))))

(defun scalpello-limes-core-finding-text (a_312)
  (let* ((s_313 a_312))
    (scalpello-limes-core--concat
      (scalpello-limes-core-signal-name (scalpello-limes-core-Finding.signal s_313))
      (scalpello-limes-core--concat
        " "
        (scalpello-limes-core--concat
          (scalpello-limes-core-value-text
            (scalpello-limes-core-Finding.signal s_313)
            (scalpello-limes-core-Finding.value s_313))
          (scalpello-limes-core--concat
            ", limit "
            (scalpello-limes-core-value-text
              (scalpello-limes-core-Finding.signal s_313)
              (scalpello-limes-core-Finding.limit s_313))))))))

(defun scalpello-limes-core-and-more (a_314)
  (cond
    ((null a_314) "")
    ((consp a_314)
      (let* ((s_315 (car a_314)) (s_316 (cdr a_314)))
        (scalpello-limes-core--concat
          ", and "
          (scalpello-limes-core--concat
            (scalpello-limes-core--show (scalpello-limes-core--length (cons s_315 s_316)))
            " more"))))
    (t (error "bottega: and-more has no case for these arguments"))))

(defun scalpello-limes-core-all-measures (a_317)
  (let* ((s_318 a_317))
    (scalpello-limes-core-join-with
      ", "
      (scalpello-limes-core--++
        (scalpello-limes-core-measured
          (list 'the-errors)
          (scalpello-limes-core-Reading.errors s_318))
        (scalpello-limes-core--++
          (scalpello-limes-core-measured
            (list 'the-duration)
            (scalpello-limes-core-Reading.duration s_318))
          (scalpello-limes-core-measured
            (list 'the-rate)
            (scalpello-limes-core-Reading.rate s_318)))))))

(defun scalpello-limes-core-condition-word (a_319)
  (cond
    ((and (consp a_319) (eq (car a_319) 'suffering)) "suffering")
    ((and (consp a_319) (eq (car a_319) 'silent)) "silent")
    ((and (consp a_319) (eq (car a_319) 'blind)) "blind")
    ((and (consp a_319) (eq (car a_319) 'strained)) "strained")
    ((and (consp a_319) (eq (car a_319) 'fine)) "fine")
    (t (error "bottega: condition-word has no case for these arguments"))))

(defun scalpello-limes-core-reason (a_324 a_325)
  (cond
    ((and (consp a_324) (eq (car a_324) 'suffering))
      (let* ((s_326 (nth 1 a_324)) (s_327 (nth 2 a_324)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-finding-text s_326)
          (scalpello-limes-core-and-more s_327))))
    ((and (consp a_324) (eq (car a_324) 'silent)) "no request reaches it")
    ((and (consp a_324) (eq (car a_324) 'blind)) "no probe measures its errors or its duration")
    ((and (consp a_324) (eq (car a_324) 'strained))
      (let* ((s_333 a_325))
        (scalpello-limes-core--concat
          "near the limit: "
          (scalpello-limes-core-all-measures s_333))))
    ((and (consp a_324) (eq (car a_324) 'fine))
      (let* ((s_334 a_325)) (scalpello-limes-core-all-measures s_334)))
    (t (error "bottega: reason has no case for these arguments"))))

(defun scalpello-limes-core-tone-of (a_335)
  (cond
    ((and (consp a_335) (eq (car a_335) 'suffering)) (list 'bad))
    ((and (consp a_335) (eq (car a_335) 'silent)) (list 'caution))
    ((and (consp a_335) (eq (car a_335) 'blind)) (list 'muted))
    ((and (consp a_335) (eq (car a_335) 'strained)) (list 'caution))
    ((and (consp a_335) (eq (car a_335) 'fine)) (list 'good))
    (t (error "bottega: tone-of has no case for these arguments"))))

(defun scalpello-limes-core-against (a_340 a_341)
  (let* ((s_342 a_340) (s_343 a_341))
    (if (scalpello-limes-core--<? s_342 s_343)
      (scalpello-limes-core--toned (list 'bad) "beyond")
      (if (scalpello-limes-core-near? s_342 s_343)
        (scalpello-limes-core--toned (list 'caution) "near")
        (scalpello-limes-core--toned (list 'good) "within")))))

(defun scalpello-limes-core-signal-cells (a_344 a_345 a_346)
  (let* ((s_347 a_344) (s_348 a_345) (s_349 a_346))
    (cons
      (scalpello-limes-core--plain (scalpello-limes-core-signal-name s_347))
      (scalpello-limes-core--signal-cells/match9449 s_347 s_348 s_349 s_349 s_348))))

(defun scalpello-limes-core-signal-items (a_350 a_351)
  (let* ((s_352 a_350) (s_353 a_351))
    (cons
      (list
        'item
        (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_353) "/rate")
        (scalpello-limes-core-signal-cells
          (list 'the-rate)
          nil
          (scalpello-limes-core-Reading.rate s_353))
        nil)
      (cons
        (list
          'item
          (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_353) "/errors")
          (scalpello-limes-core-signal-cells
            (list 'the-errors)
            (list (scalpello-limes-core-Objective.max-errors s_352))
            (scalpello-limes-core-Reading.errors s_353))
          nil)
        (cons
          (list
            'item
            (scalpello-limes-core--concat (scalpello-limes-core-Reading.service s_353) "/p95")
            (scalpello-limes-core-signal-cells
              (list 'the-duration)
              (list (scalpello-limes-core-Objective.max-duration s_352))
              (scalpello-limes-core-Reading.duration s_353))
            nil)
          nil)))))

(defun scalpello-limes-core-reading-entry (a_354 a_355)
  (let* ((s_356 a_354) (s_357 a_355))
    (list
      'entry
      (list
        'item
        (scalpello-limes-core-Reading.service s_357)
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-Reading.service s_357))
          (cons
            (scalpello-limes-core--toned
              (scalpello-limes-core-tone-of (scalpello-limes-core-judge s_356 s_357))
              (scalpello-limes-core-condition-word (scalpello-limes-core-judge s_356 s_357)))
            (cons
              (scalpello-limes-core--plain
                (scalpello-limes-core-reason (scalpello-limes-core-judge s_356 s_357) s_357))
              nil)))
        (cons
          (list
            'action
            "RET"
            "signals"
            (list 'open (scalpello-limes-core-Reading.service s_357)))
          nil))
      (scalpello-limes-core-signal-items s_356 s_357))))

(defun scalpello-limes-core-find-reading (a_358 a_359)
  (cond
    ((null a_359) nil)
    ((consp a_359)
      (let* ((s_361 a_358) (s_362 (car a_359)) (s_363 (cdr a_359)))
        (if (scalpello-limes-core--same? s_361 (scalpello-limes-core-Reading.service s_362))
          (list s_362)
          (scalpello-limes-core-find-reading s_361 s_363))))
    (t (error "bottega: find-reading has no case for these arguments"))))

(defun scalpello-limes-core-sight-of (a_364 a_365)
  (cond
    ((and (consp a_365) (eq (car a_365) 'suffering))
      (let* ((s_366 a_364)) (list 'endangers (scalpello-limes-core--concat s_366 " suffering"))))
    ((and (consp a_365) (eq (car a_365) 'silent))
      (let* ((s_369 a_364)) (list 'endangers (scalpello-limes-core--concat s_369 " silent"))))
    ((and (consp a_365) (eq (car a_365) 'blind))
      (let* ((s_370 a_364)) (list 'hides (scalpello-limes-core--concat s_370 " is blind"))))
    (t (list 'vouches))))

(defun scalpello-limes-core-sight (a_373 a_374 a_375)
  (cond
    ((null a_375)
      (let* ((s_377 a_374))
        (list 'hides (scalpello-limes-core--concat s_377 " is not at the edge"))))
    ((consp a_375)
      (let* ((s_378 a_373) (s_379 a_374) (s_380 (car a_375)))
        (scalpello-limes-core-sight-of s_379 (scalpello-limes-core-judge s_378 s_380))))
    (t (error "bottega: sight has no case for these arguments"))))

(defun scalpello-limes-core-if-danger (a_381 a_382)
  (cond
    ((and (consp a_381) (eq (car a_381) 'endangers))
      (let* ((s_383 (nth 1 a_381)) (s_384 a_382)) (cons s_383 s_384)))
    (t (let* ((s_386 a_382)) s_386))))

(defun scalpello-limes-core-dangers (a_387 a_388 a_389)
  (cond
    ((null a_388) nil)
    ((consp a_388)
      (let* ((s_392 a_387) (s_393 (car a_388)) (s_394 (cdr a_388)) (s_395 a_389))
        (scalpello-limes-core-if-danger
          (scalpello-limes-core-sight
            s_392
            s_393
            (scalpello-limes-core-find-reading s_393 s_395))
          (scalpello-limes-core-dangers s_392 s_394 s_395))))
    (t (error "bottega: dangers has no case for these arguments"))))

(defun scalpello-limes-core-if-hidden (a_396 a_397)
  (cond
    ((and (consp a_396) (eq (car a_396) 'hides))
      (let* ((s_398 (nth 1 a_396)) (s_399 a_397)) (cons s_398 s_399)))
    (t (let* ((s_401 a_397)) s_401))))

(defun scalpello-limes-core-blind-spots (a_402 a_403 a_404)
  (cond
    ((null a_403) nil)
    ((consp a_403)
      (let* ((s_407 a_402) (s_408 (car a_403)) (s_409 (cdr a_403)) (s_410 a_404))
        (scalpello-limes-core-if-hidden
          (scalpello-limes-core-sight
            s_407
            s_408
            (scalpello-limes-core-find-reading s_408 s_410))
          (scalpello-limes-core-blind-spots s_407 s_409 s_410))))
    (t (error "bottega: blind-spots has no case for these arguments"))))

(defun scalpello-limes-core-standing-from (a_411 a_412 a_413)
  (cond
    ((consp a_412)
      (let* ((s_414 a_411) (s_415 (car a_412)) (s_416 (cdr a_412)))
        (list 'at-risk s_414 s_415 s_416)))
    ((and (null a_412) (consp a_413))
      (let* ((s_418 a_411) (s_419 (car a_413)) (s_420 (cdr a_413)))
        (list 'unvouched s_418 s_419 s_420)))
    ((and (null a_412) (null a_413)) (let* ((s_421 a_411)) (list 'kept s_421)))
    (t (error "bottega: standing-from has no case for these arguments"))))

(defun scalpello-limes-core-standing (a_422 a_423 a_424)
  (let* ((s_425 a_422) (s_426 a_423) (s_427 a_424))
    (scalpello-limes-core-standing-from
      (scalpello-limes-core--Pledge.name s_427)
      (scalpello-limes-core-dangers s_425 (scalpello-limes-core--Pledge.requires s_427) s_426)
      (scalpello-limes-core-blind-spots
        s_425
        (scalpello-limes-core--Pledge.requires s_427)
        s_426))))

(defun scalpello-limes-core-standing-note (a_428)
  (cond
    ((and (consp a_428) (eq (car a_428) 'at-risk))
      (let* ((s_429 (nth 1 a_428)) (s_430 (nth 2 a_428)) (s_431 (nth 3 a_428)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_429
              (scalpello-limes-core--concat
                "» is at risk: "
                (scalpello-limes-core-join-with ", " (cons s_430 s_431))))))))
    ((and (consp a_428) (eq (car a_428) 'unvouched))
      (let* ((s_432 (nth 1 a_428)) (s_433 (nth 2 a_428)) (s_434 (nth 3 a_428)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            "«"
            (scalpello-limes-core--concat
              s_432
              (scalpello-limes-core--concat
                "» cannot be vouched for: "
                (scalpello-limes-core-join-with ", " (cons s_433 s_434))))))))
    ((and (consp a_428) (eq (car a_428) 'kept))
      (let* ((s_435 (nth 1 a_428)))
        (scalpello-limes-core--toned
          (list 'good)
          (scalpello-limes-core--concat "«" (scalpello-limes-core--concat s_435 "» holds")))))
    (t (error "bottega: standing-note has no case for these arguments"))))

(defun scalpello-limes-core-standing-rank (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'at-risk)) 0)
    ((and (consp a_436) (eq (car a_436) 'unvouched)) 1)
    ((and (consp a_436) (eq (car a_436) 'kept)) 2)
    (t (error "bottega: standing-rank has no case for these arguments"))))

(defun scalpello-limes-core-standings (a_444 a_445 a_446)
  (cond
    ((null a_446) nil)
    ((consp a_446)
      (let* ((s_449 a_444) (s_450 a_445) (s_451 (car a_446)) (s_452 (cdr a_446)))
        (cons
          (scalpello-limes-core-standing s_449 s_450 s_451)
          (scalpello-limes-core-standings s_449 s_450 s_452))))
    (t (error "bottega: standings has no case for these arguments"))))

(defun scalpello-limes-core-standing-ranked? (a_453 a_454)
  (let* ((s_455 a_453) (s_456 a_454))
    (scalpello-limes-core--nat=? (scalpello-limes-core-standing-rank s_456) s_455)))

(defun scalpello-limes-core-count-standing (a_457 a_458)
  (let* ((s_459 a_457) (s_460 a_458))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_461) (scalpello-limes-core-standing-ranked? s_459 a_461))
        s_460))))

(defun scalpello-limes-core-ranked? (a_462 a_463 a_464)
  (let* ((s_465 a_462) (s_466 a_463) (s_467 a_464))
    (scalpello-limes-core--nat=? (scalpello-limes-core-rank s_465 s_467) s_466)))

(defun scalpello-limes-core-count (a_468 a_469 a_470)
  (let* ((s_471 a_468) (s_472 a_469) (s_473 a_470))
    (scalpello-limes-core--length
      (scalpello-limes-core--filter
        (lambda (a_474) (scalpello-limes-core-ranked? s_471 s_472 a_474))
        s_473))))

(defun scalpello-limes-core-part (a_475 a_476)
  (let* ((s_477 a_475) (s_478 a_476))
    (if (scalpello-limes-core--nat=? s_477 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_477)
          (scalpello-limes-core--concat " " s_478))
        nil))))

(defun scalpello-limes-core-summary (a_479 a_480)
  (cond
    ((null a_480)
      (let* ((s_481 a_479))
        (if (scalpello-limes-core--nat=? s_481 0)
          "The limes is empty: no service was read"
          (scalpello-limes-core--concat
            "All is well: "
            (scalpello-limes-core--concat
              (scalpello-limes-core--show s_481)
              " services within their objectives")))))
    ((consp a_480)
      (let* ((s_482 a_479) (s_483 (car a_480)) (s_484 (cdr a_480)))
        (scalpello-limes-core--concat
          (scalpello-limes-core-join-with ", " (cons s_483 s_484))
          (scalpello-limes-core--concat
            ", of "
            (scalpello-limes-core--concat (scalpello-limes-core--show s_482) " services")))))
    (t (error "bottega: summary has no case for these arguments"))))

(defun scalpello-limes-core-pledge-part (a_485 a_486)
  (let* ((s_487 a_485) (s_488 a_486))
    (if (scalpello-limes-core--nat=? s_487 0)
      nil
      (cons
        (scalpello-limes-core--concat
          (scalpello-limes-core--show s_487)
          (scalpello-limes-core--concat
            (if (scalpello-limes-core--nat=? s_487 1) " pledge " " pledges ")
            s_488))
        nil))))

(defun scalpello-limes-core-headline-of (a_489 a_490 a_491)
  (let* ((s_492 a_489) (s_493 a_490) (s_494 a_491))
    (scalpello-limes-core-summary
      (scalpello-limes-core--length s_494)
      (scalpello-limes-core--++
        (scalpello-limes-core-pledge-part
          (scalpello-limes-core-count-standing 0 s_493)
          "at risk")
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-part
            (scalpello-limes-core-count-standing 1 s_493)
            "unvouched")
          (scalpello-limes-core--++
            (scalpello-limes-core-part (scalpello-limes-core-count s_492 0 s_494) "suffering")
            (scalpello-limes-core--++
              (scalpello-limes-core-part (scalpello-limes-core-count s_492 1 s_494) "silent")
              (scalpello-limes-core--++
                (scalpello-limes-core-part (scalpello-limes-core-count s_492 2 s_494) "blind")
                (scalpello-limes-core-part
                  (scalpello-limes-core-count s_492 3 s_494)
                  "strained")))))))))

(defun scalpello-limes-core-worst-tone (a_495 a_496 a_497)
  (let* ((s_498 a_495) (s_499 a_496) (s_500 a_497))
    (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count s_498 0 s_500) (scalpello-limes-core-count-standing 0 s_499)) 0)
      (if (scalpello-limes-core--nat=? (scalpello-limes-core--+ (scalpello-limes-core-count-standing 1 s_499) (scalpello-limes-core--+ (scalpello-limes-core-count s_498 1 s_500) (scalpello-limes-core--+ (scalpello-limes-core-count s_498 2 s_500) (scalpello-limes-core-count s_498 3 s_500)))) 0)
        (list 'good)
        (list 'caution))
      (list 'bad))))

(defun scalpello-limes-core-standings-of (a_501 a_502)
  (let* ((s_503 a_501) (s_504 a_502))
    (scalpello-limes-core-standings
      (scalpello-limes-core-Model.objective s_503)
      s_504
      (scalpello-limes-core-Model.pledges s_503))))

(defun scalpello-limes-core-headline (a_505)
  (let* ((s_506 a_505))
    (scalpello-limes-core--headline/match10164
      s_506
      (scalpello-limes-core-Model.readings s_506)
      (scalpello-limes-core-Model.trouble s_506))))

(defun scalpello-limes-core-readings-or-none (a_507)
  (cond
    ((null a_507) nil)
    ((consp a_507) (let* ((s_508 (car a_507))) s_508))
    (t (error "bottega: readings-or-none has no case for these arguments"))))

(defun scalpello-limes-core-entries-of (a_509 a_510)
  (cond
    ((null a_510) nil)
    ((consp a_510)
      (let* ((s_512 a_509) (s_513 (car a_510)) (s_514 (cdr a_510)))
        (cons
          (scalpello-limes-core-reading-entry s_512 s_513)
          (scalpello-limes-core-entries-of s_512 s_514))))
    (t (error "bottega: entries-of has no case for these arguments"))))

(defun scalpello-limes-core-urgent-first (a_515)
  (let* ((s_516 a_515))
    (scalpello-limes-core--++
      (scalpello-limes-core--filter
        (let ((p_517 0)) (lambda (a_518) (scalpello-limes-core-standing-ranked? p_517 a_518)))
        s_516)
      (scalpello-limes-core--++
        (scalpello-limes-core--filter
          (let ((p_519 1)) (lambda (a_520) (scalpello-limes-core-standing-ranked? p_519 a_520)))
          s_516)
        (scalpello-limes-core--filter
          (let ((p_521 2)) (lambda (a_522) (scalpello-limes-core-standing-ranked? p_521 a_522)))
          s_516)))))

(defun scalpello-limes-core-pledge-notes (a_523)
  (cond
    ((null a_523) nil)
    ((consp a_523)
      (let* ((s_524 (car a_523)) (s_525 (cdr a_523)))
        (cons
          (list 'note (scalpello-limes-core-standing-note s_524))
          (scalpello-limes-core-pledge-notes s_525))))
    (t (error "bottega: pledge-notes has no case for these arguments"))))

(defun scalpello-limes-core-view (a_526)
  (let* ((s_527 a_526))
    (list
      'layout
      (cons
        (list 'heading (scalpello-limes-core-headline s_527))
        (scalpello-limes-core--++
          (scalpello-limes-core-pledge-notes
            (scalpello-limes-core-urgent-first
              (scalpello-limes-core-standings-of
                s_527
                (scalpello-limes-core-readings-or-none
                  (scalpello-limes-core-Model.readings s_527)))))
          (cons
            (list
              'table
              nil
              (scalpello-limes-core-entries-of
                (scalpello-limes-core-Model.objective s_527)
                (scalpello-limes-core-worst-first
                  (scalpello-limes-core-Model.objective s_527)
                  (scalpello-limes-core-readings-or-none
                    (scalpello-limes-core-Model.readings s_527))))
              (scalpello-limes-core-Model.opened s_527))
            nil)))
      nil)))

(defun scalpello-limes-core-render (a_528)
  (let* ((s_529 a_528)) (scalpello-limes-core--lay-out (scalpello-limes-core-view s_529))))

(defun scalpello-limes-core-limes (a_530 a_531 a_532 a_533)
  (let* ((s_534 a_530) (s_535 a_531) (s_536 a_532) (s_537 a_533))
    (list
      'app
      (list
        'step
        (list 'model (list 'objective s_535 s_536) s_537 nil nil nil)
        (cons (scalpello-limes-core-read-again s_534) nil))
      (lambda (a_538) (lambda (a_539) (scalpello-limes-core-update s_534 a_538 a_539)))
      (lambda (a_540) (scalpello-limes-core-render a_540))
      (lambda (a_541) (lambda (a_542) (scalpello-limes-core-heard a_541 a_542)))
      (lambda (a_543) (scalpello-limes-core-listening a_543)))))

(defun scalpello-limes-core-fake-edge ()
  (list
    'edge
    "http://prometheus"
    "5m"
    (cons
      (list 'probe "traefik" "service" "rate" "errors" "duration" "")
      (cons (list 'probe "queue" "queue" "queue" "" "" "") nil))))

(defun scalpello-limes-core-member (a_544 a_545)
  (let* ((s_546 a_544) (s_547 a_545)) (list 'cell (list 'text s_546) s_547)))

(defun scalpello-limes-core-object (a_548)
  (let* ((s_549 a_548)) (list 'cell (list 'text "{") (scalpello-limes-core--items-datum s_549))))

(defun scalpello-limes-core-array (a_550)
  (let* ((s_551 a_550)) (list 'cell (list 'text "[") (scalpello-limes-core--items-datum s_551))))

(defun scalpello-limes-core-a-sample (a_552 a_553)
  (cond
    ((and (consp a_553) (consp (cdr a_553)) (null (cdr (cdr a_553))))
      (let* ((s_554 a_552) (s_555 (car a_553)) (s_556 (car (cdr a_553))))
        (scalpello-limes-core-object
          (cons
            (scalpello-limes-core-member
              "metric"
              (scalpello-limes-core-object
                (cons (scalpello-limes-core-member s_554 (list 'text s_555)) nil)))
            (cons
              (scalpello-limes-core-member
                "value"
                (scalpello-limes-core-array
                  (cons
                    (list 'cell (list 'text "#") (list 'text "1796472000.5"))
                    (cons (list 'text s_556) nil))))
              nil)))))
    (t (list 'none))))

(defun scalpello-limes-core-vector-of (a_559 a_560)
  (let* ((s_561 a_559) (s_562 a_560))
    (scalpello-limes-core-object
      (cons
        (scalpello-limes-core-member "status" (list 'text "success"))
        (cons
          (scalpello-limes-core-member
            "data"
            (scalpello-limes-core-object
              (cons
                (scalpello-limes-core-member "resultType" (list 'text "vector"))
                (cons
                  (scalpello-limes-core-member
                    "result"
                    (scalpello-limes-core-array
                      (scalpello-limes-core--map
                        (lambda (a_563) (scalpello-limes-core-a-sample s_561 a_563))
                        s_562)))
                  nil))))
          nil)))))

(defun scalpello-limes-core-asked-query (a_564)
  (cond
    ((and (consp a_564) (consp (car a_564)) (eq (car (car a_564)) 'cell) (consp (nth 1 (car a_564))) (eq (car (nth 1 (car a_564))) 'text) (consp (nth 2 (car a_564))) (eq (car (nth 2 (car a_564))) 'text))
      (let* ((s_566 (nth 1 (nth 2 (car a_564))))) s_566))
    (t "")))

(defun scalpello-limes-core-known-order ()
  (cons "api" (cons "checkout" (cons "queue" (cons "reports" (cons "search" nil))))))

(defun scalpello-limes-core-in-known-order (a_569 a_570)
  (cond
    ((null a_569) nil)
    ((consp a_569)
      (let* ((s_572 (car a_569)) (s_573 (cdr a_569)) (s_574 a_570))
        (if (scalpello-limes-core-member? s_572 s_574)
          (cons s_572 (scalpello-limes-core-in-known-order s_573 s_574))
          (scalpello-limes-core-in-known-order s_573 s_574))))
    (t (error "bottega: in-known-order has no case for these arguments"))))

(defun scalpello-limes-core-a-night (a_575 a_576)
  (cond
    ((and (consp a_576) (eq (car a_576) 'clock)) (list (list 'gives (list 'number 1796472000))))
    ((and (consp a_576) (eq (car a_576) 'get-url))
      (let* ((s_580 (nth 2 a_576)))
        (list (list 'gives (list 'text (scalpello-limes-core-asked-query s_580))))))
    ((and (consp a_576) (eq (car a_576) 'parse-json))
      (let* ((s_581 a_575) (s_582 (nth 1 a_576))) (list (list 'gives (funcall s_581 s_582)))))
    ((and (consp a_576) (eq (car a_576) 'sort-texts))
      (let* ((s_584 (nth 1 a_576)))
        (list
          (list
            'gives
            (scalpello-limes-core--items-datum
              (scalpello-limes-core--map
                (lambda (a_585) (list 'text a_585))
                (scalpello-limes-core-in-known-order (scalpello-limes-core-known-order) s_584)))))))
    (t nil)))

(defun scalpello-limes-core-quiet (a_588)
  (let* ((s_589 a_588))
    (if (scalpello-limes-core--same? s_589 "rate")
      (scalpello-limes-core-vector-of
        "service"
        (cons
          (cons "api" (cons "12" nil))
          (cons (cons "checkout" (cons "1.5" nil)) (cons (cons "search" (cons "5" nil)) nil))))
      (if (scalpello-limes-core--same? s_589 "errors")
        (scalpello-limes-core-vector-of
          "service"
          (cons
            (cons "api" (cons "0.012" nil))
            (cons (cons "checkout" (cons "0" nil)) (cons (cons "search" (cons "0.01" nil)) nil))))
        (if (scalpello-limes-core--same? s_589 "duration")
          (scalpello-limes-core-vector-of
            "service"
            (cons
              (cons "api" (cons "0.12" nil))
              (cons
                (cons "checkout" (cons "0.21" nil))
                (cons (cons "search" (cons "0.095" nil)) nil))))
          (scalpello-limes-core-vector-of "queue" nil))))))

(defun scalpello-limes-core-quiet-evening ()
  (let ((p_591 (lambda (a_590) (scalpello-limes-core-quiet a_590))))
    (lambda (a_592) (scalpello-limes-core-a-night p_591 a_592))))

(defun scalpello-limes-core-bad (a_593)
  (let* ((s_594 a_593))
    (if (scalpello-limes-core--same? s_594 "rate")
      (scalpello-limes-core-vector-of
        "service"
        (cons
          (cons "api" (cons "12" nil))
          (cons
            (cons "checkout" (cons "1.5" nil))
            (cons (cons "reports" (cons "0" nil)) (cons (cons "search" (cons "5" nil)) nil)))))
      (if (scalpello-limes-core--same? s_594 "errors")
        (scalpello-limes-core-vector-of
          "service"
          (cons
            (cons "api" (cons "0.012" nil))
            (cons
              (cons "checkout" (cons "0.108" nil))
              (cons (cons "search" (cons "0.01" nil)) nil))))
        (if (scalpello-limes-core--same? s_594 "duration")
          (scalpello-limes-core-vector-of
            "service"
            (cons
              (cons "api" (cons "0.12" nil))
              (cons
                (cons "checkout" (cons "0.84" nil))
                (cons
                  (cons "reports" (cons "NaN" nil))
                  (cons (cons "search" (cons "0.45" nil)) nil)))))
          (scalpello-limes-core-vector-of "queue" (cons (cons "queue" (cons "0.6666" nil)) nil)))))))

(defun scalpello-limes-core-bad-night ()
  (let ((p_596 (lambda (a_595) (scalpello-limes-core-bad a_595))))
    (lambda (a_597) (scalpello-limes-core-a-night p_596 a_597))))

(defun scalpello-limes-core-no-prometheus (a_598)
  (cond
    ((and (consp a_598) (eq (car a_598) 'get-url)) (list (list 'refuses "connection refused")))
    (t (let* ((s_601 a_598)) (funcall (scalpello-limes-core-bad-night) s_601)))))

(defun scalpello-limes-core-probe-of (a_602 a_603 a_604 a_605 a_606 a_607)
  (let* ((s_608 a_602) (s_609 a_603) (s_610 a_604) (s_611 a_605) (s_612 a_606) (s_613 a_607))
    (list 'probe s_608 s_609 s_610 s_611 s_612 s_613)))

(defun scalpello-limes-core-edge-of (a_614 a_615 a_616)
  (let* ((s_617 a_614) (s_618 a_615) (s_619 a_616)) (list 'edge s_617 s_618 s_619)))

(defun scalpello-limes-core-measure (a_620)
  (cond
    ((null a_620) (list 'none))
    ((consp a_620) (let* ((s_621 (car a_620))) (list 'number s_621)))
    (t (error "bottega: measure has no case for these arguments"))))

(defun scalpello-limes-core-reading-datum (a_622)
  (let* ((s_623 a_622))
    (scalpello-limes-core--items-datum
      (cons
        (list 'text (scalpello-limes-core-Reading.service s_623))
        (cons
          (scalpello-limes-core-measure (scalpello-limes-core-Reading.rate s_623))
          (cons
            (scalpello-limes-core-measure (scalpello-limes-core-Reading.errors s_623))
            (cons
              (scalpello-limes-core-measure (scalpello-limes-core-Reading.duration s_623))
              nil)))))))

(defun scalpello-limes-core-edge-data (a_624)
  (let* ((s_625 a_624))
    (scalpello-limes-core--as
      (lambda (rs_626)
        (scalpello-limes-core--items-datum
          (scalpello-limes-core--map
            (lambda (a_627) (scalpello-limes-core-reading-datum a_627))
            rs_626)))
      (scalpello-limes-core-read-edge s_625))))

(defun scalpello-limes-core-pledge-named (a_628 a_629)
  (let* ((s_630 a_628) (s_631 a_629)) (list 'pledge s_630 s_631)))

(defun scalpello-limes-core-watch ()
  (scalpello-limes-core-limes (scalpello-limes-core-fake-edge) 10 500 nil))

(defun scalpello-limes-core-guard ()
  (scalpello-limes-core-limes
    (scalpello-limes-core-fake-edge)
    10
    500
    (cons
      (list 'pledge "sell" (cons "api" (cons "checkout" nil)))
      (cons
        (list 'pledge "find" (cons "search" nil))
        (cons
          (list 'pledge "report" (cons "reports" (cons "queue" nil)))
          (cons (list 'pledge "archive" (cons "api" (cons "vault" nil))) nil))))))

(defun scalpello-limes-core-Edge.probes (a_632)
  (cond
    ((and (consp a_632) (eq (car a_632) 'edge)) (let* ((s_635 (nth 3 a_632))) s_635))
    (t (error "bottega: Edge.probes has no case for these arguments"))))

(defun scalpello-limes-core-Edge.url (a_636)
  (cond
    ((and (consp a_636) (eq (car a_636) 'edge)) (let* ((s_637 (nth 1 a_636))) s_637))
    (t (error "bottega: Edge.url has no case for these arguments"))))

(defun scalpello-limes-core-Edge.window (a_640)
  (cond
    ((and (consp a_640) (eq (car a_640) 'edge)) (let* ((s_642 (nth 2 a_640))) s_642))
    (t (error "bottega: Edge.window has no case for these arguments"))))

(defun scalpello-limes-core-Finding.limit (a_644)
  (cond
    ((and (consp a_644) (eq (car a_644) 'finding)) (let* ((s_647 (nth 3 a_644))) s_647))
    (t (error "bottega: Finding.limit has no case for these arguments"))))

(defun scalpello-limes-core-Finding.signal (a_649)
  (cond
    ((and (consp a_649) (eq (car a_649) 'finding)) (let* ((s_650 (nth 1 a_649))) s_650))
    (t (error "bottega: Finding.signal has no case for these arguments"))))

(defun scalpello-limes-core-Finding.value (a_654)
  (cond
    ((and (consp a_654) (eq (car a_654) 'finding)) (let* ((s_656 (nth 2 a_654))) s_656))
    (t (error "bottega: Finding.value has no case for these arguments"))))

(defun scalpello-limes-core-Model.objective (a_659)
  (cond
    ((and (consp a_659) (eq (car a_659) 'model)) (let* ((s_660 (nth 1 a_659))) s_660))
    (t (error "bottega: Model.objective has no case for these arguments"))))

(defun scalpello-limes-core-Model.opened (a_665)
  (cond
    ((and (consp a_665) (eq (car a_665) 'model)) (let* ((s_670 (nth 5 a_665))) s_670))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-limes-core-Model.pledges (a_671)
  (cond
    ((and (consp a_671) (eq (car a_671) 'model)) (let* ((s_673 (nth 2 a_671))) s_673))
    (t (error "bottega: Model.pledges has no case for these arguments"))))

(defun scalpello-limes-core-Model.readings (a_677)
  (cond
    ((and (consp a_677) (eq (car a_677) 'model)) (let* ((s_680 (nth 3 a_677))) s_680))
    (t (error "bottega: Model.readings has no case for these arguments"))))

(defun scalpello-limes-core-Model.trouble (a_683)
  (cond
    ((and (consp a_683) (eq (car a_683) 'model)) (let* ((s_687 (nth 4 a_683))) s_687))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-duration (a_689)
  (cond
    ((and (consp a_689) (eq (car a_689) 'objective)) (let* ((s_691 (nth 2 a_689))) s_691))
    (t (error "bottega: Objective.max-duration has no case for these arguments"))))

(defun scalpello-limes-core-Objective.max-errors (a_692)
  (cond
    ((and (consp a_692) (eq (car a_692) 'objective)) (let* ((s_693 (nth 1 a_692))) s_693))
    (t (error "bottega: Objective.max-errors has no case for these arguments"))))

(defun scalpello-limes-core-Probe.component (a_695)
  (cond
    ((and (consp a_695) (eq (car a_695) 'probe)) (let* ((s_701 (nth 6 a_695))) s_701))
    (t (error "bottega: Probe.component has no case for these arguments"))))

(defun scalpello-limes-core-Probe.duration (a_702)
  (cond
    ((and (consp a_702) (eq (car a_702) 'probe)) (let* ((s_707 (nth 5 a_702))) s_707))
    (t (error "bottega: Probe.duration has no case for these arguments"))))

(defun scalpello-limes-core-Probe.errors (a_709)
  (cond
    ((and (consp a_709) (eq (car a_709) 'probe)) (let* ((s_713 (nth 4 a_709))) s_713))
    (t (error "bottega: Probe.errors has no case for these arguments"))))

(defun scalpello-limes-core-Probe.label (a_716)
  (cond
    ((and (consp a_716) (eq (car a_716) 'probe)) (let* ((s_718 (nth 2 a_716))) s_718))
    (t (error "bottega: Probe.label has no case for these arguments"))))

(defun scalpello-limes-core-Probe.name (a_723)
  (cond
    ((and (consp a_723) (eq (car a_723) 'probe)) (let* ((s_724 (nth 1 a_723))) s_724))
    (t (error "bottega: Probe.name has no case for these arguments"))))

(defun scalpello-limes-core-Probe.rate (a_730)
  (cond
    ((and (consp a_730) (eq (car a_730) 'probe)) (let* ((s_733 (nth 3 a_730))) s_733))
    (t (error "bottega: Probe.rate has no case for these arguments"))))

(defun scalpello-limes-core-Raw.name (a_737)
  (cond
    ((and (consp a_737) (eq (car a_737) 'raw)) (let* ((s_738 (nth 1 a_737))) s_738))
    (t (error "bottega: Raw.name has no case for these arguments"))))

(defun scalpello-limes-core-Raw.written (a_740)
  (cond
    ((and (consp a_740) (eq (car a_740) 'raw)) (let* ((s_742 (nth 2 a_740))) s_742))
    (t (error "bottega: Raw.written has no case for these arguments"))))

(defun scalpello-limes-core-Reading.duration (a_743)
  (cond
    ((and (consp a_743) (eq (car a_743) 'reading)) (let* ((s_747 (nth 4 a_743))) s_747))
    (t (error "bottega: Reading.duration has no case for these arguments"))))

(defun scalpello-limes-core-Reading.errors (a_748)
  (cond
    ((and (consp a_748) (eq (car a_748) 'reading)) (let* ((s_751 (nth 3 a_748))) s_751))
    (t (error "bottega: Reading.errors has no case for these arguments"))))

(defun scalpello-limes-core-Reading.rate (a_753)
  (cond
    ((and (consp a_753) (eq (car a_753) 'reading)) (let* ((s_755 (nth 2 a_753))) s_755))
    (t (error "bottega: Reading.rate has no case for these arguments"))))

(defun scalpello-limes-core-Reading.service (a_758)
  (cond
    ((and (consp a_758) (eq (car a_758) 'reading)) (let* ((s_759 (nth 1 a_758))) s_759))
    (t (error "bottega: Reading.service has no case for these arguments"))))

(defun scalpello-limes-core-Sample.service (a_763)
  (cond
    ((and (consp a_763) (eq (car a_763) 'sample)) (let* ((s_764 (nth 1 a_763))) s_764))
    (t (error "bottega: Sample.service has no case for these arguments"))))

(defun scalpello-limes-core-Sample.value (a_766)
  (cond
    ((and (consp a_766) (eq (car a_766) 'sample)) (let* ((s_768 (nth 2 a_766))) s_768))
    (t (error "bottega: Sample.value has no case for these arguments"))))

(defun scalpello-limes-core-Signal.name (a_769)
  (cond
    ((and (consp a_769) (eq (car a_769) 'the-rate)) "the-rate")
    ((and (consp a_769) (eq (car a_769) 'the-errors)) "the-errors")
    ((and (consp a_769) (eq (car a_769) 'the-duration)) "the-duration")
    (t (error "bottega: Signal.name has no case for these arguments"))))

(defun scalpello-limes-core--<? (a_770 a_771) (< a_770 a_771))

(defun scalpello-limes-core--decide (a_772 a_773 a_774)
  (cond
    (a_772 (let* ((s_776 a_773)) (funcall s_776 (list 'tt))))
    ((not a_772) (let* ((s_780 a_774)) (funcall s_780 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-limes-core--* (a_781 a_782) (* a_781 a_782))

(defun scalpello-limes-core--≤? (a_783 a_784) (<= a_783 a_784))

(defun scalpello-limes-core--nat=? (a_785 a_786) (= a_785 a_786))

(defun scalpello-limes-core--++ (a_787 a_788)
  (cond
    ((null a_787) (let* ((s_790 a_788)) s_790))
    ((consp a_787)
      (let* ((s_792 (car a_787)) (s_793 (cdr a_787)) (s_794 a_788))
        (cons s_792 (scalpello-limes-core--++ s_793 s_794))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-limes-core--number-from (a_795)
  (cond
    ((and (consp a_795) (eq (car a_795) 'number)) (let* ((s_796 (nth 1 a_795))) (list s_796)))
    (t nil)))

(defun scalpello-limes-core--optional (a_798 a_799)
  (cond
    ((and (consp a_799) (eq (car a_799) 'none)) (list nil))
    (t
      (let* ((s_803 a_798) (s_804 a_799)) (scalpello-limes-core--present (funcall s_803 s_804))))))

(defun scalpello-limes-core--all-of (a_805 a_806)
  (cond
    ((and (consp a_806) (eq (car a_806) 'none)) (list nil))
    ((and (consp a_806) (eq (car a_806) 'cell))
      (let* ((s_810 a_805) (s_811 (nth 1 a_806)) (s_812 (nth 2 a_806)))
        (scalpello-limes-core--together
          (funcall s_810 s_811)
          (scalpello-limes-core--all-of s_810 s_812))))
    (t nil)))

(defun scalpello-limes-core--from-readings/match7737 (_a_816 a_817)
  (cond
    ((null a_817) (list 'not-understood))
    ((consp a_817) (let* ((s_820 (car a_817))) (list 'arrived s_820)))
    (t (error "bottega: from-readings/match7737 has no case for these arguments"))))

(defun scalpello-limes-core--on-revert (a_821)
  (let* ((s_822 a_821)) (list 'listen s_822 "emacs/revert" nil)))

(defun scalpello-limes-core--concat (a b) (concat a b))

(defun scalpello-limes-core--path (a_825 a_826)
  (let* ((s_827 a_825) (s_828 a_826)) (scalpello-limes-core--path-from s_827 (list s_828))))

(defun scalpello-limes-core--field (a_829 a_830)
  (cond
    ((and (consp a_830) (eq (car a_830) 'cell) (consp (nth 1 a_830)) (eq (car (nth 1 a_830)) 'text))
      (let* ((s_831 a_829) (s_832 (nth 1 (nth 1 a_830))) (s_833 (nth 2 a_830)))
        (if (scalpello-limes-core--same? s_832 "{")
          (scalpello-limes-core--member-of s_831 s_833)
          nil)))
    (t nil)))

(defun scalpello-limes-core--raw-from/match8098 (_a_836 _a_837 a_838)
  (cond
    ((null a_838) nil)
    ((consp a_838) (let* ((s_843 (car a_838))) (scalpello-limes-core--items s_843)))
    (t (error "bottega: raw-from/match8098 has no case for these arguments"))))

(defun scalpello-limes-core--same? (a_844 a_845)
  (let* ((s_846 a_844) (s_847 a_845))
    (scalpello-limes-core--not (scalpello-limes-core--distinct? s_846 s_847))))

(defun scalpello-limes-core--named-by/match8210 (_a_848 a_849 a_850 _a_851 a_852)
  (cond
    ((null a_852)
      (let* ((s_854 a_849) (s_855 a_850))
        (list (list 'sample (scalpello-limes-core-Raw.name s_854) s_855))))
    ((consp a_852) (let* ((s_859 a_850) (s_861 (car a_852))) (list (list 'sample s_861 s_859))))
    (t (error "bottega: named-by/match8210 has no case for these arguments"))))

(defun scalpello-limes-core--matched (a_862 a_863)
  (let* ((s_864 a_862) (s_865 a_863))
    (scalpello-limes-core--as
      (lambda (a_866) (scalpello-limes-core--text-of a_866))
      (list 'ask (list 'match-regexp s_864 s_865)))))

(defun scalpello-limes-core--as (a_867 a_868)
  (let* ((s_871 a_867) (s_872 a_868))
    (list 'bind s_872 (lambda (a_873) (list 'ret (funcall s_871 a_873))))))

(defun scalpello-limes-core--decimal-from (a_874)
  (let* ((s_875 a_874))
    (scalpello-limes-core--decimal-from/match4628 s_875 (scalpello-limes-core--split s_875 "e"))))

(defun scalpello-limes-core--sample-of/match8279 (a_876 a_877 a_878)
  (cond
    ((null a_878) (list 'ret nil))
    ((consp a_878)
      (let* ((s_881 a_876) (s_882 a_877) (s_883 (car a_878)))
        (scalpello-limes-core-named-by s_881 s_882 s_883)))
    (t (error "bottega: sample-of/match8279 has no case for these arguments"))))

(defun scalpello-limes-core--error-of/match8312 (_a_884 a_885)
  (cond
    ((and (consp a_885) (consp (car a_885)) (eq (car (car a_885)) 'text))
      (let* ((s_887 (nth 1 (car a_885)))) (scalpello-limes-core--concat "Prometheus: " s_887)))
    (t "Prometheus: the query failed")))

(defun scalpello-limes-core--result-of/match8347 (_a_890 a_891)
  (cond
    ((null a_891) nil)
    ((consp a_891) (let* ((s_894 (car a_891))) (scalpello-limes-core--items s_894)))
    (t (error "bottega: result-of/match8347 has no case for these arguments"))))

(defun scalpello-limes-core--answered-vector/match8392 (_a_895 _a_896 a_897)
  (cond
    ((null a_897) (list 'none))
    ((consp a_897) (let* ((s_902 (car a_897))) s_902))
    (t (error "bottega: answered-vector/match8392 has no case for these arguments"))))

(defun scalpello-limes-core--same-datum? (a_903 a_904)
  (cond
    ((and (consp a_903) (eq (car a_903) 'none) (consp a_904) (eq (car a_904) 'none)) t)
    ((and (consp a_903) (eq (car a_903) 'text) (consp a_904) (eq (car a_904) 'text))
      (let* ((s_905 (nth 1 a_903)) (s_906 (nth 1 a_904)))
        (scalpello-limes-core--same? s_905 s_906)))
    ((and (consp a_903) (eq (car a_903) 'number) (consp a_904) (eq (car a_904) 'number))
      (let* ((s_907 (nth 1 a_903)) (s_908 (nth 1 a_904)))
        (scalpello-limes-core--nat=? s_907 s_908)))
    ((and (consp a_903) (eq (car a_903) 'cell) (consp a_904) (eq (car a_904) 'cell))
      (let* ((s_909 (nth 1 a_903)) (s_910 (nth 2 a_903)) (s_911 (nth 1 a_904)) (s_912 (nth 2 a_904)))
        (if (scalpello-limes-core--same-datum? s_909 s_911)
          (scalpello-limes-core--same-datum? s_910 s_912)
          nil)))
    (t nil)))

(defun scalpello-limes-core--answered-vector/match8410 (a_915 _a_916 a_917)
  (cond
    ((null a_917) (list 'fail "Prometheus: an answer without a result"))
    ((consp a_917)
      (let* ((s_920 a_915) (s_922 (car a_917)))
        (scalpello-limes-core--as
          (lambda (a_923) (scalpello-limes-core-present a_923))
          (scalpello-limes-core--each
            (scalpello-limes-core--map
              (lambda (a_924) (scalpello-limes-core-sample-of s_920 a_924))
              (scalpello-limes-core-raws (scalpello-limes-core-Probe.label s_920) s_922))))))
    (t (error "bottega: answered-vector/match8410 has no case for these arguments"))))

(defun scalpello-limes-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-limes-core--show (n) (number-to-string n))

(defun scalpello-limes-core--fetched (a_928 a_929)
  (let* ((s_930 a_928) (s_931 a_929))
    (scalpello-limes-core--read-as
      (lambda (a_932) (scalpello-limes-core--text-of a_932))
      "a body"
      (list 'ask (list 'get-url s_930 s_931)))))

(defun scalpello-limes-core--json-in (a_933)
  (let* ((s_934 a_933)) (list 'ask (list 'parse-json s_934))))

(defun scalpello-limes-core--times-up (a_935 a_936)
  (let* ((s_937 a_935) (s_938 a_936))
    (scalpello-limes-core--div-ceiling
      (scalpello-limes-core--* (scalpello-limes-core--Decimal.digits s_938) s_937)
      (scalpello-limes-core--Decimal.unit s_938))))

(defun scalpello-limes-core--times-round (a_939 a_940)
  (let* ((s_941 a_939) (s_942 a_940))
    (scalpello-limes-core--div-round
      (scalpello-limes-core--* (scalpello-limes-core--Decimal.digits s_942) s_941)
      (scalpello-limes-core--Decimal.unit s_942))))

(defun scalpello-limes-core--positive? (a_943)
  (let* ((s_944 a_943))
    (scalpello-limes-core--not
      (scalpello-limes-core--nat=? (scalpello-limes-core--Decimal.digits s_944) 0))))

(defun scalpello-limes-core--errors-of/match8711 (_a_945 _a_946 _a_947 _a_948 a_949)
  (cond
    ((null a_949) (list 'decimal 0 0 1))
    ((consp a_949) (let* ((s_958 (car a_949))) s_958))
    (t (error "bottega: errors-of/match8711 has no case for these arguments"))))

(defun scalpello-limes-core--ratio-round (a_959 a_960 a_961)
  (let* ((s_962 a_959) (s_963 a_960) (s_964 a_961))
    (scalpello-limes-core--div-round
      (scalpello-limes-core--*
        (scalpello-limes-core--*
          (scalpello-limes-core--Decimal.digits s_963)
          (scalpello-limes-core--Decimal.unit s_964))
        s_962)
      (scalpello-limes-core--*
        (scalpello-limes-core--Decimal.digits s_964)
        (scalpello-limes-core--Decimal.unit s_963)))))

(defun scalpello-limes-core--not (a_965)
  (cond (a_965 nil) ((not a_965) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-limes-core--map (a_966 a_967)
  (cond
    ((null a_967) nil)
    ((consp a_967)
      (let* ((s_973 a_966) (s_974 (car a_967)) (s_975 (cdr a_967)))
        (cons (funcall s_973 s_974) (scalpello-limes-core--map s_973 s_975))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-limes-core--now-seconds ()
  (scalpello-limes-core--read-as
    (lambda (a_976) (scalpello-limes-core--number-of a_976))
    "a time"
    (list 'ask (list 'clock))))

(defun scalpello-limes-core--sorted (a_977)
  (let* ((s_978 a_977))
    (scalpello-limes-core--read-as
      (lambda (a_979) (scalpello-limes-core--texts-of a_979))
      "a list of texts"
      (list 'ask (list 'sort-texts s_978)))))

(defun scalpello-limes-core--asking (a_980 a_981 a_982)
  (let* ((s_985 a_980) (s_986 a_981) (s_987 a_982))
    (list
      'perform
      (list
        'recover
        (scalpello-limes-core--as s_986 s_985)
        (lambda (why_988) (list 'ret (funcall s_987 why_988)))))))

(defun scalpello-limes-core--toggle (a_989 a_990)
  (cond
    ((null a_990) (let* ((s_991 a_989)) (list s_991)))
    ((consp a_990)
      (let* ((s_992 a_989) (s_993 (car a_990)))
        (if (scalpello-limes-core--same? s_993 s_992) nil (list s_992))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-limes-core--string-length (s) (length s))

(defun scalpello-limes-core--∸ (a_995 a_996) (max 0 (- a_995 a_996)))

(defun scalpello-limes-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-limes-core--length (a_1000)
  (cond
    ((null a_1000) 0)
    ((consp a_1000)
      (let* ((s_1004 (cdr a_1000)))
        (scalpello-limes-core--+ 1 (scalpello-limes-core--length s_1004))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-limes-core--toned (a_1005 a_1006)
  (let* ((s_1007 a_1005) (s_1008 a_1006)) (list 'span s_1007 s_1008)))

(defun scalpello-limes-core--plain (a_1009)
  (let* ((s_1010 a_1009)) (list 'span (list 'neutral) s_1010)))

(defun scalpello-limes-core--signal-cells/match9449 (a_1011 _a_1012 _a_1013 a_1014 a_1015)
  (cond
    ((null a_1014) (cons (scalpello-limes-core--toned (list 'muted) "not measured") nil))
    ((and (consp a_1014) (null a_1015))
      (let* ((s_1020 a_1011) (s_1023 (car a_1014)))
        (cons (scalpello-limes-core--plain (scalpello-limes-core-value-text s_1020 s_1023)) nil)))
    ((and (consp a_1014) (consp a_1015))
      (let* ((s_1024 a_1011) (s_1027 (car a_1014)) (s_1028 (car a_1015)))
        (cons
          (scalpello-limes-core--plain (scalpello-limes-core-value-text s_1024 s_1027))
          (cons
            (scalpello-limes-core--plain
              (scalpello-limes-core--concat
                "limit "
                (scalpello-limes-core-value-text s_1024 s_1028)))
            (cons (scalpello-limes-core-against s_1028 s_1027) nil)))))
    (t (error "bottega: signal-cells/match9449 has no case for these arguments"))))

(defun scalpello-limes-core--Pledge.name (a_1029)
  (cond
    ((and (consp a_1029) (eq (car a_1029) 'pledge)) (let* ((s_1030 (nth 1 a_1029))) s_1030))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-limes-core--Pledge.requires (a_1032)
  (cond
    ((and (consp a_1032) (eq (car a_1032) 'pledge)) (let* ((s_1034 (nth 2 a_1032))) s_1034))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-limes-core--filter (a_1035 a_1036)
  (cond
    ((null a_1036) nil)
    ((consp a_1036)
      (let* ((s_1040 a_1035) (s_1041 (car a_1036)) (s_1042 (cdr a_1036)))
        (if (funcall s_1040 s_1041)
          (cons s_1041 (scalpello-limes-core--filter s_1040 s_1042))
          (scalpello-limes-core--filter s_1040 s_1042))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-limes-core--+ (a_1043 a_1044) (+ a_1043 a_1044))

(defun scalpello-limes-core--headline/match10164 (a_1045 a_1046 a_1047)
  (cond
    ((and (null a_1046) (null a_1047))
      (scalpello-limes-core--toned (list 'muted) "Limes: reading..."))
    ((and (null a_1046) (consp a_1047))
      (let* ((s_1050 (car a_1047)))
        (scalpello-limes-core--toned
          (list 'bad)
          (scalpello-limes-core--concat "The limes cannot be read: " s_1050))))
    ((and (consp a_1046) (null a_1047))
      (let* ((s_1051 a_1045) (s_1052 (car a_1046)))
        (scalpello-limes-core--toned
          (scalpello-limes-core-worst-tone
            (scalpello-limes-core-Model.objective s_1051)
            (scalpello-limes-core-standings-of s_1051 s_1052)
            s_1052)
          (scalpello-limes-core-headline-of
            (scalpello-limes-core-Model.objective s_1051)
            (scalpello-limes-core-standings-of s_1051 s_1052)
            s_1052))))
    ((and (consp a_1046) (consp a_1047))
      (let* ((s_1053 a_1045) (s_1054 (car a_1046)) (s_1055 (car a_1047)))
        (scalpello-limes-core--toned
          (list 'caution)
          (scalpello-limes-core--concat
            (scalpello-limes-core-headline-of
              (scalpello-limes-core-Model.objective s_1053)
              (scalpello-limes-core-standings-of s_1053 s_1054)
              s_1054)
            (scalpello-limes-core--concat " (stale: " (scalpello-limes-core--concat s_1055 ")"))))))
    (t (error "bottega: headline/match10164 has no case for these arguments"))))

(defun scalpello-limes-core--lay-out (a_1056)
  (let* ((s_1058 a_1056))
    (list
      'page
      (scalpello-limes-core--lay-blocks (scalpello-limes-core--Layout.blocks s_1058))
      (scalpello-limes-core--Layout.anywhere s_1058))))

(defun scalpello-limes-core--items-datum (a_1059)
  (cond
    ((null a_1059) (list 'none))
    ((consp a_1059)
      (let* ((s_1060 (car a_1059)) (s_1061 (cdr a_1059)))
        (list 'cell s_1060 (scalpello-limes-core--items-datum s_1061))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-limes-core--present (a_1062)
  (cond
    ((null a_1062) nil)
    ((consp a_1062) (let* ((s_1065 (car a_1062))) (list (list s_1065))))
    (t (error "bottega: present has no case for these arguments"))))

(defun scalpello-limes-core--together (a_1066 a_1067)
  (cond
    ((and (consp a_1066) (consp a_1067))
      (let* ((s_1069 (car a_1066)) (s_1070 (car a_1067))) (list (cons s_1069 s_1070))))
    (t nil)))

(defun scalpello-limes-core--path-from (a_1074 a_1075)
  (cond
    ((null a_1074) (let* ((s_1076 a_1075)) s_1076))
    ((consp a_1074)
      (let* ((s_1077 (car a_1074)) (s_1078 (cdr a_1074)) (s_1079 a_1075))
        (scalpello-limes-core--path-from s_1078 (scalpello-limes-core--field-of s_1077 s_1079))))
    (t (error "bottega: path-from has no case for these arguments"))))

(defun scalpello-limes-core--member-of (a_1080 a_1081)
  (cond
    ((and (consp a_1081) (eq (car a_1081) 'cell) (consp (nth 1 a_1081)) (eq (car (nth 1 a_1081)) 'cell) (consp (nth 1 (nth 1 a_1081))) (eq (car (nth 1 (nth 1 a_1081))) 'text))
      (let* ((s_1082 a_1080) (s_1083 (nth 1 (nth 1 (nth 1 a_1081)))) (s_1084 (nth 2 (nth 1 a_1081))) (s_1085 (nth 2 a_1081)))
        (if (scalpello-limes-core--same? s_1083 s_1082)
          (list s_1084)
          (scalpello-limes-core--member-of s_1082 s_1085))))
    (t nil)))

(defun scalpello-limes-core--items (a_1088)
  (cond
    ((and (consp a_1088) (eq (car a_1088) 'cell) (consp (nth 1 a_1088)) (eq (car (nth 1 a_1088)) 'text))
      (let* ((s_1089 (nth 1 (nth 1 a_1088))) (s_1090 (nth 2 a_1088)))
        (if (scalpello-limes-core--same? s_1089 "[") (scalpello-limes-core--list-of s_1090) nil)))
    (t nil)))

(defun scalpello-limes-core--distinct? (a b) (not (string= a b)))

(defun scalpello-limes-core--text-of (a_1094)
  (cond
    ((and (consp a_1094) (eq (car a_1094) 'text))
      (let* ((s_1095 (nth 1 a_1094))) (list s_1095)))
    (t nil)))

(defun scalpello-limes-core--decimal-from/match4628 (_a_1097 a_1098)
  (cond
    ((and (consp a_1098) (null (cdr a_1098)))
      (let* ((s_1100 (car a_1098))) (scalpello-limes-core--plain-decimal s_1100)))
    ((and (consp a_1098) (consp (cdr a_1098)) (null (cdr (cdr a_1098))))
      (let* ((s_1102 (car a_1098)) (s_1103 (car (cdr a_1098))))
        (scalpello-limes-core--with-exponent
          (scalpello-limes-core--plain-decimal s_1102)
          s_1103)))
    (t nil)))

(defun scalpello-limes-core--each (a_1106)
  (cond
    ((null a_1106) (list 'ret nil))
    ((consp a_1106)
      (let* ((s_1109 (car a_1106)) (s_1110 (cdr a_1106)))
        (list
          'bind
          s_1109
          (lambda (a_1111)
            (scalpello-limes-core--as
              (lambda (more_1112) (cons a_1111 more_1112))
              (scalpello-limes-core--each s_1110))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-limes-core--read-as (a_1113 a_1114 a_1115)
  (let* ((s_1117 a_1113) (s_1118 a_1114) (s_1119 a_1115))
    (list
      'bind
      s_1119
      (lambda (d_1120)
        (scalpello-limes-core--read-as/match1764
          s_1117
          s_1118
          s_1119
          d_1120
          (funcall s_1117 d_1120))))))

(defun scalpello-limes-core--Decimal.digits (a_1121)
  (cond
    ((and (consp a_1121) (eq (car a_1121) 'decimal)) (let* ((s_1122 (nth 1 a_1121))) s_1122))
    (t (error "bottega: Decimal.digits has no case for these arguments"))))

(defun scalpello-limes-core--Decimal.unit (a_1125)
  (cond
    ((and (consp a_1125) (eq (car a_1125) 'decimal)) (let* ((s_1128 (nth 3 a_1125))) s_1128))
    (t (error "bottega: Decimal.unit has no case for these arguments"))))

(defun scalpello-limes-core--div-ceiling (a_1129 a_1130)
  (let* ((s_1131 a_1129) (s_1132 a_1130))
    (scalpello-limes-core--div-floor
      (scalpello-limes-core--+ s_1131 (scalpello-limes-core--∸ s_1132 1))
      s_1132)))

(defun scalpello-limes-core--div-round (a_1133 a_1134)
  (let* ((s_1135 a_1133) (s_1136 a_1134))
    (scalpello-limes-core--div-floor
      (scalpello-limes-core--+ (scalpello-limes-core--* s_1135 2) s_1136)
      (scalpello-limes-core--* s_1136 2))))

(defun scalpello-limes-core--number-of (a_1137)
  (cond
    ((and (consp a_1137) (eq (car a_1137) 'number))
      (let* ((s_1138 (nth 1 a_1137))) (list s_1138)))
    (t nil)))

(defun scalpello-limes-core--texts-of (a_1140)
  (cond
    ((and (consp a_1140) (eq (car a_1140) 'none)) (list nil))
    ((and (consp a_1140) (eq (car a_1140) 'cell) (consp (nth 1 a_1140)) (eq (car (nth 1 a_1140)) 'text))
      (let* ((s_1141 (nth 1 (nth 1 a_1140))) (s_1142 (nth 2 a_1140)))
        (scalpello-limes-core--texts-of/match1449
          s_1141
          s_1142
          (list 'cell (list 'text s_1141) s_1142)
          (scalpello-limes-core--texts-of s_1142))))
    (t nil)))

(defun scalpello-limes-core--Layout.blocks (a_1144)
  (cond
    ((and (consp a_1144) (eq (car a_1144) 'layout)) (let* ((s_1146 (nth 1 a_1144))) s_1146))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-limes-core--lay-blocks (a_1148)
  (cond
    ((null a_1148) nil)
    ((consp a_1148)
      (let* ((s_1151 (car a_1148)) (s_1152 (cdr a_1148)))
        (scalpello-limes-core--++
          (scalpello-limes-core--lay-block s_1151)
          (scalpello-limes-core--lay-blocks s_1152))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-limes-core--Layout.anywhere (a_1153)
  (cond
    ((and (consp a_1153) (eq (car a_1153) 'layout)) (let* ((s_1156 (nth 2 a_1153))) s_1156))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-limes-core--field-of (a_1157 a_1158)
  (cond
    ((null a_1158) nil)
    ((consp a_1158)
      (let* ((s_1160 a_1157) (s_1161 (car a_1158))) (scalpello-limes-core--field s_1160 s_1161)))
    (t (error "bottega: field-of has no case for these arguments"))))

(defun scalpello-limes-core--list-of (a_1162)
  (cond
    ((and (consp a_1162) (eq (car a_1162) 'none)) (list nil))
    ((and (consp a_1162) (eq (car a_1162) 'cell))
      (let* ((s_1163 (nth 1 a_1162)) (s_1164 (nth 2 a_1162)))
        (scalpello-limes-core--list-of/match3957
          s_1163
          s_1164
          (list 'cell s_1163 s_1164)
          (scalpello-limes-core--list-of s_1164))))
    (t nil)))

(defun scalpello-limes-core--plain-decimal (a_1166)
  (let* ((s_1167 a_1166))
    (scalpello-limes-core--scan
      (scalpello-limes-core--string-length s_1167)
      s_1167
      0
      (list (list 'scanning 0 nil 0 nil)))))

(defun scalpello-limes-core--with-exponent (a_1168 a_1169)
  (let* ((s_1170 a_1168) (s_1171 a_1169))
    (scalpello-limes-core--with-exponent/match4574
      s_1170
      s_1171
      s_1170
      (scalpello-limes-core--plain-decimal
        (if (scalpello-limes-core--same? (scalpello-limes-core--substring s_1171 0 1) "-")
          (scalpello-limes-core--substring
            s_1171
            1
            (scalpello-limes-core--string-length s_1171))
          (if (scalpello-limes-core--same? (scalpello-limes-core--substring s_1171 0 1) "+")
            (scalpello-limes-core--substring
              s_1171
              1
              (scalpello-limes-core--string-length s_1171))
            s_1171))))))

(defun scalpello-limes-core--read-as/match1764 (_a_1172 a_1173 _a_1174 _a_1175 a_1176)
  (cond
    ((null a_1176)
      (let* ((s_1179 a_1173))
        (list 'fail (scalpello-limes-core--concat "the answer is not " s_1179))))
    ((consp a_1176) (let* ((s_1187 (car a_1176))) (list 'ret s_1187)))
    (t (error "bottega: read-as/match1764 has no case for these arguments"))))

(defun scalpello-limes-core--div-floor (a_1188 a_1189)
  (let* ((s_1190 a_1188) (s_1191 a_1189))
    (if (scalpello-limes-core--nat=? s_1191 0)
      0
      (scalpello-limes-core--div-from
        (scalpello-limes-core--top-bit 160 s_1190)
        s_1190
        s_1191
        0))))

(defun scalpello-limes-core--texts-of/match1449 (a_1192 _a_1193 _a_1194 a_1195)
  (cond
    ((null a_1195) nil)
    ((consp a_1195) (let* ((s_1199 a_1192) (s_1202 (car a_1195))) (list (cons s_1199 s_1202))))
    (t (error "bottega: texts-of/match1449 has no case for these arguments"))))

(defun scalpello-limes-core--lay-block (a_1203)
  (cond
    ((and (consp a_1203) (eq (car a_1203) 'heading))
      (let* ((s_1205 (nth 1 a_1203)))
        (cons (list 'laid (list 'heading-line) nil (cons s_1205 nil) nil) nil)))
    ((and (consp a_1203) (eq (car a_1203) 'note))
      (let* ((s_1207 (nth 1 a_1203)))
        (cons (list 'laid (list 'note-line) nil (cons s_1207 nil) nil) nil)))
    ((and (consp a_1203) (eq (car a_1203) 'table))
      (let* ((s_1209 (nth 1 a_1203)) (s_1210 (nth 2 a_1203)) (s_1211 (nth 3 a_1203)))
        (scalpello-limes-core--++
          (scalpello-limes-core--header-if
            (scalpello-limes-core--none-left? s_1209)
            (scalpello-limes-core--fill
              (scalpello-limes-core--widen
                (scalpello-limes-core--widths (scalpello-limes-core--items-of s_1210))
                (scalpello-limes-core--lengths s_1209))
              s_1209))
          (scalpello-limes-core--lay-entries
            (scalpello-limes-core--widen
              (scalpello-limes-core--widths (scalpello-limes-core--items-of s_1210))
              (scalpello-limes-core--lengths s_1209))
            s_1211
            s_1210))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-limes-core--list-of/match3957 (a_1212 _a_1213 _a_1214 a_1215)
  (cond
    ((null a_1215) nil)
    ((consp a_1215) (let* ((s_1219 a_1212) (s_1222 (car a_1215))) (list (cons s_1219 s_1222))))
    (t (error "bottega: list-of/match3957 has no case for these arguments"))))

(defun scalpello-limes-core--scan (a_1223 a_1224 a_1225 a_1226)
  (cond
    ((null a_1226) nil)
    ((and (eql a_1223 0) (consp a_1226))
      (let* ((s_1232 (car a_1226))) (scalpello-limes-core--finish s_1232)))
    ((and (> a_1223 0) (consp a_1226))
      (let* ((s_1233 (1- a_1223)) (s_1234 a_1224) (s_1235 a_1225) (s_1236 (car a_1226)))
        (scalpello-limes-core--scan
          s_1233
          s_1234
          (1+ s_1235)
          (scalpello-limes-core--next-char
            (scalpello-limes-core--substring s_1234 s_1235 (1+ s_1235))
            s_1236))))
    (t (error "bottega: scan has no case for these arguments"))))

(defun scalpello-limes-core--with-exponent/match4574 (_a_1237 a_1238 a_1239 a_1240)
  (cond
    ((and (consp a_1239) (consp a_1240))
      (let* ((s_1242 a_1238) (s_1243 (car a_1239)) (s_1244 (car a_1240)))
        (if (scalpello-limes-core--nat=? (scalpello-limes-core--Decimal.scale s_1244) 0)
          (list
            (scalpello-limes-core--shifted
              s_1243
              (scalpello-limes-core--same? (scalpello-limes-core--substring s_1242 0 1) "-")
              (scalpello-limes-core--Decimal.digits s_1244)))
          nil)))
    (t nil)))

(defun scalpello-limes-core--top-bit (a_1249 a_1250)
  (cond
    ((eql a_1249 0) 0)
    ((> a_1249 0)
      (let* ((s_1252 (1- a_1249)) (s_1253 a_1250))
        (if (scalpello-limes-core--≤? (scalpello-limes-core--two-to (1+ s_1252)) s_1253)
          (1+ s_1252)
          (scalpello-limes-core--top-bit s_1252 s_1253))))
    (t (error "bottega: top-bit has no case for these arguments"))))

(defun scalpello-limes-core--div-from (a_1254 a_1255 a_1256 a_1257)
  (cond
    ((eql a_1254 0)
      (let* ((s_1258 a_1255) (s_1259 a_1256) (s_1260 a_1257))
        (if (scalpello-limes-core--≤? (scalpello-limes-core--* (scalpello-limes-core--+ s_1260 1) s_1259) s_1258)
          (scalpello-limes-core--+ s_1260 1)
          s_1260)))
    ((> a_1254 0)
      (let* ((s_1261 (1- a_1254)) (s_1262 a_1255) (s_1263 a_1256) (s_1264 a_1257))
        (scalpello-limes-core--div-from
          s_1261
          s_1262
          s_1263
          (if (scalpello-limes-core--≤? (scalpello-limes-core--* (scalpello-limes-core--+ s_1264 (scalpello-limes-core--two-to (1+ s_1261))) s_1263) s_1262)
            (scalpello-limes-core--+ s_1264 (scalpello-limes-core--two-to (1+ s_1261)))
            s_1264))))
    (t (error "bottega: div-from has no case for these arguments"))))

(defun scalpello-limes-core--none-left? (a_1265)
  (cond
    ((null a_1265) t)
    ((consp a_1265) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-limes-core--items-of (a_1268)
  (cond
    ((null a_1268) nil)
    ((consp a_1268)
      (let* ((s_1271 (car a_1268)) (s_1272 (cdr a_1268)))
        (cons (scalpello-limes-core--Entry.item s_1271) (scalpello-limes-core--items-of s_1272))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-limes-core--widths (a_1273)
  (cond
    ((null a_1273) nil)
    ((consp a_1273)
      (let* ((s_1276 (car a_1273)) (s_1277 (cdr a_1273)))
        (scalpello-limes-core--widen
          (scalpello-limes-core--widths s_1277)
          (scalpello-limes-core--lengths (scalpello-limes-core--Item.cells s_1276)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-limes-core--lengths (a_1278)
  (cond
    ((null a_1278) nil)
    ((consp a_1278)
      (let* ((s_1279 (car a_1278)) (s_1280 (cdr a_1278)))
        (cons
          (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_1279))
          (scalpello-limes-core--lengths s_1280))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-limes-core--widen (a_1281 a_1282)
  (cond
    ((null a_1281) (let* ((s_1283 a_1282)) s_1283))
    ((and (consp a_1281) (null a_1282))
      (let* ((s_1284 (car a_1281)) (s_1285 (cdr a_1281))) (cons s_1284 s_1285)))
    ((and (consp a_1281) (consp a_1282))
      (let* ((s_1286 (car a_1281)) (s_1287 (cdr a_1281)) (s_1288 (car a_1282)) (s_1289 (cdr a_1282)))
        (cons
          (scalpello-limes-core--larger s_1286 s_1288)
          (scalpello-limes-core--widen s_1287 s_1289))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-limes-core--fill (a_1290 a_1291)
  (cond
    ((null a_1291) nil)
    ((consp a_1291)
      (let* ((s_1293 a_1290) (s_1294 (car a_1291)) (s_1295 (cdr a_1291)))
        (cons
          (scalpello-limes-core--filled
            (scalpello-limes-core--none-left? s_1295)
            (scalpello-limes-core--first-width s_1293)
            s_1294)
          (scalpello-limes-core--fill (scalpello-limes-core--other-widths s_1293) s_1295))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-limes-core--header-if (a_1296 a_1297)
  (cond
    (a_1296 nil)
    ((not a_1296)
      (let* ((s_1301 a_1297)) (cons (list 'laid (list 'header-line) nil s_1301 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-limes-core--lay-entries (a_1302 a_1303 a_1304)
  (cond
    ((null a_1304) nil)
    ((consp a_1304)
      (let* ((s_1309 a_1302) (s_1310 a_1303) (s_1311 (car a_1304)) (s_1312 (cdr a_1304)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_1311)))
            (scalpello-limes-core--fill
              s_1309
              (scalpello-limes-core--Item.cells (scalpello-limes-core--Entry.item s_1311)))
            (scalpello-limes-core--Item.actions (scalpello-limes-core--Entry.item s_1311)))
          (scalpello-limes-core--++
            (scalpello-limes-core--details-if
              (scalpello-limes-core--open?
                (scalpello-limes-core--Item.id (scalpello-limes-core--Entry.item s_1311))
                s_1310)
              (scalpello-limes-core--Entry.details s_1311))
            (scalpello-limes-core--lay-entries s_1309 s_1310 s_1312)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-limes-core--finish (a_1313)
  (let* ((s_1314 a_1313))
    (if (scalpello-limes-core--Scanning.any s_1314)
      (list
        (list
          'decimal
          (scalpello-limes-core--Scanning.acc s_1314)
          (scalpello-limes-core--Scanning.scale s_1314)
          (scalpello-limes-core--pow10 (scalpello-limes-core--Scanning.scale s_1314))))
      nil)))

(defun scalpello-limes-core--next-char (a_1315 a_1316)
  (let* ((s_1317 a_1315) (s_1318 a_1316))
    (if (scalpello-limes-core--same? s_1317 ".")
      (if (scalpello-limes-core--Scanning.dot s_1318)
        nil
        (list
          (list
            'scanning
            (scalpello-limes-core--Scanning.acc s_1318)
            t
            (scalpello-limes-core--Scanning.scale s_1318)
            (scalpello-limes-core--Scanning.any s_1318))))
      (scalpello-limes-core--next-char/match4430
        s_1317
        s_1318
        (scalpello-limes-core--digit s_1317)))))

(defun scalpello-limes-core--Decimal.scale (a_1319)
  (cond
    ((and (consp a_1319) (eq (car a_1319) 'decimal)) (let* ((s_1321 (nth 2 a_1319))) s_1321))
    (t (error "bottega: Decimal.scale has no case for these arguments"))))

(defun scalpello-limes-core--shifted (a_1323 a_1324 a_1325)
  (let* ((s_1326 a_1323) (s_1327 a_1324) (s_1328 a_1325))
    (if s_1327
      (list
        'decimal
        (scalpello-limes-core--Decimal.digits s_1326)
        (scalpello-limes-core--+ (scalpello-limes-core--Decimal.scale s_1326) s_1328)
        (scalpello-limes-core--*
          (scalpello-limes-core--Decimal.unit s_1326)
          (scalpello-limes-core--pow10 s_1328)))
      (list
        'decimal
        (scalpello-limes-core--*
          (scalpello-limes-core--Decimal.digits s_1326)
          (scalpello-limes-core--pow10 s_1328))
        (scalpello-limes-core--Decimal.scale s_1326)
        (scalpello-limes-core--Decimal.unit s_1326)))))

(defun scalpello-limes-core--two-to (a_1329)
  (cond
    ((eql a_1329 0) 1)
    ((> a_1329 0)
      (let* ((s_1330 (1- a_1329)))
        (scalpello-limes-core--* (scalpello-limes-core--two-to s_1330) 2)))
    (t (error "bottega: two-to has no case for these arguments"))))

(defun scalpello-limes-core--Entry.item (a_1331)
  (cond
    ((and (consp a_1331) (eq (car a_1331) 'entry)) (let* ((s_1333 (nth 1 a_1331))) s_1333))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-limes-core--Item.cells (a_1335)
  (cond
    ((and (consp a_1335) (eq (car a_1335) 'item)) (let* ((s_1338 (nth 2 a_1335))) s_1338))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-limes-core--Span.text (a_1340)
  (cond
    ((and (consp a_1340) (eq (car a_1340) 'span)) (let* ((s_1342 (nth 2 a_1340))) s_1342))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-limes-core--larger (a_1343 a_1344)
  (let* ((s_1345 a_1343) (s_1346 a_1344))
    (if (scalpello-limes-core--≤? s_1345 s_1346) s_1346 s_1345)))

(defun scalpello-limes-core--first-width (a_1347)
  (cond
    ((null a_1347) 0)
    ((consp a_1347) (let* ((s_1348 (car a_1347))) s_1348))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-limes-core--filled (a_1350 a_1351 a_1352)
  (cond
    (a_1350 (let* ((s_1354 a_1352)) s_1354))
    ((not a_1350)
      (let* ((s_1355 a_1351) (s_1356 a_1352))
        (list
          'span
          (scalpello-limes-core--Span.tone s_1356)
          (scalpello-limes-core--concat
            (scalpello-limes-core--Span.text s_1356)
            (scalpello-limes-core--spaces
              (scalpello-limes-core--+
                (scalpello-limes-core--gap)
                (scalpello-limes-core--∸
                  s_1355
                  (scalpello-limes-core--string-length (scalpello-limes-core--Span.text s_1356)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-limes-core--other-widths (a_1357)
  (cond
    ((null a_1357) nil)
    ((consp a_1357) (let* ((s_1359 (cdr a_1357))) s_1359))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-limes-core--Item.id (a_1360)
  (cond
    ((and (consp a_1360) (eq (car a_1360) 'item)) (let* ((s_1362 (nth 1 a_1360))) s_1362))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-limes-core--Item.actions (a_1365)
  (cond
    ((and (consp a_1365) (eq (car a_1365) 'item)) (let* ((s_1369 (nth 3 a_1365))) s_1369))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-limes-core--open? (a_1370 a_1371)
  (cond
    ((null a_1371) nil)
    ((consp a_1371)
      (let* ((s_1373 a_1370) (s_1374 (car a_1371))) (scalpello-limes-core--same? s_1374 s_1373)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-limes-core--Entry.details (a_1375)
  (cond
    ((and (consp a_1375) (eq (car a_1375) 'entry)) (let* ((s_1378 (nth 2 a_1375))) s_1378))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-limes-core--details-if (a_1379 a_1380)
  (cond
    (a_1379
      (let* ((s_1382 a_1380))
        (scalpello-limes-core--lay-details (scalpello-limes-core--widths s_1382) s_1382)))
    ((not a_1379) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-limes-core--Scanning.any (a_1385)
  (cond
    ((and (consp a_1385) (eq (car a_1385) 'scanning)) (let* ((s_1389 (nth 4 a_1385))) s_1389))
    (t (error "bottega: Scanning.any has no case for these arguments"))))

(defun scalpello-limes-core--Scanning.acc (a_1390)
  (cond
    ((and (consp a_1390) (eq (car a_1390) 'scanning)) (let* ((s_1391 (nth 1 a_1390))) s_1391))
    (t (error "bottega: Scanning.acc has no case for these arguments"))))

(defun scalpello-limes-core--Scanning.scale (a_1395)
  (cond
    ((and (consp a_1395) (eq (car a_1395) 'scanning)) (let* ((s_1398 (nth 3 a_1395))) s_1398))
    (t (error "bottega: Scanning.scale has no case for these arguments"))))

(defun scalpello-limes-core--pow10 (a_1400)
  (cond
    ((eql a_1400 0) 1)
    ((> a_1400 0)
      (let* ((s_1401 (1- a_1400)))
        (scalpello-limes-core--* (scalpello-limes-core--pow10 s_1401) 10)))
    (t (error "bottega: pow10 has no case for these arguments"))))

(defun scalpello-limes-core--Scanning.dot (a_1402)
  (cond
    ((and (consp a_1402) (eq (car a_1402) 'scanning)) (let* ((s_1404 (nth 2 a_1402))) s_1404))
    (t (error "bottega: Scanning.dot has no case for these arguments"))))

(defun scalpello-limes-core--digit (a_1407)
  (let* ((s_1408 a_1407))
    (if (scalpello-limes-core--same? s_1408 "0")
      (list 0)
      (if (scalpello-limes-core--same? s_1408 "1")
        (list 1)
        (if (scalpello-limes-core--same? s_1408 "2")
          (list 2)
          (if (scalpello-limes-core--same? s_1408 "3")
            (list 3)
            (if (scalpello-limes-core--same? s_1408 "4")
              (list 4)
              (if (scalpello-limes-core--same? s_1408 "5")
                (list 5)
                (if (scalpello-limes-core--same? s_1408 "6")
                  (list 6)
                  (if (scalpello-limes-core--same? s_1408 "7")
                    (list 7)
                    (if (scalpello-limes-core--same? s_1408 "8")
                      (list 8)
                      (if (scalpello-limes-core--same? s_1408 "9") (list 9) nil))))))))))))

(defun scalpello-limes-core--next-char/match4430 (_a_1409 a_1410 a_1411)
  (cond
    ((null a_1411) nil)
    ((consp a_1411)
      (let* ((s_1415 a_1410) (s_1416 (car a_1411)))
        (list (scalpello-limes-core--after-digit s_1415 s_1416))))
    (t (error "bottega: next-char/match4430 has no case for these arguments"))))

(defun scalpello-limes-core--Span.tone (a_1417)
  (cond
    ((and (consp a_1417) (eq (car a_1417) 'span)) (let* ((s_1418 (nth 1 a_1417))) s_1418))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-limes-core--gap () 2)

(defun scalpello-limes-core--spaces (a_1420)
  (cond
    ((eql a_1420 0) "")
    ((> a_1420 0)
      (let* ((s_1421 (1- a_1420)))
        (scalpello-limes-core--concat " " (scalpello-limes-core--spaces s_1421))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-limes-core--lay-details (a_1422 a_1423)
  (cond
    ((null a_1423) nil)
    ((consp a_1423)
      (let* ((s_1427 a_1422) (s_1428 (car a_1423)) (s_1429 (cdr a_1423)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-limes-core--Item.id s_1428))
            (cons
              (scalpello-limes-core--indent)
              (scalpello-limes-core--fill s_1427 (scalpello-limes-core--Item.cells s_1428)))
            (scalpello-limes-core--Item.actions s_1428))
          (scalpello-limes-core--lay-details s_1427 s_1429))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-limes-core--after-digit (a_1430 a_1431)
  (let* ((s_1432 a_1430) (s_1433 a_1431))
    (list
      'scanning
      (scalpello-limes-core--+
        (scalpello-limes-core--* (scalpello-limes-core--Scanning.acc s_1432) 10)
        s_1433)
      (scalpello-limes-core--Scanning.dot s_1432)
      (if (scalpello-limes-core--Scanning.dot s_1432)
        (1+ (scalpello-limes-core--Scanning.scale s_1432))
        (scalpello-limes-core--Scanning.scale s_1432))
      t)))

(defun scalpello-limes-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-limes-core)
;;; scalpello-limes-core.el ends here
