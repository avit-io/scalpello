;;; scalpello-emacs-buffer.el --- compiled by bottega from buffer.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit buffer.rkt and compile it again with
;;   racket -l bottega/elisp -- buffer.rkt scalpello-emacs-buffer
;; Every definition was checked by bottega's kernel before being compiled; types are erased.

;;; Code:

(defun scalpello-emacs-buffer-regione-di (a_1)
  (let* ((s_2 a_1))
    (scalpello-emacs-buffer--regione-di/match1185 s_2 (scalpello-emacs-buffer-Buffer.segno s_2))))

(defun scalpello-emacs-buffer-osserva (a_3 a_4 a_5 a_6 a_7 a_8 a_9)
  (let* ((s_10 a_3) (s_11 a_4) (s_12 a_5) (s_13 a_6) (s_14 a_7) (s_15 a_8) (s_16 a_9))
    (scalpello-emacs-buffer--osserva/match1241
      s_10
      s_11
      s_12
      s_13
      s_14
      s_15
      s_16
      (scalpello-emacs-buffer--posizione? s_11 (scalpello-emacs-buffer--∸ s_12 1)))))

(defun scalpello-emacs-buffer-prova ()
  (list 'buffer "*scratch*" 12 (list 'pos 12 3 (list 'tt)) nil "lisp-interaction-mode" nil nil))

(defun scalpello-emacs-buffer-Buffer.file (a_17)
  (cond
    ((and (consp a_17) (eq (car a_17) 'buffer)) (let* ((s_23 (nth 6 a_17))) s_23))
    (t (error "bottega: Buffer.file has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.modificato (a_25)
  (cond
    ((and (consp a_25) (eq (car a_25) 'buffer)) (let* ((s_32 (nth 7 a_25))) s_32))
    (t (error "bottega: Buffer.modificato has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.modo (a_33)
  (cond
    ((and (consp a_33) (eq (car a_33) 'buffer)) (let* ((s_38 (nth 5 a_33))) s_38))
    (t (error "bottega: Buffer.modo has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.nome (a_41)
  (cond
    ((and (consp a_41) (eq (car a_41) 'buffer)) (let* ((s_42 (nth 1 a_41))) s_42))
    (t (error "bottega: Buffer.nome has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.punto (a_49)
  (cond
    ((and (consp a_49) (eq (car a_49) 'buffer)) (let* ((s_52 (nth 3 a_49))) s_52))
    (t (error "bottega: Buffer.punto has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.segno (a_57)
  (cond
    ((and (consp a_57) (eq (car a_57) 'buffer)) (let* ((s_61 (nth 4 a_57))) s_61))
    (t (error "bottega: Buffer.segno has no case for these arguments"))))

(defun scalpello-emacs-buffer-Buffer.taglia (a_65)
  (cond
    ((and (consp a_65) (eq (car a_65) 'buffer)) (let* ((s_67 (nth 2 a_65))) s_67))
    (t (error "bottega: Buffer.taglia has no case for these arguments"))))

(defun scalpello-emacs-buffer--regione-di/match1185 (a_73 a_74)
  (cond
    ((null a_74) nil)
    ((consp a_74)
      (let* ((s_76 a_73) (s_77 (car a_74)))
        (list
          (scalpello-emacs-buffer--regione-fra
            (scalpello-emacs-buffer-Buffer.taglia s_76)
            s_77
            (scalpello-emacs-buffer-Buffer.punto s_76)))))
    (t (error "bottega: regione-di/match1185 has no case for these arguments"))))

(defun scalpello-emacs-buffer--∸ (a_78 a_79) (max 0 (- a_78 a_79)))

(defun scalpello-emacs-buffer--posizione? (a_80 a_81)
  (let* ((s_82 a_80) (s_83 a_81))
    (scalpello-emacs-buffer--decidi
      (scalpello-emacs-buffer--≤? s_83 s_82)
      (lambda (d_84) (list (list 'pos s_82 s_83 d_84)))
      (lambda (_x_85) nil))))

(defun scalpello-emacs-buffer--osserva/match1241 (a_86 a_87 a_88 a_89 a_90 a_91 a_92 a_93)
  (cond
    ((null a_93) nil)
    ((consp a_93)
      (let* ((s_101 a_86) (s_102 a_87) (s_103 a_88) (s_104 a_89) (s_105 a_90) (s_106 a_91) (s_107 a_92) (s_108 (car a_93)))
        (scalpello-emacs-buffer--osserva/match1241/match1267
          s_101
          s_102
          s_103
          s_104
          s_105
          s_106
          s_107
          s_108
          s_104)))
    (t (error "bottega: osserva/match1241 has no case for these arguments"))))

(defun scalpello-emacs-buffer--regione-fra (a_109 a_110 a_111)
  (let* ((s_112 a_109) (s_113 a_110) (s_114 a_111))
    (scalpello-emacs-buffer--decidi
      (scalpello-emacs-buffer--≤?
        (scalpello-emacs-buffer--Pos.scarto s_112 s_113)
        (scalpello-emacs-buffer--Pos.scarto s_112 s_114))
      (lambda (o_115) (list 'regione s_112 s_113 s_114 o_115))
      (lambda (no_116)
        (list
          'regione
          s_112
          s_114
          s_113
          (scalpello-emacs-buffer--≤?-totale
            (scalpello-emacs-buffer--Pos.scarto s_112 s_113)
            (scalpello-emacs-buffer--Pos.scarto s_112 s_114)
            no_116))))))

(defun scalpello-emacs-buffer--≤? (a_117 a_118) (<= a_117 a_118))

(defun scalpello-emacs-buffer--decidi (a_119 a_120 a_121)
  (cond
    (a_119 (let* ((s_123 a_120)) (funcall s_123 (list 'tt))))
    ((not a_119) (let* ((s_127 a_121)) (funcall s_127 (list 'tt))))
    (t (error "bottega: decidi has no case for these arguments"))))

(defun scalpello-emacs-buffer--osserva/match1241/match1267 (a_128 a_129 a_130 a_131 a_132 a_133 a_134 a_135 a_136)
  (cond
    ((null a_136)
      (let* ((s_137 a_128) (s_138 a_129) (s_141 a_132) (s_142 a_133) (s_143 a_134) (s_144 a_135))
        (list (list 'buffer s_137 s_138 s_144 nil s_141 s_142 s_143))))
    ((consp a_136)
      (let* ((s_145 a_128) (s_146 a_129) (s_147 a_130) (s_148 a_131) (s_149 a_132) (s_150 a_133) (s_151 a_134) (s_152 a_135) (s_153 (car a_136)))
        (scalpello-emacs-buffer--osserva/match1241/match1267/match1298
          s_145
          s_146
          s_147
          s_148
          s_149
          s_150
          s_151
          s_152
          s_153
          (scalpello-emacs-buffer--posizione? s_146 (scalpello-emacs-buffer--∸ s_153 1)))))
    (t (error "bottega: osserva/match1241/match1267 has no case for these arguments"))))

(defun scalpello-emacs-buffer--Pos.scarto (_a_154 a_155)
  (cond
    ((and (consp a_155) (eq (car a_155) 'pos)) (let* ((s_157 (nth 2 a_155))) s_157))
    (t (error "bottega: Pos.scarto has no case for these arguments"))))

(defun scalpello-emacs-buffer--≤?-totale (a_159 a_160 a_161)
  (cond
    ((and (> a_159 0) (eql a_160 0)) (list 'tt))
    ((and (> a_159 0) (> a_160 0))
      (let* ((s_164 (1- a_159)) (s_165 (1- a_160)) (s_166 a_161))
        (scalpello-emacs-buffer--≤?-totale s_164 s_165 s_166)))
    (t (error "bottega: ≤?-totale has no case for these arguments"))))

(defun scalpello-emacs-buffer--osserva/match1241/match1267/match1298 (a_167 a_168 _a_169 _a_170 a_171 a_172 a_173 a_174 _a_175 a_176)
  (cond
    ((null a_176) nil)
    ((consp a_176)
      (let* ((s_186 a_167) (s_187 a_168) (s_190 a_171) (s_191 a_172) (s_192 a_173) (s_193 a_174) (s_195 (car a_176)))
        (list (list 'buffer s_186 s_187 s_193 (list s_195) s_190 s_191 s_192))))
    (t (error "bottega: osserva/match1241/match1267/match1298 has no case for these arguments"))))

(provide 'scalpello-emacs-buffer)
;;; scalpello-emacs-buffer.el ends here
