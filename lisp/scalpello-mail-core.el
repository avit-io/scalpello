;;; scalpello-mail-core.el --- compiled by bottega from mail.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit mail.rkt and compile it again with
;;   racket -l bottega/elisp -- mail.rkt scalpello-mail-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   refused-nothing-sent : (Π ((id String)) (Π ((subject String)) (Π ((to (List String))) (Π ((because String)) (Π ((rest (List Reply))) (≡ (run (sending id subject to) (:: (refuses because) rest)) (trace #:outcome (stopped because) #:asked (:: (asked-whether subject to) nil) #:left rest)))))))
;;   kept : (Π ((id String)) (Π ((subject String)) (Π ((to (List String))) (Π ((d Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? (text "send") d) false) (≡ (run (sending id subject to) (:: (gives d) rest)) (trace #:outcome (stopped "not sent: the draft stays in Drafts") #:asked (:: (asked-whether subject to) nil) #:left rest))))))))
;;   sent : (Π ((id String)) (Π ((subject String)) (Π ((to (List String))) (Π ((d Datum)) (Π ((s Datum)) (Π ((f Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? (text "send") d) true) (≡ (run (sending id subject to) (:: (gives d) (:: (gives s) (:: (gives f) rest)))) (trace #:outcome (done (concat "sent to " (joined to))) #:asked (:: (asked-whether subject to) (:: (call "mail/send" (:: (text id) (map text to))) (:: (call "mail/file" (:: (text id) (:: (text "sent") nil))) nil))) #:left rest))))))))))
;;   at-start : (≡ (session mail a-morning nil) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco")
;;   a-reply-is-a-draft : (≡ (session mail a-morning (:: (reply "1") nil)) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» a draft to anna@bottega.it is in Drafts")
;;   a-person-sends : (≡ (session mail a-morning (:: (send "9") nil)) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» sent to anna@bottega.it")
;;   an-agent-does-not-send : (≡ (session mail offline-agent (:: (archive "2") (:: (send "9") nil))) "Inbox: 1 unseen, of 1 (not synchronized: the server does not answer)\nDec 05  anna@bottega.it  The fresco\nDrafts\nanna@bottega.it  Re: The fresco\n» archived\n» only a person can answer «Send «Re: The fresco» to anna@bottega.it?»")

;;; Code:

(defun scalpello-mail-core-seen-from (a_1)
  (cond
    ((and (consp a_1) (eq (car a_1) 'number))
      (let* ((s_2 (nth 1 a_1))) (list (scalpello-mail-core--nat=? s_2 1))))
    (t nil)))

(defun scalpello-mail-core-letter-with (a_4 a_5 a_6 a_7 a_8 a_9 a_10)
  (cond
    ((and (consp a_6) (consp a_9))
      (let* ((s_11 a_4) (s_12 a_5) (s_13 (car a_6)) (s_14 a_7) (s_15 a_8) (s_16 (car a_9)) (s_17 a_10))
        (list (list 'letter s_11 s_12 s_13 s_14 s_15 s_16 s_17))))
    (t nil)))

(defun scalpello-mail-core-letter-from (a_25)
  (cond
    ((and (consp a_25) (eq (car a_25) 'cell) (consp (nth 1 a_25)) (eq (car (nth 1 a_25)) 'text) (consp (nth 2 a_25)) (eq (car (nth 2 a_25)) 'cell) (consp (nth 1 (nth 2 a_25))) (eq (car (nth 1 (nth 2 a_25))) 'text) (consp (nth 2 (nth 2 a_25))) (eq (car (nth 2 (nth 2 a_25))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_25)))) (eq (car (nth 2 (nth 2 (nth 2 a_25)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_25))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_25))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_25))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_25))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25)))))))) 'none))
      (let* ((s_26 (nth 1 (nth 1 a_25))) (s_27 (nth 1 (nth 1 (nth 2 a_25)))) (s_28 (nth 1 (nth 2 (nth 2 a_25)))) (s_29 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_25)))))) (s_30 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_25))))))) (s_31 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25))))))) (s_32 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_25))))))))))
        (scalpello-mail-core-letter-with
          s_26
          s_27
          (scalpello-mail-core--all-of
            (lambda (a_33) (scalpello-mail-core--text-from a_33))
            s_28)
          s_29
          s_30
          (scalpello-mail-core-seen-from s_31)
          s_32)))
    (t nil)))

