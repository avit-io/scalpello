;;; scalpello-jira-cuore.el --- compiled by bottega from jira.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit jira.rkt and compile it again with
;;   racket -l bottega/elisp -- jira.rkt scalpello-jira-cuore
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   all-avvio : (≡ (sessione jira jira-finto nil) "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README")
;;   aperta-una : (≡ (sessione jira jira-finto (:: (apri "AV-2") nil)) "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\n      La sfera esce dal blocco.\nAV-3  fatta         Scrivere il README")
;;   spostata-una : (≡ (sessione jira jira-finto (:: (sposta "AV-1") nil)) "Le mie issue\nAV-1  in corso      Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» AV-1: ora è «in corso»")
;;   non-si-salta : (≡ (sessione jira jira-testardo (:: (sposta "AV-1") nil)) "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» da «da fare» non si passa a «fatta»")
;;   fatta-resta-fatta : (≡ (sessione jira jira-finto (:: (sposta "AV-3") nil)) "Le mie issue\nAV-1  da fare       Il sito non si costruisce\nAV-2  in corso      Il logo è storto\nAV-3  fatta         Scrivere il README\n» AV-3 è «fatta»: non si sposta più")
;;   Transizione.ammessa : (Π ((%r Transizione)) (So (lecita? (Transizione.da %r) (Transizione.a %r))))

;;; Code:

(defun scalpello-jira-cuore-lecita? (a_1 a_2)
  (cond
    ((and (consp a_1) (eq (car a_1) 'da-fare) (consp a_2) (eq (car a_2) 'in-corso)) t)
    ((and (consp a_1) (eq (car a_1) 'in-corso) (consp a_2) (eq (car a_2) 'in-revisione)) t)
    ((and (consp a_1) (eq (car a_1) 'in-corso) (consp a_2) (eq (car a_2) 'da-fare)) t)
    ((and (consp a_1) (eq (car a_1) 'in-revisione) (consp a_2) (eq (car a_2) 'fatta)) t)
    ((and (consp a_1) (eq (car a_1) 'in-revisione) (consp a_2) (eq (car a_2) 'in-corso)) t)
    (t nil)))

