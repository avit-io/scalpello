;;; scalpello-emacs-comando.el --- compiled by bottega from comando.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit comando.rkt and compile it again with
;;   racket -l bottega/elisp -- comando.rkt scalpello-emacs-comando
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   Piano.in-ordine : (∀ ((n Nat)) (Π ((%r (Piano n))) (So (separati? n (Piano.ritocchi %r)))))

;;; Code:

(defun scalpello-emacs-comando-osserva (a_1 a_2 a_3 a_4 a_5)
  (let* ((s_6 a_1) (s_7 a_2) (s_8 a_3) (s_9 a_4) (s_10 a_5))
    (list
      'vista
      s_6
      (scalpello-emacs-comando--entro s_6 s_7)
      (scalpello-emacs-comando--osserva/match1193 s_6 s_7 s_8 s_9 s_10 s_8)
      (scalpello-emacs-comando--regione-fra
        s_6
        (scalpello-emacs-comando--entro s_6 s_9)
        (scalpello-emacs-comando--entro s_6 s_10)))))

(defun scalpello-emacs-comando-dove (a_11 a_12)
  (cond
    ((and (consp a_12) (eq (car a_12) 'qui))
      (let* ((s_13 a_11)) (list (scalpello-emacs-comando-Vista.punto s_13))))
    ((and (consp a_12) (eq (car a_12) 'in-testa))
      (let* ((s_14 a_11))
        (list (scalpello-emacs-comando--inizio (scalpello-emacs-comando-Vista.taglia s_14)))))
    ((and (consp a_12) (eq (car a_12) 'in-fondo))
      (let* ((s_15 a_11))
        (list (scalpello-emacs-comando--fine (scalpello-emacs-comando-Vista.taglia s_15)))))
    ((and (consp a_12) (eq (car a_12) 'inizio-riga))
      (let* ((s_16 a_11))
        (list
          (scalpello-emacs-comando--Regione.da
            (scalpello-emacs-comando-Vista.taglia s_16)
            (scalpello-emacs-comando-Vista.riga s_16)))))
    ((and (consp a_12) (eq (car a_12) 'fine-riga))
      (let* ((s_17 a_11))
        (list
          (scalpello-emacs-comando--Regione.a
            (scalpello-emacs-comando-Vista.taglia s_17)
            (scalpello-emacs-comando-Vista.riga s_17)))))
    ((and (consp a_12) (eq (car a_12) 'inizio-regione))
      (let* ((s_18 a_11))
        (scalpello-emacs-comando--dove/match1286
          s_18
          (list 'inizio-regione)
          (scalpello-emacs-comando-Vista.segno s_18))))
    ((and (consp a_12) (eq (car a_12) 'fine-regione))
      (let* ((s_19 a_11))
        (scalpello-emacs-comando--dove/match1312
          s_19
          (list 'fine-regione)
          (scalpello-emacs-comando-Vista.segno s_19))))
    ((and (consp a_12) (eq (car a_12) 'prima))
      (let* ((s_20 a_11) (s_21 (nth 1 a_12)) (s_22 (nth 2 a_12)))
        (scalpello-emacs-comando--dove/match1338
          s_20
          s_21
          s_22
          (list 'prima s_21 s_22)
          (scalpello-emacs-comando-dove s_20 s_22))))
    ((and (consp a_12) (eq (car a_12) 'dopo))
      (let* ((s_23 a_11) (s_24 (nth 1 a_12)) (s_25 (nth 2 a_12)))
        (scalpello-emacs-comando--dove/match1370
          s_23
          s_24
          s_25
          (list 'dopo s_24 s_25)
          (scalpello-emacs-comando-dove s_23 s_25))))
    ((and (consp a_12) (eq (car a_12) 'scelto))
      (let* ((s_26 a_11) (s_27 (nth 1 a_12))) (list (funcall s_27 s_26))))
    (t (error "bottega: dove has no case for these arguments"))))

(defun scalpello-emacs-comando-inizio-di (a_28 a_29)
  (let* ((s_30 a_28) (s_31 a_29))
    (scalpello-emacs-comando--Pos.scarto
      s_30
      (scalpello-emacs-comando--Regione.da
        s_30
        (scalpello-emacs-comando-Ritocco.tratto s_30 s_31)))))

(defun scalpello-emacs-comando-fine-di (a_32 a_33)
  (let* ((s_34 a_32) (s_35 a_33))
    (scalpello-emacs-comando--Pos.scarto
      s_34
      (scalpello-emacs-comando--Regione.a
        s_34
        (scalpello-emacs-comando-Ritocco.tratto s_34 s_35)))))

(defun scalpello-emacs-comando-fra (a_36 a_37 a_38 a_39)
  (let* ((s_40 a_36) (s_41 a_37) (s_42 a_38) (s_43 a_39))
    (scalpello-emacs-comando--fra/match1523
      s_40
      s_41
      s_42
      s_43
      (scalpello-emacs-comando-dove s_40 s_41))))

(defun scalpello-emacs-comando-ritocco-di (a_44 a_45)
  (cond
    ((and (consp a_45) (eq (car a_45) 'inserisci-a))
      (let* ((s_46 a_44) (s_47 (nth 1 a_45)) (s_48 (nth 2 a_45)))
        (scalpello-emacs-comando-fra s_46 s_47 s_47 s_48)))
    ((and (consp a_45) (eq (car a_45) 'cancella-fra))
      (let* ((s_49 a_44) (s_50 (nth 1 a_45)) (s_51 (nth 2 a_45)))
        (scalpello-emacs-comando-fra s_49 s_50 s_51 "")))
    ((and (consp a_45) (eq (car a_45) 'sostituisci-fra))
      (let* ((s_52 a_44) (s_53 (nth 1 a_45)) (s_54 (nth 2 a_45)) (s_55 (nth 3 a_45)))
        (scalpello-emacs-comando-fra s_52 s_53 s_54 s_55)))
    (t (error "bottega: ritocco-di has no case for these arguments"))))

(defun scalpello-emacs-comando-e-poi (_a_56 a_57 a_58)
  (cond
    ((and (consp a_57) (consp a_58))
      (let* ((s_60 (car a_57)) (s_61 (car a_58))) (list (cons s_60 s_61))))
    (t nil)))

(defun scalpello-emacs-comando-ritocchi-di (a_65 a_66)
  (cond
    ((null a_66) (list nil))
    ((consp a_66)
      (let* ((s_68 a_65) (s_69 (car a_66)) (s_70 (cdr a_66)))
        (scalpello-emacs-comando-e-poi
          (scalpello-emacs-comando-Vista.taglia s_68)
          (scalpello-emacs-comando-ritocco-di s_68 s_69)
          (scalpello-emacs-comando-ritocchi-di s_68 s_70))))
    (t (error "bottega: ritocchi-di has no case for these arguments"))))

(defun scalpello-emacs-comando-va-prima? (a_71 a_72 a_73)
  (let* ((s_74 a_71) (s_75 a_72) (s_76 a_73))
    (scalpello-emacs-comando--or
      (scalpello-emacs-comando--<?
        (scalpello-emacs-comando-inizio-di s_74 s_76)
        (scalpello-emacs-comando-inizio-di s_74 s_75))
      (scalpello-emacs-comando--and
        (scalpello-emacs-comando--nat=?
          (scalpello-emacs-comando-inizio-di s_74 s_76)
          (scalpello-emacs-comando-inizio-di s_74 s_75))
        (scalpello-emacs-comando--≤?
          (scalpello-emacs-comando-fine-di s_74 s_76)
          (scalpello-emacs-comando-fine-di s_74 s_75))))))

(defun scalpello-emacs-comando-metti (a_77 a_78 a_79)
  (cond
    ((null a_79) (let* ((s_81 a_78)) (cons s_81 nil)))
    ((consp a_79)
      (let* ((s_82 a_77) (s_83 a_78) (s_84 (car a_79)) (s_85 (cdr a_79)))
        (if (scalpello-emacs-comando-va-prima? s_82 s_83 s_84)
          (cons s_83 (cons s_84 s_85))
          (cons s_84 (scalpello-emacs-comando-metti s_82 s_83 s_85)))))
    (t (error "bottega: metti has no case for these arguments"))))

(defun scalpello-emacs-comando-ordina (a_86 a_87 a_88)
  (cond
    ((null a_88) (let* ((s_90 a_87)) s_90))
    ((consp a_88)
      (let* ((s_91 a_86) (s_92 a_87) (s_93 (car a_88)) (s_94 (cdr a_88)))
        (scalpello-emacs-comando-ordina
          s_91
          (scalpello-emacs-comando-metti s_91 s_93 s_92)
          s_94)))
    (t (error "bottega: ordina has no case for these arguments"))))

(defun scalpello-emacs-comando-separati-da? (a_95 a_96 a_97)
  (cond
    ((null a_97) t)
    ((consp a_97)
      (let* ((s_100 a_95) (s_101 a_96) (s_102 (car a_97)) (s_103 (cdr a_97)))
        (scalpello-emacs-comando--and
          (scalpello-emacs-comando--≤?
            (scalpello-emacs-comando-fine-di s_100 s_102)
            (scalpello-emacs-comando-inizio-di s_100 s_101))
          (scalpello-emacs-comando-separati-da? s_100 s_102 s_103))))
    (t (error "bottega: separati-da? has no case for these arguments"))))

(defun scalpello-emacs-comando-separati? (a_104 a_105)
  (cond
    ((null a_105) t)
    ((consp a_105)
      (let* ((s_107 a_104) (s_108 (car a_105)) (s_109 (cdr a_105)))
        (scalpello-emacs-comando-separati-da? s_107 s_108 s_109)))
    (t (error "bottega: separati? has no case for these arguments"))))

(defun scalpello-emacs-comando-pianifica (a_110 a_111)
  (let* ((s_112 a_110) (s_113 a_111))
    (scalpello-emacs-comando--decidi
      (scalpello-emacs-comando-separati? s_112 (scalpello-emacs-comando-ordina s_112 nil s_113))
      (lambda (ok_114)
        (list (list 'piano s_112 (scalpello-emacs-comando-ordina s_112 nil s_113) ok_114)))
      (lambda (_x_115) nil))))

(defun scalpello-emacs-comando-grezze (a_116 a_117)
  (cond
    ((null a_117) nil)
    ((consp a_117)
      (let* ((s_119 a_116) (s_120 (car a_117)) (s_121 (cdr a_117)))
        (cons
          (list
            'ritocca
            (scalpello-emacs-comando-inizio-di s_119 s_120)
            (scalpello-emacs-comando-fine-di s_119 s_120)
            (scalpello-emacs-comando-Ritocco.nuovo s_119 s_120))
          (scalpello-emacs-comando-grezze s_119 s_121))))
    (t (error "bottega: grezze has no case for these arguments"))))

(defun scalpello-emacs-comando-esegui (a_122 a_123)
  (let* ((s_124 a_122) (s_125 a_123))
    (scalpello-emacs-comando--esegui/match1997
      s_124
      s_125
      (scalpello-emacs-comando-ritocchi-di s_125 s_124))))

(defun scalpello-emacs-comando-Piano.ritocchi (_a_126 a_127)
  (cond
    ((and (consp a_127) (eq (car a_127) 'piano)) (let* ((s_129 (nth 2 a_127))) s_129))
    (t (error "bottega: Piano.ritocchi has no case for these arguments"))))

(defun scalpello-emacs-comando-Ritocco.nuovo (_a_131 a_132)
  (cond
    ((and (consp a_132) (eq (car a_132) 'ritocco)) (let* ((s_135 (nth 3 a_132))) s_135))
    (t (error "bottega: Ritocco.nuovo has no case for these arguments"))))

(defun scalpello-emacs-comando-Ritocco.tratto (_a_136 a_137)
  (cond
    ((and (consp a_137) (eq (car a_137) 'ritocco)) (let* ((s_139 (nth 2 a_137))) s_139))
    (t (error "bottega: Ritocco.tratto has no case for these arguments"))))

(defun scalpello-emacs-comando-Vista.punto (a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'vista)) (let* ((s_143 (nth 2 a_141))) s_143))
    (t (error "bottega: Vista.punto has no case for these arguments"))))

(defun scalpello-emacs-comando-Vista.riga (a_146)
  (cond
    ((and (consp a_146) (eq (car a_146) 'vista)) (let* ((s_150 (nth 4 a_146))) s_150))
    (t (error "bottega: Vista.riga has no case for these arguments"))))

(defun scalpello-emacs-comando-Vista.segno (a_151)
  (cond
    ((and (consp a_151) (eq (car a_151) 'vista)) (let* ((s_154 (nth 3 a_151))) s_154))
    (t (error "bottega: Vista.segno has no case for these arguments"))))

(defun scalpello-emacs-comando-Vista.taglia (a_156)
  (cond
    ((and (consp a_156) (eq (car a_156) 'vista)) (let* ((s_157 (nth 1 a_156))) s_157))
    (t (error "bottega: Vista.taglia has no case for these arguments"))))

(defun scalpello-emacs-comando--entro (a_161 a_162)
  (let* ((s_163 a_161) (s_164 a_162))
    (list 'pos s_163 (if (scalpello-emacs-comando--≤? s_164 s_163) s_164 s_163) (list 'tt))))

(defun scalpello-emacs-comando--osserva/match1193 (a_165 _a_166 _a_167 _a_168 _a_169 a_170)
  (cond
    ((null a_170) nil)
    ((consp a_170)
      (let* ((s_176 a_165) (s_181 (car a_170)))
        (list (scalpello-emacs-comando--entro s_176 s_181))))
    (t (error "bottega: osserva/match1193 has no case for these arguments"))))

(defun scalpello-emacs-comando--regione-fra (a_182 a_183 a_184)
  (let* ((s_185 a_182) (s_186 a_183) (s_187 a_184))
    (scalpello-emacs-comando--decidi
      (scalpello-emacs-comando--≤?
        (scalpello-emacs-comando--Pos.scarto s_185 s_186)
        (scalpello-emacs-comando--Pos.scarto s_185 s_187))
      (lambda (o_188) (list 'regione s_185 s_186 s_187 o_188))
      (lambda (_no_189) (list 'regione s_185 s_187 s_186 (list 'tt))))))

(defun scalpello-emacs-comando--inizio (a_190)
  (let* ((s_191 a_190)) (list 'pos s_191 0 (list 'tt))))

(defun scalpello-emacs-comando--fine (a_192)
  (let* ((s_193 a_192)) (list 'pos s_193 s_193 (list 'tt))))

(defun scalpello-emacs-comando--Regione.da (_a_194 a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'regione)) (let* ((s_197 (nth 2 a_195))) s_197))
    (t (error "bottega: Regione.da has no case for these arguments"))))

(defun scalpello-emacs-comando--Regione.a (_a_200 a_201)
  (cond
    ((and (consp a_201) (eq (car a_201) 'regione)) (let* ((s_204 (nth 3 a_201))) s_204))
    (t (error "bottega: Regione.a has no case for these arguments"))))

(defun scalpello-emacs-comando--dove/match1286 (a_206 _a_207 a_208)
  (cond
    ((null a_208) nil)
    ((consp a_208)
      (let* ((s_211 a_206) (s_213 (car a_208)))
        (list
          (scalpello-emacs-comando--Regione.da
            (scalpello-emacs-comando-Vista.taglia s_211)
            (scalpello-emacs-comando--regione-fra
              (scalpello-emacs-comando-Vista.taglia s_211)
              s_213
              (scalpello-emacs-comando-Vista.punto s_211))))))
    (t (error "bottega: dove/match1286 has no case for these arguments"))))

(defun scalpello-emacs-comando--dove/match1312 (a_214 _a_215 a_216)
  (cond
    ((null a_216) nil)
    ((consp a_216)
      (let* ((s_219 a_214) (s_221 (car a_216)))
        (list
          (scalpello-emacs-comando--Regione.a
            (scalpello-emacs-comando-Vista.taglia s_219)
            (scalpello-emacs-comando--regione-fra
              (scalpello-emacs-comando-Vista.taglia s_219)
              s_221
              (scalpello-emacs-comando-Vista.punto s_219))))))
    (t (error "bottega: dove/match1312 has no case for these arguments"))))

(defun scalpello-emacs-comando--dove/match1338 (a_222 a_223 _a_224 _a_225 a_226)
  (cond
    ((null a_226) nil)
    ((consp a_226)
      (let* ((s_231 a_222) (s_232 a_223) (s_235 (car a_226)))
        (list
          (scalpello-emacs-comando--indietro
            (scalpello-emacs-comando-Vista.taglia s_231)
            s_232
            s_235))))
    (t (error "bottega: dove/match1338 has no case for these arguments"))))

(defun scalpello-emacs-comando--dove/match1370 (a_236 a_237 _a_238 _a_239 a_240)
  (cond
    ((null a_240) nil)
    ((consp a_240)
      (let* ((s_245 a_236) (s_246 a_237) (s_249 (car a_240)))
        (list
          (scalpello-emacs-comando--avanti
            (scalpello-emacs-comando-Vista.taglia s_245)
            s_246
            s_249))))
    (t (error "bottega: dove/match1370 has no case for these arguments"))))

(defun scalpello-emacs-comando--Pos.scarto (_a_250 a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'pos)) (let* ((s_253 (nth 2 a_251))) s_253))
    (t (error "bottega: Pos.scarto has no case for these arguments"))))

(defun scalpello-emacs-comando--fra/match1523 (a_255 a_256 a_257 a_258 a_259)
  (cond
    ((null a_259) nil)
    ((consp a_259)
      (let* ((s_264 a_255) (s_265 a_256) (s_266 a_257) (s_267 a_258) (s_268 (car a_259)))
        (scalpello-emacs-comando--fra/match1523/match1542
          s_264
          s_265
          s_266
          s_267
          s_268
          (scalpello-emacs-comando-dove s_264 s_266))))
    (t (error "bottega: fra/match1523 has no case for these arguments"))))

(defun scalpello-emacs-comando--<? (a_269 a_270) (< a_269 a_270))

(defun scalpello-emacs-comando--nat=? (a_271 a_272) (= a_271 a_272))

(defun scalpello-emacs-comando--≤? (a_273 a_274) (<= a_273 a_274))

(defun scalpello-emacs-comando--and (a_275 a_276)
  (cond
    (a_275 (let* ((s_277 a_276)) s_277))
    ((not a_275) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-emacs-comando--or (a_279 a_280)
  (cond
    (a_279 t)
    ((not a_279) (let* ((s_282 a_280)) s_282))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-emacs-comando--decidi (a_283 a_284 a_285)
  (cond
    (a_283 (let* ((s_287 a_284)) (funcall s_287 (list 'tt))))
    ((not a_283) (let* ((s_291 a_285)) (funcall s_291 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(defun scalpello-emacs-comando--esegui/match1997 (a_292 a_293 a_294)
  (cond
    ((null a_294) (cons (list 'messaggio "manca il segno: non c'è una regione") nil))
    ((consp a_294)
      (let* ((s_297 a_292) (s_298 a_293) (s_299 (car a_294)))
        (scalpello-emacs-comando--esegui/match1997/match2021
          s_297
          s_298
          s_299
          (scalpello-emacs-comando-pianifica (scalpello-emacs-comando-Vista.taglia s_298) s_299))))
    (t (error "bottega: esegui/match1997 has no case for these arguments"))))

(defun scalpello-emacs-comando--indietro (a_300 a_301 a_302)
  (let* ((s_303 a_300) (s_304 a_301) (s_305 a_302))
    (scalpello-emacs-comando--entro
      s_303
      (scalpello-emacs-comando--∸ (scalpello-emacs-comando--Pos.scarto s_303 s_305) s_304))))

(defun scalpello-emacs-comando--avanti (a_306 a_307 a_308)
  (let* ((s_309 a_306) (s_310 a_307) (s_311 a_308))
    (scalpello-emacs-comando--entro
      s_309
      (scalpello-emacs-comando--+ (scalpello-emacs-comando--Pos.scarto s_309 s_311) s_310))))

(defun scalpello-emacs-comando--fra/match1523/match1542 (a_312 _a_313 _a_314 a_315 a_316 a_317)
  (cond
    ((null a_317) nil)
    ((consp a_317)
      (let* ((s_323 a_312) (s_326 a_315) (s_327 a_316) (s_328 (car a_317)))
        (list
          (list
            'ritocco
            (scalpello-emacs-comando-Vista.taglia s_323)
            (scalpello-emacs-comando--regione-fra
              (scalpello-emacs-comando-Vista.taglia s_323)
              s_327
              s_328)
            s_326))))
    (t (error "bottega: fra/match1523/match1542 has no case for these arguments"))))

(defun scalpello-emacs-comando--esegui/match1997/match2021 (_a_329 a_330 _a_331 a_332)
  (cond
    ((null a_332) (cons (list 'messaggio "due modifiche toccano lo stesso tratto") nil))
    ((consp a_332)
      (let* ((s_337 a_330) (s_339 (car a_332)))
        (scalpello-emacs-comando-grezze
          (scalpello-emacs-comando-Vista.taglia s_337)
          (scalpello-emacs-comando-Piano.ritocchi
            (scalpello-emacs-comando-Vista.taglia s_337)
            s_339))))
    (t (error "bottega: esegui/match1997/match2021 has no case for these arguments"))))

(defun scalpello-emacs-comando--∸ (a_340 a_341) (max 0 (- a_340 a_341)))

(defun scalpello-emacs-comando--+ (a_342 a_343) (+ a_342 a_343))

(provide 'scalpello-emacs-comando)
;;; scalpello-emacs-comando.el ends here
