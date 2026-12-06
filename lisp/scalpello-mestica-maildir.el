;;; scalpello-mestica-maildir.el --- compiled by bottega from maildir.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit maildir.rkt and compile it again with
;;   racket -l bottega/elisp -- maildir.rkt scalpello-mestica-maildir
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   seen-is-added : (≡ (flagged "17.a.host:2,R" "S") "17.a.host:2,RS")
;;   from-new : (≡ (flagged "17.a.host" "S") "17.a.host:2,S")
;;   seen-twice : (≡ (flagged "17.a.host:2,DS" "S") "17.a.host:2,DS")

;;; Code:

(defun scalpello-mestica-maildir-id-of (a_1)
  (let* ((s_2 a_1))
    (scalpello-mestica-maildir--id-of/match2484
      s_2
      (scalpello-mestica-maildir--split s_2 ":2,"))))

(defun scalpello-mestica-maildir-flags-of (a_3)
  (let* ((s_4 a_3))
    (scalpello-mestica-maildir--flags-of/match2496
      s_4
      (scalpello-mestica-maildir--split s_4 ":2,"))))

(defun scalpello-mestica-maildir-seen-stored? (a_5)
  (let* ((s_6 a_5))
    (if (scalpello-mestica-maildir--same? (scalpello-mestica-maildir-Stored.sub s_6) "cur")
      (scalpello-mestica-maildir--contains?
        (scalpello-mestica-maildir-flags-of (scalpello-mestica-maildir-Stored.name s_6))
        "S")
      nil)))

(defun scalpello-mestica-maildir-stored-id (a_7)
  (let* ((s_8 a_7))
    (scalpello-mestica-maildir-id-of (scalpello-mestica-maildir-Stored.name s_8))))

(defun scalpello-mestica-maildir-place-of (a_9 a_10)
  (let* ((s_11 a_9) (s_12 a_10))
    (list
      'place
      s_11
      (scalpello-mestica-maildir--++
        (scalpello-mestica-maildir-Stored.folder s_12)
        (cons
          (scalpello-mestica-maildir-Stored.sub s_12)
          (cons (scalpello-mestica-maildir-Stored.name s_12) nil))))))

(defun scalpello-mestica-maildir-flag-order ()
  (cons "D" (cons "F" (cons "P" (cons "R" (cons "S" (cons "T" nil)))))))

(defun scalpello-mestica-maildir-keep-flags (a_13 a_14 a_15)
  (cond
    ((null a_15) "")
    ((consp a_15)
      (let* ((s_18 a_13) (s_19 a_14) (s_20 (car a_15)) (s_21 (cdr a_15)))
        (scalpello-mestica-maildir--concat
          (if (if (scalpello-mestica-maildir--contains? s_18 s_20) t (scalpello-mestica-maildir--same? s_20 s_19))
            s_20
            "")
          (scalpello-mestica-maildir-keep-flags s_18 s_19 s_21))))
    (t (error "bottega: keep-flags has no case for these arguments"))))

(defun scalpello-mestica-maildir-flagged (a_22 a_23)
  (let* ((s_24 a_22) (s_25 a_23))
    (scalpello-mestica-maildir--concat
      (scalpello-mestica-maildir-id-of s_24)
      (scalpello-mestica-maildir--concat
        ":2,"
        (scalpello-mestica-maildir-keep-flags
          (scalpello-mestica-maildir-flags-of s_24)
          s_25
          (scalpello-mestica-maildir-flag-order))))))

