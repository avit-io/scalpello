;;; scalpello-emacs-sessione.el --- compiled by bottega from sessione.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit sessione.rkt and compile it again with
;;   racket -l bottega/elisp -- sessione.rkt scalpello-emacs-sessione
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-emacs-sessione-con-risposta (a_1 a_2 a_3 a_4)
  (cond
    ((null a_4) (let* ((s_8 a_2)) (list 'giro s_8 nil)))
    ((consp a_4)
      (let* ((s_12 a_1) (s_13 a_2) (s_14 a_3) (s_15 (car a_4)))
        (list
          'giro
          (list
            'corsa
            (scalpello-emacs-sessione--Passo.modello
              (scalpello-emacs-sessione--app-risposta
                s_12
                (scalpello-emacs-sessione-Corsa.modello s_13)
                s_14
                s_15))
            (scalpello-emacs-sessione-Corsa.detti s_13))
          (scalpello-emacs-sessione--Passo.richieste
            (scalpello-emacs-sessione--app-risposta
              s_12
              (scalpello-emacs-sessione-Corsa.modello s_13)
              s_14
              s_15)))))
    (t (error "bottega: con-risposta has no case for these arguments"))))

(defun scalpello-emacs-sessione-un-giro (a_16 a_17 a_18 a_19)
  (cond
    ((and (consp a_19) (eq (car a_19) 'di))
      (let* ((s_24 a_18) (s_25 (nth 1 a_19)))
        (list
          'giro
          (list
            'corsa
            (scalpello-emacs-sessione-Corsa.modello s_24)
            (cons s_25 (scalpello-emacs-sessione-Corsa.detti s_24)))
          nil)))
    ((and (consp a_19) (eq (car a_19) 'chiama))
      (let* ((s_28 a_16) (s_29 a_17) (s_30 a_18) (s_31 (nth 1 a_19)) (s_32 (nth 2 a_19)) (s_33 (nth 3 a_19)))
        (scalpello-emacs-sessione-con-risposta
          s_28
          s_30
          s_31
          (funcall s_29 (list 'chiama s_31 s_32 s_33)))))
    ((and (consp a_19) (eq (car a_19) 'domanda))
      (let* ((s_36 a_16) (s_37 a_17) (s_38 a_18) (s_39 (nth 1 a_19)) (s_40 (nth 2 a_19)) (s_41 (nth 3 a_19)))
        (scalpello-emacs-sessione-con-risposta
          s_36
          s_38
          s_39
          (funcall s_37 (list 'domanda s_39 s_40 s_41)))))
    (t (error "bottega: un-giro has no case for these arguments"))))

(defun scalpello-emacs-sessione-smaltisci (a_42 a_43 a_44 a_45 a_46)
  (cond
    ((eql a_42 0) (let* ((s_51 a_45)) s_51))
    ((and (> a_42 0) (null a_46)) (let* ((s_58 a_45)) s_58))
    ((and (> a_42 0) (consp a_46))
      (let* ((s_61 (1- a_42)) (s_62 a_43) (s_63 a_44) (s_64 a_45) (s_65 (car a_46)) (s_66 (cdr a_46)))
        (scalpello-emacs-sessione-smaltisci
          s_61
          s_62
          s_63
          (scalpello-emacs-sessione-Giro.corsa
            (scalpello-emacs-sessione-un-giro s_62 s_63 s_64 s_65))
          (scalpello-emacs-sessione--++
            s_66
            (scalpello-emacs-sessione-Giro.nuove
              (scalpello-emacs-sessione-un-giro s_62 s_63 s_64 s_65))))))
    (t (error "bottega: smaltisci has no case for these arguments"))))

(defun scalpello-emacs-sessione-dopo-il-passo (a_67 a_68 a_69 a_70)
  (let* ((s_73 a_67) (s_74 a_68) (s_75 a_69) (s_76 a_70))
    (scalpello-emacs-sessione-smaltisci
      50
      s_73
      s_74
      (list 'corsa (scalpello-emacs-sessione--Passo.modello s_76) s_75)
      (scalpello-emacs-sessione--Passo.richieste s_76))))

(defun scalpello-emacs-sessione-prosegui (a_77 a_78 a_79 a_80)
  (cond
    ((null a_80) (let* ((s_85 a_79)) s_85))
    ((consp a_80)
      (let* ((s_88 a_77) (s_89 a_78) (s_90 a_79) (s_91 (car a_80)) (s_92 (cdr a_80)))
        (scalpello-emacs-sessione-prosegui
          s_88
          s_89
          (scalpello-emacs-sessione-dopo-il-passo
            s_88
            s_89
            (scalpello-emacs-sessione-Corsa.detti s_90)
            (scalpello-emacs-sessione--app-premuto
              s_88
              (scalpello-emacs-sessione-Corsa.modello s_90)
              s_91))
          s_92)))
    (t (error "bottega: prosegui has no case for these arguments"))))

(defun scalpello-emacs-sessione-in-fila (a_93)
  (cond
    ((null a_93) "")
    ((consp a_93)
      (let* ((s_94 (car a_93)) (s_95 (cdr a_93)))
        (scalpello-emacs-sessione--concat
          (scalpello-emacs-sessione-in-fila s_95)
          (scalpello-emacs-sessione--concat "\n» " s_94))))
    (t (error "bottega: in-fila has no case for these arguments"))))

(defun scalpello-emacs-sessione-racconto (a_96 a_97)
  (let* ((s_100 a_96) (s_101 a_97))
    (scalpello-emacs-sessione--concat
      (scalpello-emacs-sessione--testo-dello-schermo
        (scalpello-emacs-sessione--app-schermo
          s_100
          (scalpello-emacs-sessione-Corsa.modello s_101)))
      (scalpello-emacs-sessione-in-fila (scalpello-emacs-sessione-Corsa.detti s_101)))))

(defun scalpello-emacs-sessione-sessione (a_102 a_103 a_104)
  (let* ((s_107 a_102) (s_108 a_103) (s_109 a_104))
    (scalpello-emacs-sessione-racconto
      s_107
      (scalpello-emacs-sessione-prosegui
        s_107
        s_108
        (scalpello-emacs-sessione-dopo-il-passo
          s_107
          s_108
          nil
          (scalpello-emacs-sessione--app-avvio s_107))
        s_109))))

(defun scalpello-emacs-sessione-Corsa.detti (a_110)
  (cond
    ((and (consp a_110) (eq (car a_110) 'corsa)) (let* ((s_113 (nth 2 a_110))) s_113))
    (t (error "bottega: Corsa.detti has no case for these arguments"))))

(defun scalpello-emacs-sessione-Corsa.modello (a_114)
  (cond
    ((and (consp a_114) (eq (car a_114) 'corsa)) (let* ((s_116 (nth 1 a_114))) s_116))
    (t (error "bottega: Corsa.modello has no case for these arguments"))))

(defun scalpello-emacs-sessione-Giro.corsa (a_118)
  (cond
    ((and (consp a_118) (eq (car a_118) 'giro)) (let* ((s_120 (nth 1 a_118))) s_120))
    (t (error "bottega: Giro.corsa has no case for these arguments"))))

(defun scalpello-emacs-sessione-Giro.nuove (a_122)
  (cond
    ((and (consp a_122) (eq (car a_122) 'giro)) (let* ((s_125 (nth 2 a_122))) s_125))
    (t (error "bottega: Giro.nuove has no case for these arguments"))))

(defun scalpello-emacs-sessione--app-risposta (a_126 a_127 a_128 a_129)
  (let* ((s_132 a_126) (s_133 a_127) (s_134 a_128) (s_135 a_129))
    (funcall
      (funcall (scalpello-emacs-sessione--App.aggiorna s_132) s_133)
      (funcall (funcall (scalpello-emacs-sessione--App.dal-mondo s_132) s_134) s_135))))

(defun scalpello-emacs-sessione--Passo.modello (a_136)
  (cond
    ((and (consp a_136) (eq (car a_136) 'passo)) (let* ((s_138 (nth 1 a_136))) s_138))
    (t (error "bottega: Passo.modello has no case for these arguments"))))

(defun scalpello-emacs-sessione--Passo.richieste (a_140)
  (cond
    ((and (consp a_140) (eq (car a_140) 'passo)) (let* ((s_143 (nth 2 a_140))) s_143))
    (t (error "bottega: Passo.richieste has no case for these arguments"))))

(defun scalpello-emacs-sessione--++ (a_144 a_145)
  (cond
    ((null a_144) (let* ((s_147 a_145)) s_147))
    ((consp a_144)
      (let* ((s_149 (car a_144)) (s_150 (cdr a_144)) (s_151 a_145))
        (cons s_149 (scalpello-emacs-sessione--++ s_150 s_151))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-emacs-sessione--app-premuto (a_152 a_153 a_154)
  (let* ((s_157 a_152) (s_158 a_153) (s_159 a_154))
    (funcall (funcall (scalpello-emacs-sessione--App.aggiorna s_157) s_158) s_159)))

(defun scalpello-emacs-sessione--concat (a b) (concat a b))

(defun scalpello-emacs-sessione--app-schermo (a_162 a_163)
  (let* ((s_166 a_162) (s_167 a_163))
    (funcall (scalpello-emacs-sessione--App.mostra s_166) s_167)))

(defun scalpello-emacs-sessione--testo-dello-schermo (a_168)
  (let* ((s_170 a_168))
    (scalpello-emacs-sessione--concat
      (scalpello-emacs-sessione--Schermo.titolo s_170)
      (scalpello-emacs-sessione--scritte (scalpello-emacs-sessione--Schermo.righe s_170)))))

(defun scalpello-emacs-sessione--app-avvio (a_171)
  (let* ((s_174 a_171)) (scalpello-emacs-sessione--App.avvio s_174)))

(defun scalpello-emacs-sessione--App.dal-mondo (a_175)
  (cond
    ((and (consp a_175) (eq (car a_175) 'app)) (let* ((s_181 (nth 4 a_175))) s_181))
    (t (error "bottega: App.dal-mondo has no case for these arguments"))))

(defun scalpello-emacs-sessione--App.aggiorna (a_182)
  (cond
    ((and (consp a_182) (eq (car a_182) 'app)) (let* ((s_186 (nth 2 a_182))) s_186))
    (t (error "bottega: App.aggiorna has no case for these arguments"))))

(defun scalpello-emacs-sessione--App.mostra (a_189)
  (cond
    ((and (consp a_189) (eq (car a_189) 'app)) (let* ((s_194 (nth 3 a_189))) s_194))
    (t (error "bottega: App.mostra has no case for these arguments"))))

(defun scalpello-emacs-sessione--Schermo.titolo (a_196)
  (cond
    ((and (consp a_196) (eq (car a_196) 'schermo)) (let* ((s_198 (nth 1 a_196))) s_198))
    (t (error "bottega: Schermo.titolo has no case for these arguments"))))

(defun scalpello-emacs-sessione--Schermo.righe (a_201)
  (cond
    ((and (consp a_201) (eq (car a_201) 'schermo)) (let* ((s_204 (nth 2 a_201))) s_204))
    (t (error "bottega: Schermo.righe has no case for these arguments"))))

(defun scalpello-emacs-sessione--scritte (a_206)
  (cond
    ((null a_206) "")
    ((consp a_206)
      (let* ((s_209 (car a_206)) (s_210 (cdr a_206)))
        (scalpello-emacs-sessione--concat
          "\n"
          (scalpello-emacs-sessione--concat
            (scalpello-emacs-sessione--Riga.scritta s_209)
            (scalpello-emacs-sessione--scritte s_210)))))
    (t (error "bottega: scritte has no case for these arguments"))))

(defun scalpello-emacs-sessione--App.avvio (a_211)
  (cond
    ((and (consp a_211) (eq (car a_211) 'app)) (let* ((s_214 (nth 1 a_211))) s_214))
    (t (error "bottega: App.avvio has no case for these arguments"))))

(defun scalpello-emacs-sessione--Riga.scritta (a_218)
  (cond
    ((and (consp a_218) (eq (car a_218) 'riga)) (let* ((s_221 (nth 2 a_218))) s_221))
    (t (error "bottega: Riga.scritta has no case for these arguments"))))

(provide 'scalpello-emacs-sessione)
;;; scalpello-emacs-sessione.el ends here
