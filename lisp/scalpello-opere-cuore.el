;;; scalpello-opere-cuore.el --- compiled by bottega from opere.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit opere.rkt and compile it again with
;;   racket -l bottega/elisp -- opere.rkt scalpello-opere-cuore
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   niente-latest : (≡ (immagine-da "api:latest") nothing)
;;   niente-senza-versione : (≡ (immagine-da "api") nothing)
;;   sotto-il-minimo : (≡ (ammesso? produzione servizio (stabile #:immagine api-142 #:presenza (attive 1))) false)
;;   con-la-pausa : (≡ (ammesso? produzione servizio (stabile #:immagine api-142 #:presenza (in-pausa "migrazione del database"))) true)
;;   non-senza-ragione : (≡ (ammesso? produzione servizio (stabile #:immagine api-142 #:presenza (in-pausa ""))) false)
;;   tutto-bene : (≡ (avvisi (negozio (attive 2) 2 (attive 2) 2)) nil)
;;   regge-l-altro : (≡ (avvisi (negozio (in-pausa "manutenzione") 0 (attive 2) 2)) nil)
;;   tempo-di-fermo : (≡ (avvisi (negozio (in-pausa "manutenzione") 0 (in-pausa "manutenzione") 0)) (:: "non promette «vendere»: in pausa cassa" nil))
;;   non-risponde : (≡ (avvisi (negozio (attive 2) 0 (attive 2) 0)) (:: "non mantiene «vendere»: non risponde cassa" nil))
;;   scalare-si-può : (≡ (giudica helm-semplice produzione servizio (stabile #:immagine api-142 #:presenza (attive 3)) (stabile #:immagine api-142 #:presenza (attive 4))) si-può)
;;   la-pausa-con-helm : (≡ (giudica helm-semplice produzione servizio (stabile #:immagine api-142 #:presenza (attive 3)) (stabile #:immagine api-142 #:presenza (in-pausa "manutenzione"))) (non-esprimibile "questo repository non sa dichiarare: la pausa"))
;;   la-pausa-in-casa : (≡ (giudica di-casa produzione servizio (stabile #:immagine api-142 #:presenza (attive 3)) (stabile #:immagine api-142 #:presenza (in-pausa "manutenzione"))) si-può)
;;   una-copia-sola : (≡ (giudica di-casa produzione servizio (stabile #:immagine api-142 #:presenza (attive 3)) (stabile #:immagine api-142 #:presenza (attive 1))) (vietato "qui servono almeno 2 copie; per scendere sotto si dichiara una pausa, con la sua ragione"))
;;   latest-dal-mondo : (≡ (giudica-i-dati di-casa "produzione" "servizio" tre-copie con-latest) (vietato "«api:latest» non si può dichiarare: serve un'immagine con una versione vera, non «latest»"))
;;   una-copia-dal-mondo : (≡ (giudica-i-dati di-casa "produzione" "servizio" tre-copie una-copia) (vietato "qui servono almeno 2 copie; per scendere sotto si dichiara una pausa, con la sua ragione"))
;;   in-prova-una-copia-va : (≡ (giudica-i-dati di-casa "prova" "servizio" tre-copie una-copia) si-può)
;;   Cambio.ammesso : (∀ ((a Ambiente)) (∀ ((g Genere)) (Π ((%r (Cambio a g))) (So (ammesso? a g (Cambio.nuovo %r))))))
;;   Immagine.vera : (Π ((%r Immagine)) (So (versione-vera? (Immagine.versione %r))))
;;   Scrittura.esprimibile : (∀ ((f Facoltà)) (∀ ((a Ambiente)) (∀ ((g Genere)) (∀ ((vecchio (Dichiarato g))) (Π ((%r (Scrittura f a g vecchio))) (So (esprimibile? f g vecchio (Cambio.nuovo (Scrittura.cambio %r)))))))))

;;; Code:

(defun scalpello-opere-cuore-versione-vera? (a_1)
  (let* ((s_2 a_1))
    (scalpello-opere-cuore--and
      (scalpello-opere-cuore--not (scalpello-opere-cuore--same? s_2 ""))
      (scalpello-opere-cuore--not (scalpello-opere-cuore--same? s_2 "latest")))))

(defun scalpello-opere-cuore-scritta (a_3)
  (let* ((s_4 a_3))
    (scalpello-opere-cuore--concat
      (scalpello-opere-cuore-Immagine.nome s_4)
      (scalpello-opere-cuore--concat ":" (scalpello-opere-cuore-Immagine.versione s_4)))))

(defun scalpello-opere-cuore-con-versione (a_5 a_6)
  (let* ((s_7 a_5) (s_8 a_6))
    (scalpello-opere-cuore--decidi
      (scalpello-opere-cuore-versione-vera? s_8)
      (lambda (sì_9) (list (list 'immagine s_7 s_8 sì_9)))
      (lambda (_x_10) nil))))

(defun scalpello-opere-cuore-immagine-dai-pezzi (a_11)
  (cond
    ((and (consp a_11) (consp (cdr a_11)) (null (cdr (cdr a_11))))
      (let* ((s_12 (car a_11)) (s_13 (car (cdr a_11))))
        (scalpello-opere-cuore-con-versione s_12 s_13)))
    (t nil)))

(defun scalpello-opere-cuore-immagine-da (a_15)
  (let* ((s_16 a_15))
    (scalpello-opere-cuore-immagine-dai-pezzi (scalpello-opere-cuore--split s_16 ":"))))

(defun scalpello-opere-cuore-salute-stabile (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-opere-cuore--salute-stabile/match1994
      s_19
      s_20
      (scalpello-opere-cuore-Stabile.presenza s_19))))

(defun scalpello-opere-cuore-salute-a-termine (a_21 a_22)
  (let* ((s_23 a_21) (s_24 a_22))
    (scalpello-opere-cuore--salute-a-termine/match2025
      s_23
      s_24
      (scalpello-opere-cuore-Corso.esito s_24))))

(defun scalpello-opere-cuore-salute-per-genere (a_25 a_26 a_27)
  (cond
    ((and (consp a_25) (eq (car a_25) 'servizio))
      (let* ((s_28 a_26) (s_29 a_27)) (scalpello-opere-cuore-salute-stabile s_28 s_29)))
    ((and (consp a_25) (eq (car a_25) 'worker))
      (let* ((s_30 a_26) (s_31 a_27)) (scalpello-opere-cuore-salute-stabile s_30 s_31)))
    ((and (consp a_25) (eq (car a_25) 'job))
      (let* ((s_32 a_26) (s_33 a_27)) (scalpello-opere-cuore-salute-a-termine s_32 s_33)))
    (t (error "bottega: salute-per-genere has no case for these arguments"))))

(defun scalpello-opere-cuore-salute (a_34)
  (let* ((s_35 a_34))
    (if (scalpello-opere-cuore-Componente.sincronizzato s_35)
      (scalpello-opere-cuore-salute-per-genere
        (scalpello-opere-cuore-Componente.genere s_35)
        (scalpello-opere-cuore-Componente.dichiarato s_35)
        (scalpello-opere-cuore-Componente.osservato s_35))
      (list 'da-sincronizzare))))

(defun scalpello-opere-cuore-minimo (a_36 a_37)
  (cond
    ((and (consp a_36) (eq (car a_36) 'produzione) (consp a_37) (eq (car a_37) 'servizio)) 2)
    ((and (consp a_36) (eq (car a_36) 'produzione) (consp a_37) (eq (car a_37) 'worker)) 1)
    (t 0)))

(defun scalpello-opere-cuore-presenza-ammessa? (a_40 a_41)
  (cond
    ((and (consp a_41) (eq (car a_41) 'attive))
      (let* ((s_42 a_40) (s_43 (nth 1 a_41))) (scalpello-opere-cuore--≤? s_42 s_43)))
    ((and (consp a_41) (eq (car a_41) 'in-pausa))
      (let* ((s_45 (nth 1 a_41)))
        (scalpello-opere-cuore--not (scalpello-opere-cuore--same? s_45 ""))))
    (t (error "bottega: presenza-ammessa? has no case for these arguments"))))

(defun scalpello-opere-cuore-ammesso? (a_46 a_47 a_48)
  (cond
    ((and (consp a_47) (eq (car a_47) 'servizio))
      (let* ((s_49 a_46) (s_50 a_48))
        (scalpello-opere-cuore-presenza-ammessa?
          (scalpello-opere-cuore-minimo s_49 (list 'servizio))
          (scalpello-opere-cuore-Stabile.presenza s_50))))
    ((and (consp a_47) (eq (car a_47) 'worker))
      (let* ((s_51 a_46) (s_52 a_48))
        (scalpello-opere-cuore-presenza-ammessa?
          (scalpello-opere-cuore-minimo s_51 (list 'worker))
          (scalpello-opere-cuore-Stabile.presenza s_52))))
    ((and (consp a_47) (eq (car a_47) 'job)) t)
    (t (error "bottega: ammesso? has no case for these arguments"))))

(defun scalpello-opere-cuore-cambio? (a_55 a_56 a_57)
  (let* ((s_58 a_55) (s_59 a_56) (s_60 a_57))
    (scalpello-opere-cuore--decidi
      (scalpello-opere-cuore-ammesso? s_58 s_59 s_60)
      (lambda (sì_61) (list (list 'cambio s_58 s_59 s_60 sì_61)))
      (lambda (_x_62) nil))))

(defun scalpello-opere-cuore-regola (a_63 a_64)
  (let* ((s_65 a_63) (s_66 a_64))
    (scalpello-opere-cuore--concat
      "qui servono almeno "
      (scalpello-opere-cuore--concat
        (scalpello-opere-cuore--show (scalpello-opere-cuore-minimo s_65 s_66))
        " copie; per scendere sotto si dichiara una pausa, con la sua ragione"))))

(defun scalpello-opere-cuore-dichiarato-attivo? (a_67 a_68)
  (cond
    ((and (consp a_67) (eq (car a_67) 'servizio))
      (let* ((s_69 a_68))
        (scalpello-opere-cuore--dichiarato-attivo?/match2336
          s_69
          (list 'servizio)
          (scalpello-opere-cuore-Stabile.presenza s_69))))
    ((and (consp a_67) (eq (car a_67) 'worker))
      (let* ((s_70 a_68))
        (scalpello-opere-cuore--dichiarato-attivo?/match2349
          s_70
          (list 'worker)
          (scalpello-opere-cuore-Stabile.presenza s_70))))
    ((and (consp a_67) (eq (car a_67) 'job))
      (let* ((s_71 a_68))
        (scalpello-opere-cuore--dichiarato-attivo?/match2362
          s_71
          (list 'job)
          (scalpello-opere-cuore-ATermine.pausa s_71))))
    (t (error "bottega: dichiarato-attivo? has no case for these arguments"))))

(defun scalpello-opere-cuore-osservato-vivo? (a_72 a_73)
  (cond
    ((and (consp a_72) (eq (car a_72) 'servizio))
      (let* ((s_74 a_73))
        (scalpello-opere-cuore--≤? 1 (scalpello-opere-cuore-Girano.pronte s_74))))
    ((and (consp a_72) (eq (car a_72) 'worker))
      (let* ((s_75 a_73))
        (scalpello-opere-cuore--≤? 1 (scalpello-opere-cuore-Girano.pronte s_75))))
    ((and (consp a_72) (eq (car a_72) 'job))
      (let* ((s_76 a_73))
        (scalpello-opere-cuore--osservato-vivo?/match2387
          s_76
          (list 'job)
          (scalpello-opere-cuore-Corso.esito s_76))))
    (t (error "bottega: osservato-vivo? has no case for these arguments"))))

(defun scalpello-opere-cuore-promesso? (a_77)
  (let* ((s_78 a_77))
    (scalpello-opere-cuore-dichiarato-attivo?
      (scalpello-opere-cuore-Componente.genere s_78)
      (scalpello-opere-cuore-Componente.dichiarato s_78))))

(defun scalpello-opere-cuore-mantenuto? (a_79)
  (let* ((s_80 a_79))
    (scalpello-opere-cuore-osservato-vivo?
      (scalpello-opere-cuore-Componente.genere s_80)
      (scalpello-opere-cuore-Componente.osservato s_80))))

(defun scalpello-opere-cuore-fra-questi? (a_81 a_82 a_83)
  (cond
    ((null a_83) nil)
    ((consp a_83)
      (let* ((s_86 a_81) (s_87 a_82) (s_88 (car a_83)) (s_89 (cdr a_83)))
        (scalpello-opere-cuore--or
          (scalpello-opere-cuore--and
            (scalpello-opere-cuore--same? s_87 (scalpello-opere-cuore-Componente.nome s_88))
            (funcall s_86 s_88))
          (scalpello-opere-cuore-fra-questi? s_86 s_87 s_89))))
    (t (error "bottega: fra-questi? has no case for these arguments"))))

(defun scalpello-opere-cuore-in-produzione? (a_90)
  (cond
    ((and (consp a_90) (eq (car a_90) 'produzione)) t)
    ((and (consp a_90) (eq (car a_90) 'prova)) nil)
    (t (error "bottega: in-produzione? has no case for these arguments"))))

(defun scalpello-opere-cuore-da-qualche-parte? (a_91 a_92 a_93)
  (cond
    ((null a_93) nil)
    ((consp a_93)
      (let* ((s_96 a_91) (s_97 a_92) (s_98 (car a_93)) (s_99 (cdr a_93)))
        (scalpello-opere-cuore--or
          (scalpello-opere-cuore--and
            (scalpello-opere-cuore-in-produzione?
              (scalpello-opere-cuore-Dispiegamento.ambiente s_98))
            (scalpello-opere-cuore-fra-questi?
              s_96
              s_97
              (scalpello-opere-cuore-Dispiegamento.componenti s_98)))
          (scalpello-opere-cuore-da-qualche-parte? s_96 s_97 s_99))))
    (t (error "bottega: da-qualche-parte? has no case for these arguments"))))

(defun scalpello-opere-cuore-tenendo (a_100 a_101 a_102)
  (cond
    (a_100 (let* ((s_103 a_101) (s_104 a_102)) (cons s_103 s_104)))
    ((not a_100) (let* ((s_106 a_102)) s_106))
    (t (error "bottega: tenendo has no case for these arguments"))))

(defun scalpello-opere-cuore-mancanti (a_107 a_108 a_109)
  (cond
    ((null a_108) nil)
    ((consp a_108)
      (let* ((s_112 a_107) (s_113 (car a_108)) (s_114 (cdr a_108)) (s_115 a_109))
        (scalpello-opere-cuore-tenendo
          (scalpello-opere-cuore--not
            (scalpello-opere-cuore-da-qualche-parte? s_112 s_113 s_115))
          s_113
          (scalpello-opere-cuore-mancanti s_112 s_114 s_115))))
    (t (error "bottega: mancanti has no case for these arguments"))))

(defun scalpello-opere-cuore-elenca (a_116)
  (cond
    ((null a_116) "")
    ((and (consp a_116) (null (cdr a_116))) (let* ((s_117 (car a_116))) s_117))
    ((consp a_116)
      (let* ((s_118 (car a_116)) (s_119 (cdr a_116)))
        (scalpello-opere-cuore--concat
          s_118
          (scalpello-opere-cuore--concat ", " (scalpello-opere-cuore-elenca s_119)))))
    (t (error "bottega: elenca has no case for these arguments"))))

(defun scalpello-opere-cuore-avviso-da (a_120 a_121 a_122)
  (cond
    ((and (null a_121) (null a_122)) nil)
    ((consp a_121)
      (let* ((s_124 a_120) (s_125 (car a_121)) (s_126 (cdr a_121)))
        (cons
          (scalpello-opere-cuore--concat
            "non promette «"
            (scalpello-opere-cuore--concat
              s_124
              (scalpello-opere-cuore--concat
                "»: in pausa "
                (scalpello-opere-cuore-elenca (cons s_125 s_126)))))
          nil)))
    ((and (null a_121) (consp a_122))
      (let* ((s_128 a_120) (s_129 (car a_122)) (s_130 (cdr a_122)))
        (cons
          (scalpello-opere-cuore--concat
            "non mantiene «"
            (scalpello-opere-cuore--concat
              s_128
              (scalpello-opere-cuore--concat
                "»: non risponde "
                (scalpello-opere-cuore-elenca (cons s_129 s_130)))))
          nil)))
    (t (error "bottega: avviso-da has no case for these arguments"))))

(defun scalpello-opere-cuore-avvisi-delle (a_131 a_132)
  (cond
    ((null a_131) nil)
    ((consp a_131)
      (let* ((s_134 (car a_131)) (s_135 (cdr a_131)) (s_136 a_132))
        (scalpello-opere-cuore--++
          (scalpello-opere-cuore-avviso-da
            (scalpello-opere-cuore-Capacità.nome s_134)
            (scalpello-opere-cuore-mancanti
              (lambda (a_137) (scalpello-opere-cuore-promesso? a_137))
              (scalpello-opere-cuore-Capacità.richiede s_134)
              s_136)
            (scalpello-opere-cuore-mancanti
              (lambda (a_138) (scalpello-opere-cuore-mantenuto? a_138))
              (scalpello-opere-cuore-Capacità.richiede s_134)
              s_136))
          (scalpello-opere-cuore-avvisi-delle s_135 s_136))))
    (t (error "bottega: avvisi-delle has no case for these arguments"))))

(defun scalpello-opere-cuore-avvisi (a_139)
  (let* ((s_140 a_139))
    (scalpello-opere-cuore-avvisi-delle
      (scalpello-opere-cuore-Opera.promette s_140)
      (scalpello-opere-cuore-Opera.dove s_140))))

(defun scalpello-opere-cuore-nome-dell-aspetto (a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'l-immagine)) "l'immagine")
    ((and (consp a_141) (eq (car a_141) 'le-copie)) "le copie")
    ((and (consp a_141) (eq (car a_141) 'la-pausa)) "la pausa")
    (t (error "bottega: nome-dell-aspetto has no case for these arguments"))))

(defun scalpello-opere-cuore-stesso-aspetto? (a_142 a_143)
  (cond
    ((and (consp a_142) (eq (car a_142) 'l-immagine) (consp a_143) (eq (car a_143) 'l-immagine))
      t)
    ((and (consp a_142) (eq (car a_142) 'le-copie) (consp a_143) (eq (car a_143) 'le-copie)) t)
    ((and (consp a_142) (eq (car a_142) 'la-pausa) (consp a_143) (eq (car a_143) 'la-pausa)) t)
    (t nil)))

(defun scalpello-opere-cuore-scrivibili (a_146 a_147)
  (cond
    ((and (consp a_147) (eq (car a_147) 'servizio))
      (let* ((s_148 a_146)) (scalpello-opere-cuore-Facoltà.del-servizio s_148)))
    ((and (consp a_147) (eq (car a_147) 'worker))
      (let* ((s_149 a_146)) (scalpello-opere-cuore-Facoltà.del-worker s_149)))
    ((and (consp a_147) (eq (car a_147) 'job))
      (let* ((s_150 a_146)) (scalpello-opere-cuore-Facoltà.del-job s_150)))
    (t (error "bottega: scrivibili has no case for these arguments"))))

(defun scalpello-opere-cuore-con (a_151 a_152 a_153)
  (cond
    (a_151 (let* ((s_154 a_152) (s_155 a_153)) (cons s_154 s_155)))
    ((not a_151) (let* ((s_157 a_153)) s_157))
    (t (error "bottega: con has no case for these arguments"))))

(defun scalpello-opere-cuore-presenza-toccata (a_158 a_159)
  (cond
    ((and (consp a_158) (eq (car a_158) 'attive) (consp a_159) (eq (car a_159) 'attive))
      (let* ((s_160 (nth 1 a_158)) (s_161 (nth 1 a_159)))
        (scalpello-opere-cuore-con
          (scalpello-opere-cuore--not (scalpello-opere-cuore--nat=? s_160 s_161))
          (list 'le-copie)
          nil)))
    ((and (consp a_158) (eq (car a_158) 'in-pausa) (consp a_159) (eq (car a_159) 'in-pausa))
      (let* ((s_162 (nth 1 a_158)) (s_163 (nth 1 a_159)))
        (scalpello-opere-cuore-con
          (scalpello-opere-cuore--not (scalpello-opere-cuore--same? s_162 s_163))
          (list 'la-pausa)
          nil)))
    ((and (consp a_158) (eq (car a_158) 'attive) (consp a_159) (eq (car a_159) 'in-pausa))
      (cons (list 'la-pausa) nil))
    ((and (consp a_158) (eq (car a_158) 'in-pausa) (consp a_159) (eq (car a_159) 'attive))
      (cons (list 'la-pausa) (cons (list 'le-copie) nil)))
    (t (error "bottega: presenza-toccata has no case for these arguments"))))

(defun scalpello-opere-cuore-stessa-immagine? (a_168 a_169)
  (let* ((s_170 a_168) (s_171 a_169))
    (scalpello-opere-cuore--same?
      (scalpello-opere-cuore-scritta s_170)
      (scalpello-opere-cuore-scritta s_171))))

(defun scalpello-opere-cuore-toccati-stabile (a_172 a_173)
  (let* ((s_174 a_172) (s_175 a_173))
    (scalpello-opere-cuore-con
      (scalpello-opere-cuore--not
        (scalpello-opere-cuore-stessa-immagine?
          (scalpello-opere-cuore-Stabile.immagine s_174)
          (scalpello-opere-cuore-Stabile.immagine s_175)))
      (list 'l-immagine)
      (scalpello-opere-cuore-presenza-toccata
        (scalpello-opere-cuore-Stabile.presenza s_174)
        (scalpello-opere-cuore-Stabile.presenza s_175)))))

(defun scalpello-opere-cuore-stessa-pausa? (a_176 a_177)
  (cond
    ((and (null a_176) (null a_177)) t)
    ((and (consp a_176) (consp a_177))
      (let* ((s_178 (car a_176)) (s_179 (car a_177)))
        (scalpello-opere-cuore--same? s_178 s_179)))
    (t nil)))

(defun scalpello-opere-cuore-toccati-a-termine (a_182 a_183)
  (let* ((s_184 a_182) (s_185 a_183))
    (scalpello-opere-cuore-con
      (scalpello-opere-cuore--not
        (scalpello-opere-cuore-stessa-immagine?
          (scalpello-opere-cuore-ATermine.immagine s_184)
          (scalpello-opere-cuore-ATermine.immagine s_185)))
      (list 'l-immagine)
      (scalpello-opere-cuore-con
        (scalpello-opere-cuore--not
          (scalpello-opere-cuore-stessa-pausa?
            (scalpello-opere-cuore-ATermine.pausa s_184)
            (scalpello-opere-cuore-ATermine.pausa s_185)))
        (list 'la-pausa)
        nil))))

(defun scalpello-opere-cuore-toccati (a_186 a_187 a_188)
  (cond
    ((and (consp a_186) (eq (car a_186) 'servizio))
      (let* ((s_189 a_187) (s_190 a_188)) (scalpello-opere-cuore-toccati-stabile s_189 s_190)))
    ((and (consp a_186) (eq (car a_186) 'worker))
      (let* ((s_191 a_187) (s_192 a_188)) (scalpello-opere-cuore-toccati-stabile s_191 s_192)))
    ((and (consp a_186) (eq (car a_186) 'job))
      (let* ((s_193 a_187) (s_194 a_188)) (scalpello-opere-cuore-toccati-a-termine s_193 s_194)))
    (t (error "bottega: toccati has no case for these arguments"))))

(defun scalpello-opere-cuore-fra-gli-aspetti? (a_195 a_196)
  (cond
    ((null a_196) nil)
    ((consp a_196)
      (let* ((s_198 a_195) (s_199 (car a_196)) (s_200 (cdr a_196)))
        (scalpello-opere-cuore--or
          (scalpello-opere-cuore-stesso-aspetto? s_198 s_199)
          (scalpello-opere-cuore-fra-gli-aspetti? s_198 s_200))))
    (t (error "bottega: fra-gli-aspetti? has no case for these arguments"))))

(defun scalpello-opere-cuore-fuori-facoltà (a_201 a_202 a_203 a_204)
  (let* ((s_205 a_201) (s_206 a_202) (s_207 a_203) (s_208 a_204))
    (scalpello-opere-cuore--filter
      (lambda (x_209)
        (scalpello-opere-cuore--not
          (scalpello-opere-cuore-fra-gli-aspetti?
            x_209
            (scalpello-opere-cuore-scrivibili s_205 s_206))))
      (scalpello-opere-cuore-toccati s_206 s_207 s_208))))

(defun scalpello-opere-cuore-nessuno? (a_210)
  (cond
    ((null a_210) t)
    ((consp a_210) nil)
    (t (error "bottega: nessuno? has no case for these arguments"))))

(defun scalpello-opere-cuore-esprimibile? (a_213 a_214 a_215 a_216)
  (let* ((s_217 a_213) (s_218 a_214) (s_219 a_215) (s_220 a_216))
    (scalpello-opere-cuore-nessuno?
      (scalpello-opere-cuore-fuori-facoltà s_217 s_218 s_219 s_220))))

(defun scalpello-opere-cuore-nomi-degli-aspetti (a_221)
  (cond
    ((null a_221) "")
    ((and (consp a_221) (null (cdr a_221)))
      (let* ((s_222 (car a_221))) (scalpello-opere-cuore-nome-dell-aspetto s_222)))
    ((consp a_221)
      (let* ((s_223 (car a_221)) (s_224 (cdr a_221)))
        (scalpello-opere-cuore--concat
          (scalpello-opere-cuore-nome-dell-aspetto s_223)
          (scalpello-opere-cuore--concat ", " (scalpello-opere-cuore-nomi-degli-aspetti s_224)))))
    (t (error "bottega: nomi-degli-aspetti has no case for these arguments"))))

(defun scalpello-opere-cuore-giudizio-su (a_225 a_226 a_227)
  (cond
    ((not a_225) (let* ((s_228 a_226)) (list 'vietato s_228)))
    ((and a_225 (null a_227)) (list 'si-può))
    ((and a_225 (consp a_227))
      (let* ((s_232 (car a_227)) (s_233 (cdr a_227)))
        (list
          'non-esprimibile
          (scalpello-opere-cuore--concat
            "questo repository non sa dichiarare: "
            (scalpello-opere-cuore-nomi-degli-aspetti (cons s_232 s_233))))))
    (t (error "bottega: giudizio-su has no case for these arguments"))))

(defun scalpello-opere-cuore-giudica (a_234 a_235 a_236 a_237 a_238)
  (let* ((s_239 a_234) (s_240 a_235) (s_241 a_236) (s_242 a_237) (s_243 a_238))
    (scalpello-opere-cuore-giudizio-su
      (scalpello-opere-cuore-ammesso? s_240 s_241 s_243)
      (scalpello-opere-cuore-regola s_240 s_241)
      (scalpello-opere-cuore-fuori-facoltà s_239 s_241 s_242 s_243))))

(defun scalpello-opere-cuore-immagine-letta (a_244 a_245)
  (cond
    ((consp a_245) (let* ((s_247 (car a_245))) (list 'letto s_247)))
    ((null a_245)
      (let* ((s_248 a_244))
        (list
          'illeggibile
          (scalpello-opere-cuore--concat
            "«"
            (scalpello-opere-cuore--concat
              s_248
              "» non si può dichiarare: serve un'immagine con una versione vera, non «latest»")))))
    (t (error "bottega: immagine-letta has no case for these arguments"))))

(defun scalpello-opere-cuore-con-presenza (a_249 a_250)
  (cond
    ((and (consp a_249) (eq (car a_249) 'letto))
      (let* ((s_251 (nth 1 a_249)) (s_252 a_250)) (list 'letto (list 'stabile s_251 s_252))))
    ((and (consp a_249) (eq (car a_249) 'illeggibile))
      (let* ((s_253 (nth 1 a_249))) (list 'illeggibile s_253)))
    (t (error "bottega: con-presenza has no case for these arguments"))))

(defun scalpello-opere-cuore-stabile-da (a_255)
  (cond
    ((and (consp a_255) (eq (car a_255) 'coppia) (consp (nth 1 a_255)) (eq (car (nth 1 a_255)) 'stringa) (consp (nth 2 a_255)) (eq (car (nth 2 a_255)) 'coppia) (consp (nth 1 (nth 2 a_255))) (eq (car (nth 1 (nth 2 a_255))) 'numero) (consp (nth 2 (nth 2 a_255))) (eq (car (nth 2 (nth 2 a_255))) 'nulla))
      (let* ((s_256 (nth 1 (nth 1 a_255))) (s_257 (nth 1 (nth 1 (nth 2 a_255)))))
        (scalpello-opere-cuore-con-presenza
          (scalpello-opere-cuore-immagine-letta s_256 (scalpello-opere-cuore-immagine-da s_256))
          (list 'attive s_257))))
    ((and (consp a_255) (eq (car a_255) 'coppia) (consp (nth 1 a_255)) (eq (car (nth 1 a_255)) 'stringa) (consp (nth 2 a_255)) (eq (car (nth 2 a_255)) 'coppia) (consp (nth 1 (nth 2 a_255))) (eq (car (nth 1 (nth 2 a_255))) 'stringa) (consp (nth 2 (nth 2 a_255))) (eq (car (nth 2 (nth 2 a_255))) 'nulla))
      (let* ((s_258 (nth 1 (nth 1 a_255))) (s_259 (nth 1 (nth 1 (nth 2 a_255)))))
        (scalpello-opere-cuore-con-presenza
          (scalpello-opere-cuore-immagine-letta s_258 (scalpello-opere-cuore-immagine-da s_258))
          (list 'in-pausa s_259))))
    (t
      (list
        'illeggibile
        "non ha la forma di un dichiarato: servono l'immagine e le copie, o la ragione della pausa"))))

(defun scalpello-opere-cuore-con-pausa (a_261 a_262)
  (cond
    ((and (consp a_261) (eq (car a_261) 'letto))
      (let* ((s_263 (nth 1 a_261)) (s_264 a_262)) (list 'letto (list 'aTermine s_263 s_264))))
    ((and (consp a_261) (eq (car a_261) 'illeggibile))
      (let* ((s_265 (nth 1 a_261))) (list 'illeggibile s_265)))
    (t (error "bottega: con-pausa has no case for these arguments"))))

(defun scalpello-opere-cuore-a-termine-da (a_267)
  (cond
    ((and (consp a_267) (eq (car a_267) 'coppia) (consp (nth 1 a_267)) (eq (car (nth 1 a_267)) 'stringa) (consp (nth 2 a_267)) (eq (car (nth 2 a_267)) 'nulla))
      (let* ((s_268 (nth 1 (nth 1 a_267))))
        (scalpello-opere-cuore-con-pausa
          (scalpello-opere-cuore-immagine-letta s_268 (scalpello-opere-cuore-immagine-da s_268))
          nil)))
    ((and (consp a_267) (eq (car a_267) 'coppia) (consp (nth 1 a_267)) (eq (car (nth 1 a_267)) 'stringa) (consp (nth 2 a_267)) (eq (car (nth 2 a_267)) 'coppia) (consp (nth 1 (nth 2 a_267))) (eq (car (nth 1 (nth 2 a_267))) 'stringa) (consp (nth 2 (nth 2 a_267))) (eq (car (nth 2 (nth 2 a_267))) 'nulla))
      (let* ((s_269 (nth 1 (nth 1 a_267))) (s_270 (nth 1 (nth 1 (nth 2 a_267)))))
        (scalpello-opere-cuore-con-pausa
          (scalpello-opere-cuore-immagine-letta s_269 (scalpello-opere-cuore-immagine-da s_269))
          (list s_270))))
    (t
      (list
        'illeggibile
        "non ha la forma del dichiarato di un job: serve l'immagine, e la ragione se è in pausa"))))

(defun scalpello-opere-cuore-dichiarato-da (a_272 a_273)
  (cond
    ((and (consp a_272) (eq (car a_272) 'servizio))
      (let* ((s_274 a_273)) (scalpello-opere-cuore-stabile-da s_274)))
    ((and (consp a_272) (eq (car a_272) 'worker))
      (let* ((s_275 a_273)) (scalpello-opere-cuore-stabile-da s_275)))
    ((and (consp a_272) (eq (car a_272) 'job))
      (let* ((s_276 a_273)) (scalpello-opere-cuore-a-termine-da s_276)))
    (t (error "bottega: dichiarato-da has no case for these arguments"))))

(defun scalpello-opere-cuore-girano-da (a_277)
  (cond
    ((and (consp a_277) (eq (car a_277) 'coppia) (consp (nth 1 a_277)) (eq (car (nth 1 a_277)) 'numero) (consp (nth 2 a_277)) (eq (car (nth 2 a_277)) 'coppia) (consp (nth 1 (nth 2 a_277))) (eq (car (nth 1 (nth 2 a_277))) 'stringa) (consp (nth 2 (nth 2 a_277))) (eq (car (nth 2 (nth 2 a_277))) 'nulla))
      (let* ((s_278 (nth 1 (nth 1 a_277))) (s_279 (nth 1 (nth 1 (nth 2 a_277)))))
        (list 'letto (list 'girano s_278 s_279))))
    (t
      (list
        'illeggibile
        "non ha la forma di un osservato: servono le copie pronte e l'immagine"))))

(defun scalpello-opere-cuore-esito-da (a_281)
  (let* ((s_282 a_281))
    (if (scalpello-opere-cuore--same? s_282 "riuscito")
      (list 'riuscito)
      (if (scalpello-opere-cuore--same? s_282 "fallito")
        (list 'fallito)
        (if (scalpello-opere-cuore--same? s_282 "in corso")
          (list 'in-corso)
          (list 'mai-partito))))))

(defun scalpello-opere-cuore-corso-da (a_283)
  (cond
    ((and (consp a_283) (eq (car a_283) 'coppia) (consp (nth 1 a_283)) (eq (car (nth 1 a_283)) 'stringa) (consp (nth 2 a_283)) (eq (car (nth 2 a_283)) 'coppia) (consp (nth 1 (nth 2 a_283))) (eq (car (nth 1 (nth 2 a_283))) 'stringa) (consp (nth 2 (nth 2 a_283))) (eq (car (nth 2 (nth 2 a_283))) 'nulla))
      (let* ((s_284 (nth 1 (nth 1 a_283))) (s_285 (nth 1 (nth 1 (nth 2 a_283)))))
        (list 'letto (list 'corso (scalpello-opere-cuore-esito-da s_284) s_285))))
    (t
      (list
        'illeggibile
        "non ha la forma dell'osservato di un job: servono l'esito e l'immagine"))))

(defun scalpello-opere-cuore-osservato-da (a_287 a_288)
  (cond
    ((and (consp a_287) (eq (car a_287) 'servizio))
      (let* ((s_289 a_288)) (scalpello-opere-cuore-girano-da s_289)))
    ((and (consp a_287) (eq (car a_287) 'worker))
      (let* ((s_290 a_288)) (scalpello-opere-cuore-girano-da s_290)))
    ((and (consp a_287) (eq (car a_287) 'job))
      (let* ((s_291 a_288)) (scalpello-opere-cuore-corso-da s_291)))
    (t (error "bottega: osservato-da has no case for these arguments"))))

(defun scalpello-opere-cuore-genere-da (a_292)
  (let* ((s_293 a_292))
    (if (scalpello-opere-cuore--same? s_293 "servizio")
      (list 'letto (list 'servizio))
      (if (scalpello-opere-cuore--same? s_293 "worker")
        (list 'letto (list 'worker))
        (if (scalpello-opere-cuore--same? s_293 "job")
          (list 'letto (list 'job))
          (list
            'illeggibile
            (scalpello-opere-cuore--concat
              "«"
              (scalpello-opere-cuore--concat s_293 "» non è un genere: servizio, worker o job"))))))))

(defun scalpello-opere-cuore-componente-letto (a_294 a_295 a_296 a_297 a_298)
  (cond
    ((and (consp a_296) (eq (car a_296) 'letto) (consp a_297) (eq (car a_297) 'letto) (consp a_298) (eq (car a_298) 'letto))
      (let* ((s_299 a_294) (s_300 a_295) (s_301 (nth 1 a_296)) (s_302 (nth 1 a_297)) (s_303 (nth 1 a_298)))
        (list
          'letto
          (list
            'componente
            s_299
            s_300
            s_301
            (scalpello-opere-cuore-nessuno? (scalpello-opere-cuore-toccati s_300 s_301 s_302))
            s_303))))
    ((and (consp a_296) (eq (car a_296) 'illeggibile))
      (let* ((s_304 a_294) (s_306 (nth 1 a_296)))
        (list
          'illeggibile
          (scalpello-opere-cuore--concat
            s_304
            (scalpello-opere-cuore--concat ", in git: " s_306)))))
    ((and (consp a_297) (eq (car a_297) 'illeggibile))
      (let* ((s_309 a_294) (s_312 (nth 1 a_297)))
        (list
          'illeggibile
          (scalpello-opere-cuore--concat
            s_309
            (scalpello-opere-cuore--concat ", sul cluster: " s_312)))))
    ((and (consp a_298) (eq (car a_298) 'illeggibile))
      (let* ((s_314 a_294) (s_318 (nth 1 a_298)))
        (list
          'illeggibile
          (scalpello-opere-cuore--concat
            s_314
            (scalpello-opere-cuore--concat ", osservato: " s_318)))))
    (t (error "bottega: componente-letto has no case for these arguments"))))

(defun scalpello-opere-cuore-del-genere (a_319 a_320 a_321 a_322 a_323)
  (cond
    ((and (consp a_320) (eq (car a_320) 'illeggibile))
      (let* ((s_324 a_319) (s_325 (nth 1 a_320)))
        (list
          'illeggibile
          (scalpello-opere-cuore--concat s_324 (scalpello-opere-cuore--concat ": " s_325)))))
    ((and (consp a_320) (eq (car a_320) 'letto))
      (let* ((s_329 a_319) (s_330 (nth 1 a_320)) (s_331 a_321) (s_332 a_322) (s_333 a_323))
        (scalpello-opere-cuore-componente-letto
          s_329
          s_330
          (scalpello-opere-cuore-dichiarato-da s_330 s_331)
          (scalpello-opere-cuore-dichiarato-da s_330 s_332)
          (scalpello-opere-cuore-osservato-da s_330 s_333))))
    (t (error "bottega: del-genere has no case for these arguments"))))

(defun scalpello-opere-cuore-leggi-componente (a_334 a_335 a_336 a_337 a_338)
  (let* ((s_339 a_334) (s_340 a_335) (s_341 a_336) (s_342 a_337) (s_343 a_338))
    (scalpello-opere-cuore-del-genere
      s_339
      (scalpello-opere-cuore-genere-da s_340)
      s_341
      s_342
      s_343)))

(defun scalpello-opere-cuore-salute-in-parole (a_344)
  (let* ((s_345 a_344))
    (scalpello-opere-cuore--salute-in-parole/match3576
      s_345
      (scalpello-opere-cuore-salute s_345))))

(defun scalpello-opere-cuore-ambiente-da (a_346)
  (let* ((s_347 a_346))
    (if (scalpello-opere-cuore--same? s_347 "produzione") (list 'produzione) (list 'prova))))

(defun scalpello-opere-cuore-in-cluster (a_348 a_349 a_350)
  (let* ((s_351 a_348) (s_352 a_349) (s_353 a_350))
    (list 'dispiegamento s_351 (scalpello-opere-cuore-ambiente-da s_352) s_353)))

(defun scalpello-opere-cuore-promessa-di (a_354 a_355)
  (let* ((s_356 a_354) (s_357 a_355)) (list 'capacità s_356 s_357)))

(defun scalpello-opere-cuore-opera-di (a_358 a_359 a_360)
  (let* ((s_361 a_358) (s_362 a_359) (s_363 a_360)) (list 'opera s_361 s_362 s_363)))

(defun scalpello-opere-cuore-aspetto-da (a_364)
  (let* ((s_365 a_364))
    (if (scalpello-opere-cuore--same? s_365 "immagine")
      (cons (list 'l-immagine) nil)
      (if (scalpello-opere-cuore--same? s_365 "copie")
        (cons (list 'le-copie) nil)
        (if (scalpello-opere-cuore--same? s_365 "pausa") (cons (list 'la-pausa) nil) nil)))))

(defun scalpello-opere-cuore-aspetti-da (a_366)
  (cond
    ((null a_366) nil)
    ((consp a_366)
      (let* ((s_367 (car a_366)) (s_368 (cdr a_366)))
        (scalpello-opere-cuore--++
          (scalpello-opere-cuore-aspetto-da s_367)
          (scalpello-opere-cuore-aspetti-da s_368))))
    (t (error "bottega: aspetti-da has no case for these arguments"))))

(defun scalpello-opere-cuore-facoltà-di (a_369 a_370 a_371)
  (let* ((s_372 a_369) (s_373 a_370) (s_374 a_371))
    (list
      'facoltà
      (scalpello-opere-cuore-aspetti-da s_372)
      (scalpello-opere-cuore-aspetti-da s_373)
      (scalpello-opere-cuore-aspetti-da s_374))))

(defun scalpello-opere-cuore-giudizio-letto (a_375 a_376 a_377 a_378 a_379)
  (cond
    ((and (consp a_378) (eq (car a_378) 'letto) (consp a_379) (eq (car a_379) 'letto))
      (let* ((s_380 a_375) (s_381 a_376) (s_382 a_377) (s_383 (nth 1 a_378)) (s_384 (nth 1 a_379)))
        (scalpello-opere-cuore-giudica s_380 s_381 s_382 s_383 s_384)))
    ((and (consp a_379) (eq (car a_379) 'illeggibile))
      (let* ((s_389 (nth 1 a_379))) (list 'vietato s_389)))
    ((and (consp a_378) (eq (car a_378) 'illeggibile))
      (let* ((s_393 (nth 1 a_378)))
        (list 'vietato (scalpello-opere-cuore--concat "ciò che c'è ora non si legge: " s_393))))
    (t (error "bottega: giudizio-letto has no case for these arguments"))))

(defun scalpello-opere-cuore-giudizio-del-genere (a_395 a_396 a_397 a_398 a_399)
  (cond
    ((and (consp a_397) (eq (car a_397) 'illeggibile))
      (let* ((s_402 (nth 1 a_397))) (list 'vietato s_402)))
    ((and (consp a_397) (eq (car a_397) 'letto))
      (let* ((s_405 a_395) (s_406 a_396) (s_407 (nth 1 a_397)) (s_408 a_398) (s_409 a_399))
        (scalpello-opere-cuore-giudizio-letto
          s_405
          s_406
          s_407
          (scalpello-opere-cuore-dichiarato-da s_407 s_408)
          (scalpello-opere-cuore-dichiarato-da s_407 s_409))))
    (t (error "bottega: giudizio-del-genere has no case for these arguments"))))

(defun scalpello-opere-cuore-giudica-i-dati (a_410 a_411 a_412 a_413 a_414)
  (let* ((s_415 a_410) (s_416 a_411) (s_417 a_412) (s_418 a_413) (s_419 a_414))
    (scalpello-opere-cuore-giudizio-del-genere
      s_415
      (scalpello-opere-cuore-ambiente-da s_416)
      (scalpello-opere-cuore-genere-da s_417)
      s_418
      s_419)))

(defun scalpello-opere-cuore-api-142 () (list 'immagine "api" "1.4.2" (list 'tt)))

(defun scalpello-opere-cuore-cassa-20 () (list 'immagine "cassa" "2.0" (list 'tt)))

(defun scalpello-opere-cuore-api-su (a_420 a_421)
  (let* ((s_422 a_420) (s_423 a_421))
    (list
      'componente
      "api"
      (list 'servizio)
      (list 'stabile (scalpello-opere-cuore-api-142) s_422)
      t
      (list 'girano s_423 "api:1.4.2"))))

(defun scalpello-opere-cuore-cassa-su (a_424 a_425)
  (let* ((s_426 a_424) (s_427 a_425))
    (list
      'componente
      "cassa"
      (list 'servizio)
      (list 'stabile (scalpello-opere-cuore-cassa-20) s_426)
      t
      (list 'girano s_427 "cassa:2.0"))))

(defun scalpello-opere-cuore-negozio (a_428 a_429 a_430 a_431)
  (let* ((s_432 a_428) (s_433 a_429) (s_434 a_430) (s_435 a_431))
    (list
      'opera
      "negozio"
      (cons (list 'capacità "vendere" (cons "api" (cons "cassa" nil))) nil)
      (cons
        (list
          'dispiegamento
          "prod-eu"
          (list 'produzione)
          (cons
            (scalpello-opere-cuore-api-su (list 'attive 3) 3)
            (cons (scalpello-opere-cuore-cassa-su s_432 s_433) nil)))
        (cons
          (list
            'dispiegamento
            "prod-us"
            (list 'produzione)
            (cons
              (scalpello-opere-cuore-api-su (list 'attive 3) 3)
              (cons (scalpello-opere-cuore-cassa-su s_434 s_435) nil)))
          nil)))))

(defun scalpello-opere-cuore-helm-semplice ()
  (list
    'facoltà
    (cons (list 'l-immagine) (cons (list 'le-copie) nil))
    (cons (list 'l-immagine) (cons (list 'le-copie) nil))
    (cons (list 'l-immagine) nil)))

(defun scalpello-opere-cuore-di-casa ()
  (list
    'facoltà
    (cons (list 'l-immagine) (cons (list 'le-copie) (cons (list 'la-pausa) nil)))
    (cons (list 'l-immagine) (cons (list 'le-copie) (cons (list 'la-pausa) nil)))
    (cons (list 'l-immagine) (cons (list 'la-pausa) nil))))

(defun scalpello-opere-cuore-tre-copie ()
  (list 'coppia (list 'stringa "api:1.4.2") (list 'coppia (list 'numero 3) (list 'nulla))))

(defun scalpello-opere-cuore-una-copia ()
  (list 'coppia (list 'stringa "api:1.4.2") (list 'coppia (list 'numero 1) (list 'nulla))))

(defun scalpello-opere-cuore-con-latest ()
  (list 'coppia (list 'stringa "api:latest") (list 'coppia (list 'numero 3) (list 'nulla))))

(defun scalpello-opere-cuore-ATermine.immagine (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'aTermine)) (let* ((s_437 (nth 1 a_436))) s_437))
    (t (error "bottega: ATermine.immagine has no case for these arguments"))))

(defun scalpello-opere-cuore-ATermine.pausa (a_439)
  (cond
    ((and (consp a_439) (eq (car a_439) 'aTermine)) (let* ((s_441 (nth 2 a_439))) s_441))
    (t (error "bottega: ATermine.pausa has no case for these arguments"))))

(defun scalpello-opere-cuore-Ambiente.name (a_442)
  (cond
    ((and (consp a_442) (eq (car a_442) 'produzione)) "produzione")
    ((and (consp a_442) (eq (car a_442) 'prova)) "prova")
    (t (error "bottega: Ambiente.name has no case for these arguments"))))

(defun scalpello-opere-cuore-Aspetto.name (a_443)
  (cond
    ((and (consp a_443) (eq (car a_443) 'l-immagine)) "l-immagine")
    ((and (consp a_443) (eq (car a_443) 'le-copie)) "le-copie")
    ((and (consp a_443) (eq (car a_443) 'la-pausa)) "la-pausa")
    (t (error "bottega: Aspetto.name has no case for these arguments"))))

(defun scalpello-opere-cuore-Cambio.nuovo (_a_444 _a_445 a_446)
  (cond
    ((and (consp a_446) (eq (car a_446) 'cambio)) (let* ((s_449 (nth 3 a_446))) s_449))
    (t (error "bottega: Cambio.nuovo has no case for these arguments"))))

(defun scalpello-opere-cuore-Capacità.nome (a_451)
  (cond
    ((and (consp a_451) (eq (car a_451) 'capacità)) (let* ((s_452 (nth 1 a_451))) s_452))
    (t (error "bottega: Capacità.nome has no case for these arguments"))))

(defun scalpello-opere-cuore-Capacità.richiede (a_454)
  (cond
    ((and (consp a_454) (eq (car a_454) 'capacità)) (let* ((s_456 (nth 2 a_454))) s_456))
    (t (error "bottega: Capacità.richiede has no case for these arguments"))))

(defun scalpello-opere-cuore-Componente.dichiarato (a_457)
  (cond
    ((and (consp a_457) (eq (car a_457) 'componente)) (let* ((s_460 (nth 3 a_457))) s_460))
    (t (error "bottega: Componente.dichiarato has no case for these arguments"))))

(defun scalpello-opere-cuore-Componente.genere (a_463)
  (cond
    ((and (consp a_463) (eq (car a_463) 'componente)) (let* ((s_465 (nth 2 a_463))) s_465))
    (t (error "bottega: Componente.genere has no case for these arguments"))))

(defun scalpello-opere-cuore-Componente.nome (a_469)
  (cond
    ((and (consp a_469) (eq (car a_469) 'componente)) (let* ((s_470 (nth 1 a_469))) s_470))
    (t (error "bottega: Componente.nome has no case for these arguments"))))

(defun scalpello-opere-cuore-Componente.osservato (a_475)
  (cond
    ((and (consp a_475) (eq (car a_475) 'componente)) (let* ((s_480 (nth 5 a_475))) s_480))
    (t (error "bottega: Componente.osservato has no case for these arguments"))))

(defun scalpello-opere-cuore-Componente.sincronizzato (a_481)
  (cond
    ((and (consp a_481) (eq (car a_481) 'componente)) (let* ((s_485 (nth 4 a_481))) s_485))
    (t (error "bottega: Componente.sincronizzato has no case for these arguments"))))

(defun scalpello-opere-cuore-Corso.esito (a_487)
  (cond
    ((and (consp a_487) (eq (car a_487) 'corso)) (let* ((s_488 (nth 1 a_487))) s_488))
    (t (error "bottega: Corso.esito has no case for these arguments"))))

(defun scalpello-opere-cuore-Corso.immagine (a_490)
  (cond
    ((and (consp a_490) (eq (car a_490) 'corso)) (let* ((s_492 (nth 2 a_490))) s_492))
    (t (error "bottega: Corso.immagine has no case for these arguments"))))

(defun scalpello-opere-cuore-Dispiegamento.ambiente (a_493)
  (cond
    ((and (consp a_493) (eq (car a_493) 'dispiegamento)) (let* ((s_495 (nth 2 a_493))) s_495))
    (t (error "bottega: Dispiegamento.ambiente has no case for these arguments"))))

(defun scalpello-opere-cuore-Dispiegamento.cluster (a_497)
  (cond
    ((and (consp a_497) (eq (car a_497) 'dispiegamento)) (let* ((s_498 (nth 1 a_497))) s_498))
    (t (error "bottega: Dispiegamento.cluster has no case for these arguments"))))

(defun scalpello-opere-cuore-Dispiegamento.componenti (a_501)
  (cond
    ((and (consp a_501) (eq (car a_501) 'dispiegamento)) (let* ((s_504 (nth 3 a_501))) s_504))
    (t (error "bottega: Dispiegamento.componenti has no case for these arguments"))))

(defun scalpello-opere-cuore-Esito.name (a_505)
  (cond
    ((and (consp a_505) (eq (car a_505) 'mai-partito)) "mai-partito")
    ((and (consp a_505) (eq (car a_505) 'in-corso)) "in-corso")
    ((and (consp a_505) (eq (car a_505) 'riuscito)) "riuscito")
    ((and (consp a_505) (eq (car a_505) 'fallito)) "fallito")
    (t (error "bottega: Esito.name has no case for these arguments"))))

(defun scalpello-opere-cuore-Facoltà.del-job (a_506)
  (cond
    ((and (consp a_506) (eq (car a_506) 'facoltà)) (let* ((s_509 (nth 3 a_506))) s_509))
    (t (error "bottega: Facoltà.del-job has no case for these arguments"))))

(defun scalpello-opere-cuore-Facoltà.del-servizio (a_510)
  (cond
    ((and (consp a_510) (eq (car a_510) 'facoltà)) (let* ((s_511 (nth 1 a_510))) s_511))
    (t (error "bottega: Facoltà.del-servizio has no case for these arguments"))))

(defun scalpello-opere-cuore-Facoltà.del-worker (a_514)
  (cond
    ((and (consp a_514) (eq (car a_514) 'facoltà)) (let* ((s_516 (nth 2 a_514))) s_516))
    (t (error "bottega: Facoltà.del-worker has no case for these arguments"))))

(defun scalpello-opere-cuore-Genere.name (a_518)
  (cond
    ((and (consp a_518) (eq (car a_518) 'servizio)) "servizio")
    ((and (consp a_518) (eq (car a_518) 'worker)) "worker")
    ((and (consp a_518) (eq (car a_518) 'job)) "job")
    (t (error "bottega: Genere.name has no case for these arguments"))))

(defun scalpello-opere-cuore-Girano.immagine (a_519)
  (cond
    ((and (consp a_519) (eq (car a_519) 'girano)) (let* ((s_521 (nth 2 a_519))) s_521))
    (t (error "bottega: Girano.immagine has no case for these arguments"))))

(defun scalpello-opere-cuore-Girano.pronte (a_522)
  (cond
    ((and (consp a_522) (eq (car a_522) 'girano)) (let* ((s_523 (nth 1 a_522))) s_523))
    (t (error "bottega: Girano.pronte has no case for these arguments"))))

(defun scalpello-opere-cuore-Immagine.nome (a_525)
  (cond
    ((and (consp a_525) (eq (car a_525) 'immagine)) (let* ((s_526 (nth 1 a_525))) s_526))
    (t (error "bottega: Immagine.nome has no case for these arguments"))))

(defun scalpello-opere-cuore-Immagine.versione (a_529)
  (cond
    ((and (consp a_529) (eq (car a_529) 'immagine)) (let* ((s_531 (nth 2 a_529))) s_531))
    (t (error "bottega: Immagine.versione has no case for these arguments"))))

(defun scalpello-opere-cuore-Opera.dove (a_533)
  (cond
    ((and (consp a_533) (eq (car a_533) 'opera)) (let* ((s_536 (nth 3 a_533))) s_536))
    (t (error "bottega: Opera.dove has no case for these arguments"))))

(defun scalpello-opere-cuore-Opera.nome (a_537)
  (cond
    ((and (consp a_537) (eq (car a_537) 'opera)) (let* ((s_538 (nth 1 a_537))) s_538))
    (t (error "bottega: Opera.nome has no case for these arguments"))))

(defun scalpello-opere-cuore-Opera.promette (a_541)
  (cond
    ((and (consp a_541) (eq (car a_541) 'opera)) (let* ((s_543 (nth 2 a_541))) s_543))
    (t (error "bottega: Opera.promette has no case for these arguments"))))

(defun scalpello-opere-cuore-Salute.name (a_545)
  (cond
    ((and (consp a_545) (eq (car a_545) 'allineato)) "allineato")
    ((and (consp a_545) (eq (car a_545) 'fermo)) "fermo")
    ((and (consp a_545) (eq (car a_545) 'da-sincronizzare)) "da-sincronizzare")
    ((and (consp a_545) (eq (car a_545) 'in-convergenza)) "in-convergenza")
    ((and (consp a_545) (eq (car a_545) 'guasto)) "guasto")
    (t (error "bottega: Salute.name has no case for these arguments"))))

(defun scalpello-opere-cuore-Scrittura.cambio (_a_546 _a_547 _a_548 _a_549 a_550)
  (cond
    ((and (consp a_550) (eq (car a_550) 'scrittura)) (let* ((s_555 (nth 5 a_550))) s_555))
    (t (error "bottega: Scrittura.cambio has no case for these arguments"))))

(defun scalpello-opere-cuore-Stabile.immagine (a_557)
  (cond
    ((and (consp a_557) (eq (car a_557) 'stabile)) (let* ((s_558 (nth 1 a_557))) s_558))
    (t (error "bottega: Stabile.immagine has no case for these arguments"))))

(defun scalpello-opere-cuore-Stabile.presenza (a_560)
  (cond
    ((and (consp a_560) (eq (car a_560) 'stabile)) (let* ((s_562 (nth 2 a_560))) s_562))
    (t (error "bottega: Stabile.presenza has no case for these arguments"))))

(defun scalpello-opere-cuore--same? (a_563 a_564)
  (let* ((s_565 a_563) (s_566 a_564))
    (scalpello-opere-cuore--not (scalpello-opere-cuore--distinct? s_565 s_566))))

(defun scalpello-opere-cuore--not (a_567)
  (cond (a_567 nil) ((not a_567) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-opere-cuore--and (a_568 a_569)
  (cond
    (a_568 (let* ((s_570 a_569)) s_570))
    ((not a_568) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-opere-cuore--concat (a b) (concat a b))

(defun scalpello-opere-cuore--decidi (a_574 a_575 a_576)
  (cond
    (a_574 (let* ((s_578 a_575)) (funcall s_578 (list 'tt))))
    ((not a_574) (let* ((s_582 a_576)) (funcall s_582 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(defun scalpello-opere-cuore--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-opere-cuore--salute-stabile/match1994 (a_585 a_586 a_587)
  (cond
    ((and (consp a_587) (eq (car a_587) 'in-pausa))
      (let* ((s_589 a_586))
        (if (scalpello-opere-cuore--nat=? (scalpello-opere-cuore-Girano.pronte s_589) 0)
          (list 'fermo)
          (list 'in-convergenza))))
    ((and (consp a_587) (eq (car a_587) 'attive))
      (let* ((s_591 a_585) (s_592 a_586) (s_593 (nth 1 a_587)))
        (if (scalpello-opere-cuore--and (scalpello-opere-cuore--nat=? s_593 (scalpello-opere-cuore-Girano.pronte s_592)) (scalpello-opere-cuore--same? (scalpello-opere-cuore-scritta (scalpello-opere-cuore-Stabile.immagine s_591)) (scalpello-opere-cuore-Girano.immagine s_592)))
          (list 'allineato)
          (list 'in-convergenza))))
    (t (error "bottega: salute-stabile/match1994 has no case for these arguments"))))

(defun scalpello-opere-cuore--salute-a-termine/match2025 (a_594 a_595 a_596)
  (cond
    ((and (consp a_596) (eq (car a_596) 'fallito)) (list 'guasto))
    ((and (consp a_596) (eq (car a_596) 'in-corso)) (list 'in-convergenza))
    ((and (consp a_596) (eq (car a_596) 'riuscito))
      (let* ((s_601 a_594) (s_602 a_595))
        (if (scalpello-opere-cuore--same? (scalpello-opere-cuore-scritta (scalpello-opere-cuore-ATermine.immagine s_601)) (scalpello-opere-cuore-Corso.immagine s_602))
          (list 'allineato)
          (list 'in-convergenza))))
    ((and (consp a_596) (eq (car a_596) 'mai-partito))
      (let* ((s_603 a_594) (s_604 a_595))
        (scalpello-opere-cuore--salute-a-termine/match2025/match2036
          s_603
          s_604
          (scalpello-opere-cuore-ATermine.pausa s_603))))
    (t (error "bottega: salute-a-termine/match2025 has no case for these arguments"))))

(defun scalpello-opere-cuore--≤? (a_605 a_606) (<= a_605 a_606))

(defun scalpello-opere-cuore--show (n) (number-to-string n))

(defun scalpello-opere-cuore--dichiarato-attivo?/match2336 (_a_608 _a_609 a_610)
  (cond
    ((and (consp a_610) (eq (car a_610) 'attive))
      (let* ((s_613 (nth 1 a_610))) (scalpello-opere-cuore--≤? 1 s_613)))
    ((and (consp a_610) (eq (car a_610) 'in-pausa)) nil)
    (t (error "bottega: dichiarato-attivo?/match2336 has no case for these arguments"))))

(defun scalpello-opere-cuore--dichiarato-attivo?/match2349 (_a_617 _a_618 a_619)
  (cond
    ((and (consp a_619) (eq (car a_619) 'attive))
      (let* ((s_622 (nth 1 a_619))) (scalpello-opere-cuore--≤? 1 s_622)))
    ((and (consp a_619) (eq (car a_619) 'in-pausa)) nil)
    (t (error "bottega: dichiarato-attivo?/match2349 has no case for these arguments"))))

(defun scalpello-opere-cuore--dichiarato-attivo?/match2362 (_a_626 _a_627 a_628)
  (cond
    ((null a_628) t)
    ((consp a_628) nil)
    (t (error "bottega: dichiarato-attivo?/match2362 has no case for these arguments"))))

(defun scalpello-opere-cuore--osservato-vivo?/match2387 (_a_634 _a_635 a_636)
  (cond ((and (consp a_636) (eq (car a_636) 'fallito)) nil) (t t)))

(defun scalpello-opere-cuore--or (a_642 a_643)
  (cond
    (a_642 t)
    ((not a_642) (let* ((s_645 a_643)) s_645))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-opere-cuore--++ (a_646 a_647)
  (cond
    ((null a_646) (let* ((s_649 a_647)) s_649))
    ((consp a_646)
      (let* ((s_651 (car a_646)) (s_652 (cdr a_646)) (s_653 a_647))
        (cons s_651 (scalpello-opere-cuore--++ s_652 s_653))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-opere-cuore--nat=? (a_654 a_655) (= a_654 a_655))

(defun scalpello-opere-cuore--filter (a_656 a_657)
  (cond
    ((null a_657) nil)
    ((consp a_657)
      (let* ((s_661 a_656) (s_662 (car a_657)) (s_663 (cdr a_657)))
        (if (funcall s_661 s_662)
          (cons s_662 (scalpello-opere-cuore--filter s_661 s_663))
          (scalpello-opere-cuore--filter s_661 s_663))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-opere-cuore--salute-in-parole/match3576 (_a_664 a_665)
  (cond
    ((and (consp a_665) (eq (car a_665) 'allineato)) "allineato")
    ((and (consp a_665) (eq (car a_665) 'fermo)) "fermo")
    ((and (consp a_665) (eq (car a_665) 'da-sincronizzare)) "da sincronizzare")
    ((and (consp a_665) (eq (car a_665) 'in-convergenza)) "in convergenza")
    ((and (consp a_665) (eq (car a_665) 'guasto)) "guasto")
    (t (error "bottega: salute-in-parole/match3576 has no case for these arguments"))))

(defun scalpello-opere-cuore--distinct? (a b) (not (string= a b)))

(defun scalpello-opere-cuore--salute-a-termine/match2025/match2036 (_a_673 _a_674 a_675)
  (cond
    ((null a_675) (list 'in-convergenza))
    ((consp a_675) (list 'fermo))
    (t (error "bottega: salute-a-termine/match2025/match2036 has no case for these arguments"))))

(provide 'scalpello-opere-cuore)
;;; scalpello-opere-cuore.el ends here
