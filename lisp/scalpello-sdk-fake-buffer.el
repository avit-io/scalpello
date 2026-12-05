;;; scalpello-sdk-fake-buffer.el --- compiled by bottega from fake-buffer.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit fake-buffer.rkt and compile it again with
;;   racket -l bottega/elisp -- fake-buffer.rkt scalpello-sdk-fake-buffer
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-sdk-fake-buffer-join (a_1)
  (cond
    ((null a_1) "")
    ((consp a_1)
      (let* ((s_2 (car a_1)) (s_3 (cdr a_1)))
        (scalpello-sdk-fake-buffer--concat s_2 (scalpello-sdk-fake-buffer-join s_3))))
    (t (error "bottega: join has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer-first-of (a_4)
  (cond
    ((null a_4) "")
    ((consp a_4) (let* ((s_5 (car a_4))) s_5))
    (t (error "bottega: first-of has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer-last-of (a_7)
  (cond
    ((null a_7) "")
    ((and (consp a_7) (null (cdr a_7))) (let* ((s_8 (car a_7))) s_8))
    ((consp a_7) (let* ((s_10 (cdr a_7))) (scalpello-sdk-fake-buffer-last-of s_10)))
    (t (error "bottega: last-of has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer-view-at (a_11 a_12 a_13)
  (let* ((s_14 a_11) (s_15 a_12) (s_16 a_13))
    (scalpello-sdk-fake-buffer--observe
      (scalpello-sdk-fake-buffer--string-length s_14)
      s_15
      s_16
      (scalpello-sdk-fake-buffer--∸
        s_15
        (scalpello-sdk-fake-buffer--string-length
          (scalpello-sdk-fake-buffer-last-of
            (scalpello-sdk-fake-buffer--split
              (scalpello-sdk-fake-buffer--substring s_14 0 s_15)
              "\n"))))
      (scalpello-sdk-fake-buffer--+
        s_15
        (scalpello-sdk-fake-buffer--string-length
          (scalpello-sdk-fake-buffer-first-of
            (scalpello-sdk-fake-buffer--split
              (scalpello-sdk-fake-buffer--substring
                s_14
                s_15
                (scalpello-sdk-fake-buffer--string-length s_14))
              "\n")))))))

(defun scalpello-sdk-fake-buffer-view-of-parts (a_17 a_18)
  (cond
    ((null a_17) (let* ((s_19 a_18)) (scalpello-sdk-fake-buffer-view-at s_19 0 nil)))
    ((and (consp a_17) (null (cdr a_17)))
      (let* ((s_21 a_18)) (scalpello-sdk-fake-buffer-view-at s_21 0 nil)))
    ((and (consp a_17) (consp (cdr a_17)) (null (cdr (cdr a_17))))
      (let* ((s_22 (car a_17)) (s_24 a_18))
        (scalpello-sdk-fake-buffer-view-at
          s_24
          (scalpello-sdk-fake-buffer--string-length s_22)
          nil)))
    ((and (consp a_17) (consp (cdr a_17)) (consp (cdr (cdr a_17))))
      (let* ((s_25 (car a_17)) (s_26 (car (cdr a_17))) (s_29 a_18))
        (scalpello-sdk-fake-buffer-view-at
          s_29
          (scalpello-sdk-fake-buffer--+
            (scalpello-sdk-fake-buffer--string-length s_25)
            (scalpello-sdk-fake-buffer--string-length s_26))
          (list (scalpello-sdk-fake-buffer--string-length s_25)))))
    (t (error "bottega: view-of-parts has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer-text-of (a_30)
  (let* ((s_31 a_30))
    (scalpello-sdk-fake-buffer-join (scalpello-sdk-fake-buffer--split s_31 "|"))))

(defun scalpello-sdk-fake-buffer-view-of (a_32)
  (let* ((s_33 a_32))
    (scalpello-sdk-fake-buffer-view-of-parts
      (scalpello-sdk-fake-buffer--split s_33 "|")
      (scalpello-sdk-fake-buffer-text-of s_33))))

(defun scalpello-sdk-fake-buffer-apply-to (a_34 a_35)
  (cond
    ((null a_34) (let* ((s_36 a_35)) s_36))
    ((and (consp a_34) (consp (car a_34)) (eq (car (car a_34)) 'retouch))
      (let* ((s_37 (nth 1 (car a_34))) (s_38 (nth 2 (car a_34))) (s_39 (nth 3 (car a_34))) (s_40 (cdr a_34)) (s_41 a_35))
        (scalpello-sdk-fake-buffer-apply-to
          s_40
          (scalpello-sdk-fake-buffer--concat
            (scalpello-sdk-fake-buffer--substring s_41 0 s_37)
            (scalpello-sdk-fake-buffer--concat
              s_39
              (scalpello-sdk-fake-buffer--substring
                s_41
                s_38
                (scalpello-sdk-fake-buffer--string-length s_41)))))))
    ((and (consp a_34) (consp (car a_34)) (eq (car (car a_34)) 'message))
      (let* ((s_42 (nth 1 (car a_34)))) (scalpello-sdk-fake-buffer--concat "refused: " s_42)))
    (t (error "bottega: apply-to has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer-run-on (a_45 a_46)
  (let* ((s_47 a_45) (s_48 a_46))
    (scalpello-sdk-fake-buffer-apply-to
      (scalpello-sdk-fake-buffer--execute s_47 (scalpello-sdk-fake-buffer-view-of s_48))
      (scalpello-sdk-fake-buffer-text-of s_48))))

(defun scalpello-sdk-fake-buffer--concat (a b) (concat a b))

(defun scalpello-sdk-fake-buffer--string-length (s) (length s))

(defun scalpello-sdk-fake-buffer--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-sdk-fake-buffer--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-sdk-fake-buffer--∸ (a_57 a_58) (max 0 (- a_57 a_58)))

(defun scalpello-sdk-fake-buffer--+ (a_59 a_60) (+ a_59 a_60))

(defun scalpello-sdk-fake-buffer--observe (a_61 a_62 a_63 a_64 a_65)
  (let* ((s_66 a_61) (s_67 a_62) (s_68 a_63) (s_69 a_64) (s_70 a_65))
    (list
      'view
      s_66
      (scalpello-sdk-fake-buffer--within s_66 s_67)
      (scalpello-sdk-fake-buffer--observe/match1193 s_66 s_67 s_68 s_69 s_70 s_68)
      (scalpello-sdk-fake-buffer--region-between
        s_66
        (scalpello-sdk-fake-buffer--within s_66 s_69)
        (scalpello-sdk-fake-buffer--within s_66 s_70)))))

(defun scalpello-sdk-fake-buffer--execute (a_71 a_72)
  (let* ((s_73 a_71) (s_74 a_72))
    (scalpello-sdk-fake-buffer--execute/match1997
      s_73
      s_74
      (scalpello-sdk-fake-buffer--touches-of s_74 s_73))))

(defun scalpello-sdk-fake-buffer--within (a_75 a_76)
  (let* ((s_77 a_75) (s_78 a_76))
    (list 'pos s_77 (if (scalpello-sdk-fake-buffer--≤? s_78 s_77) s_78 s_77) (list 'tt))))

(defun scalpello-sdk-fake-buffer--observe/match1193 (a_79 _a_80 _a_81 _a_82 _a_83 a_84)
  (cond
    ((null a_84) nil)
    ((consp a_84)
      (let* ((s_90 a_79) (s_95 (car a_84)))
        (list (scalpello-sdk-fake-buffer--within s_90 s_95))))
    (t (error "bottega: observe/match1193 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--region-between (a_96 a_97 a_98)
  (let* ((s_99 a_96) (s_100 a_97) (s_101 a_98))
    (scalpello-sdk-fake-buffer--decide
      (scalpello-sdk-fake-buffer--≤?
        (scalpello-sdk-fake-buffer--Pos.offset s_99 s_100)
        (scalpello-sdk-fake-buffer--Pos.offset s_99 s_101))
      (lambda (o_102) (list 'region s_99 s_100 s_101 o_102))
      (lambda (_no_103) (list 'region s_99 s_101 s_100 (list 'tt))))))

(defun scalpello-sdk-fake-buffer--touches-of (a_104 a_105)
  (cond
    ((null a_105) (list nil))
    ((consp a_105)
      (let* ((s_107 a_104) (s_108 (car a_105)) (s_109 (cdr a_105)))
        (scalpello-sdk-fake-buffer--and-then
          (scalpello-sdk-fake-buffer--View.size s_107)
          (scalpello-sdk-fake-buffer--touch-of s_107 s_108)
          (scalpello-sdk-fake-buffer--touches-of s_107 s_109))))
    (t (error "bottega: touches-of has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--execute/match1997 (a_110 a_111 a_112)
  (cond
    ((null a_112) (cons (list 'message "no mark: there is no region") nil))
    ((consp a_112)
      (let* ((s_115 a_110) (s_116 a_111) (s_117 (car a_112)))
        (scalpello-sdk-fake-buffer--execute/match1997/match2021
          s_115
          s_116
          s_117
          (scalpello-sdk-fake-buffer--make-plan
            (scalpello-sdk-fake-buffer--View.size s_116)
            s_117))))
    (t (error "bottega: execute/match1997 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--≤? (a_118 a_119) (<= a_118 a_119))

(defun scalpello-sdk-fake-buffer--Pos.offset (_a_120 a_121)
  (cond
    ((and (consp a_121) (eq (car a_121) 'pos)) (let* ((s_123 (nth 2 a_121))) s_123))
    (t (error "bottega: Pos.offset has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--decide (a_125 a_126 a_127)
  (cond
    (a_125 (let* ((s_129 a_126)) (funcall s_129 (list 'tt))))
    ((not a_125) (let* ((s_133 a_127)) (funcall s_133 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--View.size (a_134)
  (cond
    ((and (consp a_134) (eq (car a_134) 'view)) (let* ((s_135 (nth 1 a_134))) s_135))
    (t (error "bottega: View.size has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--touch-of (a_139 a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'insert-at))
      (let* ((s_141 a_139) (s_142 (nth 1 a_140)) (s_143 (nth 2 a_140)))
        (scalpello-sdk-fake-buffer--between s_141 s_142 s_142 s_143)))
    ((and (consp a_140) (eq (car a_140) 'delete-between))
      (let* ((s_144 a_139) (s_145 (nth 1 a_140)) (s_146 (nth 2 a_140)))
        (scalpello-sdk-fake-buffer--between s_144 s_145 s_146 "")))
    ((and (consp a_140) (eq (car a_140) 'replace-between))
      (let* ((s_147 a_139) (s_148 (nth 1 a_140)) (s_149 (nth 2 a_140)) (s_150 (nth 3 a_140)))
        (scalpello-sdk-fake-buffer--between s_147 s_148 s_149 s_150)))
    (t (error "bottega: touch-of has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--and-then (_a_151 a_152 a_153)
  (cond
    ((and (consp a_152) (consp a_153))
      (let* ((s_155 (car a_152)) (s_156 (car a_153))) (list (cons s_155 s_156))))
    (t nil)))

(defun scalpello-sdk-fake-buffer--make-plan (a_160 a_161)
  (let* ((s_162 a_160) (s_163 a_161))
    (scalpello-sdk-fake-buffer--decide
      (scalpello-sdk-fake-buffer--apart?
        s_162
        (scalpello-sdk-fake-buffer--sort-touches s_162 nil s_163))
      (lambda (ok_164)
        (list
          (list 'plan s_162 (scalpello-sdk-fake-buffer--sort-touches s_162 nil s_163) ok_164)))
      (lambda (_x_165) nil))))

(defun scalpello-sdk-fake-buffer--execute/match1997/match2021 (_a_166 a_167 _a_168 a_169)
  (cond
    ((null a_169) (cons (list 'message "two edits touch the same span") nil))
    ((consp a_169)
      (let* ((s_174 a_167) (s_176 (car a_169)))
        (scalpello-sdk-fake-buffer--raws
          (scalpello-sdk-fake-buffer--View.size s_174)
          (scalpello-sdk-fake-buffer--Plan.touches
            (scalpello-sdk-fake-buffer--View.size s_174)
            s_176))))
    (t (error "bottega: execute/match1997/match2021 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--between (a_177 a_178 a_179 a_180)
  (let* ((s_181 a_177) (s_182 a_178) (s_183 a_179) (s_184 a_180))
    (scalpello-sdk-fake-buffer--between/match1523
      s_181
      s_182
      s_183
      s_184
      (scalpello-sdk-fake-buffer--locate s_181 s_182))))

(defun scalpello-sdk-fake-buffer--sort-touches (a_185 a_186 a_187)
  (cond
    ((null a_187) (let* ((s_189 a_186)) s_189))
    ((consp a_187)
      (let* ((s_190 a_185) (s_191 a_186) (s_192 (car a_187)) (s_193 (cdr a_187)))
        (scalpello-sdk-fake-buffer--sort-touches
          s_190
          (scalpello-sdk-fake-buffer--insert-touch s_190 s_192 s_191)
          s_193)))
    (t (error "bottega: sort-touches has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--apart? (a_194 a_195)
  (cond
    ((null a_195) t)
    ((consp a_195)
      (let* ((s_197 a_194) (s_198 (car a_195)) (s_199 (cdr a_195)))
        (scalpello-sdk-fake-buffer--apart-from? s_197 s_198 s_199)))
    (t (error "bottega: apart? has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--Plan.touches (_a_200 a_201)
  (cond
    ((and (consp a_201) (eq (car a_201) 'plan)) (let* ((s_203 (nth 2 a_201))) s_203))
    (t (error "bottega: Plan.touches has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--raws (a_205 a_206)
  (cond
    ((null a_206) nil)
    ((consp a_206)
      (let* ((s_208 a_205) (s_209 (car a_206)) (s_210 (cdr a_206)))
        (cons
          (list
            'retouch
            (scalpello-sdk-fake-buffer--start-of s_208 s_209)
            (scalpello-sdk-fake-buffer--end-of s_208 s_209)
            (scalpello-sdk-fake-buffer--Touch.new s_208 s_209))
          (scalpello-sdk-fake-buffer--raws s_208 s_210))))
    (t (error "bottega: raws has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--locate (a_211 a_212)
  (cond
    ((and (consp a_212) (eq (car a_212) 'here))
      (let* ((s_213 a_211)) (list (scalpello-sdk-fake-buffer--View.point s_213))))
    ((and (consp a_212) (eq (car a_212) 'at-top))
      (let* ((s_214 a_211))
        (list
          (scalpello-sdk-fake-buffer--at-start (scalpello-sdk-fake-buffer--View.size s_214)))))
    ((and (consp a_212) (eq (car a_212) 'at-bottom))
      (let* ((s_215 a_211))
        (list (scalpello-sdk-fake-buffer--at-end (scalpello-sdk-fake-buffer--View.size s_215)))))
    ((and (consp a_212) (eq (car a_212) 'line-start))
      (let* ((s_216 a_211))
        (list
          (scalpello-sdk-fake-buffer--Region.from
            (scalpello-sdk-fake-buffer--View.size s_216)
            (scalpello-sdk-fake-buffer--View.line s_216)))))
    ((and (consp a_212) (eq (car a_212) 'line-end))
      (let* ((s_217 a_211))
        (list
          (scalpello-sdk-fake-buffer--Region.to
            (scalpello-sdk-fake-buffer--View.size s_217)
            (scalpello-sdk-fake-buffer--View.line s_217)))))
    ((and (consp a_212) (eq (car a_212) 'region-start))
      (let* ((s_218 a_211))
        (scalpello-sdk-fake-buffer--locate/match1286
          s_218
          (list 'region-start)
          (scalpello-sdk-fake-buffer--View.mark s_218))))
    ((and (consp a_212) (eq (car a_212) 'region-end))
      (let* ((s_219 a_211))
        (scalpello-sdk-fake-buffer--locate/match1312
          s_219
          (list 'region-end)
          (scalpello-sdk-fake-buffer--View.mark s_219))))
    ((and (consp a_212) (eq (car a_212) 'before))
      (let* ((s_220 a_211) (s_221 (nth 1 a_212)) (s_222 (nth 2 a_212)))
        (scalpello-sdk-fake-buffer--locate/match1338
          s_220
          s_221
          s_222
          (list 'before s_221 s_222)
          (scalpello-sdk-fake-buffer--locate s_220 s_222))))
    ((and (consp a_212) (eq (car a_212) 'after))
      (let* ((s_223 a_211) (s_224 (nth 1 a_212)) (s_225 (nth 2 a_212)))
        (scalpello-sdk-fake-buffer--locate/match1370
          s_223
          s_224
          s_225
          (list 'after s_224 s_225)
          (scalpello-sdk-fake-buffer--locate s_223 s_225))))
    ((and (consp a_212) (eq (car a_212) 'chosen))
      (let* ((s_226 a_211) (s_227 (nth 1 a_212))) (list (funcall s_227 s_226))))
    (t (error "bottega: locate has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--between/match1523 (a_228 a_229 a_230 a_231 a_232)
  (cond
    ((null a_232) nil)
    ((consp a_232)
      (let* ((s_237 a_228) (s_238 a_229) (s_239 a_230) (s_240 a_231) (s_241 (car a_232)))
        (scalpello-sdk-fake-buffer--between/match1523/match1542
          s_237
          s_238
          s_239
          s_240
          s_241
          (scalpello-sdk-fake-buffer--locate s_237 s_239))))
    (t (error "bottega: between/match1523 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--insert-touch (a_242 a_243 a_244)
  (cond
    ((null a_244) (let* ((s_246 a_243)) (cons s_246 nil)))
    ((consp a_244)
      (let* ((s_247 a_242) (s_248 a_243) (s_249 (car a_244)) (s_250 (cdr a_244)))
        (if (scalpello-sdk-fake-buffer--goes-first? s_247 s_248 s_249)
          (cons s_248 (cons s_249 s_250))
          (cons s_249 (scalpello-sdk-fake-buffer--insert-touch s_247 s_248 s_250)))))
    (t (error "bottega: insert-touch has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--apart-from? (a_251 a_252 a_253)
  (cond
    ((null a_253) t)
    ((consp a_253)
      (let* ((s_256 a_251) (s_257 a_252) (s_258 (car a_253)) (s_259 (cdr a_253)))
        (scalpello-sdk-fake-buffer--and
          (scalpello-sdk-fake-buffer--≤?
            (scalpello-sdk-fake-buffer--end-of s_256 s_258)
            (scalpello-sdk-fake-buffer--start-of s_256 s_257))
          (scalpello-sdk-fake-buffer--apart-from? s_256 s_258 s_259))))
    (t (error "bottega: apart-from? has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--start-of (a_260 a_261)
  (let* ((s_262 a_260) (s_263 a_261))
    (scalpello-sdk-fake-buffer--Pos.offset
      s_262
      (scalpello-sdk-fake-buffer--Region.from
        s_262
        (scalpello-sdk-fake-buffer--Touch.span s_262 s_263)))))

(defun scalpello-sdk-fake-buffer--end-of (a_264 a_265)
  (let* ((s_266 a_264) (s_267 a_265))
    (scalpello-sdk-fake-buffer--Pos.offset
      s_266
      (scalpello-sdk-fake-buffer--Region.to
        s_266
        (scalpello-sdk-fake-buffer--Touch.span s_266 s_267)))))

(defun scalpello-sdk-fake-buffer--Touch.new (_a_268 a_269)
  (cond
    ((and (consp a_269) (eq (car a_269) 'touch)) (let* ((s_272 (nth 3 a_269))) s_272))
    (t (error "bottega: Touch.new has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--View.point (a_273)
  (cond
    ((and (consp a_273) (eq (car a_273) 'view)) (let* ((s_275 (nth 2 a_273))) s_275))
    (t (error "bottega: View.point has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--at-start (a_278)
  (let* ((s_279 a_278)) (list 'pos s_279 0 (list 'tt))))

(defun scalpello-sdk-fake-buffer--at-end (a_280)
  (let* ((s_281 a_280)) (list 'pos s_281 s_281 (list 'tt))))

(defun scalpello-sdk-fake-buffer--View.line (a_282)
  (cond
    ((and (consp a_282) (eq (car a_282) 'view)) (let* ((s_286 (nth 4 a_282))) s_286))
    (t (error "bottega: View.line has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--Region.from (_a_287 a_288)
  (cond
    ((and (consp a_288) (eq (car a_288) 'region)) (let* ((s_290 (nth 2 a_288))) s_290))
    (t (error "bottega: Region.from has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--Region.to (_a_293 a_294)
  (cond
    ((and (consp a_294) (eq (car a_294) 'region)) (let* ((s_297 (nth 3 a_294))) s_297))
    (t (error "bottega: Region.to has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--View.mark (a_299)
  (cond
    ((and (consp a_299) (eq (car a_299) 'view)) (let* ((s_302 (nth 3 a_299))) s_302))
    (t (error "bottega: View.mark has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--locate/match1286 (a_304 _a_305 a_306)
  (cond
    ((null a_306) nil)
    ((consp a_306)
      (let* ((s_309 a_304) (s_311 (car a_306)))
        (list
          (scalpello-sdk-fake-buffer--Region.from
            (scalpello-sdk-fake-buffer--View.size s_309)
            (scalpello-sdk-fake-buffer--region-between
              (scalpello-sdk-fake-buffer--View.size s_309)
              s_311
              (scalpello-sdk-fake-buffer--View.point s_309))))))
    (t (error "bottega: locate/match1286 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--locate/match1312 (a_312 _a_313 a_314)
  (cond
    ((null a_314) nil)
    ((consp a_314)
      (let* ((s_317 a_312) (s_319 (car a_314)))
        (list
          (scalpello-sdk-fake-buffer--Region.to
            (scalpello-sdk-fake-buffer--View.size s_317)
            (scalpello-sdk-fake-buffer--region-between
              (scalpello-sdk-fake-buffer--View.size s_317)
              s_319
              (scalpello-sdk-fake-buffer--View.point s_317))))))
    (t (error "bottega: locate/match1312 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--locate/match1338 (a_320 a_321 _a_322 _a_323 a_324)
  (cond
    ((null a_324) nil)
    ((consp a_324)
      (let* ((s_329 a_320) (s_330 a_321) (s_333 (car a_324)))
        (list
          (scalpello-sdk-fake-buffer--backward
            (scalpello-sdk-fake-buffer--View.size s_329)
            s_330
            s_333))))
    (t (error "bottega: locate/match1338 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--locate/match1370 (a_334 a_335 _a_336 _a_337 a_338)
  (cond
    ((null a_338) nil)
    ((consp a_338)
      (let* ((s_343 a_334) (s_344 a_335) (s_347 (car a_338)))
        (list
          (scalpello-sdk-fake-buffer--forward
            (scalpello-sdk-fake-buffer--View.size s_343)
            s_344
            s_347))))
    (t (error "bottega: locate/match1370 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--between/match1523/match1542 (a_348 _a_349 _a_350 a_351 a_352 a_353)
  (cond
    ((null a_353) nil)
    ((consp a_353)
      (let* ((s_359 a_348) (s_362 a_351) (s_363 a_352) (s_364 (car a_353)))
        (list
          (list
            'touch
            (scalpello-sdk-fake-buffer--View.size s_359)
            (scalpello-sdk-fake-buffer--region-between
              (scalpello-sdk-fake-buffer--View.size s_359)
              s_363
              s_364)
            s_362))))
    (t (error "bottega: between/match1523/match1542 has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--goes-first? (a_365 a_366 a_367)
  (let* ((s_368 a_365) (s_369 a_366) (s_370 a_367))
    (scalpello-sdk-fake-buffer--or
      (scalpello-sdk-fake-buffer--<?
        (scalpello-sdk-fake-buffer--start-of s_368 s_370)
        (scalpello-sdk-fake-buffer--start-of s_368 s_369))
      (scalpello-sdk-fake-buffer--and
        (scalpello-sdk-fake-buffer--nat=?
          (scalpello-sdk-fake-buffer--start-of s_368 s_370)
          (scalpello-sdk-fake-buffer--start-of s_368 s_369))
        (scalpello-sdk-fake-buffer--≤?
          (scalpello-sdk-fake-buffer--end-of s_368 s_370)
          (scalpello-sdk-fake-buffer--end-of s_368 s_369))))))

(defun scalpello-sdk-fake-buffer--and (a_371 a_372)
  (cond
    (a_371 (let* ((s_373 a_372)) s_373))
    ((not a_371) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--Touch.span (_a_375 a_376)
  (cond
    ((and (consp a_376) (eq (car a_376) 'touch)) (let* ((s_378 (nth 2 a_376))) s_378))
    (t (error "bottega: Touch.span has no case for these arguments"))))

(defun scalpello-sdk-fake-buffer--backward (a_380 a_381 a_382)
  (let* ((s_383 a_380) (s_384 a_381) (s_385 a_382))
    (scalpello-sdk-fake-buffer--within
      s_383
      (scalpello-sdk-fake-buffer--∸ (scalpello-sdk-fake-buffer--Pos.offset s_383 s_385) s_384))))

(defun scalpello-sdk-fake-buffer--forward (a_386 a_387 a_388)
  (let* ((s_389 a_386) (s_390 a_387) (s_391 a_388))
    (scalpello-sdk-fake-buffer--within
      s_389
      (scalpello-sdk-fake-buffer--+ (scalpello-sdk-fake-buffer--Pos.offset s_389 s_391) s_390))))

(defun scalpello-sdk-fake-buffer--<? (a_392 a_393) (< a_392 a_393))

(defun scalpello-sdk-fake-buffer--nat=? (a_394 a_395) (= a_394 a_395))

(defun scalpello-sdk-fake-buffer--or (a_396 a_397)
  (cond
    (a_396 t)
    ((not a_396) (let* ((s_399 a_397)) s_399))
    (t (error "bottega: or has no case for these arguments"))))

(provide 'scalpello-sdk-fake-buffer)
;;; scalpello-sdk-fake-buffer.el ends here