(defun scalpello-jira-cuore-transizione? (a_5 a_6)
  (let* ((s_7 a_5) (s_8 a_6))
    (scalpello-jira-cuore--decidi
      (scalpello-jira-cuore-lecita? s_7 s_8)
      (lambda (sì_9) (list (list 'transizione s_7 s_8 sì_9)))
      (lambda (_x_10) nil))))

(defun scalpello-jira-cuore-tutti ()
  (cons
    (list 'da-fare)
    (cons (list 'in-corso) (cons (list 'in-revisione) (cons (list 'fatta) nil)))))

(defun scalpello-jira-cuore-prossimi (a_11)
  (let* ((s_12 a_11))
    (scalpello-jira-cuore--filter
      (lambda (a_13) (scalpello-jira-cuore-lecita? s_12 a_13))
      (scalpello-jira-cuore-tutti))))

(defun scalpello-jira-cuore-nome-di (a_14)
  (cond
    ((and (consp a_14) (eq (car a_14) 'da-fare)) "da fare")
    ((and (consp a_14) (eq (car a_14) 'in-corso)) "in corso")
    ((and (consp a_14) (eq (car a_14) 'in-revisione)) "in revisione")
    ((and (consp a_14) (eq (car a_14) 'fatta)) "fatta")
    (t (error "bottega: nome-di has no case for these arguments"))))

(defun scalpello-jira-cuore-cerca-stato (a_15 a_16)
  (cond
    ((null a_16) nil)
    ((consp a_16)
      (let* ((s_18 a_15) (s_19 (car a_16)) (s_20 (cdr a_16)))
        (if (scalpello-jira-cuore--same? s_18 (scalpello-jira-cuore-nome-di s_19))
          (list s_19)
          (scalpello-jira-cuore-cerca-stato s_18 s_20))))
    (t (error "bottega: cerca-stato has no case for these arguments"))))

(defun scalpello-jira-cuore-stato-da (a_21)
  (let* ((s_22 a_21)) (scalpello-jira-cuore-cerca-stato s_22 (scalpello-jira-cuore-tutti))))

(defun scalpello-jira-cuore-con-stato (a_23 a_24 a_25 a_26)
  (cond
    ((null a_26) nil)
    ((consp a_26)
      (let* ((s_30 a_23) (s_31 a_24) (s_32 a_25) (s_33 (car a_26)))
        (list (list 'issue s_30 s_31 s_33 s_32))))
    (t (error "bottega: con-stato has no case for these arguments"))))

(defun scalpello-jira-cuore-issue-da (a_34)
  (cond
    ((and (consp a_34) (eq (car a_34) 'coppia) (consp (nth 1 a_34)) (eq (car (nth 1 a_34)) 'stringa) (consp (nth 2 a_34)) (eq (car (nth 2 a_34)) 'coppia) (consp (nth 1 (nth 2 a_34))) (eq (car (nth 1 (nth 2 a_34))) 'stringa) (consp (nth 2 (nth 2 a_34))) (eq (car (nth 2 (nth 2 a_34))) 'coppia) (consp (nth 1 (nth 2 (nth 2 a_34)))) (eq (car (nth 1 (nth 2 (nth 2 a_34)))) 'stringa) (consp (nth 2 (nth 2 (nth 2 a_34)))) (eq (car (nth 2 (nth 2 (nth 2 a_34)))) 'coppia) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_34))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_34))))) 'stringa) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_34))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_34))))) 'nulla))
      (let* ((s_35 (nth 1 (nth 1 a_34))) (s_36 (nth 1 (nth 1 (nth 2 a_34)))) (s_37 (nth 1 (nth 1 (nth 2 (nth 2 a_34))))) (s_38 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_34)))))))
        (scalpello-jira-cuore-con-stato s_35 s_36 s_38 (scalpello-jira-cuore-stato-da s_37))))
    (t nil)))

(defun scalpello-jira-cuore-insieme (a_40 a_41)
  (cond
    ((and (consp a_40) (consp a_41))
      (let* ((s_42 (car a_40)) (s_43 (car a_41))) (list (cons s_42 s_43))))
    (t nil)))

(defun scalpello-jira-cuore-elenco-da (a_46)
  (cond
    ((and (consp a_46) (eq (car a_46) 'nulla)) (list nil))
    ((and (consp a_46) (eq (car a_46) 'coppia))
      (let* ((s_47 (nth 1 a_46)) (s_48 (nth 2 a_46)))
        (scalpello-jira-cuore-insieme
          (scalpello-jira-cuore-issue-da s_47)
          (scalpello-jira-cuore-elenco-da s_48))))
    (t nil)))

(defun scalpello-jira-cuore-trova (a_50 a_51)
  (cond
    ((null a_51) nil)
    ((consp a_51)
      (let* ((s_53 a_50) (s_54 (car a_51)) (s_55 (cdr a_51)))
        (if (scalpello-jira-cuore--same? s_53 (scalpello-jira-cuore-Issue.chiave s_54))
          (list s_54)
          (scalpello-jira-cuore-trova s_53 s_55))))
    (t (error "bottega: trova has no case for these arguments"))))

(defun scalpello-jira-cuore-da-elenco (a_56)
  (let* ((s_57 a_56))
    (scalpello-jira-cuore--da-elenco/match2656 s_57 (scalpello-jira-cuore-elenco-da s_57))))

(defun scalpello-jira-cuore-da-scelta (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'stringa))
      (let* ((s_59 (nth 1 a_58))) (list 'scelto s_59)))
    (t (list 'non-capito "la scelta"))))

(defun scalpello-jira-cuore-da-spostata (a_61)
  (cond
    ((and (consp a_61) (eq (car a_61) 'coppia) (consp (nth 1 a_61)) (eq (car (nth 1 a_61)) 'stringa) (consp (nth 2 a_61)) (eq (car (nth 2 a_61)) 'coppia) (consp (nth 1 (nth 2 a_61))) (eq (car (nth 1 (nth 2 a_61))) 'stringa) (consp (nth 2 (nth 2 a_61))) (eq (car (nth 2 (nth 2 a_61))) 'nulla))
      (let* ((s_62 (nth 1 (nth 1 a_61))) (s_63 (nth 1 (nth 1 (nth 2 a_61)))))
        (list 'spostata s_62 s_63)))
    (t (list 'non-capito "la conferma dello spostamento"))))

(defun scalpello-jira-cuore-dal-mondo (a_65 a_66)
  (let* ((s_67 a_65) (s_68 a_66))
    (if (scalpello-jira-cuore--same? s_67 "elenco")
      (scalpello-jira-cuore-da-elenco s_68)
      (if (scalpello-jira-cuore--same? s_67 "scelta")
        (scalpello-jira-cuore-da-scelta s_68)
        (if (scalpello-jira-cuore--same? s_67 "spostata")
          (scalpello-jira-cuore-da-spostata s_68)
          (list 'non-capito s_67))))))

(defun scalpello-jira-cuore-fermo (a_69) (let* ((s_70 a_69)) (list 'passo s_70 nil)))

(defun scalpello-jira-cuore-dicendo (a_71 a_72)
  (let* ((s_73 a_71) (s_74 a_72)) (list 'passo s_73 (cons (list 'di s_74) nil))))

(defun scalpello-jira-cuore-alterna (a_75 a_76)
  (cond
    ((null a_76) (let* ((s_77 a_75)) (list s_77)))
    ((consp a_76)
      (let* ((s_78 a_75) (s_79 (car a_76)))
        (if (scalpello-jira-cuore--same? s_79 s_78) nil (list s_78))))
    (t (error "bottega: alterna has no case for these arguments"))))

(defun scalpello-jira-cuore-fra-virgolette (a_80)
  (let* ((s_81 a_80))
    (scalpello-jira-cuore--concat
      "«"
      (scalpello-jira-cuore--concat (scalpello-jira-cuore-nome-di s_81) "»"))))

(defun scalpello-jira-cuore-chiedi-dove (a_82 a_83 a_84)
  (cond
    ((null a_84)
      (let* ((s_85 a_82) (s_86 a_83))
        (scalpello-jira-cuore-dicendo
          s_85
          (scalpello-jira-cuore--concat
            (scalpello-jira-cuore-Issue.chiave s_86)
            (scalpello-jira-cuore--concat
              " è "
              (scalpello-jira-cuore--concat
                (scalpello-jira-cuore-fra-virgolette (scalpello-jira-cuore-Issue.stato s_86))
                ": non si sposta più"))))))
    ((consp a_84)
      (let* ((s_87 a_82) (s_88 a_83) (s_89 (car a_84)) (s_90 (cdr a_84)))
        (list
          'passo
          (list
            'modello
            (scalpello-jira-cuore-Modello.elenco s_87)
            (scalpello-jira-cuore-Modello.aperta s_87)
            (list (scalpello-jira-cuore-Issue.chiave s_88)))
          (cons
            (list
              'domanda
              "scelta"
              (scalpello-jira-cuore--concat
                "Sposta "
                (scalpello-jira-cuore--concat (scalpello-jira-cuore-Issue.chiave s_88) " in"))
              (scalpello-jira-cuore--map
                (lambda (a_91) (scalpello-jira-cuore-nome-di a_91))
                (cons s_89 s_90)))
            nil))))
    (t (error "bottega: chiedi-dove has no case for these arguments"))))

(defun scalpello-jira-cuore-chiedi-di-spostare (a_92 a_93)
  (let* ((s_94 a_92) (s_95 a_93))
    (list
      'chiama
      "spostata"
      "jira/sposta"
      (cons
        (scalpello-jira-cuore-Issue.chiave s_94)
        (cons (scalpello-jira-cuore-nome-di (scalpello-jira-cuore-Transizione.a s_95)) nil)))))

(defun scalpello-jira-cuore-se-ammessa (a_96 a_97 a_98 a_99)
  (cond
    ((null a_99)
      (let* ((s_100 a_96) (s_101 a_97) (s_102 a_98))
        (scalpello-jira-cuore-dicendo
          s_100
          (scalpello-jira-cuore--concat
            "da "
            (scalpello-jira-cuore--concat
              (scalpello-jira-cuore-fra-virgolette (scalpello-jira-cuore-Issue.stato s_101))
              (scalpello-jira-cuore--concat
                " non si passa a "
                (scalpello-jira-cuore-fra-virgolette s_102)))))))
    ((consp a_99)
      (let* ((s_103 a_96) (s_104 a_97) (s_106 (car a_99)))
        (list 'passo s_103 (cons (scalpello-jira-cuore-chiedi-di-spostare s_104 s_106) nil))))
    (t (error "bottega: se-ammessa has no case for these arguments"))))

(defun scalpello-jira-cuore-verso (a_107 a_108 a_109 a_110)
  (cond
    ((null a_110)
      (let* ((s_111 a_107) (s_113 a_109))
        (scalpello-jira-cuore-dicendo
          s_111
          (scalpello-jira-cuore--concat
            "«"
            (scalpello-jira-cuore--concat s_113 "» non è uno stato")))))
    ((consp a_110)
      (let* ((s_114 a_107) (s_115 a_108) (s_117 (car a_110)))
        (scalpello-jira-cuore-se-ammessa
          s_114
          s_115
          s_117
          (scalpello-jira-cuore-transizione? (scalpello-jira-cuore-Issue.stato s_115) s_117))))
    (t (error "bottega: verso has no case for these arguments"))))

(defun scalpello-jira-cuore-con-la-issue (a_118 a_119 a_120)
  (cond
    ((null a_120) (let* ((s_121 a_118)) (scalpello-jira-cuore-fermo s_121)))
    ((consp a_120)
      (let* ((s_123 a_118) (s_124 a_119) (s_125 (car a_120)))
        (scalpello-jira-cuore-verso s_123 s_125 s_124 (scalpello-jira-cuore-stato-da s_124))))
    (t (error "bottega: con-la-issue has no case for these arguments"))))

(defun scalpello-jira-cuore-con-la-scelta (a_126 a_127 a_128)
  (cond
    ((null a_128) (let* ((s_129 a_126)) (scalpello-jira-cuore-fermo s_129)))
    ((consp a_128)
      (let* ((s_131 a_126) (s_132 a_127) (s_133 (car a_128)))
        (scalpello-jira-cuore-con-la-issue
          (list
            'modello
            (scalpello-jira-cuore-Modello.elenco s_131)
            (scalpello-jira-cuore-Modello.aperta s_131)
            nil)
          s_132
          (scalpello-jira-cuore-trova s_133 (scalpello-jira-cuore-Modello.elenco s_131)))))
    (t (error "bottega: con-la-scelta has no case for these arguments"))))

(defun scalpello-jira-cuore-da-spostare (a_134 a_135)
  (cond
    ((null a_135) (let* ((s_136 a_134)) (scalpello-jira-cuore-fermo s_136)))
    ((consp a_135)
      (let* ((s_137 a_134) (s_138 (car a_135)))
        (scalpello-jira-cuore-chiedi-dove
          s_137
          s_138
          (scalpello-jira-cuore-prossimi (scalpello-jira-cuore-Issue.stato s_138)))))
    (t (error "bottega: da-spostare has no case for these arguments"))))

(defun scalpello-jira-cuore-con-lo-stato (a_139 a_140 a_141)
  (let* ((s_142 a_139) (s_143 a_140) (s_144 a_141))
    (if (scalpello-jira-cuore--same? s_142 (scalpello-jira-cuore-Issue.chiave s_144))
      (list
        'issue
        (scalpello-jira-cuore-Issue.chiave s_144)
        (scalpello-jira-cuore-Issue.titolo s_144)
        s_143
        (scalpello-jira-cuore-Issue.descrizione s_144))
      s_144)))

(defun scalpello-jira-cuore-confermata (a_145 a_146 a_147)
  (cond
    ((null a_147)
      (let* ((s_148 a_145)) (scalpello-jira-cuore-dicendo s_148 "non ho capito lo stato nuovo")))
    ((consp a_147)
      (let* ((s_150 a_145) (s_151 a_146) (s_152 (car a_147)))
        (list
          'passo
          (list
            'modello
            (scalpello-jira-cuore--map
              (lambda (a_153) (scalpello-jira-cuore-con-lo-stato s_151 s_152 a_153))
              (scalpello-jira-cuore-Modello.elenco s_150))
            (scalpello-jira-cuore-Modello.aperta s_150)
            nil)
          (cons
            (list
              'di
              (scalpello-jira-cuore--concat
                s_151
                (scalpello-jira-cuore--concat
                  ": ora è "
                  (scalpello-jira-cuore-fra-virgolette s_152))))
            nil))))
    (t (error "bottega: confermata has no case for these arguments"))))

(defun scalpello-jira-cuore-aggiorna (a_154 a_155)
  (cond
    ((and (consp a_155) (eq (car a_155) 'arrivate))
      (let* ((s_156 a_154) (s_157 (nth 1 a_155)))
        (scalpello-jira-cuore-fermo
          (list 'modello s_157 (scalpello-jira-cuore-Modello.aperta s_156) nil))))
    ((and (consp a_155) (eq (car a_155) 'non-capito))
      (let* ((s_158 a_154) (s_159 (nth 1 a_155)))
        (scalpello-jira-cuore-dicendo
          s_158
          (scalpello-jira-cuore--concat "non ho capito " s_159))))
    ((and (consp a_155) (eq (car a_155) 'apri))
      (let* ((s_160 a_154) (s_161 (nth 1 a_155)))
        (scalpello-jira-cuore-fermo
          (list
            'modello
            (scalpello-jira-cuore-Modello.elenco s_160)
            (scalpello-jira-cuore-alterna s_161 (scalpello-jira-cuore-Modello.aperta s_160))
            (scalpello-jira-cuore-Modello.spostando s_160)))))
    ((and (consp a_155) (eq (car a_155) 'sposta))
      (let* ((s_162 a_154) (s_163 (nth 1 a_155)))
        (scalpello-jira-cuore-da-spostare
          s_162
          (scalpello-jira-cuore-trova s_163 (scalpello-jira-cuore-Modello.elenco s_162)))))
    ((and (consp a_155) (eq (car a_155) 'scelto))
      (let* ((s_164 a_154) (s_165 (nth 1 a_155)))
        (scalpello-jira-cuore-con-la-scelta
          s_164
          s_165
          (scalpello-jira-cuore-Modello.spostando s_164))))
    ((and (consp a_155) (eq (car a_155) 'spostata))
      (let* ((s_166 a_154) (s_167 (nth 1 a_155)) (s_168 (nth 2 a_155)))
        (scalpello-jira-cuore-confermata s_166 s_167 (scalpello-jira-cuore-stato-da s_168))))
    ((and (consp a_155) (eq (car a_155) 'ricarica))
      (let* ((s_169 a_154))
        (list 'passo s_169 (cons (list 'chiama "elenco" "jira/elenco" nil) nil))))
    (t (error "bottega: aggiorna has no case for these arguments"))))

(defun scalpello-jira-cuore-riempi (a_170 a_171)
  (let* ((s_172 a_170) (s_173 a_171))
    (scalpello-jira-cuore--concat
      s_172
      (scalpello-jira-cuore--substring
        "                    "
        0
        (scalpello-jira-cuore--∸ s_173 (scalpello-jira-cuore--string-length s_172))))))

(defun scalpello-jira-cuore-righe-della (a_174 a_175)
  (let* ((s_176 a_174) (s_177 a_175))
    (cons
      (list
        'riga
        (scalpello-jira-cuore-Issue.chiave s_176)
        (scalpello-jira-cuore--concat
          (scalpello-jira-cuore-riempi (scalpello-jira-cuore-Issue.chiave s_176) 6)
          (scalpello-jira-cuore--concat
            (scalpello-jira-cuore-riempi
              (scalpello-jira-cuore-nome-di (scalpello-jira-cuore-Issue.stato s_176))
              14)
            (scalpello-jira-cuore-Issue.titolo s_176)))
        (cons
          (list 'azione "RET" "apri" (list 'apri (scalpello-jira-cuore-Issue.chiave s_176)))
          (cons
            (list 'azione "s" "sposta" (list 'sposta (scalpello-jira-cuore-Issue.chiave s_176)))
            nil)))
      (scalpello-jira-cuore--righe-della/match3127 s_176 s_177 s_177))))

(defun scalpello-jira-cuore-righe-di (a_178 a_179)
  (cond
    ((null a_178) nil)
    ((consp a_178)
      (let* ((s_181 (car a_178)) (s_182 (cdr a_178)) (s_183 a_179))
        (scalpello-jira-cuore--++
          (scalpello-jira-cuore-righe-della s_181 s_183)
          (scalpello-jira-cuore-righe-di s_182 s_183))))
    (t (error "bottega: righe-di has no case for these arguments"))))

(defun scalpello-jira-cuore-mostra (a_184)
  (let* ((s_185 a_184))
    (list
      'schermo
      "Le mie issue"
      (scalpello-jira-cuore-righe-di
        (scalpello-jira-cuore-Modello.elenco s_185)
        (scalpello-jira-cuore-Modello.aperta s_185))
      (cons (list 'azione "g" "ricarica" (list 'ricarica)) nil))))

(defun scalpello-jira-cuore-jira ()
  (list
    'app
    (list
      'passo
      (list 'modello nil nil nil)
      (cons (list 'chiama "elenco" "jira/elenco" nil) nil))
    (lambda (a_186) (lambda (a_187) (scalpello-jira-cuore-aggiorna a_186 a_187)))
    (lambda (a_188) (scalpello-jira-cuore-mostra a_188))
    (lambda (a_189) (lambda (a_190) (scalpello-jira-cuore-dal-mondo a_189 a_190)))))

(defun scalpello-jira-cuore-voce (a_191 a_192 a_193 a_194)
  (let* ((s_195 a_191) (s_196 a_192) (s_197 a_193) (s_198 a_194))
    (list
      'coppia
      (list 'stringa s_195)
      (list
        'coppia
        (list 'stringa s_196)
        (list 'coppia (list 'stringa s_197) (list 'coppia (list 'stringa s_198) (list 'nulla)))))))

(defun scalpello-jira-cuore-tre-issue ()
  (list
    'coppia
    (scalpello-jira-cuore-voce
      "AV-1"
      "Il sito non si costruisce"
      "da fare"
      "Manca il flake.lock.")
    (list
      'coppia
      (scalpello-jira-cuore-voce
        "AV-2"
        "Il logo è storto"
        "in corso"
        "La sfera esce dal blocco.")
      (list
        'coppia
        (scalpello-jira-cuore-voce "AV-3" "Scrivere il README" "fatta" "Fatto in dicembre.")
        (list 'nulla)))))

(defun scalpello-jira-cuore-conferma (a_199)
  (cond
    ((and (consp a_199) (consp (cdr a_199)) (null (cdr (cdr a_199))))
      (let* ((s_200 (car a_199)) (s_201 (car (cdr a_199))))
        (list
          (list
            'coppia
            (list 'stringa s_200)
            (list 'coppia (list 'stringa s_201) (list 'nulla))))))
    (t nil)))

(defun scalpello-jira-cuore-prima-scelta (a_203)
  (cond
    ((null a_203) nil)
    ((consp a_203) (let* ((s_204 (car a_203))) (list (list 'stringa s_204))))
    (t (error "bottega: prima-scelta has no case for these arguments"))))

(defun scalpello-jira-cuore-jira-finto (a_206)
  (cond
    ((and (consp a_206) (eq (car a_206) 'chiama))
      (let* ((s_208 (nth 2 a_206)) (s_209 (nth 3 a_206)))
        (if (scalpello-jira-cuore--same? s_208 "jira/elenco")
          (list (scalpello-jira-cuore-tre-issue))
          (if (scalpello-jira-cuore--same? s_208 "jira/sposta")
            (scalpello-jira-cuore-conferma s_209)
            nil))))
    ((and (consp a_206) (eq (car a_206) 'domanda))
      (let* ((s_212 (nth 3 a_206))) (scalpello-jira-cuore-prima-scelta s_212)))
    ((and (consp a_206) (eq (car a_206) 'di)) nil)
    (t (error "bottega: jira-finto has no case for these arguments"))))

(defun scalpello-jira-cuore-jira-testardo (a_214)
  (cond
    ((and (consp a_214) (eq (car a_214) 'domanda)) (list (list 'stringa "fatta")))
    (t (let* ((s_218 a_214)) (scalpello-jira-cuore-jira-finto s_218)))))

(defun scalpello-jira-cuore-Issue.chiave (a_219)
  (cond
    ((and (consp a_219) (eq (car a_219) 'issue)) (let* ((s_220 (nth 1 a_219))) s_220))
    (t (error "bottega: Issue.chiave has no case for these arguments"))))

(defun scalpello-jira-cuore-Issue.descrizione (a_224)
  (cond
    ((and (consp a_224) (eq (car a_224) 'issue)) (let* ((s_228 (nth 4 a_224))) s_228))
    (t (error "bottega: Issue.descrizione has no case for these arguments"))))

(defun scalpello-jira-cuore-Issue.stato (a_229)
  (cond
    ((and (consp a_229) (eq (car a_229) 'issue)) (let* ((s_232 (nth 3 a_229))) s_232))
    (t (error "bottega: Issue.stato has no case for these arguments"))))

(defun scalpello-jira-cuore-Issue.titolo (a_234)
  (cond
    ((and (consp a_234) (eq (car a_234) 'issue)) (let* ((s_236 (nth 2 a_234))) s_236))
    (t (error "bottega: Issue.titolo has no case for these arguments"))))

(defun scalpello-jira-cuore-Modello.aperta (a_239)
  (cond
    ((and (consp a_239) (eq (car a_239) 'modello)) (let* ((s_241 (nth 2 a_239))) s_241))
    (t (error "bottega: Modello.aperta has no case for these arguments"))))

(defun scalpello-jira-cuore-Modello.elenco (a_243)
  (cond
    ((and (consp a_243) (eq (car a_243) 'modello)) (let* ((s_244 (nth 1 a_243))) s_244))
    (t (error "bottega: Modello.elenco has no case for these arguments"))))

(defun scalpello-jira-cuore-Modello.spostando (a_247)
  (cond
    ((and (consp a_247) (eq (car a_247) 'modello)) (let* ((s_250 (nth 3 a_247))) s_250))
    (t (error "bottega: Modello.spostando has no case for these arguments"))))

(defun scalpello-jira-cuore-Stato.name (a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'da-fare)) "da-fare")
    ((and (consp a_251) (eq (car a_251) 'in-corso)) "in-corso")
    ((and (consp a_251) (eq (car a_251) 'in-revisione)) "in-revisione")
    ((and (consp a_251) (eq (car a_251) 'fatta)) "fatta")
    (t (error "bottega: Stato.name has no case for these arguments"))))

(defun scalpello-jira-cuore-Transizione.a (a_252)
  (cond
    ((and (consp a_252) (eq (car a_252) 'transizione)) (let* ((s_254 (nth 2 a_252))) s_254))
    (t (error "bottega: Transizione.a has no case for these arguments"))))

(defun scalpello-jira-cuore-Transizione.da (a_256)
  (cond
    ((and (consp a_256) (eq (car a_256) 'transizione)) (let* ((s_257 (nth 1 a_256))) s_257))
    (t (error "bottega: Transizione.da has no case for these arguments"))))

(defun scalpello-jira-cuore--decidi (a_260 a_261 a_262)
  (cond
    (a_260 (let* ((s_264 a_261)) (funcall s_264 (list 'tt))))
    ((not a_260) (let* ((s_268 a_262)) (funcall s_268 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(defun scalpello-jira-cuore--filter (a_269 a_270)
  (cond
    ((null a_270) nil)
    ((consp a_270)
      (let* ((s_274 a_269) (s_275 (car a_270)) (s_276 (cdr a_270)))
        (if (funcall s_274 s_275)
          (cons s_275 (scalpello-jira-cuore--filter s_274 s_276))
          (scalpello-jira-cuore--filter s_274 s_276))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-cuore--same? (a_277 a_278)
  (let* ((s_279 a_277) (s_280 a_278))
    (scalpello-jira-cuore--not (scalpello-jira-cuore--distinct? s_279 s_280))))

(defun scalpello-jira-cuore--da-elenco/match2656 (_a_281 a_282)
  (cond
    ((null a_282) (list 'non-capito "l'elenco delle issue"))
    ((consp a_282) (let* ((s_285 (car a_282))) (list 'arrivate s_285)))
    (t (error "bottega: da-elenco/match2656 has no case for these arguments"))))

(defun scalpello-jira-cuore--concat (a b) (concat a b))

(defun scalpello-jira-cuore--map (a_288 a_289)
  (cond
    ((null a_289) nil)
    ((consp a_289)
      (let* ((s_295 a_288) (s_296 (car a_289)) (s_297 (cdr a_289)))
        (cons (funcall s_295 s_296) (scalpello-jira-cuore--map s_295 s_297))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-cuore--string-length (s) (length s))

(defun scalpello-jira-cuore--∸ (a_299 a_300) (max 0 (- a_299 a_300)))

(defun scalpello-jira-cuore--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-jira-cuore--righe-della/match3127 (a_304 _a_305 a_306)
  (cond
    ((null a_306) nil)
    ((consp a_306)
      (let* ((s_309 a_304) (s_311 (car a_306)))
        (if (scalpello-jira-cuore--same? s_311 (scalpello-jira-cuore-Issue.chiave s_309))
          (cons
            (list
              'riga
              (scalpello-jira-cuore--concat s_311 "/descrizione")
              (scalpello-jira-cuore--concat
                "      "
                (scalpello-jira-cuore-Issue.descrizione s_309))
              nil)
            nil)
          nil)))
    (t (error "bottega: righe-della/match3127 has no case for these arguments"))))

(defun scalpello-jira-cuore--++ (a_312 a_313)
  (cond
    ((null a_312) (let* ((s_315 a_313)) s_315))
    ((consp a_312)
      (let* ((s_317 (car a_312)) (s_318 (cdr a_312)) (s_319 a_313))
        (cons s_317 (scalpello-jira-cuore--++ s_318 s_319))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-cuore--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-cuore--not (a_322)
  (cond (a_322 nil) ((not a_322) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-jira-cuore)
;;; scalpello-jira-cuore.el ends here