(defun scalpello-mail-core-mailbox-with (a_35 a_36)
  (cond
    ((and (consp a_35) (consp a_36))
      (let* ((s_37 (car a_35)) (s_38 (car a_36))) (list (list 'mailbox s_37 s_38))))
    (t nil)))

(defun scalpello-mail-core-mailbox-from (a_41)
  (cond
    ((and (consp a_41) (eq (car a_41) 'cell) (consp (nth 2 a_41)) (eq (car (nth 2 a_41)) 'cell) (consp (nth 2 (nth 2 a_41))) (eq (car (nth 2 (nth 2 a_41))) 'none))
      (let* ((s_42 (nth 1 a_41)) (s_43 (nth 1 (nth 2 a_41))))
        (scalpello-mail-core-mailbox-with
          (scalpello-mail-core--all-of
            (lambda (a_44) (scalpello-mail-core-letter-from a_44))
            s_42)
          (scalpello-mail-core--all-of
            (lambda (a_45) (scalpello-mail-core-letter-from a_45))
            s_43))))
    (t nil)))

(defun scalpello-mail-core-with (a_47) (let* ((s_48 a_47)) (cons (list 'text s_48) nil)))

(defun scalpello-mail-core-read-mail () (list 'ask (list 'call "mail/read" nil)))

(defun scalpello-mail-core-understood (a_49 a_50)
  (let* ((s_51 a_49) (s_52 a_50))
    (scalpello-mail-core--understood/match5304
      s_51
      s_52
      (scalpello-mail-core-mailbox-from s_52))))

(defun scalpello-mail-core-sync-and-read ()
  (scalpello-mail-core--asking
    (list
      'bind
      (list
        'recover
        (scalpello-mail-core--as (lambda (_x_53) nil) (list 'ask (list 'call "mail/sync" nil)))
        (lambda (why_54) (list 'ret (list why_54))))
      (lambda (warning_55)
        (scalpello-mail-core--as
          (let ((p_57 (lambda (box_56) (list 'arrived box_56 warning_55))))
            (lambda (a_58) (scalpello-mail-core-understood p_57 a_58)))
          (scalpello-mail-core-read-mail))))
    (lambda (m_59) m_59)
    (lambda (a_60) (list 'not-read a_60))))

(defun scalpello-mail-core-read-again ()
  (scalpello-mail-core--asking
    (scalpello-mail-core-read-mail)
    (let ((p_62 (lambda (a_61) (list 're-read a_61))))
      (lambda (a_63) (scalpello-mail-core-understood p_62 a_63)))
    (lambda (a_64) (list 'not-read a_64))))

(defun scalpello-mail-core-archiving (a_65)
  (let* ((s_66 a_65))
    (scalpello-mail-core--then
      (list
        'ask
        (list 'call "mail/file" (cons (list 'text s_66) (cons (list 'text "archive") nil))))
      (scalpello-mail-core--guard
        (list 'ask (list 'call "mail/where" (scalpello-mail-core-with s_66)))
        (let ((p_67 (list 'text "archive")))
          (lambda (a_68) (scalpello-mail-core--same-datum? p_67 a_68)))
        "the letter is not in the archive after moving it"
        (lambda (_x_69) (list 'ret s_66))))))

(defun scalpello-mail-core-joined (a_70)
  (cond
    ((null a_70) "")
    ((and (consp a_70) (null (cdr a_70))) (let* ((s_71 (car a_70))) s_71))
    ((consp a_70)
      (let* ((s_72 (car a_70)) (s_73 (cdr a_70)))
        (scalpello-mail-core--concat
          s_72
          (scalpello-mail-core--concat ", " (scalpello-mail-core-joined s_73)))))
    (t (error "bottega: joined has no case for these arguments"))))

(defun scalpello-mail-core-drafting (a_74 a_75 a_76 a_77)
  (let* ((s_78 a_74) (s_79 a_75) (s_80 a_76) (s_81 a_77))
    (scalpello-mail-core--as
      (lambda (_x_82)
        (scalpello-mail-core--concat
          "a draft to "
          (scalpello-mail-core--concat (scalpello-mail-core-joined s_78) " is in Drafts")))
      (list
        'ask
        (list
          'call
          "mail/draft"
          (cons
            (scalpello-mail-core--items-datum
              (scalpello-mail-core--map (lambda (a_83) (list 'text a_83)) s_78))
            (cons (list 'text s_79) (cons (list 'text s_80) (cons (list 'text s_81) nil)))))))))

(defun scalpello-mail-core-re (a_84)
  (let* ((s_85 a_84))
    (if (scalpello-mail-core--same? (scalpello-mail-core--substring s_85 0 3) "Re:")
      s_85
      (scalpello-mail-core--concat "Re: " s_85))))

(defun scalpello-mail-core-replying (a_86)
  (let* ((s_87 a_86))
    (list
      'bind
      (scalpello-mail-core--worded
        (list
          'ask
          (list
            'enter
            (scalpello-mail-core--concat "Reply to " (scalpello-mail-core-Letter.from s_87)))))
      (lambda (body_88)
        (scalpello-mail-core-drafting
          (cons (scalpello-mail-core-Letter.from s_87) nil)
          (scalpello-mail-core-re (scalpello-mail-core-Letter.subject s_87))
          body_88
          (scalpello-mail-core-Letter.id s_87))))))

(defun scalpello-mail-core-writing ()
  (list
    'bind
    (scalpello-mail-core--worded (list 'ask (list 'enter "To")))
    (lambda (to_89)
      (list
        'bind
        (scalpello-mail-core--worded (list 'ask (list 'enter "Subject")))
        (lambda (subject_90)
          (list
            'bind
            (scalpello-mail-core--worded (list 'ask (list 'enter "Text")))
            (lambda (body_91)
              (scalpello-mail-core-drafting (cons to_89 nil) subject_90 body_91 ""))))))))

(defun scalpello-mail-core-send-question (a_92 a_93)
  (let* ((s_94 a_92) (s_95 a_93))
    (scalpello-mail-core--concat
      "Send «"
      (scalpello-mail-core--concat
        s_94
        (scalpello-mail-core--concat
          "» to "
          (scalpello-mail-core--concat (scalpello-mail-core-joined s_95) "?"))))))

(defun scalpello-mail-core-sending-by (a_96 a_97 a_98 a_99)
  (let* ((s_100 a_96) (s_101 a_97) (s_102 a_98) (s_103 a_99))
    (list
      'bind
      (list
        'ask
        (list
          'in-person
          (scalpello-mail-core-send-question s_102 s_103)
          (cons "send" (cons "keep" nil))))
      (lambda (d_104)
        (if (funcall s_100 d_104)
          (scalpello-mail-core--then
            (list
              'ask
              (list
                'call
                "mail/send"
                (cons
                  (list 'text s_101)
                  (scalpello-mail-core--map (lambda (a_105) (list 'text a_105)) s_103))))
            (list
              'recover
              (scalpello-mail-core--as
                (lambda (_x_106)
                  (scalpello-mail-core--concat "sent to " (scalpello-mail-core-joined s_103)))
                (list
                  'ask
                  (list
                    'call
                    "mail/file"
                    (cons (list 'text s_101) (cons (list 'text "sent") nil)))))
              (lambda (why_107)
                (list
                  'ret
                  (scalpello-mail-core--concat "sent, but not filed among the sent: " why_107)))))
          (list 'fail "not sent: the draft stays in Drafts"))))))

(defun scalpello-mail-core-sending (a_108 a_109 a_110)
  (let* ((s_111 a_108) (s_112 a_109) (s_113 a_110))
    (scalpello-mail-core-sending-by
      (let ((p_114 (list 'text "send")))
        (lambda (a_115) (scalpello-mail-core--same-datum? p_114 a_115)))
      s_111
      s_112
      s_113)))

(defun scalpello-mail-core-find-letter (a_116 a_117)
  (cond
    ((null a_117) nil)
    ((consp a_117)
      (let* ((s_119 a_116) (s_120 (car a_117)) (s_121 (cdr a_117)))
        (if (scalpello-mail-core--same? s_119 (scalpello-mail-core-Letter.id s_120))
          (list s_120)
          (scalpello-mail-core-find-letter s_119 s_121))))
    (t (error "bottega: find-letter has no case for these arguments"))))

(defun scalpello-mail-core-in-the-mail (a_122)
  (let* ((s_123 a_122))
    (scalpello-mail-core--in-the-mail/match5615 s_123 (scalpello-mail-core--known s_123))))

(defun scalpello-mail-core-marked (a_124 a_125)
  (let* ((s_126 a_124) (s_127 a_125))
    (if (scalpello-mail-core--same? s_126 (scalpello-mail-core-Letter.id s_127))
      (list
        'letter
        (scalpello-mail-core-Letter.id s_127)
        (scalpello-mail-core-Letter.from s_127)
        (scalpello-mail-core-Letter.to s_127)
        (scalpello-mail-core-Letter.subject s_127)
        (scalpello-mail-core-Letter.date s_127)
        t
        (scalpello-mail-core-Letter.body s_127))
      s_127)))

(defun scalpello-mail-core-mark-in (a_128 a_129)
  (let* ((s_130 a_128) (s_131 a_129))
    (scalpello-mail-core--map (lambda (a_132) (scalpello-mail-core-marked s_130 a_132)) s_131)))

(defun scalpello-mail-core-without (a_133 a_134)
  (cond
    ((null a_134) nil)
    ((consp a_134)
      (let* ((s_136 a_133) (s_137 (car a_134)) (s_138 (cdr a_134)))
        (if (scalpello-mail-core--same? s_136 (scalpello-mail-core-Letter.id s_137))
          (scalpello-mail-core-without s_136 s_138)
          (cons s_137 (scalpello-mail-core-without s_136 s_138)))))
    (t (error "bottega: without has no case for these arguments"))))

(defun scalpello-mail-core-on-inbox (a_139 a_140)
  (let* ((s_141 a_139) (s_142 a_140))
    (list
      'mailbox
      (funcall s_141 (scalpello-mail-core-Mailbox.inbox s_142))
      (scalpello-mail-core-Mailbox.drafts s_142))))

(defun scalpello-mail-core-with-mail (a_143 a_144)
  (let* ((s_145 a_143) (s_146 a_144))
    (list
      'model
      s_146
      (scalpello-mail-core-Model.warning s_145)
      (scalpello-mail-core-Model.opened s_145))))

(defun scalpello-mail-core-saying (a_147 a_148)
  (let* ((s_149 a_147) (s_150 a_148)) (list 'step s_149 (cons (list 'say s_150) nil))))

(defun scalpello-mail-core-doing (a_151 a_152)
  (let* ((s_153 a_151) (s_154 a_152))
    (list
      'step
      s_153
      (cons
        (scalpello-mail-core--asking
          s_154
          (lambda (a_155) (list 'said a_155))
          (lambda (a_156) (list 'said a_156)))
        nil))))

(defun scalpello-mail-core-opening (a_157 a_158 a_159)
  (cond
    ((null a_159) (let* ((s_160 a_157)) (list 'step s_160 nil)))
    ((consp a_159)
      (let* ((s_162 a_157) (s_163 a_158) (s_164 (car a_159)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core-Model.mail s_162)
            (scalpello-mail-core-Model.warning s_162)
            (scalpello-mail-core--toggle s_163 (scalpello-mail-core-Model.opened s_162)))
          (if (scalpello-mail-core-Letter.seen s_164)
            nil
            (cons
              (scalpello-mail-core--asking
                (list 'ask (list 'call "mail/seen" (scalpello-mail-core-with s_163)))
                (lambda (_x_165) (list 'marked-seen s_163))
                (lambda (a_166) (list 'said a_166)))
              nil)))))
    (t (error "bottega: opening has no case for these arguments"))))

(defun scalpello-mail-core-to-send (a_167 a_168)
  (cond
    ((null a_168) (let* ((s_169 a_167)) (list 'step s_169 nil)))
    ((consp a_168)
      (let* ((s_170 a_167) (s_171 (car a_168)))
        (scalpello-mail-core--to-send/match5919
          s_170
          s_171
          (list s_171)
          (scalpello-mail-core-Letter.to s_171))))
    (t (error "bottega: to-send has no case for these arguments"))))

(defun scalpello-mail-core-to-reply (a_172 a_173)
  (cond
    ((null a_173) (let* ((s_174 a_172)) (list 'step s_174 nil)))
    ((consp a_173)
      (let* ((s_175 a_172) (s_176 (car a_173)))
        (scalpello-mail-core-doing s_175 (scalpello-mail-core-replying s_176))))
    (t (error "bottega: to-reply has no case for these arguments"))))

(defun scalpello-mail-core-update (a_177 a_178)
  (cond
    ((and (consp a_178) (eq (car a_178) 'arrived))
      (let* ((s_179 a_177) (s_180 (nth 1 a_178)) (s_181 (nth 2 a_178)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_180 (scalpello-mail-core-Model.mail s_179))
            s_181
            (scalpello-mail-core-Model.opened s_179))
          nil)))
    ((and (consp a_178) (eq (car a_178) 're-read))
      (let* ((s_182 a_177) (s_183 (nth 1 a_178)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_183 (scalpello-mail-core-Model.mail s_182))
            (scalpello-mail-core-Model.warning s_182)
            (scalpello-mail-core-Model.opened s_182))
          nil)))
    ((and (consp a_178) (eq (car a_178) 'not-read))
      (let* ((s_184 a_177) (s_185 (nth 1 a_178)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_184
            (scalpello-mail-core--lost s_185 (scalpello-mail-core-Model.mail s_184)))
          (scalpello-mail-core--concat "the mail cannot be read: " s_185))))
    ((and (consp a_178) (eq (car a_178) 'open))
      (let* ((s_186 a_177) (s_187 (nth 1 a_178)))
        (scalpello-mail-core-opening
          s_186
          s_187
          (scalpello-mail-core-find-letter
            s_187
            (scalpello-mail-core-in-the-mail (scalpello-mail-core-Model.mail s_186))))))
    ((and (consp a_178) (eq (car a_178) 'marked-seen))
      (let* ((s_188 a_177) (s_189 (nth 1 a_178)))
        (list
          'step
          (scalpello-mail-core-with-mail
            s_188
            (scalpello-mail-core--amend
              (let ((p_191 (lambda (a_190) (scalpello-mail-core-mark-in s_189 a_190))))
                (lambda (a_192) (scalpello-mail-core-on-inbox p_191 a_192)))
              (scalpello-mail-core-Model.mail s_188)))
          nil)))
    ((and (consp a_178) (eq (car a_178) 'archive))
      (let* ((s_193 a_177) (s_194 (nth 1 a_178)))
        (list
          'step
          s_193
          (cons
            (scalpello-mail-core--asking
              (scalpello-mail-core-archiving s_194)
              (lambda (a_195) (list 'archived a_195))
              (lambda (a_196) (list 'said a_196)))
            nil))))
    ((and (consp a_178) (eq (car a_178) 'archived))
      (let* ((s_197 a_177) (s_198 (nth 1 a_178)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_197
            (scalpello-mail-core--amend
              (let ((p_200 (lambda (a_199) (scalpello-mail-core-without s_198 a_199))))
                (lambda (a_201) (scalpello-mail-core-on-inbox p_200 a_201)))
              (scalpello-mail-core-Model.mail s_197)))
          "archived")))
    ((and (consp a_178) (eq (car a_178) 'reply))
      (let* ((s_202 a_177) (s_203 (nth 1 a_178)))
        (scalpello-mail-core-to-reply
          s_202
          (scalpello-mail-core-find-letter
            s_203
            (scalpello-mail-core-in-the-mail (scalpello-mail-core-Model.mail s_202))))))
    ((and (consp a_178) (eq (car a_178) 'write))
      (let* ((s_204 a_177)) (scalpello-mail-core-doing s_204 (scalpello-mail-core-writing))))
    ((and (consp a_178) (eq (car a_178) 'edit))
      (let* ((s_205 a_177) (s_206 (nth 1 a_178)))
        (list
          'step
          s_205
          (cons
            (scalpello-mail-core--asking
              (list 'ask (list 'call "mail/edit" (scalpello-mail-core-with s_206)))
              (lambda (_x_207) (list 'said ""))
              (lambda (a_208) (list 'said a_208)))
            nil))))
    ((and (consp a_178) (eq (car a_178) 'send))
      (let* ((s_209 a_177) (s_210 (nth 1 a_178)))
        (scalpello-mail-core-to-send
          s_209
          (scalpello-mail-core-find-letter
            s_210
            (scalpello-mail-core-in-the-mail (scalpello-mail-core-Model.mail s_209))))))
    ((and (consp a_178) (eq (car a_178) 'said))
      (let* ((s_211 a_177) (s_212 (nth 1 a_178)))
        (if (scalpello-mail-core--same? s_212 "")
          (list 'step s_211 nil)
          (scalpello-mail-core-saying s_211 s_212))))
    ((and (consp a_178) (eq (car a_178) 'changed))
      (let* ((s_213 a_177)) (list 'step s_213 (cons (scalpello-mail-core-read-again) nil))))
    ((and (consp a_178) (eq (car a_178) 'reload))
      (let* ((s_214 a_177)) (list 'step s_214 (cons (scalpello-mail-core-sync-and-read) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-mail-core-body-items (a_215 a_216 a_217)
  (cond
    ((null a_217) nil)
    ((consp a_217)
      (let* ((s_220 a_215) (s_221 a_216) (s_222 (car a_217)) (s_223 (cdr a_217)))
        (cons
          (list
            'item
            (scalpello-mail-core--concat
              s_220
              (scalpello-mail-core--concat "/" (scalpello-mail-core--show s_221)))
            (cons (scalpello-mail-core--plain s_222) nil)
            nil)
          (scalpello-mail-core-body-items s_220 (1+ s_221) s_223))))
    (t (error "bottega: body-items has no case for these arguments"))))

(defun scalpello-mail-core-the-text (a_224)
  (let* ((s_225 a_224))
    (scalpello-mail-core-body-items
      (scalpello-mail-core-Letter.id s_225)
      1
      (scalpello-mail-core--split (scalpello-mail-core-Letter.body s_225) "\n"))))

(defun scalpello-mail-core-seen-tone (a_226)
  (let* ((s_227 a_226)) (if s_227 (list 'muted) (list 'neutral))))

(defun scalpello-mail-core-letter-entry (a_228)
  (let* ((s_229 a_228))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-Letter.id s_229)
        (cons
          (scalpello-mail-core--toned
            (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_229))
            (scalpello-mail-core-Letter.date s_229))
          (cons
            (scalpello-mail-core--toned
              (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_229))
              (scalpello-mail-core-Letter.from s_229))
            (cons
              (scalpello-mail-core--toned
                (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_229))
                (scalpello-mail-core-Letter.subject s_229))
              nil)))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-Letter.id s_229)))
          (cons
            (list 'action "a" "archive" (list 'archive (scalpello-mail-core-Letter.id s_229)))
            (cons
              (list 'action "r" "reply" (list 'reply (scalpello-mail-core-Letter.id s_229)))
              nil))))
      (scalpello-mail-core-the-text s_229))))

(defun scalpello-mail-core-draft-entry (a_230)
  (let* ((s_231 a_230))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-Letter.id s_231)
        (cons
          (scalpello-mail-core--plain
            (scalpello-mail-core-joined (scalpello-mail-core-Letter.to s_231)))
          (cons (scalpello-mail-core--plain (scalpello-mail-core-Letter.subject s_231)) nil))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-Letter.id s_231)))
          (cons
            (list 'action "e" "edit" (list 'edit (scalpello-mail-core-Letter.id s_231)))
            (cons
              (list 'action "s" "send" (list 'send (scalpello-mail-core-Letter.id s_231)))
              nil))))
      (scalpello-mail-core-the-text s_231))))

(defun scalpello-mail-core-unseen (a_232)
  (cond
    ((null a_232) 0)
    ((consp a_232)
      (let* ((s_233 (car a_232)) (s_234 (cdr a_232)))
        (if (scalpello-mail-core-Letter.seen s_233)
          (scalpello-mail-core-unseen s_234)
          (1+ (scalpello-mail-core-unseen s_234)))))
    (t (error "bottega: unseen has no case for these arguments"))))

(defun scalpello-mail-core-warned (a_235 a_236)
  (cond
    ((null a_236) (let* ((s_237 a_235)) s_237))
    ((consp a_236)
      (let* ((s_238 a_235) (s_239 (car a_236)))
        (scalpello-mail-core--concat
          s_238
          (scalpello-mail-core--concat
            " (not synchronized: "
            (scalpello-mail-core--concat s_239 ")")))))
    (t (error "bottega: warned has no case for these arguments"))))

(defun scalpello-mail-core-headline (a_240 a_241)
  (let* ((s_242 a_240) (s_243 a_241))
    (scalpello-mail-core--toned
      (if (scalpello-mail-core--nat=? (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_242)) 0)
        (list 'muted)
        (list 'neutral))
      (scalpello-mail-core-warned
        (scalpello-mail-core--concat
          "Inbox: "
          (scalpello-mail-core--concat
            (scalpello-mail-core--show
              (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_242)))
            (scalpello-mail-core--concat
              " unseen, of "
              (scalpello-mail-core--show
                (scalpello-mail-core--length (scalpello-mail-core-Mailbox.inbox s_242))))))
        s_243))))

(defun scalpello-mail-core-drafts-blocks (a_244 a_245)
  (cond
    ((null a_244) nil)
    (t
      (let* ((s_247 a_244) (s_248 a_245))
        (cons
          (list 'heading (scalpello-mail-core--plain "Drafts"))
          (cons
            (list
              'table
              nil
              (scalpello-mail-core--map
                (lambda (a_249) (scalpello-mail-core-draft-entry a_249))
                s_247)
              s_248)
            nil))))))

(defun scalpello-mail-core-mail-blocks (a_250 a_251 a_252)
  (let* ((s_253 a_250) (s_254 a_251) (s_255 a_252))
    (cons
      (list 'heading (scalpello-mail-core-headline s_253 s_254))
      (cons
        (list
          'table
          nil
          (scalpello-mail-core--map
            (lambda (a_256) (scalpello-mail-core-letter-entry a_256))
            (scalpello-mail-core-Mailbox.inbox s_253))
          s_255)
        (scalpello-mail-core-drafts-blocks (scalpello-mail-core-Mailbox.drafts s_253) s_255)))))

(defun scalpello-mail-core-blocks (a_257)
  (let* ((s_258 a_257))
    (scalpello-mail-core--blocks/match6504 s_258 (scalpello-mail-core-Model.mail s_258))))

(defun scalpello-mail-core-render (a_259)
  (let* ((s_260 a_259))
    (scalpello-mail-core--lay-out
      (list
        'layout
        (scalpello-mail-core-blocks s_260)
        (cons (list 'action "w" "write" (list 'write)) nil)))))

(defun scalpello-mail-core-listening (_a_261)
  (cons
    (scalpello-mail-core--on-revert "reload")
    (cons (list 'listen "changed" "mail/folders" nil) nil)))

(defun scalpello-mail-core-heard (a_263 _a_264)
  (let* ((s_265 a_263))
    (if (scalpello-mail-core--same? s_265 "reload") (list 'reload) (list 'changed))))

(defun scalpello-mail-core-mail ()
  (list
    'app
    (list
      'step
      (list 'model (list 'waiting) nil nil)
      (cons (scalpello-mail-core-sync-and-read) nil))
    (lambda (a_267) (lambda (a_268) (scalpello-mail-core-update a_267 a_268)))
    (lambda (a_269) (scalpello-mail-core-render a_269))
    (lambda (a_270) (lambda (a_271) (scalpello-mail-core-heard a_270 a_271)))
    (lambda (a_272) (scalpello-mail-core-listening a_272))))

(defun scalpello-mail-core-asked-whether (a_273 a_274)
  (let* ((s_275 a_273) (s_276 a_274))
    (list
      'in-person
      (scalpello-mail-core-send-question s_275 s_276)
      (cons "send" (cons "keep" nil)))))

(defun scalpello-mail-core-a-letter (a_277 a_278 a_279 a_280 a_281 a_282)
  (let* ((s_283 a_277) (s_284 a_278) (s_285 a_279) (s_286 a_280) (s_287 a_281) (s_288 a_282))
    (scalpello-mail-core--items-datum
      (cons
        (list 'text s_283)
        (cons
          (list 'text s_284)
          (cons
            (scalpello-mail-core--items-datum (cons (list 'text "me@avit.io") nil))
            (cons
              (list 'text s_285)
              (cons
                (list 'text s_286)
                (cons (list 'number s_287) (cons (list 'text s_288) nil))))))))))

(defun scalpello-mail-core-a-draft (a_289 a_290 a_291 a_292)
  (let* ((s_293 a_289) (s_294 a_290) (s_295 a_291) (s_296 a_292))
    (scalpello-mail-core--items-datum
      (cons
        (list 'text s_293)
        (cons
          (list 'text "me@avit.io")
          (cons
            (scalpello-mail-core--items-datum (cons (list 'text s_294) nil))
            (cons
              (list 'text s_295)
              (cons (list 'text "") (cons (list 'number 1) (cons (list 'text s_296) nil))))))))))

(defun scalpello-mail-core-this-morning ()
  (scalpello-mail-core--items-datum
    (cons
      (scalpello-mail-core--items-datum
        (cons
          (scalpello-mail-core-a-letter
            "1"
            "anna@bottega.it"
            "The fresco"
            "Dec 05"
            0
            "The plaster is ready.\nCome tomorrow.")
          (cons
            (scalpello-mail-core-a-letter
              "2"
              "ci@github.com"
              "Run failed"
              "Dec 04"
              1
              "roundtrip: failed")
            nil)))
      (cons
        (scalpello-mail-core--items-datum
          (cons
            (scalpello-mail-core-a-draft
              "9"
              "anna@bottega.it"
              "Re: The fresco"
              "I will be there.")
            nil))
        nil))))

(defun scalpello-mail-core-a-morning (a_297)
  (cond
    ((and (consp a_297) (eq (car a_297) 'call))
      (let* ((s_298 (nth 1 a_297)))
        (if (scalpello-mail-core--same? s_298 "mail/read")
          (list (list 'gives (scalpello-mail-core-this-morning)))
          (if (scalpello-mail-core--same? s_298 "mail/where")
            (list (list 'gives (list 'text "archive")))
            (list (list 'gives (list 'none)))))))
    ((and (consp a_297) (eq (car a_297) 'in-person) (null (nth 2 a_297))) nil)
    ((and (consp a_297) (eq (car a_297) 'in-person) (consp (nth 2 a_297)))
      (let* ((s_302 (car (nth 2 a_297)))) (list (list 'gives (list 'text s_302)))))
    ((and (consp a_297) (eq (car a_297) 'enter))
      (let* ((s_304 (nth 1 a_297)))
        (list (list 'gives (list 'text (scalpello-mail-core--concat "an answer to " s_304))))))
    (t nil)))

(defun scalpello-mail-core-offline-agent (a_306)
  (cond
    ((and (consp a_306) (eq (car a_306) 'call))
      (let* ((s_307 (nth 1 a_306)) (s_308 (nth 2 a_306)))
        (if (scalpello-mail-core--same? s_307 "mail/sync")
          (list (list 'refuses "the server does not answer"))
          (scalpello-mail-core-a-morning (list 'call s_307 s_308)))))
    ((and (consp a_306) (eq (car a_306) 'in-person))
      (let* ((s_309 (nth 1 a_306)))
        (list
          (list
            'refuses
            (scalpello-mail-core--concat
              "only a person can answer «"
              (scalpello-mail-core--concat s_309 "»"))))))
    (t (let* ((s_311 a_306)) (scalpello-mail-core-a-morning s_311)))))

(defun scalpello-mail-core-Letter.body (a_312)
  (cond
    ((and (consp a_312) (eq (car a_312) 'letter)) (let* ((s_319 (nth 7 a_312))) s_319))
    (t (error "bottega: Letter.body has no case for these arguments"))))

(defun scalpello-mail-core-Letter.date (a_320)
  (cond
    ((and (consp a_320) (eq (car a_320) 'letter)) (let* ((s_325 (nth 5 a_320))) s_325))
    (t (error "bottega: Letter.date has no case for these arguments"))))

(defun scalpello-mail-core-Letter.from (a_328)
  (cond
    ((and (consp a_328) (eq (car a_328) 'letter)) (let* ((s_330 (nth 2 a_328))) s_330))
    (t (error "bottega: Letter.from has no case for these arguments"))))

(defun scalpello-mail-core-Letter.id (a_336)
  (cond
    ((and (consp a_336) (eq (car a_336) 'letter)) (let* ((s_337 (nth 1 a_336))) s_337))
    (t (error "bottega: Letter.id has no case for these arguments"))))

(defun scalpello-mail-core-Letter.seen (a_344)
  (cond
    ((and (consp a_344) (eq (car a_344) 'letter)) (let* ((s_350 (nth 6 a_344))) s_350))
    (t (error "bottega: Letter.seen has no case for these arguments"))))

(defun scalpello-mail-core-Letter.subject (a_352)
  (cond
    ((and (consp a_352) (eq (car a_352) 'letter)) (let* ((s_356 (nth 4 a_352))) s_356))
    (t (error "bottega: Letter.subject has no case for these arguments"))))

(defun scalpello-mail-core-Letter.to (a_360)
  (cond
    ((and (consp a_360) (eq (car a_360) 'letter)) (let* ((s_363 (nth 3 a_360))) s_363))
    (t (error "bottega: Letter.to has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.drafts (a_368)
  (cond
    ((and (consp a_368) (eq (car a_368) 'mailbox)) (let* ((s_370 (nth 2 a_368))) s_370))
    (t (error "bottega: Mailbox.drafts has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.inbox (a_371)
  (cond
    ((and (consp a_371) (eq (car a_371) 'mailbox)) (let* ((s_372 (nth 1 a_371))) s_372))
    (t (error "bottega: Mailbox.inbox has no case for these arguments"))))

(defun scalpello-mail-core-Model.mail (a_374)
  (cond
    ((and (consp a_374) (eq (car a_374) 'model)) (let* ((s_375 (nth 1 a_374))) s_375))
    (t (error "bottega: Model.mail has no case for these arguments"))))

(defun scalpello-mail-core-Model.opened (a_378)
  (cond
    ((and (consp a_378) (eq (car a_378) 'model)) (let* ((s_381 (nth 3 a_378))) s_381))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-mail-core-Model.warning (a_382)
  (cond
    ((and (consp a_382) (eq (car a_382) 'model)) (let* ((s_384 (nth 2 a_382))) s_384))
    (t (error "bottega: Model.warning has no case for these arguments"))))

(defun scalpello-mail-core--nat=? (a_386 a_387) (= a_386 a_387))

(defun scalpello-mail-core--text-from (a_388)
  (cond
    ((and (consp a_388) (eq (car a_388) 'text)) (let* ((s_389 (nth 1 a_388))) (list s_389)))
    (t nil)))

(defun scalpello-mail-core--all-of (a_391 a_392)
  (cond
    ((and (consp a_392) (eq (car a_392) 'none)) (list nil))
    ((and (consp a_392) (eq (car a_392) 'cell))
      (let* ((s_396 a_391) (s_397 (nth 1 a_392)) (s_398 (nth 2 a_392)))
        (scalpello-mail-core--together
          (funcall s_396 s_397)
          (scalpello-mail-core--all-of s_396 s_398))))
    (t nil)))

(defun scalpello-mail-core--understood/match5304 (a_402 _a_403 a_404)
  (cond
    ((null a_404) (list 'not-read "the folders do not have the expected shape"))
    ((consp a_404) (let* ((s_407 a_402) (s_409 (car a_404))) (funcall s_407 s_409)))
    (t (error "bottega: understood/match5304 has no case for these arguments"))))

(defun scalpello-mail-core--as (a_410 a_411)
  (let* ((s_414 a_410) (s_415 a_411))
    (list 'bind s_415 (lambda (a_416) (list 'ret (funcall s_414 a_416))))))

(defun scalpello-mail-core--asking (a_417 a_418 a_419)
  (let* ((s_422 a_417) (s_423 a_418) (s_424 a_419))
    (list
      'perform
      (list
        'recover
        (scalpello-mail-core--as s_423 s_422)
        (lambda (why_425) (list 'ret (funcall s_424 why_425)))))))

(defun scalpello-mail-core--same-datum? (a_426 a_427)
  (cond
    ((and (consp a_426) (eq (car a_426) 'none) (consp a_427) (eq (car a_427) 'none)) t)
    ((and (consp a_426) (eq (car a_426) 'text) (consp a_427) (eq (car a_427) 'text))
      (let* ((s_428 (nth 1 a_426)) (s_429 (nth 1 a_427)))
        (scalpello-mail-core--same? s_428 s_429)))
    ((and (consp a_426) (eq (car a_426) 'number) (consp a_427) (eq (car a_427) 'number))
      (let* ((s_430 (nth 1 a_426)) (s_431 (nth 1 a_427)))
        (scalpello-mail-core--nat=? s_430 s_431)))
    ((and (consp a_426) (eq (car a_426) 'cell) (consp a_427) (eq (car a_427) 'cell))
      (let* ((s_432 (nth 1 a_426)) (s_433 (nth 2 a_426)) (s_434 (nth 1 a_427)) (s_435 (nth 2 a_427)))
        (if (scalpello-mail-core--same-datum? s_432 s_434)
          (scalpello-mail-core--same-datum? s_433 s_435)
          nil)))
    (t nil)))

(defun scalpello-mail-core--guard (a_438 a_439 a_440 a_441)
  (let* ((s_444 a_438) (s_445 a_439) (s_446 a_440) (s_447 a_441))
    (list
      'bind
      s_444
      (lambda (a_448) (if (funcall s_445 a_448) (funcall s_447 a_448) (list 'fail s_446))))))

(defun scalpello-mail-core--then (a_449 a_450)
  (let* ((s_453 a_449) (s_454 a_450)) (list 'bind s_453 (lambda (_x_455) s_454))))

(defun scalpello-mail-core--concat (a b) (concat a b))

(defun scalpello-mail-core--map (a_458 a_459)
  (cond
    ((null a_459) nil)
    ((consp a_459)
      (let* ((s_465 a_458) (s_466 (car a_459)) (s_467 (cdr a_459)))
        (cons (funcall s_465 s_466) (scalpello-mail-core--map s_465 s_467))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-mail-core--items-datum (a_468)
  (cond
    ((null a_468) (list 'none))
    ((consp a_468)
      (let* ((s_469 (car a_468)) (s_470 (cdr a_468)))
        (list 'cell s_469 (scalpello-mail-core--items-datum s_470))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-mail-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-mail-core--same? (a_474 a_475)
  (let* ((s_476 a_474) (s_477 a_475))
    (scalpello-mail-core--not (scalpello-mail-core--distinct? s_476 s_477))))

(defun scalpello-mail-core--worded (a_478)
  (let* ((s_479 a_478))
    (list 'bind s_479 (lambda (d_480) (scalpello-mail-core--worded/match994 s_479 d_480 d_480)))))

(defun scalpello-mail-core--known (a_481)
  (cond
    ((and (consp a_481) (eq (car a_481) 'fresh)) (let* ((s_483 (nth 1 a_481))) (list s_483)))
    ((and (consp a_481) (eq (car a_481) 'stale)) (let* ((s_485 (nth 1 a_481))) (list s_485)))
    (t nil)))

(defun scalpello-mail-core--in-the-mail/match5615 (_a_489 a_490)
  (cond
    ((null a_490) nil)
    ((consp a_490)
      (let* ((s_493 (car a_490)))
        (scalpello-mail-core--++
          (scalpello-mail-core-Mailbox.inbox s_493)
          (scalpello-mail-core-Mailbox.drafts s_493))))
    (t (error "bottega: in-the-mail/match5615 has no case for these arguments"))))

(defun scalpello-mail-core--toggle (a_494 a_495)
  (cond
    ((null a_495) (let* ((s_496 a_494)) (list s_496)))
    ((consp a_495)
      (let* ((s_497 a_494) (s_498 (car a_495)))
        (if (scalpello-mail-core--same? s_498 s_497) nil (list s_497))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-mail-core--to-send/match5919 (a_499 a_500 _a_501 a_502)
  (cond
    ((null a_502)
      (let* ((s_503 a_499)) (scalpello-mail-core-saying s_503 "the draft has no recipient")))
    (t
      (let* ((s_506 a_499) (s_507 a_500))
        (scalpello-mail-core-doing
          s_506
          (scalpello-mail-core-sending
            (scalpello-mail-core-Letter.id s_507)
            (scalpello-mail-core-Letter.subject s_507)
            (scalpello-mail-core-Letter.to s_507)))))))

(defun scalpello-mail-core--now (a_510 _a_511) (let* ((s_513 a_510)) (list 'fresh s_513)))

(defun scalpello-mail-core--lost (a_515 a_516)
  (cond
    ((and (consp a_516) (eq (car a_516) 'fresh))
      (let* ((s_518 a_515) (s_519 (nth 1 a_516))) (list 'stale s_519 s_518)))
    ((and (consp a_516) (eq (car a_516) 'stale))
      (let* ((s_521 a_515) (s_522 (nth 1 a_516))) (list 'stale s_522 s_521)))
    (t (let* ((s_525 a_515)) (list 'unread s_525)))))

(defun scalpello-mail-core--amend (a_527 a_528)
  (cond
    ((and (consp a_528) (eq (car a_528) 'fresh))
      (let* ((s_530 a_527) (s_531 (nth 1 a_528))) (list 'fresh (funcall s_530 s_531))))
    ((and (consp a_528) (eq (car a_528) 'stale))
      (let* ((s_533 a_527) (s_534 (nth 1 a_528)) (s_535 (nth 2 a_528)))
        (list 'stale (funcall s_533 s_534) s_535)))
    (t (let* ((s_538 a_528)) s_538))))

(defun scalpello-mail-core--show (n) (number-to-string n))

(defun scalpello-mail-core--plain (a_540)
  (let* ((s_541 a_540)) (list 'span (list 'neutral) s_541)))

(defun scalpello-mail-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-mail-core--toned (a_544 a_545)
  (let* ((s_546 a_544) (s_547 a_545)) (list 'span s_546 s_547)))

(defun scalpello-mail-core--length (a_548)
  (cond
    ((null a_548) 0)
    ((consp a_548)
      (let* ((s_552 (cdr a_548)))
        (scalpello-mail-core--+ 1 (scalpello-mail-core--length s_552))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-mail-core--blocks/match6504 (a_553 a_554)
  (cond
    ((and (consp a_554) (eq (car a_554) 'waiting))
      (cons (list 'heading (scalpello-mail-core--toned (list 'muted) "Mail: reading...")) nil))
    ((and (consp a_554) (eq (car a_554) 'unread))
      (let* ((s_557 (nth 1 a_554)))
        (cons
          (list
            'heading
            (scalpello-mail-core--toned
              (list 'bad)
              (scalpello-mail-core--concat "The mail cannot be read: " s_557)))
          nil)))
    ((and (consp a_554) (eq (car a_554) 'fresh))
      (let* ((s_558 a_553) (s_559 (nth 1 a_554)))
        (scalpello-mail-core-mail-blocks
          s_559
          (scalpello-mail-core-Model.warning s_558)
          (scalpello-mail-core-Model.opened s_558))))
    ((and (consp a_554) (eq (car a_554) 'stale))
      (let* ((s_560 a_553) (s_561 (nth 1 a_554)) (s_562 (nth 2 a_554)))
        (scalpello-mail-core-mail-blocks
          s_561
          (list s_562)
          (scalpello-mail-core-Model.opened s_560))))
    (t (error "bottega: blocks/match6504 has no case for these arguments"))))

(defun scalpello-mail-core--lay-out (a_563)
  (let* ((s_565 a_563))
    (list
      'page
      (scalpello-mail-core--lay-blocks (scalpello-mail-core--Layout.blocks s_565))
      (scalpello-mail-core--Layout.anywhere s_565))))

(defun scalpello-mail-core--on-revert (a_566)
  (let* ((s_567 a_566)) (list 'listen s_567 "emacs/revert" nil)))

(defun scalpello-mail-core--together (a_568 a_569)
  (cond
    ((and (consp a_568) (consp a_569))
      (let* ((s_571 (car a_568)) (s_572 (car a_569))) (list (cons s_571 s_572))))
    (t nil)))

(defun scalpello-mail-core--distinct? (a b) (not (string= a b)))

(defun scalpello-mail-core--not (a_578)
  (cond (a_578 nil) ((not a_578) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-mail-core--worded/match994 (_a_579 _a_580 a_581)
  (cond
    ((and (consp a_581) (eq (car a_581) 'text))
      (let* ((s_584 (nth 1 a_581))) (list 'ret s_584)))
    (t (list 'fail "an answer in words was expected"))))

(defun scalpello-mail-core--++ (a_588 a_589)
  (cond
    ((null a_588) (let* ((s_591 a_589)) s_591))
    ((consp a_588)
      (let* ((s_593 (car a_588)) (s_594 (cdr a_588)) (s_595 a_589))
        (cons s_593 (scalpello-mail-core--++ s_594 s_595))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-mail-core--+ (a_596 a_597) (+ a_596 a_597))

(defun scalpello-mail-core--Layout.blocks (a_598)
  (cond
    ((and (consp a_598) (eq (car a_598) 'layout)) (let* ((s_600 (nth 1 a_598))) s_600))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-mail-core--lay-blocks (a_602)
  (cond
    ((null a_602) nil)
    ((consp a_602)
      (let* ((s_605 (car a_602)) (s_606 (cdr a_602)))
        (scalpello-mail-core--++
          (scalpello-mail-core--lay-block s_605)
          (scalpello-mail-core--lay-blocks s_606))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-mail-core--Layout.anywhere (a_607)
  (cond
    ((and (consp a_607) (eq (car a_607) 'layout)) (let* ((s_610 (nth 2 a_607))) s_610))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-mail-core--lay-block (a_611)
  (cond
    ((and (consp a_611) (eq (car a_611) 'heading))
      (let* ((s_613 (nth 1 a_611)))
        (cons (list 'laid (list 'heading-line) nil (cons s_613 nil) nil) nil)))
    ((and (consp a_611) (eq (car a_611) 'note))
      (let* ((s_615 (nth 1 a_611)))
        (cons (list 'laid (list 'note-line) nil (cons s_615 nil) nil) nil)))
    ((and (consp a_611) (eq (car a_611) 'table))
      (let* ((s_617 (nth 1 a_611)) (s_618 (nth 2 a_611)) (s_619 (nth 3 a_611)))
        (scalpello-mail-core--++
          (scalpello-mail-core--header-if
            (scalpello-mail-core--none-left? s_617)
            (scalpello-mail-core--fill
              (scalpello-mail-core--widen
                (scalpello-mail-core--widths (scalpello-mail-core--items-of s_618))
                (scalpello-mail-core--lengths s_617))
              s_617))
          (scalpello-mail-core--lay-entries
            (scalpello-mail-core--widen
              (scalpello-mail-core--widths (scalpello-mail-core--items-of s_618))
              (scalpello-mail-core--lengths s_617))
            s_619
            s_618))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-mail-core--none-left? (a_620)
  (cond
    ((null a_620) t)
    ((consp a_620) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-mail-core--items-of (a_623)
  (cond
    ((null a_623) nil)
    ((consp a_623)
      (let* ((s_626 (car a_623)) (s_627 (cdr a_623)))
        (cons (scalpello-mail-core--Entry.item s_626) (scalpello-mail-core--items-of s_627))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-mail-core--widths (a_628)
  (cond
    ((null a_628) nil)
    ((consp a_628)
      (let* ((s_631 (car a_628)) (s_632 (cdr a_628)))
        (scalpello-mail-core--widen
          (scalpello-mail-core--widths s_632)
          (scalpello-mail-core--lengths (scalpello-mail-core--Item.cells s_631)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-mail-core--lengths (a_633)
  (cond
    ((null a_633) nil)
    ((consp a_633)
      (let* ((s_634 (car a_633)) (s_635 (cdr a_633)))
        (cons
          (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_634))
          (scalpello-mail-core--lengths s_635))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-mail-core--widen (a_636 a_637)
  (cond
    ((null a_636) (let* ((s_638 a_637)) s_638))
    ((and (consp a_636) (null a_637))
      (let* ((s_639 (car a_636)) (s_640 (cdr a_636))) (cons s_639 s_640)))
    ((and (consp a_636) (consp a_637))
      (let* ((s_641 (car a_636)) (s_642 (cdr a_636)) (s_643 (car a_637)) (s_644 (cdr a_637)))
        (cons
          (scalpello-mail-core--larger s_641 s_643)
          (scalpello-mail-core--widen s_642 s_644))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-mail-core--fill (a_645 a_646)
  (cond
    ((null a_646) nil)
    ((consp a_646)
      (let* ((s_648 a_645) (s_649 (car a_646)) (s_650 (cdr a_646)))
        (cons
          (scalpello-mail-core--filled
            (scalpello-mail-core--none-left? s_650)
            (scalpello-mail-core--first-width s_648)
            s_649)
          (scalpello-mail-core--fill (scalpello-mail-core--other-widths s_648) s_650))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-mail-core--header-if (a_651 a_652)
  (cond
    (a_651 nil)
    ((not a_651)
      (let* ((s_656 a_652)) (cons (list 'laid (list 'header-line) nil s_656 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-mail-core--lay-entries (a_657 a_658 a_659)
  (cond
    ((null a_659) nil)
    ((consp a_659)
      (let* ((s_664 a_657) (s_665 a_658) (s_666 (car a_659)) (s_667 (cdr a_659)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_666)))
            (scalpello-mail-core--fill
              s_664
              (scalpello-mail-core--Item.cells (scalpello-mail-core--Entry.item s_666)))
            (scalpello-mail-core--Item.actions (scalpello-mail-core--Entry.item s_666)))
          (scalpello-mail-core--++
            (scalpello-mail-core--details-if
              (scalpello-mail-core--open?
                (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_666))
                s_665)
              (scalpello-mail-core--Entry.details s_666))
            (scalpello-mail-core--lay-entries s_664 s_665 s_667)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-mail-core--Entry.item (a_668)
  (cond
    ((and (consp a_668) (eq (car a_668) 'entry)) (let* ((s_670 (nth 1 a_668))) s_670))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-mail-core--Item.cells (a_672)
  (cond
    ((and (consp a_672) (eq (car a_672) 'item)) (let* ((s_675 (nth 2 a_672))) s_675))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-mail-core--Span.text (a_677)
  (cond
    ((and (consp a_677) (eq (car a_677) 'span)) (let* ((s_679 (nth 2 a_677))) s_679))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-mail-core--string-length (s) (length s))

(defun scalpello-mail-core--larger (a_681 a_682)
  (let* ((s_683 a_681) (s_684 a_682)) (if (scalpello-mail-core--≤? s_683 s_684) s_684 s_683)))

(defun scalpello-mail-core--first-width (a_685)
  (cond
    ((null a_685) 0)
    ((consp a_685) (let* ((s_686 (car a_685))) s_686))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-mail-core--filled (a_688 a_689 a_690)
  (cond
    (a_688 (let* ((s_692 a_690)) s_692))
    ((not a_688)
      (let* ((s_693 a_689) (s_694 a_690))
        (list
          'span
          (scalpello-mail-core--Span.tone s_694)
          (scalpello-mail-core--concat
            (scalpello-mail-core--Span.text s_694)
            (scalpello-mail-core--spaces
              (scalpello-mail-core--+
                (scalpello-mail-core--gap)
                (scalpello-mail-core--∸
                  s_693
                  (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_694)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-mail-core--other-widths (a_695)
  (cond
    ((null a_695) nil)
    ((consp a_695) (let* ((s_697 (cdr a_695))) s_697))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-mail-core--Item.id (a_698)
  (cond
    ((and (consp a_698) (eq (car a_698) 'item)) (let* ((s_700 (nth 1 a_698))) s_700))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-mail-core--Item.actions (a_703)
  (cond
    ((and (consp a_703) (eq (car a_703) 'item)) (let* ((s_707 (nth 3 a_703))) s_707))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-mail-core--open? (a_708 a_709)
  (cond
    ((null a_709) nil)
    ((consp a_709)
      (let* ((s_711 a_708) (s_712 (car a_709))) (scalpello-mail-core--same? s_712 s_711)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-mail-core--Entry.details (a_713)
  (cond
    ((and (consp a_713) (eq (car a_713) 'entry)) (let* ((s_716 (nth 2 a_713))) s_716))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-mail-core--details-if (a_717 a_718)
  (cond
    (a_717
      (let* ((s_720 a_718))
        (scalpello-mail-core--lay-details (scalpello-mail-core--widths s_720) s_720)))
    ((not a_717) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-mail-core--≤? (a_723 a_724) (<= a_723 a_724))

(defun scalpello-mail-core--Span.tone (a_725)
  (cond
    ((and (consp a_725) (eq (car a_725) 'span)) (let* ((s_726 (nth 1 a_725))) s_726))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-mail-core--gap () 2)

(defun scalpello-mail-core--∸ (a_728 a_729) (max 0 (- a_728 a_729)))

(defun scalpello-mail-core--spaces (a_730)
  (cond
    ((eql a_730 0) "")
    ((> a_730 0)
      (let* ((s_731 (1- a_730)))
        (scalpello-mail-core--concat " " (scalpello-mail-core--spaces s_731))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-mail-core--lay-details (a_732 a_733)
  (cond
    ((null a_733) nil)
    ((consp a_733)
      (let* ((s_737 a_732) (s_738 (car a_733)) (s_739 (cdr a_733)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-mail-core--Item.id s_738))
            (cons
              (scalpello-mail-core--indent)
              (scalpello-mail-core--fill s_737 (scalpello-mail-core--Item.cells s_738)))
            (scalpello-mail-core--Item.actions s_738))
          (scalpello-mail-core--lay-details s_737 s_739))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-mail-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-mail-core)
;;; scalpello-mail-core.el ends here
