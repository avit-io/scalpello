;;; scalpello-sdk-command.el --- compiled by bottega from command.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit command.rkt and compile it again with
;;   racket -l bottega/elisp -- command.rkt scalpello-sdk-command
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   Plan.in-order : (∀ ((n Nat)) (Π ((%r (Plan n))) (So (apart? n (Plan.touches %r)))))

;;; Code:

(defun scalpello-sdk-command-observe (a_1 a_2 a_3 a_4 a_5)
  (let* ((s_6 a_1) (s_7 a_2) (s_8 a_3) (s_9 a_4) (s_10 a_5))
    (list
      'view
      s_6
      (scalpello-sdk-command--within s_6 s_7)
      (scalpello-sdk-command--observe/match1193 s_6 s_7 s_8 s_9 s_10 s_8)
      (scalpello-sdk-command--region-between
        s_6
        (scalpello-sdk-command--within s_6 s_9)
        (scalpello-sdk-command--within s_6 s_10)))))

(defun scalpello-sdk-command-locate (a_11 a_12)
  (cond
    ((and (consp a_12) (eq (car a_12) 'here))
      (let* ((s_13 a_11)) (list (scalpello-sdk-command-View.point s_13))))
    ((and (consp a_12) (eq (car a_12) 'at-top))
      (let* ((s_14 a_11))
        (list (scalpello-sdk-command--at-start (scalpello-sdk-command-View.size s_14)))))
    ((and (consp a_12) (eq (car a_12) 'at-bottom))
      (let* ((s_15 a_11))
        (list (scalpello-sdk-command--at-end (scalpello-sdk-command-View.size s_15)))))
    ((and (consp a_12) (eq (car a_12) 'line-start))
      (let* ((s_16 a_11))
        (list
          (scalpello-sdk-command--Region.from
            (scalpello-sdk-command-View.size s_16)
            (scalpello-sdk-command-View.line s_16)))))
    ((and (consp a_12) (eq (car a_12) 'line-end))
      (let* ((s_17 a_11))
        (list
          (scalpello-sdk-command--Region.to
            (scalpello-sdk-command-View.size s_17)
            (scalpello-sdk-command-View.line s_17)))))
    ((and (consp a_12) (eq (car a_12) 'region-start))
      (let* ((s_18 a_11))
        (scalpello-sdk-command--locate/match1286
          s_18
          (list 'region-start)
          (scalpello-sdk-command-View.mark s_18))))
    ((and (consp a_12) (eq (car a_12) 'region-end))
      (let* ((s_19 a_11))
        (scalpello-sdk-command--locate/match1312
          s_19
          (list 'region-end)
          (scalpello-sdk-command-View.mark s_19))))
    ((and (consp a_12) (eq (car a_12) 'before))
      (let* ((s_20 a_11) (s_21 (nth 1 a_12)) (s_22 (nth 2 a_12)))
        (scalpello-sdk-command--locate/match1338
          s_20
          s_21
          s_22
          (list 'before s_21 s_22)
          (scalpello-sdk-command-locate s_20 s_22))))
    ((and (consp a_12) (eq (car a_12) 'after))
      (let* ((s_23 a_11) (s_24 (nth 1 a_12)) (s_25 (nth 2 a_12)))
        (scalpello-sdk-command--locate/match1370
          s_23
          s_24
          s_25
          (list 'after s_24 s_25)
          (scalpello-sdk-command-locate s_23 s_25))))
    ((and (consp a_12) (eq (car a_12) 'chosen))
      (let* ((s_26 a_11) (s_27 (nth 1 a_12))) (list (funcall s_27 s_26))))
    (t (error "bottega: locate has no case for these arguments"))))

(defun scalpello-sdk-command-start-of (a_28 a_29)
  (let* ((s_30 a_28) (s_31 a_29))
    (scalpello-sdk-command--Pos.offset
      s_30
      (scalpello-sdk-command--Region.from s_30 (scalpello-sdk-command-Touch.span s_30 s_31)))))

(defun scalpello-sdk-command-end-of (a_32 a_33)
  (let* ((s_34 a_32) (s_35 a_33))
    (scalpello-sdk-command--Pos.offset
      s_34
      (scalpello-sdk-command--Region.to s_34 (scalpello-sdk-command-Touch.span s_34 s_35)))))

(defun scalpello-sdk-command-between (a_36 a_37 a_38 a_39)
  (let* ((s_40 a_36) (s_41 a_37) (s_42 a_38) (s_43 a_39))
    (scalpello-sdk-command--between/match1523
      s_40
      s_41
      s_42
      s_43
      (scalpello-sdk-command-locate s_40 s_41))))

(defun scalpello-sdk-command-touch-of (a_44 a_45)
  (cond
    ((and (consp a_45) (eq (car a_45) 'insert-at))
      (let* ((s_46 a_44) (s_47 (nth 1 a_45)) (s_48 (nth 2 a_45)))
        (scalpello-sdk-command-between s_46 s_47 s_47 s_48)))
    ((and (consp a_45) (eq (car a_45) 'delete-between))
      (let* ((s_49 a_44) (s_50 (nth 1 a_45)) (s_51 (nth 2 a_45)))
        (scalpello-sdk-command-between s_49 s_50 s_51 "")))
    ((and (consp a_45) (eq (car a_45) 'replace-between))
      (let* ((s_52 a_44) (s_53 (nth 1 a_45)) (s_54 (nth 2 a_45)) (s_55 (nth 3 a_45)))
        (scalpello-sdk-command-between s_52 s_53 s_54 s_55)))
    (t (error "bottega: touch-of has no case for these arguments"))))

(defun scalpello-sdk-command-and-then (_a_56 a_57 a_58)
  (cond
    ((and (consp a_57) (consp a_58))
      (let* ((s_60 (car a_57)) (s_61 (car a_58))) (list (cons s_60 s_61))))
    (t nil)))

(defun scalpello-sdk-command-touches-of (a_65 a_66)
  (cond
    ((null a_66) (list nil))
    ((consp a_66)
      (let* ((s_68 a_65) (s_69 (car a_66)) (s_70 (cdr a_66)))
        (scalpello-sdk-command-and-then
          (scalpello-sdk-command-View.size s_68)
          (scalpello-sdk-command-touch-of s_68 s_69)
          (scalpello-sdk-command-touches-of s_68 s_70))))
    (t (error "bottega: touches-of has no case for these arguments"))))

(defun scalpello-sdk-command-goes-first? (a_71 a_72 a_73)
  (let* ((s_74 a_71) (s_75 a_72) (s_76 a_73))
    (scalpello-sdk-command--or
      (scalpello-sdk-command--<?
        (scalpello-sdk-command-start-of s_74 s_76)
        (scalpello-sdk-command-start-of s_74 s_75))
      (scalpello-sdk-command--and
        (scalpello-sdk-command--nat=?
          (scalpello-sdk-command-start-of s_74 s_76)
          (scalpello-sdk-command-start-of s_74 s_75))
        (scalpello-sdk-command--≤?
          (scalpello-sdk-command-end-of s_74 s_76)
          (scalpello-sdk-command-end-of s_74 s_75))))))

(defun scalpello-sdk-command-insert-touch (a_77 a_78 a_79)
  (cond
    ((null a_79) (let* ((s_81 a_78)) (cons s_81 nil)))
    ((consp a_79)
      (let* ((s_82 a_77) (s_83 a_78) (s_84 (car a_79)) (s_85 (cdr a_79)))
        (if (scalpello-sdk-command-goes-first? s_82 s_83 s_84)
          (cons s_83 (cons s_84 s_85))
          (cons s_84 (scalpello-sdk-command-insert-touch s_82 s_83 s_85)))))
    (t (error "bottega: insert-touch has no case for these arguments"))))

(defun scalpello-sdk-command-sort-touches (a_86 a_87 a_88)
  (cond
    ((null a_88) (let* ((s_90 a_87)) s_90))
    ((consp a_88)
      (let* ((s_91 a_86) (s_92 a_87) (s_93 (car a_88)) (s_94 (cdr a_88)))
        (scalpello-sdk-command-sort-touches
          s_91
          (scalpello-sdk-command-insert-touch s_91 s_93 s_92)
          s_94)))
    (t (error "bottega: sort-touches has no case for these arguments"))))

(defun scalpello-sdk-command-apart-from? (a_95 a_96 a_97)
  (cond
    ((null a_97) t)
    ((consp a_97)
      (let* ((s_100 a_95) (s_101 a_96) (s_102 (car a_97)) (s_103 (cdr a_97)))
        (scalpello-sdk-command--and
          (scalpello-sdk-command--≤?
            (scalpello-sdk-command-end-of s_100 s_102)
            (scalpello-sdk-command-start-of s_100 s_101))
          (scalpello-sdk-command-apart-from? s_100 s_102 s_103))))
    (t (error "bottega: apart-from? has no case for these arguments"))))

(defun scalpello-sdk-command-apart? (a_104 a_105)
  (cond
    ((null a_105) t)
    ((consp a_105)
      (let* ((s_107 a_104) (s_108 (car a_105)) (s_109 (cdr a_105)))
        (scalpello-sdk-command-apart-from? s_107 s_108 s_109)))
    (t (error "bottega: apart? has no case for these arguments"))))

(defun scalpello-sdk-command-make-plan (a_110 a_111)
  (let* ((s_112 a_110) (s_113 a_111))
    (scalpello-sdk-command--decide
      (scalpello-sdk-command-apart? s_112 (scalpello-sdk-command-sort-touches s_112 nil s_113))
      (lambda (ok_114)
        (list (list 'plan s_112 (scalpello-sdk-command-sort-touches s_112 nil s_113) ok_114)))
      (lambda (_x_115) nil))))

(defun scalpello-sdk-command-raws (a_116 a_117)
  (cond
    ((null a_117) nil)
    ((consp a_117)
      (let* ((s_119 a_116) (s_120 (car a_117)) (s_121 (cdr a_117)))
        (cons
          (list
            'retouch
            (scalpello-sdk-command-start-of s_119 s_120)
            (scalpello-sdk-command-end-of s_119 s_120)
            (scalpello-sdk-command-Touch.new s_119 s_120))
          (scalpello-sdk-command-raws s_119 s_121))))
    (t (error "bottega: raws has no case for these arguments"))))

(defun scalpello-sdk-command-execute (a_122 a_123)
  (let* ((s_124 a_122) (s_125 a_123))
    (scalpello-sdk-command--execute/match1997
      s_124
      s_125
      (scalpello-sdk-command-touches-of s_125 s_124))))

(defun scalpello-sdk-command-Plan.touches (_a_126 a_127)
  (cond
    ((and (consp a_127) (eq (car a_127) 'plan)) (let* ((s_129 (nth 2 a_127))) s_129))
    (t (error "bottega: Plan.touches has no case for these arguments"))))

(defun scalpello-sdk-command-Touch.new (_a_131 a_132)
  (cond
    ((and (consp a_132) (eq (car a_132) 'touch)) (let* ((s_135 (nth 3 a_132))) s_135))
    (t (error "bottega: Touch.new has no case for these arguments"))))

(defun scalpello-sdk-command-Touch.span (_a_136 a_137)
  (cond
    ((and (consp a_137) (eq (car a_137) 'touch)) (let* ((s_139 (nth 2 a_137))) s_139))
    (t (error "bottega: Touch.span has no case for these arguments"))))

(defun scalpello-sdk-command-View.line (a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'view)) (let* ((s_145 (nth 4 a_141))) s_145))
    (t (error "bottega: View.line has no case for these arguments"))))

(defun scalpello-sdk-command-View.mark (a_146)
  (cond
    ((and (consp a_146) (eq (car a_146) 'view)) (let* ((s_149 (nth 3 a_146))) s_149))
    (t (error "bottega: View.mark has no case for these arguments"))))

(defun scalpello-sdk-command-View.point (a_151)
  (cond
    ((and (consp a_151) (eq (car a_151) 'view)) (let* ((s_153 (nth 2 a_151))) s_153))
    (t (error "bottega: View.point has no case for these arguments"))))

(defun scalpello-sdk-command-View.size (a_156)
  (cond
    ((and (consp a_156) (eq (car a_156) 'view)) (let* ((s_157 (nth 1 a_156))) s_157))
    (t (error "bottega: View.size has no case for these arguments"))))

(defun scalpello-sdk-command--within (a_161 a_162)
  (let* ((s_163 a_161) (s_164 a_162))
    (list 'pos s_163 (if (scalpello-sdk-command--≤? s_164 s_163) s_164 s_163) (list 'tt))))

(defun scalpello-sdk-command--observe/match1193 (a_165 _a_166 _a_167 _a_168 _a_169 a_170)
  (cond
    ((null a_170) nil)
    ((consp a_170)
      (let* ((s_176 a_165) (s_181 (car a_170)))
        (list (scalpello-sdk-command--within s_176 s_181))))
    (t (error "bottega: observe/match1193 has no case for these arguments"))))

(defun scalpello-sdk-command--region-between (a_182 a_183 a_184)
  (let* ((s_185 a_182) (s_186 a_183) (s_187 a_184))
    (scalpello-sdk-command--decide
      (scalpello-sdk-command--≤?
        (scalpello-sdk-command--Pos.offset s_185 s_186)
        (scalpello-sdk-command--Pos.offset s_185 s_187))
      (lambda (o_188) (list 'region s_185 s_186 s_187 o_188))
      (lambda (_no_189) (list 'region s_185 s_187 s_186 (list 'tt))))))

(defun scalpello-sdk-command--at-start (a_190)
  (let* ((s_191 a_190)) (list 'pos s_191 0 (list 'tt))))

(defun scalpello-sdk-command--at-end (a_192)
  (let* ((s_193 a_192)) (list 'pos s_193 s_193 (list 'tt))))

(defun scalpello-sdk-command--Region.from (_a_194 a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'region)) (let* ((s_197 (nth 2 a_195))) s_197))
    (t (error "bottega: Region.from has no case for these arguments"))))

(defun scalpello-sdk-command--Region.to (_a_200 a_201)
  (cond
    ((and (consp a_201) (eq (car a_201) 'region)) (let* ((s_204 (nth 3 a_201))) s_204))
    (t (error "bottega: Region.to has no case for these arguments"))))

(defun scalpello-sdk-command--locate/match1286 (a_206 _a_207 a_208)
  (cond
    ((null a_208) nil)
    ((consp a_208)
      (let* ((s_211 a_206) (s_213 (car a_208)))
        (list
          (scalpello-sdk-command--Region.from
            (scalpello-sdk-command-View.size s_211)
            (scalpello-sdk-command--region-between
              (scalpello-sdk-command-View.size s_211)
              s_213
              (scalpello-sdk-command-View.point s_211))))))
    (t (error "bottega: locate/match1286 has no case for these arguments"))))

(defun scalpello-sdk-command--locate/match1312 (a_214 _a_215 a_216)
  (cond
    ((null a_216) nil)
    ((consp a_216)
      (let* ((s_219 a_214) (s_221 (car a_216)))
        (list
          (scalpello-sdk-command--Region.to
            (scalpello-sdk-command-View.size s_219)
            (scalpello-sdk-command--region-between
              (scalpello-sdk-command-View.size s_219)
              s_221
              (scalpello-sdk-command-View.point s_219))))))
    (t (error "bottega: locate/match1312 has no case for these arguments"))))

(defun scalpello-sdk-command--locate/match1338 (a_222 a_223 _a_224 _a_225 a_226)
  (cond
    ((null a_226) nil)
    ((consp a_226)
      (let* ((s_231 a_222) (s_232 a_223) (s_235 (car a_226)))
        (list
          (scalpello-sdk-command--backward (scalpello-sdk-command-View.size s_231) s_232 s_235))))
    (t (error "bottega: locate/match1338 has no case for these arguments"))))

(defun scalpello-sdk-command--locate/match1370 (a_236 a_237 _a_238 _a_239 a_240)
  (cond
    ((null a_240) nil)
    ((consp a_240)
      (let* ((s_245 a_236) (s_246 a_237) (s_249 (car a_240)))
        (list
          (scalpello-sdk-command--forward (scalpello-sdk-command-View.size s_245) s_246 s_249))))
    (t (error "bottega: locate/match1370 has no case for these arguments"))))

(defun scalpello-sdk-command--Pos.offset (_a_250 a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'pos)) (let* ((s_253 (nth 2 a_251))) s_253))
    (t (error "bottega: Pos.offset has no case for these arguments"))))

(defun scalpello-sdk-command--between/match1523 (a_255 a_256 a_257 a_258 a_259)
  (cond
    ((null a_259) nil)
    ((consp a_259)
      (let* ((s_264 a_255) (s_265 a_256) (s_266 a_257) (s_267 a_258) (s_268 (car a_259)))
        (scalpello-sdk-command--between/match1523/match1542
          s_264
          s_265
          s_266
          s_267
          s_268
          (scalpello-sdk-command-locate s_264 s_266))))
    (t (error "bottega: between/match1523 has no case for these arguments"))))

(defun scalpello-sdk-command--<? (a_269 a_270) (< a_269 a_270))

(defun scalpello-sdk-command--nat=? (a_271 a_272) (= a_271 a_272))

(defun scalpello-sdk-command--≤? (a_273 a_274) (<= a_273 a_274))

(defun scalpello-sdk-command--and (a_275 a_276)
  (cond
    (a_275 (let* ((s_277 a_276)) s_277))
    ((not a_275) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-sdk-command--or (a_279 a_280)
  (cond
    (a_279 t)
    ((not a_279) (let* ((s_282 a_280)) s_282))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-sdk-command--decide (a_283 a_284 a_285)
  (cond
    (a_283 (let* ((s_287 a_284)) (funcall s_287 (list 'tt))))
    ((not a_283) (let* ((s_291 a_285)) (funcall s_291 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-sdk-command--execute/match1997 (a_292 a_293 a_294)
  (cond
    ((null a_294) (cons (list 'message "no mark: there is no region") nil))
    ((consp a_294)
      (let* ((s_297 a_292) (s_298 a_293) (s_299 (car a_294)))
        (scalpello-sdk-command--execute/match1997/match2021
          s_297
          s_298
          s_299
          (scalpello-sdk-command-make-plan (scalpello-sdk-command-View.size s_298) s_299))))
    (t (error "bottega: execute/match1997 has no case for these arguments"))))

(defun scalpello-sdk-command--backward (a_300 a_301 a_302)
  (let* ((s_303 a_300) (s_304 a_301) (s_305 a_302))
    (scalpello-sdk-command--within
      s_303
      (scalpello-sdk-command--∸ (scalpello-sdk-command--Pos.offset s_303 s_305) s_304))))

(defun scalpello-sdk-command--forward (a_306 a_307 a_308)
  (let* ((s_309 a_306) (s_310 a_307) (s_311 a_308))
    (scalpello-sdk-command--within
      s_309
      (scalpello-sdk-command--+ (scalpello-sdk-command--Pos.offset s_309 s_311) s_310))))

(defun scalpello-sdk-command--between/match1523/match1542 (a_312 _a_313 _a_314 a_315 a_316 a_317)
  (cond
    ((null a_317) nil)
    ((consp a_317)
      (let* ((s_323 a_312) (s_326 a_315) (s_327 a_316) (s_328 (car a_317)))
        (list
          (list
            'touch
            (scalpello-sdk-command-View.size s_323)
            (scalpello-sdk-command--region-between
              (scalpello-sdk-command-View.size s_323)
              s_327
              s_328)
            s_326))))
    (t (error "bottega: between/match1523/match1542 has no case for these arguments"))))

(defun scalpello-sdk-command--execute/match1997/match2021 (_a_329 a_330 _a_331 a_332)
  (cond
    ((null a_332) (cons (list 'message "two edits touch the same span") nil))
    ((consp a_332)
      (let* ((s_337 a_330) (s_339 (car a_332)))
        (scalpello-sdk-command-raws
          (scalpello-sdk-command-View.size s_337)
          (scalpello-sdk-command-Plan.touches (scalpello-sdk-command-View.size s_337) s_339))))
    (t (error "bottega: execute/match1997/match2021 has no case for these arguments"))))

(defun scalpello-sdk-command--∸ (a_340 a_341) (max 0 (- a_340 a_341)))

(defun scalpello-sdk-command--+ (a_342 a_343) (+ a_342 a_343))

(provide 'scalpello-sdk-command)
;;; scalpello-sdk-command.el ends here