(defun scalpello-mestica-maildir-in-sub (a_26 a_27 a_28)
  (cond
    ((null a_28) nil)
    ((consp a_28)
      (let* ((s_31 a_26) (s_32 a_27) (s_33 (car a_28)) (s_34 (cdr a_28)))
        (cons (list 'stored s_31 s_32 s_33) (scalpello-mestica-maildir-in-sub s_31 s_32 s_34))))
    (t (error "bottega: in-sub has no case for these arguments"))))

(defun scalpello-mestica-maildir-stored-in (a_35 a_36)
  (let* ((s_37 a_35) (s_38 a_36))
    (list
      'bind
      (scalpello-mestica-maildir--names-in
        (list 'place s_37 (scalpello-mestica-maildir--++ s_38 (cons "new" nil))))
      (lambda (fresh_39)
        (scalpello-mestica-maildir--as
          (lambda (looked_40)
            (scalpello-mestica-maildir--++
              (scalpello-mestica-maildir-in-sub s_38 "new" fresh_39)
              (scalpello-mestica-maildir-in-sub s_38 "cur" looked_40)))
          (scalpello-mestica-maildir--names-in
            (list 'place s_37 (scalpello-mestica-maildir--++ s_38 (cons "cur" nil)))))))))

(defun scalpello-mestica-maildir-with-id (a_41 a_42)
  (cond
    ((null a_42) nil)
    ((consp a_42)
      (let* ((s_44 a_41) (s_45 (car a_42)) (s_46 (cdr a_42)))
        (if (scalpello-mestica-maildir--same? s_44 (scalpello-mestica-maildir-stored-id s_45))
          (list s_45)
          (scalpello-mestica-maildir-with-id s_44 s_46))))
    (t (error "bottega: with-id has no case for these arguments"))))

(defun scalpello-mestica-maildir-concat-all (a_47)
  (cond
    ((null a_47) nil)
    ((consp a_47)
      (let* ((s_48 (car a_47)) (s_49 (cdr a_47)))
        (scalpello-mestica-maildir--++ s_48 (scalpello-mestica-maildir-concat-all s_49))))
    (t (error "bottega: concat-all has no case for these arguments"))))

(defun scalpello-mestica-maildir-find-letter (a_50 a_51 a_52)
  (let* ((s_53 a_50) (s_54 a_51) (s_55 a_52))
    (scalpello-mestica-maildir--as
      (lambda (ss_56) (scalpello-mestica-maildir-with-id s_55 ss_56))
      (list
        'bind
        (scalpello-mestica-maildir--each
          (scalpello-mestica-maildir--map
            (lambda (a_57) (scalpello-mestica-maildir-stored-in s_53 a_57))
            s_54))
        (lambda (sss_58) (list 'ret (scalpello-mestica-maildir-concat-all sss_58)))))))

(defun scalpello-mestica-maildir-moving (a_59 a_60 a_61 a_62)
  (let* ((s_63 a_59) (s_64 a_60) (s_65 a_61) (s_66 a_62))
    (list
      'move-file
      s_63
      (scalpello-mestica-maildir--++
        (scalpello-mestica-maildir-Stored.folder s_64)
        (cons
          (scalpello-mestica-maildir-Stored.sub s_64)
          (cons (scalpello-mestica-maildir-Stored.name s_64) nil)))
      (scalpello-mestica-maildir--++
        s_65
        (cons
          "cur"
          (cons
            (scalpello-mestica-maildir-flagged
              (scalpello-mestica-maildir-Stored.name s_64)
              s_66)
            nil))))))

(defun scalpello-mestica-maildir-move-letter (a_67 a_68 a_69 a_70)
  (let* ((s_71 a_67) (s_72 a_68) (s_73 a_69) (s_74 a_70))
    (scalpello-mestica-maildir--as
      (lambda (_x_75)
        (list
          'stored
          s_73
          "cur"
          (scalpello-mestica-maildir-flagged (scalpello-mestica-maildir-Stored.name s_72) s_74)))
      (list 'ask (scalpello-mestica-maildir-moving s_71 s_72 s_73 s_74)))))

(defun scalpello-mestica-maildir-put-letter (a_76 a_77 a_78 a_79)
  (let* ((s_80 a_76) (s_81 a_77) (s_82 a_78) (s_83 a_79))
    (list
      'bind
      (scalpello-mestica-maildir--a-fresh-name)
      (lambda (n_84)
        (scalpello-mestica-maildir--as
          (lambda (_x_85)
            (list
              'stored
              s_81
              "cur"
              (scalpello-mestica-maildir--concat
                n_84
                (scalpello-mestica-maildir--concat ":2," s_82))))
          (scalpello-mestica-maildir--written
            (list
              'place
              s_80
              (scalpello-mestica-maildir--++
                s_81
                (cons
                  "cur"
                  (cons
                    (scalpello-mestica-maildir--concat
                      n_84
                      (scalpello-mestica-maildir--concat ":2," s_82))
                    nil))))
            s_83))))))

(defun scalpello-mestica-maildir-read-letter (a_86 a_87)
  (let* ((s_88 a_86) (s_89 a_87))
    (list
      'bind
      (scalpello-mestica-maildir--text-in (scalpello-mestica-maildir-place-of s_88 s_89))
      (lambda (a_90) (scalpello-mestica-maildir--letter-in a_90)))))

(defun scalpello-mestica-maildir-Stored.folder (a_91)
  (cond
    ((and (consp a_91) (eq (car a_91) 'stored)) (let* ((s_92 (nth 1 a_91))) s_92))
    (t (error "bottega: Stored.folder has no case for these arguments"))))

(defun scalpello-mestica-maildir-Stored.name (a_95)
  (cond
    ((and (consp a_95) (eq (car a_95) 'stored)) (let* ((s_98 (nth 3 a_95))) s_98))
    (t (error "bottega: Stored.name has no case for these arguments"))))

(defun scalpello-mestica-maildir-Stored.sub (a_99)
  (cond
    ((and (consp a_99) (eq (car a_99) 'stored)) (let* ((s_101 (nth 2 a_99))) s_101))
    (t (error "bottega: Stored.sub has no case for these arguments"))))

(defun scalpello-mestica-maildir--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-mestica-maildir--id-of/match2484 (a_105 a_106)
  (cond
    ((null a_106) (let* ((s_107 a_105)) s_107))
    ((consp a_106) (let* ((s_109 (car a_106))) s_109))
    (t (error "bottega: id-of/match2484 has no case for these arguments"))))

(defun scalpello-mestica-maildir--flags-of/match2496 (_a_111 a_112)
  (cond
    ((and (consp a_112) (consp (cdr a_112))) (let* ((s_115 (car (cdr a_112)))) s_115))
    (t "")))

(defun scalpello-mestica-maildir--same? (a_119 a_120)
  (let* ((s_121 a_119) (s_122 a_120))
    (scalpello-mestica-maildir--not (scalpello-mestica-maildir--distinct? s_121 s_122))))

(defun scalpello-mestica-maildir--contains? (s x) (and (string-search x s) t))

(defun scalpello-mestica-maildir--++ (a_125 a_126)
  (cond
    ((null a_125) (let* ((s_128 a_126)) s_128))
    ((consp a_125)
      (let* ((s_130 (car a_125)) (s_131 (cdr a_125)) (s_132 a_126))
        (cons s_130 (scalpello-mestica-maildir--++ s_131 s_132))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-mestica-maildir--concat (a b) (concat a b))

(defun scalpello-mestica-maildir--names-in (a_135)
  (let* ((s_136 a_135))
    (scalpello-mestica-maildir--read-as
      (lambda (a_137) (scalpello-mestica-maildir--texts-of a_137))
      "a list of names"
      (list 'ask (list 'list-files s_136)))))

(defun scalpello-mestica-maildir--as (a_138 a_139)
  (let* ((s_142 a_138) (s_143 a_139))
    (list 'bind s_143 (lambda (a_144) (list 'ret (funcall s_142 a_144))))))

(defun scalpello-mestica-maildir--map (a_145 a_146)
  (cond
    ((null a_146) nil)
    ((consp a_146)
      (let* ((s_152 a_145) (s_153 (car a_146)) (s_154 (cdr a_146)))
        (cons (funcall s_152 s_153) (scalpello-mestica-maildir--map s_152 s_154))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-mestica-maildir--each (a_155)
  (cond
    ((null a_155) (list 'ret nil))
    ((consp a_155)
      (let* ((s_158 (car a_155)) (s_159 (cdr a_155)))
        (list
          'bind
          s_158
          (lambda (a_160)
            (scalpello-mestica-maildir--as
              (lambda (more_161) (cons a_160 more_161))
              (scalpello-mestica-maildir--each s_159))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-mestica-maildir--a-fresh-name ()
  (scalpello-mestica-maildir--read-as
    (lambda (a_162) (scalpello-mestica-maildir--text-of a_162))
    "a name"
    (list 'ask (list 'fresh-name))))

(defun scalpello-mestica-maildir--written (a_163 a_164)
  (let* ((s_165 a_163) (s_166 a_164)) (list 'ask (list 'write-file s_165 s_166))))

(defun scalpello-mestica-maildir--text-in (a_167)
  (let* ((s_168 a_167))
    (scalpello-mestica-maildir--read-as
      (lambda (a_169) (scalpello-mestica-maildir--text-of a_169))
      "a text"
      (list 'ask (list 'read-file s_168)))))

(defun scalpello-mestica-maildir--letter-in (a_170)
  (let* ((s_171 a_170))
    (scalpello-mestica-maildir--read-as
      (lambda (a_172) (scalpello-mestica-maildir--parsed-from a_172))
      "a letter"
      (list 'ask (list 'parse-letter s_171)))))

(defun scalpello-mestica-maildir--distinct? (a b) (not (string= a b)))

(defun scalpello-mestica-maildir--not (a_175)
  (cond (a_175 nil) ((not a_175) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-mestica-maildir--texts-of (a_176)
  (cond
    ((and (consp a_176) (eq (car a_176) 'none)) (list nil))
    ((and (consp a_176) (eq (car a_176) 'cell) (consp (nth 1 a_176)) (eq (car (nth 1 a_176)) 'text))
      (let* ((s_177 (nth 1 (nth 1 a_176))) (s_178 (nth 2 a_176)))
        (scalpello-mestica-maildir--texts-of/match1173
          s_177
          s_178
          (list 'cell (list 'text s_177) s_178)
          (scalpello-mestica-maildir--texts-of s_178))))
    (t nil)))

(defun scalpello-mestica-maildir--read-as (a_180 a_181 a_182)
  (let* ((s_184 a_180) (s_185 a_181) (s_186 a_182))
    (list
      'bind
      s_186
      (lambda (d_187)
        (scalpello-mestica-maildir--read-as/match1488
          s_184
          s_185
          s_186
          d_187
          (funcall s_184 d_187))))))

(defun scalpello-mestica-maildir--text-of (a_188)
  (cond
    ((and (consp a_188) (eq (car a_188) 'text)) (let* ((s_189 (nth 1 a_188))) (list s_189)))
    (t nil)))

(defun scalpello-mestica-maildir--parsed-from (a_191)
  (cond
    ((and (consp a_191) (eq (car a_191) 'cell) (consp (nth 1 a_191)) (eq (car (nth 1 a_191)) 'text) (consp (nth 2 a_191)) (eq (car (nth 2 a_191)) 'cell) (consp (nth 2 (nth 2 a_191))) (eq (car (nth 2 (nth 2 a_191))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_191)))) (eq (car (nth 1 (nth 2 (nth 2 a_191)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_191)))) (eq (car (nth 2 (nth 2 (nth 2 a_191)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_191))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_191))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_191))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_191))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))))) 'none))
      (let* ((s_192 (nth 1 (nth 1 a_191))) (s_193 (nth 1 (nth 2 a_191))) (s_194 (nth 1 (nth 1 (nth 2 (nth 2 a_191))))) (s_195 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_191)))))) (s_196 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))) (s_197 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191)))))))) (s_198 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_191))))))))))
        (scalpello-mestica-maildir--parsed-with
          s_192
          (scalpello-mestica-maildir--texts-of s_193)
          s_194
          s_195
          s_196
          s_197
          s_198)))
    (t nil)))

(defun scalpello-mestica-maildir--texts-of/match1173 (a_200 _a_201 _a_202 a_203)
  (cond
    ((null a_203) nil)
    ((consp a_203) (let* ((s_207 a_200) (s_210 (car a_203))) (list (cons s_207 s_210))))
    (t (error "bottega: texts-of/match1173 has no case for these arguments"))))

(defun scalpello-mestica-maildir--read-as/match1488 (_a_211 a_212 _a_213 _a_214 a_215)
  (cond
    ((null a_215)
      (let* ((s_218 a_212))
        (list 'fail (scalpello-mestica-maildir--concat "the answer is not " s_218))))
    ((consp a_215) (let* ((s_226 (car a_215))) (list 'ret s_226)))
    (t (error "bottega: read-as/match1488 has no case for these arguments"))))

(defun scalpello-mestica-maildir--parsed-with (a_227 a_228 a_229 a_230 a_231 a_232 a_233)
  (cond
    ((null a_228) nil)
    ((consp a_228)
      (let* ((s_240 a_227) (s_241 (car a_228)) (s_242 a_229) (s_243 a_230) (s_244 a_231) (s_245 a_232) (s_246 a_233))
        (list (list 'parsed s_240 s_241 s_242 s_243 s_244 s_245 s_246))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(provide 'scalpello-mestica-maildir)
;;; scalpello-mestica-maildir.el ends here
