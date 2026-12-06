;;; scalpello-mail-core.el --- compiled by bottega from mail.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit mail.rkt and compile it again with
;;   racket -l bottega/elisp -- mail.rkt scalpello-mail-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   refused-nothing-sent : (Π ((root String)) (Π ((sent (List String))) (Π ((draft Stored)) (Π ((subject String)) (Π ((to (List String))) (Π ((because String)) (Π ((rest (List Reply))) (≡ (run (sending-by (same-datum? (text "send")) (still-to? to) root sent draft subject to) (:: (refuses because) rest)) (trace #:outcome (stopped because) #:asked (:: (asked-whether subject to) nil) #:left rest)))))))))
;;   kept : (Π ((root String)) (Π ((sent (List String))) (Π ((draft Stored)) (Π ((subject String)) (Π ((to (List String))) (Π ((d Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? (text "send") d) false) (≡ (run (sending-by (same-datum? (text "send")) (still-to? to) root sent draft subject to) (:: (gives d) rest)) (trace #:outcome (stopped "not sent: the draft stays in Drafts") #:asked (:: (asked-whether subject to) nil) #:left rest))))))))))
;;   changed-not-sent : (Π ((root String)) (Π ((sent (List String))) (Π ((draft Stored)) (Π ((subject String)) (Π ((to (List String))) (Π ((d Datum)) (Π ((t String)) (Π ((p Datum)) (Π ((rest (List Reply))) (→ (≡ (still-to? to p) false) (≡ (run (sending-by (λ (_) true) (still-to? to) root sent draft subject to) (:: (gives d) (:: (gives (text t)) (:: (gives p) rest)))) (trace #:outcome (stopped "the recipients changed since they were confirmed") #:asked (:: (asked-whether subject to) (:: (reading-draft root draft) (:: (parse-letter t) nil))) #:left rest))))))))))))
;;   sent-as-checked : (Π ((root String)) (Π ((sent (List String))) (Π ((draft Stored)) (Π ((subject String)) (Π ((to (List String))) (Π ((d Datum)) (Π ((t String)) (Π ((p Datum)) (Π ((s Datum)) (Π ((f Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? (text "send") d) true) (≡ (run (sending-by (same-datum? (text "send")) (λ (_) true) root sent draft subject to) (:: (gives d) (:: (gives (text t)) (:: (gives p) (:: (gives s) (:: (gives f) rest)))))) (trace #:outcome (done (concat "sent to " (joined to))) #:asked (:: (asked-whether subject to) (:: (reading-draft root draft) (:: (parse-letter t) (:: (send-letter t) (:: (moving root draft sent "S") nil))))) #:left rest))))))))))))))
;;   at-start : (≡ (session mail a-morning nil) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco")
;;   a-reply-is-a-draft : (≡ (session mail a-morning (:: (reply "1.a.host") nil)) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» a draft to anna@bottega.it is in Drafts")
;;   a-person-sends : (≡ (session mail a-morning (:: (send "9.c.host") nil)) "Inbox: 1 unseen, of 2\nDec 05  anna@bottega.it  The fresco\nDec 04  ci@github.com    Run failed\nDrafts\nanna@bottega.it  Re: The fresco\n» sent to anna@bottega.it")
;;   an-agent-does-not-send : (≡ (session with-sync offline-agent (:: (archive "2.b.host") (:: (send "9.c.host") nil))) "Inbox: 1 unseen, of 1 (not synchronized: no route to host)\nDec 05  anna@bottega.it  The fresco\nDrafts\nanna@bottega.it  Re: The fresco\n» archived\n» only a person can answer «Send «Re: The fresco» to anna@bottega.it?»")

;;; Code:

(defun scalpello-mail-core-letter-id (a_1)
  (let* ((s_2 a_1)) (scalpello-mail-core--stored-id (scalpello-mail-core-Letter.stored s_2))))

(defun scalpello-mail-core-newer? (a_3 a_4)
  (let* ((s_5 a_3) (s_6 a_4))
    (scalpello-mail-core--<?
      (scalpello-mail-core--Parsed.time (scalpello-mail-core-Letter.parsed s_6))
      (scalpello-mail-core--Parsed.time (scalpello-mail-core-Letter.parsed s_5)))))

(defun scalpello-mail-core-insert-by-date (a_7 a_8)
  (cond
    ((null a_8) (let* ((s_9 a_7)) (cons s_9 nil)))
    ((consp a_8)
      (let* ((s_10 a_7) (s_11 (car a_8)) (s_12 (cdr a_8)))
        (if (scalpello-mail-core-newer? s_10 s_11)
          (cons s_10 (cons s_11 s_12))
          (cons s_11 (scalpello-mail-core-insert-by-date s_10 s_12)))))
    (t (error "bottega: insert-by-date has no case for these arguments"))))

(defun scalpello-mail-core-newest-first (a_13)
  (cond
    ((null a_13) nil)
    ((consp a_13)
      (let* ((s_14 (car a_13)) (s_15 (cdr a_13)))
        (scalpello-mail-core-insert-by-date s_14 (scalpello-mail-core-newest-first s_15))))
    (t (error "bottega: newest-first has no case for these arguments"))))

(defun scalpello-mail-core-letter-at (a_16 a_17)
  (let* ((s_18 a_16) (s_19 a_17))
    (scalpello-mail-core--as
      (lambda (p_20) (list 'letter s_19 p_20 (scalpello-mail-core--seen-stored? s_19)))
      (scalpello-mail-core--read-letter s_18 s_19))))

(defun scalpello-mail-core-letters-of (a_21 a_22)
  (let* ((s_23 a_21) (s_24 a_22))
    (scalpello-mail-core--as
      (lambda (a_25) (scalpello-mail-core-newest-first a_25))
      (list
        'bind
        (scalpello-mail-core--stored-in s_23 s_24)
        (lambda (ss_26)
          (scalpello-mail-core--each
            (scalpello-mail-core--map
              (lambda (a_27) (scalpello-mail-core-letter-at s_23 a_27))
              ss_26)))))))

(defun scalpello-mail-core-read-mailbox (a_28)
  (let* ((s_29 a_28))
    (list
      'bind
      (scalpello-mail-core-letters-of
        (scalpello-mail-core-Config.root s_29)
        (scalpello-mail-core-Config.inbox s_29))
      (lambda (inbox_30)
        (scalpello-mail-core--as
          (lambda (a_31) (list 'mailbox inbox_30 a_31))
          (scalpello-mail-core-letters-of
            (scalpello-mail-core-Config.root s_29)
            (scalpello-mail-core-Config.drafts s_29)))))))

(defun scalpello-mail-core-last-line (a_32)
  (cond
    ((null a_32) "")
    ((and (consp a_32) (null (cdr a_32))) (let* ((s_33 (car a_32))) s_33))
    ((consp a_32)
      (let* ((s_34 (car a_32)) (s_35 (cdr a_32)))
        (if (scalpello-mail-core--same? (scalpello-mail-core-last-line s_35) "")
          s_34
          (scalpello-mail-core-last-line s_35))))
    (t (error "bottega: last-line has no case for these arguments"))))

(defun scalpello-mail-core-sync-said (a_36)
  (let* ((s_37 a_36))
    (if (scalpello-mail-core--nat=? (scalpello-mail-core--Ran.code s_37) 0)
      nil
      (list
        (scalpello-mail-core-last-line
          (scalpello-mail-core--split (scalpello-mail-core--Ran.output s_37) "\n"))))))

(defun scalpello-mail-core-synchronizing (a_38)
  (cond
    ((null a_38) (list 'ret nil))
    ((consp a_38)
      (let* ((s_39 (car a_38)) (s_40 (cdr a_38)))
        (list
          'recover
          (scalpello-mail-core--as
            (lambda (a_41) (scalpello-mail-core-sync-said a_41))
            (scalpello-mail-core--running s_39 s_40))
          (lambda (why_42) (list 'ret (list why_42))))))
    (t (error "bottega: synchronizing has no case for these arguments"))))

(defun scalpello-mail-core-sync-and-read (a_43)
  (let* ((s_44 a_43))
    (scalpello-mail-core--asking
      (list
        'bind
        (scalpello-mail-core-synchronizing (scalpello-mail-core-Config.sync s_44))
        (lambda (warning_45)
          (scalpello-mail-core--as
            (lambda (box_46) (list 'arrived box_46 warning_45))
            (scalpello-mail-core-read-mailbox s_44))))
      (lambda (m_47) m_47)
      (lambda (a_48) (list 'not-read a_48)))))

(defun scalpello-mail-core-read-again (a_49)
  (let* ((s_50 a_49))
    (scalpello-mail-core--asking
      (scalpello-mail-core-read-mailbox s_50)
      (lambda (a_51) (list 're-read a_51))
      (lambda (a_52) (list 'not-read a_52)))))

(defun scalpello-mail-core-found? (a_53)
  (cond
    ((null a_53) nil)
    ((consp a_53) t)
    (t (error "bottega: found? has no case for these arguments"))))

(defun scalpello-mail-core-archiving (a_55 a_56)
  (let* ((s_57 a_55) (s_58 a_56))
    (scalpello-mail-core--then
      (scalpello-mail-core--move-letter
        (scalpello-mail-core-Config.root s_57)
        s_58
        (scalpello-mail-core-Config.archive s_57)
        "")
      (scalpello-mail-core--guard
        (scalpello-mail-core--find-letter
          (scalpello-mail-core-Config.root s_57)
          (cons (scalpello-mail-core-Config.archive s_57) nil)
          (scalpello-mail-core--stored-id s_58))
        (lambda (a_59) (scalpello-mail-core-found? a_59))
        "the letter is not in the archive after moving it"
        (lambda (_x_60) (list 'ret (scalpello-mail-core--stored-id s_58)))))))

(defun scalpello-mail-core-joined (a_61)
  (cond
    ((null a_61) "")
    ((and (consp a_61) (null (cdr a_61))) (let* ((s_62 (car a_61))) s_62))
    ((consp a_61)
      (let* ((s_63 (car a_61)) (s_64 (cdr a_61)))
        (scalpello-mail-core--concat
          s_63
          (scalpello-mail-core--concat ", " (scalpello-mail-core-joined s_64)))))
    (t (error "bottega: joined has no case for these arguments"))))

(defun scalpello-mail-core-drafting (a_65 a_66 a_67 a_68 a_69)
  (let* ((s_70 a_65) (s_71 a_66) (s_72 a_67) (s_73 a_68) (s_74 a_69))
    (list
      'bind
      (scalpello-mail-core--composed (scalpello-mail-core-Config.me s_70) s_71 s_72 s_73 s_74)
      (lambda (text_75)
        (scalpello-mail-core--as
          (lambda (_x_76)
            (scalpello-mail-core--concat
              "a draft to "
              (scalpello-mail-core--concat (scalpello-mail-core-joined s_71) " is in Drafts")))
          (scalpello-mail-core--put-letter
            (scalpello-mail-core-Config.root s_70)
            (scalpello-mail-core-Config.drafts s_70)
            "DS"
            text_75))))))

(defun scalpello-mail-core-re (a_77)
  (let* ((s_78 a_77))
    (if (scalpello-mail-core--same? (scalpello-mail-core--substring s_78 0 3) "Re:")
      s_78
      (scalpello-mail-core--concat "Re: " s_78))))

(defun scalpello-mail-core-replying (a_79 a_80)
  (let* ((s_81 a_79) (s_82 a_80))
    (list
      'bind
      (scalpello-mail-core--worded
        (list
          'ask
          (list
            'enter
            (scalpello-mail-core--concat
              "Reply to "
              (scalpello-mail-core--Parsed.from (scalpello-mail-core-Letter.parsed s_82))))))
      (let ((p_83 (cons (scalpello-mail-core--Parsed.from (scalpello-mail-core-Letter.parsed s_82)) nil)) (p_84 (scalpello-mail-core-re (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_82)))) (p_85 (scalpello-mail-core--Parsed.message-id (scalpello-mail-core-Letter.parsed s_82))))
        (lambda (a_86) (scalpello-mail-core-drafting s_81 p_83 p_84 p_85 a_86))))))

(defun scalpello-mail-core-writing (a_87)
  (let* ((s_88 a_87))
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
              (let ((p_91 (cons to_89 nil)) (p_92 ""))
                (lambda (a_93) (scalpello-mail-core-drafting s_88 p_91 subject_90 p_92 a_93))))))))))

(defun scalpello-mail-core-send-question (a_94 a_95)
  (let* ((s_96 a_94) (s_97 a_95))
    (scalpello-mail-core--concat
      "Send «"
      (scalpello-mail-core--concat
        s_96
        (scalpello-mail-core--concat
          "» to "
          (scalpello-mail-core--concat (scalpello-mail-core-joined s_97) "?"))))))

(defun scalpello-mail-core-sending-by (a_98 a_99 a_100 a_101 a_102 a_103 a_104)
  (let* ((s_105 a_98) (s_106 a_99) (s_107 a_100) (s_108 a_101) (s_109 a_102) (s_110 a_103) (s_111 a_104))
    (list
      'bind
      (list
        'ask
        (list
          'in-person
          (scalpello-mail-core-send-question s_110 s_111)
          (cons "send" (cons "keep" nil))))
      (lambda (d_112)
        (if (funcall s_105 d_112)
          (list
            'bind
            (scalpello-mail-core--worded
              (list 'ask (list 'read-file (scalpello-mail-core--place-of s_107 s_109))))
            (lambda (t_113)
              (scalpello-mail-core--guard
                (list 'ask (list 'parse-letter t_113))
                s_106
                "the recipients changed since they were confirmed"
                (lambda (_x_114)
                  (scalpello-mail-core--then
                    (list 'ask (list 'send-letter t_113))
                    (list
                      'recover
                      (scalpello-mail-core--as
                        (lambda (_x_115)
                          (scalpello-mail-core--concat
                            "sent to "
                            (scalpello-mail-core-joined s_111)))
                        (list 'ask (scalpello-mail-core--moving s_107 s_109 s_108 "S")))
                      (lambda (why_116)
                        (list
                          'ret
                          (scalpello-mail-core--concat
                            "sent, but not filed among the sent: "
                            why_116)))))))))
          (list 'fail "not sent: the draft stays in Drafts"))))))

(defun scalpello-mail-core-same-texts? (a_117 a_118)
  (cond
    ((and (null a_117) (null a_118)) t)
    ((and (consp a_117) (consp a_118))
      (let* ((s_119 (car a_117)) (s_120 (cdr a_117)) (s_121 (car a_118)) (s_122 (cdr a_118)))
        (if (scalpello-mail-core--same? s_119 s_121)
          (scalpello-mail-core-same-texts? s_120 s_122)
          nil)))
    (t nil)))

(defun scalpello-mail-core-still-to? (a_125 a_126)
  (let* ((s_127 a_125) (s_128 a_126))
    (scalpello-mail-core--still-to?/match6622
      s_127
      s_128
      (scalpello-mail-core--parsed-from s_128))))

(defun scalpello-mail-core-sending (a_129 a_130)
  (let* ((s_131 a_129) (s_132 a_130))
    (scalpello-mail-core-sending-by
      (let ((p_133 (list 'text "send")))
        (lambda (a_134) (scalpello-mail-core--same-datum? p_133 a_134)))
      (let ((p_135 (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_132))))
        (lambda (a_136) (scalpello-mail-core-still-to? p_135 a_136)))
      (scalpello-mail-core-Config.root s_131)
      (scalpello-mail-core-Config.sent s_131)
      (scalpello-mail-core-Letter.stored s_132)
      (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_132))
      (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_132)))))

(defun scalpello-mail-core-find-in (a_137 a_138)
  (cond
    ((null a_138) nil)
    ((consp a_138)
      (let* ((s_140 a_137) (s_141 (car a_138)) (s_142 (cdr a_138)))
        (if (scalpello-mail-core--same? s_140 (scalpello-mail-core-letter-id s_141))
          (list s_141)
          (scalpello-mail-core-find-in s_140 s_142))))
    (t (error "bottega: find-in has no case for these arguments"))))

(defun scalpello-mail-core-in-the-mail (a_143)
  (let* ((s_144 a_143))
    (scalpello-mail-core--in-the-mail/match6703 s_144 (scalpello-mail-core--known s_144))))

(defun scalpello-mail-core-marked (a_145 a_146)
  (let* ((s_147 a_145) (s_148 a_146))
    (if (scalpello-mail-core--same? s_147 (scalpello-mail-core-letter-id s_148))
      (list
        'letter
        (scalpello-mail-core-Letter.stored s_148)
        (scalpello-mail-core-Letter.parsed s_148)
        t)
      s_148)))

(defun scalpello-mail-core-without (a_149 a_150)
  (cond
    ((null a_150) nil)
    ((consp a_150)
      (let* ((s_152 a_149) (s_153 (car a_150)) (s_154 (cdr a_150)))
        (if (scalpello-mail-core--same? s_152 (scalpello-mail-core-letter-id s_153))
          (scalpello-mail-core-without s_152 s_154)
          (cons s_153 (scalpello-mail-core-without s_152 s_154)))))
    (t (error "bottega: without has no case for these arguments"))))

(defun scalpello-mail-core-on-inbox (a_155 a_156)
  (let* ((s_157 a_155) (s_158 a_156))
    (list
      'mailbox
      (funcall s_157 (scalpello-mail-core-Mailbox.inbox s_158))
      (scalpello-mail-core-Mailbox.drafts s_158))))

(defun scalpello-mail-core-with-mail (a_159 a_160)
  (let* ((s_161 a_159) (s_162 a_160))
    (list
      'model
      s_162
      (scalpello-mail-core-Model.warning s_161)
      (scalpello-mail-core-Model.opened s_161))))

(defun scalpello-mail-core-saying (a_163 a_164)
  (let* ((s_165 a_163) (s_166 a_164)) (list 'step s_165 (cons (list 'say s_166) nil))))

(defun scalpello-mail-core-doing (a_167 a_168)
  (let* ((s_169 a_167) (s_170 a_168))
    (list
      'step
      s_169
      (cons
        (scalpello-mail-core--asking
          s_170
          (lambda (a_171) (list 'said a_171))
          (lambda (a_172) (list 'said a_172)))
        nil))))

(defun scalpello-mail-core-with-letter (a_173 a_174 a_175)
  (let* ((s_176 a_173) (s_177 a_174) (s_178 a_175))
    (scalpello-mail-core--with-letter/match6913
      s_176
      s_177
      s_178
      (scalpello-mail-core-find-in
        s_177
        (scalpello-mail-core-in-the-mail (scalpello-mail-core-Model.mail s_176))))))

(defun scalpello-mail-core-opening (a_179 a_180 a_181 a_182)
  (let* ((s_183 a_179) (s_184 a_180) (s_185 a_181) (s_186 a_182))
    (list
      'step
      (list
        'model
        (scalpello-mail-core-Model.mail s_184)
        (scalpello-mail-core-Model.warning s_184)
        (scalpello-mail-core--toggle s_185 (scalpello-mail-core-Model.opened s_184)))
      (if (scalpello-mail-core-Letter.seen s_186)
        nil
        (cons
          (scalpello-mail-core--asking
            (scalpello-mail-core--move-letter
              (scalpello-mail-core-Config.root s_183)
              (scalpello-mail-core-Letter.stored s_186)
              (scalpello-mail-core--Stored.folder (scalpello-mail-core-Letter.stored s_186))
              "S")
            (lambda (_x_187) (list 'marked-seen s_185))
            (lambda (a_188) (list 'said a_188)))
          nil)))))

(defun scalpello-mail-core-to-send (a_189 a_190 a_191)
  (let* ((s_192 a_189) (s_193 a_190) (s_194 a_191))
    (scalpello-mail-core--to-send/match7031
      s_192
      s_193
      s_194
      (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_194)))))

(defun scalpello-mail-core-update (a_195 a_196 a_197)
  (cond
    ((and (consp a_197) (eq (car a_197) 'arrived))
      (let* ((s_199 a_196) (s_200 (nth 1 a_197)) (s_201 (nth 2 a_197)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_200 (scalpello-mail-core-Model.mail s_199))
            s_201
            (scalpello-mail-core-Model.opened s_199))
          nil)))
    ((and (consp a_197) (eq (car a_197) 're-read))
      (let* ((s_203 a_196) (s_204 (nth 1 a_197)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_204 (scalpello-mail-core-Model.mail s_203))
            (scalpello-mail-core-Model.warning s_203)
            (scalpello-mail-core-Model.opened s_203))
          nil)))
    ((and (consp a_197) (eq (car a_197) 'not-read))
      (let* ((s_206 a_196) (s_207 (nth 1 a_197)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_206
            (scalpello-mail-core--lost s_207 (scalpello-mail-core-Model.mail s_206)))
          (scalpello-mail-core--concat "the mail cannot be read: " s_207))))
    ((and (consp a_197) (eq (car a_197) 'open))
      (let* ((s_208 a_195) (s_209 a_196) (s_210 (nth 1 a_197)))
        (scalpello-mail-core-with-letter
          s_209
          s_210
          (lambda (a_211) (scalpello-mail-core-opening s_208 s_209 s_210 a_211)))))
    ((and (consp a_197) (eq (car a_197) 'marked-seen))
      (let* ((s_213 a_196) (s_214 (nth 1 a_197)))
        (list
          'step
          (scalpello-mail-core-with-mail
            s_213
            (scalpello-mail-core--amend
              (let ((p_218 (let ((p_216 (lambda (a_215) (scalpello-mail-core-marked s_214 a_215)))) (lambda (a_217) (scalpello-mail-core--map p_216 a_217)))))
                (lambda (a_219) (scalpello-mail-core-on-inbox p_218 a_219)))
              (scalpello-mail-core-Model.mail s_213)))
          nil)))
    ((and (consp a_197) (eq (car a_197) 'archive))
      (let* ((s_220 a_195) (s_221 a_196) (s_222 (nth 1 a_197)))
        (scalpello-mail-core-with-letter
          s_221
          s_222
          (lambda (l_223)
            (list
              'step
              s_221
              (cons
                (scalpello-mail-core--asking
                  (scalpello-mail-core-archiving
                    s_220
                    (scalpello-mail-core-Letter.stored l_223))
                  (lambda (a_224) (list 'archived a_224))
                  (lambda (a_225) (list 'said a_225)))
                nil))))))
    ((and (consp a_197) (eq (car a_197) 'archived))
      (let* ((s_227 a_196) (s_228 (nth 1 a_197)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_227
            (scalpello-mail-core--amend
              (let ((p_230 (lambda (a_229) (scalpello-mail-core-without s_228 a_229))))
                (lambda (a_231) (scalpello-mail-core-on-inbox p_230 a_231)))
              (scalpello-mail-core-Model.mail s_227)))
          "archived")))
    ((and (consp a_197) (eq (car a_197) 'reply))
      (let* ((s_232 a_195) (s_233 a_196) (s_234 (nth 1 a_197)))
        (scalpello-mail-core-with-letter
          s_233
          s_234
          (lambda (l_235)
            (scalpello-mail-core-doing s_233 (scalpello-mail-core-replying s_232 l_235))))))
    ((and (consp a_197) (eq (car a_197) 'write))
      (let* ((s_236 a_195) (s_237 a_196))
        (scalpello-mail-core-doing s_237 (scalpello-mail-core-writing s_236))))
    ((and (consp a_197) (eq (car a_197) 'edit))
      (let* ((s_238 a_195) (s_239 a_196) (s_240 (nth 1 a_197)))
        (scalpello-mail-core-with-letter
          s_239
          s_240
          (lambda (l_241)
            (list
              'step
              s_239
              (cons
                (scalpello-mail-core--asking
                  (scalpello-mail-core--edited
                    (scalpello-mail-core--place-of
                      (scalpello-mail-core-Config.root s_238)
                      (scalpello-mail-core-Letter.stored l_241)))
                  (lambda (_x_242) (list 'said ""))
                  (lambda (a_243) (list 'said a_243)))
                nil))))))
    ((and (consp a_197) (eq (car a_197) 'send))
      (let* ((s_244 a_195) (s_245 a_196) (s_246 (nth 1 a_197)))
        (scalpello-mail-core-with-letter
          s_245
          s_246
          (lambda (a_247) (scalpello-mail-core-to-send s_244 s_245 a_247)))))
    ((and (consp a_197) (eq (car a_197) 'said))
      (let* ((s_249 a_196) (s_250 (nth 1 a_197)))
        (if (scalpello-mail-core--same? s_250 "")
          (list 'step s_249 nil)
          (scalpello-mail-core-saying s_249 s_250))))
    ((and (consp a_197) (eq (car a_197) 'changed))
      (let* ((s_251 a_195) (s_252 a_196))
        (list 'step s_252 (cons (scalpello-mail-core-read-again s_251) nil))))
    ((and (consp a_197) (eq (car a_197) 'reload))
      (let* ((s_253 a_195) (s_254 a_196))
        (list 'step s_254 (cons (scalpello-mail-core-sync-and-read s_253) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-mail-core-body-items (a_255 a_256 a_257)
  (cond
    ((null a_257) nil)
    ((consp a_257)
      (let* ((s_260 a_255) (s_261 a_256) (s_262 (car a_257)) (s_263 (cdr a_257)))
        (if (scalpello-mail-core--nat=? s_261 41)
          (cons
            (list
              'item
              (scalpello-mail-core--concat s_260 "/more")
              (cons (scalpello-mail-core--toned (list 'muted) "...") nil)
              nil)
            nil)
          (cons
            (list
              'item
              (scalpello-mail-core--concat
                s_260
                (scalpello-mail-core--concat "/" (scalpello-mail-core--show s_261)))
              (cons (scalpello-mail-core--plain s_262) nil)
              nil)
            (scalpello-mail-core-body-items s_260 (1+ s_261) s_263)))))
    (t (error "bottega: body-items has no case for these arguments"))))

(defun scalpello-mail-core-the-text (a_264)
  (let* ((s_265 a_264))
    (scalpello-mail-core-body-items
      (scalpello-mail-core-letter-id s_265)
      1
      (scalpello-mail-core--split
        (scalpello-mail-core--Parsed.body (scalpello-mail-core-Letter.parsed s_265))
        "\n"))))

(defun scalpello-mail-core-seen-tone (a_266)
  (let* ((s_267 a_266)) (if s_267 (list 'muted) (list 'neutral))))

(defun scalpello-mail-core-letter-entry (a_268)
  (let* ((s_269 a_268))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-letter-id s_269)
        (cons
          (scalpello-mail-core--toned
            (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_269))
            (scalpello-mail-core--Parsed.date (scalpello-mail-core-Letter.parsed s_269)))
          (cons
            (scalpello-mail-core--toned
              (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_269))
              (scalpello-mail-core--Parsed.from (scalpello-mail-core-Letter.parsed s_269)))
            (cons
              (scalpello-mail-core--toned
                (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_269))
                (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_269)))
              nil)))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-letter-id s_269)))
          (cons
            (list 'action "a" "archive" (list 'archive (scalpello-mail-core-letter-id s_269)))
            (cons
              (list 'action "r" "reply" (list 'reply (scalpello-mail-core-letter-id s_269)))
              nil))))
      (scalpello-mail-core-the-text s_269))))

(defun scalpello-mail-core-draft-entry (a_270)
  (let* ((s_271 a_270))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-letter-id s_271)
        (cons
          (scalpello-mail-core--plain
            (scalpello-mail-core-joined
              (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_271))))
          (cons
            (scalpello-mail-core--plain
              (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_271)))
            nil))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-letter-id s_271)))
          (cons
            (list 'action "e" "edit" (list 'edit (scalpello-mail-core-letter-id s_271)))
            (cons
              (list 'action "s" "send" (list 'send (scalpello-mail-core-letter-id s_271)))
              nil))))
      (scalpello-mail-core-the-text s_271))))

(defun scalpello-mail-core-unseen (a_272)
  (cond
    ((null a_272) 0)
    ((consp a_272)
      (let* ((s_273 (car a_272)) (s_274 (cdr a_272)))
        (if (scalpello-mail-core-Letter.seen s_273)
          (scalpello-mail-core-unseen s_274)
          (1+ (scalpello-mail-core-unseen s_274)))))
    (t (error "bottega: unseen has no case for these arguments"))))

(defun scalpello-mail-core-warned (a_275 a_276)
  (cond
    ((null a_276) (let* ((s_277 a_275)) s_277))
    ((consp a_276)
      (let* ((s_278 a_275) (s_279 (car a_276)))
        (scalpello-mail-core--concat
          s_278
          (scalpello-mail-core--concat
            " (not synchronized: "
            (scalpello-mail-core--concat s_279 ")")))))
    (t (error "bottega: warned has no case for these arguments"))))

(defun scalpello-mail-core-headline (a_280 a_281)
  (let* ((s_282 a_280) (s_283 a_281))
    (scalpello-mail-core--toned
      (if (scalpello-mail-core--nat=? (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_282)) 0)
        (list 'muted)
        (list 'neutral))
      (scalpello-mail-core-warned
        (scalpello-mail-core--concat
          "Inbox: "
          (scalpello-mail-core--concat
            (scalpello-mail-core--show
              (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_282)))
            (scalpello-mail-core--concat
              " unseen, of "
              (scalpello-mail-core--show
                (scalpello-mail-core--length (scalpello-mail-core-Mailbox.inbox s_282))))))
        s_283))))

(defun scalpello-mail-core-drafts-blocks (a_284 a_285)
  (cond
    ((null a_284) nil)
    (t
      (let* ((s_287 a_284) (s_288 a_285))
        (cons
          (list 'heading (scalpello-mail-core--plain "Drafts"))
          (cons
            (list
              'table
              nil
              (scalpello-mail-core--map
                (lambda (a_289) (scalpello-mail-core-draft-entry a_289))
                s_287)
              s_288)
            nil))))))

(defun scalpello-mail-core-mail-blocks (a_290 a_291 a_292)
  (let* ((s_293 a_290) (s_294 a_291) (s_295 a_292))
    (cons
      (list 'heading (scalpello-mail-core-headline s_293 s_294))
      (cons
        (list
          'table
          nil
          (scalpello-mail-core--map
            (lambda (a_296) (scalpello-mail-core-letter-entry a_296))
            (scalpello-mail-core-Mailbox.inbox s_293))
          s_295)
        (scalpello-mail-core-drafts-blocks (scalpello-mail-core-Mailbox.drafts s_293) s_295)))))

(defun scalpello-mail-core-blocks (a_297)
  (let* ((s_298 a_297))
    (scalpello-mail-core--blocks/match7609 s_298 (scalpello-mail-core-Model.mail s_298))))

(defun scalpello-mail-core-render (a_299)
  (let* ((s_300 a_299))
    (scalpello-mail-core--lay-out
      (list
        'layout
        (scalpello-mail-core-blocks s_300)
        (cons (list 'action "w" "write" (list 'write)) nil)))))

(defun scalpello-mail-core-folder-watch (a_301 a_302 a_303)
  (let* ((s_304 a_301) (s_305 a_302) (s_306 a_303))
    (list
      'listen
      "changed"
      "files/watch"
      (cons s_304 (scalpello-mail-core--++ s_305 (cons s_306 nil))))))

(defun scalpello-mail-core-listening (a_307 _a_308)
  (let* ((s_309 a_307))
    (cons
      (scalpello-mail-core--on-revert "reload")
      (cons
        (scalpello-mail-core-folder-watch
          (scalpello-mail-core-Config.root s_309)
          (scalpello-mail-core-Config.inbox s_309)
          "new")
        (cons
          (scalpello-mail-core-folder-watch
            (scalpello-mail-core-Config.root s_309)
            (scalpello-mail-core-Config.inbox s_309)
            "cur")
          (cons
            (scalpello-mail-core-folder-watch
              (scalpello-mail-core-Config.root s_309)
              (scalpello-mail-core-Config.drafts s_309)
              "cur")
            nil))))))

(defun scalpello-mail-core-heard (a_311 _a_312)
  (let* ((s_313 a_311))
    (if (scalpello-mail-core--same? s_313 "reload") (list 'reload) (list 'changed))))

(defun scalpello-mail-core-mail-for (a_315)
  (let* ((s_316 a_315))
    (list
      'app
      (list
        'step
        (list 'model (list 'waiting) nil nil)
        (cons (scalpello-mail-core-sync-and-read s_316) nil))
      (lambda (a_317) (lambda (a_318) (scalpello-mail-core-update s_316 a_317 a_318)))
      (lambda (a_319) (scalpello-mail-core-render a_319))
      (lambda (a_320) (lambda (a_321) (scalpello-mail-core-heard a_320 a_321)))
      (lambda (a_322) (scalpello-mail-core-listening s_316 a_322)))))

(defun scalpello-mail-core-mail-on (a_323 a_324 a_325 a_326 a_327 a_328 a_329)
  (let* ((s_330 a_323) (s_331 a_324) (s_332 a_325) (s_333 a_326) (s_334 a_327) (s_335 a_328) (s_336 a_329))
    (scalpello-mail-core-mail-for (list 'config s_330 s_331 s_332 s_333 s_334 s_335 s_336))))

(defun scalpello-mail-core-asked-whether (a_337 a_338)
  (let* ((s_339 a_337) (s_340 a_338))
    (list
      'in-person
      (scalpello-mail-core-send-question s_339 s_340)
      (cons "send" (cons "keep" nil)))))

(defun scalpello-mail-core-reading-draft (a_341 a_342)
  (let* ((s_343 a_341) (s_344 a_342))
    (list 'read-file (scalpello-mail-core--place-of s_343 s_344))))

(defun scalpello-mail-core-here ()
  (list
    'config
    "mail"
    (cons "INBOX" nil)
    (cons "Archive" nil)
    (cons "Drafts" nil)
    (cons "Sent" nil)
    "me@avit.io"
    nil))

(defun scalpello-mail-core-names (a_345)
  (let* ((s_346 a_345))
    (scalpello-mail-core--items-datum
      (scalpello-mail-core--map (lambda (a_347) (list 'text a_347)) s_346))))

(defun scalpello-mail-core-a-parsed (a_348 a_349 a_350 a_351 a_352 a_353 a_354)
  (let* ((s_355 a_348) (s_356 a_349) (s_357 a_350) (s_358 a_351) (s_359 a_352) (s_360 a_353) (s_361 a_354))
    (scalpello-mail-core--items-datum
      (cons
        (list 'text s_355)
        (cons
          (scalpello-mail-core-names (cons s_356 nil))
          (cons
            (list 'text s_357)
            (cons
              (list 'text s_358)
              (cons
                (list 'number s_359)
                (cons (list 'text s_360) (cons (list 'text s_361) nil))))))))))

(defun scalpello-mail-core-listing (a_362)
  (let* ((s_363 a_362))
    (if (scalpello-mail-core-same-texts? s_363 (cons "INBOX" (cons "new" nil)))
      (scalpello-mail-core-names (cons "1.a.host" nil))
      (if (scalpello-mail-core-same-texts? s_363 (cons "INBOX" (cons "cur" nil)))
        (scalpello-mail-core-names (cons "2.b.host:2,S" nil))
        (if (scalpello-mail-core-same-texts? s_363 (cons "Drafts" (cons "cur" nil)))
          (scalpello-mail-core-names (cons "9.c.host:2,DS" nil))
          (if (scalpello-mail-core-same-texts? s_363 (cons "Archive" (cons "cur" nil)))
            (scalpello-mail-core-names (cons "2.b.host:2,S" nil))
            (list 'none)))))))

(defun scalpello-mail-core-parsing (a_364)
  (let* ((s_365 a_364))
    (if (scalpello-mail-core--same? s_365 "the fresco")
      (scalpello-mail-core-a-parsed
        "anna@bottega.it"
        "me@avit.io"
        "The fresco"
        "Dec 05"
        2
        "<fresco@bottega.it>"
        "The plaster is ready.\nCome tomorrow.")
      (if (scalpello-mail-core--same? s_365 "the run")
        (scalpello-mail-core-a-parsed
          "ci@github.com"
          "me@avit.io"
          "Run failed"
          "Dec 04"
          1
          "<run@github.com>"
          "roundtrip: failed")
        (scalpello-mail-core-a-parsed
          "me@avit.io"
          "anna@bottega.it"
          "Re: The fresco"
          ""
          0
          ""
          "I will be there.")))))

(defun scalpello-mail-core-file-text (a_366)
  (let* ((s_367 a_366))
    (list
      'text
      (if (scalpello-mail-core--same? s_367 "1.a.host")
        "the fresco"
        (if (scalpello-mail-core--same? s_367 "2.b.host:2,S") "the run" "the draft")))))

(defun scalpello-mail-core-last-step (a_368)
  (cond
    ((null a_368) "")
    ((and (consp a_368) (null (cdr a_368))) (let* ((s_369 (car a_368))) s_369))
    ((consp a_368) (let* ((s_371 (cdr a_368))) (scalpello-mail-core-last-step s_371)))
    (t (error "bottega: last-step has no case for these arguments"))))

(defun scalpello-mail-core-a-morning (a_372)
  (cond
    ((and (consp a_372) (eq (car a_372) 'list-files))
      (let* ((s_373 (nth 1 a_372)))
        (list
          (list 'gives (scalpello-mail-core-listing (scalpello-mail-core--Place.steps s_373))))))
    ((and (consp a_372) (eq (car a_372) 'read-file))
      (let* ((s_374 (nth 1 a_372)))
        (list
          (list
            'gives
            (scalpello-mail-core-file-text
              (scalpello-mail-core-last-step (scalpello-mail-core--Place.steps s_374)))))))
    ((and (consp a_372) (eq (car a_372) 'parse-letter))
      (let* ((s_375 (nth 1 a_372))) (list (list 'gives (scalpello-mail-core-parsing s_375)))))
    ((and (consp a_372) (eq (car a_372) 'compose-letter))
      (list (list 'gives (list 'text "the reply"))))
    ((and (consp a_372) (eq (car a_372) 'fresh-name))
      (list (list 'gives (list 'text "10.d.host"))))
    ((and (consp a_372) (eq (car a_372) 'enter))
      (let* ((s_381 (nth 1 a_372)))
        (list (list 'gives (list 'text (scalpello-mail-core--concat "an answer to " s_381))))))
    ((and (consp a_372) (eq (car a_372) 'in-person) (null (nth 2 a_372))) nil)
    ((and (consp a_372) (eq (car a_372) 'in-person) (consp (nth 2 a_372)))
      (let* ((s_384 (car (nth 2 a_372)))) (list (list 'gives (list 'text s_384)))))
    (t (list (list 'gives (list 'none))))))

(defun scalpello-mail-core-offline-agent (a_387)
  (cond
    ((and (consp a_387) (eq (car a_387) 'in-person))
      (let* ((s_388 (nth 1 a_387)))
        (list
          (list
            'refuses
            (scalpello-mail-core--concat
              "only a person can answer «"
              (scalpello-mail-core--concat s_388 "»"))))))
    ((and (consp a_387) (eq (car a_387) 'run-process))
      (list
        (list
          'gives
          (scalpello-mail-core--items-datum
            (cons (list 'number 1) (cons (list 'text "connecting\nno route to host\n") nil))))))
    (t (let* ((s_392 a_387)) (scalpello-mail-core-a-morning s_392)))))

(defun scalpello-mail-core-mail () (scalpello-mail-core-mail-for (scalpello-mail-core-here)))

(defun scalpello-mail-core-with-sync ()
  (scalpello-mail-core-mail-for
    (list
      'config
      "mail"
      (cons "INBOX" nil)
      (cons "Archive" nil)
      (cons "Drafts" nil)
      (cons "Sent" nil)
      "me@avit.io"
      (cons "mbsync" (cons "-a" nil)))))

(defun scalpello-mail-core-Config.archive (a_393)
  (cond
    ((and (consp a_393) (eq (car a_393) 'config)) (let* ((s_396 (nth 3 a_393))) s_396))
    (t (error "bottega: Config.archive has no case for these arguments"))))

(defun scalpello-mail-core-Config.drafts (a_401)
  (cond
    ((and (consp a_401) (eq (car a_401) 'config)) (let* ((s_405 (nth 4 a_401))) s_405))
    (t (error "bottega: Config.drafts has no case for these arguments"))))

(defun scalpello-mail-core-Config.inbox (a_409)
  (cond
    ((and (consp a_409) (eq (car a_409) 'config)) (let* ((s_411 (nth 2 a_409))) s_411))
    (t (error "bottega: Config.inbox has no case for these arguments"))))

(defun scalpello-mail-core-Config.me (a_417)
  (cond
    ((and (consp a_417) (eq (car a_417) 'config)) (let* ((s_423 (nth 6 a_417))) s_423))
    (t (error "bottega: Config.me has no case for these arguments"))))

(defun scalpello-mail-core-Config.root (a_425)
  (cond
    ((and (consp a_425) (eq (car a_425) 'config)) (let* ((s_426 (nth 1 a_425))) s_426))
    (t (error "bottega: Config.root has no case for these arguments"))))

(defun scalpello-mail-core-Config.sent (a_433)
  (cond
    ((and (consp a_433) (eq (car a_433) 'config)) (let* ((s_438 (nth 5 a_433))) s_438))
    (t (error "bottega: Config.sent has no case for these arguments"))))

(defun scalpello-mail-core-Config.sync (a_441)
  (cond
    ((and (consp a_441) (eq (car a_441) 'config)) (let* ((s_448 (nth 7 a_441))) s_448))
    (t (error "bottega: Config.sync has no case for these arguments"))))

(defun scalpello-mail-core-Letter.parsed (a_449)
  (cond
    ((and (consp a_449) (eq (car a_449) 'letter)) (let* ((s_451 (nth 2 a_449))) s_451))
    (t (error "bottega: Letter.parsed has no case for these arguments"))))

(defun scalpello-mail-core-Letter.seen (a_453)
  (cond
    ((and (consp a_453) (eq (car a_453) 'letter)) (let* ((s_456 (nth 3 a_453))) s_456))
    (t (error "bottega: Letter.seen has no case for these arguments"))))

(defun scalpello-mail-core-Letter.stored (a_457)
  (cond
    ((and (consp a_457) (eq (car a_457) 'letter)) (let* ((s_458 (nth 1 a_457))) s_458))
    (t (error "bottega: Letter.stored has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.drafts (a_461)
  (cond
    ((and (consp a_461) (eq (car a_461) 'mailbox)) (let* ((s_463 (nth 2 a_461))) s_463))
    (t (error "bottega: Mailbox.drafts has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.inbox (a_464)
  (cond
    ((and (consp a_464) (eq (car a_464) 'mailbox)) (let* ((s_465 (nth 1 a_464))) s_465))
    (t (error "bottega: Mailbox.inbox has no case for these arguments"))))

(defun scalpello-mail-core-Model.mail (a_467)
  (cond
    ((and (consp a_467) (eq (car a_467) 'model)) (let* ((s_468 (nth 1 a_467))) s_468))
    (t (error "bottega: Model.mail has no case for these arguments"))))

(defun scalpello-mail-core-Model.opened (a_471)
  (cond
    ((and (consp a_471) (eq (car a_471) 'model)) (let* ((s_474 (nth 3 a_471))) s_474))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-mail-core-Model.warning (a_475)
  (cond
    ((and (consp a_475) (eq (car a_475) 'model)) (let* ((s_477 (nth 2 a_475))) s_477))
    (t (error "bottega: Model.warning has no case for these arguments"))))

(defun scalpello-mail-core--stored-id (a_479)
  (let* ((s_480 a_479)) (scalpello-mail-core--id-of (scalpello-mail-core--Stored.name s_480))))

(defun scalpello-mail-core--Parsed.time (a_481)
  (cond
    ((and (consp a_481) (eq (car a_481) 'parsed)) (let* ((s_486 (nth 5 a_481))) s_486))
    (t (error "bottega: Parsed.time has no case for these arguments"))))

(defun scalpello-mail-core--<? (a_489 a_490) (< a_489 a_490))

(defun scalpello-mail-core--seen-stored? (a_491)
  (let* ((s_492 a_491))
    (if (scalpello-mail-core--same? (scalpello-mail-core--Stored.sub s_492) "cur")
      (scalpello-mail-core--contains?
        (scalpello-mail-core--flags-of (scalpello-mail-core--Stored.name s_492))
        "S")
      nil)))

(defun scalpello-mail-core--read-letter (a_493 a_494)
  (let* ((s_495 a_493) (s_496 a_494))
    (list
      'bind
      (scalpello-mail-core--text-in (scalpello-mail-core--place-of s_495 s_496))
      (lambda (a_497) (scalpello-mail-core--letter-in a_497)))))

(defun scalpello-mail-core--as (a_498 a_499)
  (let* ((s_502 a_498) (s_503 a_499))
    (list 'bind s_503 (lambda (a_504) (list 'ret (funcall s_502 a_504))))))

(defun scalpello-mail-core--stored-in (a_505 a_506)
  (let* ((s_507 a_505) (s_508 a_506))
    (list
      'bind
      (scalpello-mail-core--names-in
        (list 'place s_507 (scalpello-mail-core--++ s_508 (cons "new" nil))))
      (lambda (fresh_509)
        (scalpello-mail-core--as
          (lambda (looked_510)
            (scalpello-mail-core--++
              (scalpello-mail-core--in-sub s_508 "new" fresh_509)
              (scalpello-mail-core--in-sub s_508 "cur" looked_510)))
          (scalpello-mail-core--names-in
            (list 'place s_507 (scalpello-mail-core--++ s_508 (cons "cur" nil)))))))))

(defun scalpello-mail-core--map (a_511 a_512)
  (cond
    ((null a_512) nil)
    ((consp a_512)
      (let* ((s_518 a_511) (s_519 (car a_512)) (s_520 (cdr a_512)))
        (cons (funcall s_518 s_519) (scalpello-mail-core--map s_518 s_520))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-mail-core--each (a_521)
  (cond
    ((null a_521) (list 'ret nil))
    ((consp a_521)
      (let* ((s_524 (car a_521)) (s_525 (cdr a_521)))
        (list
          'bind
          s_524
          (lambda (a_526)
            (scalpello-mail-core--as
              (lambda (more_527) (cons a_526 more_527))
              (scalpello-mail-core--each s_525))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-mail-core--same? (a_528 a_529)
  (let* ((s_530 a_528) (s_531 a_529))
    (scalpello-mail-core--not (scalpello-mail-core--distinct? s_530 s_531))))

(defun scalpello-mail-core--Ran.code (a_532)
  (cond
    ((and (consp a_532) (eq (car a_532) 'ran)) (let* ((s_533 (nth 1 a_532))) s_533))
    (t (error "bottega: Ran.code has no case for these arguments"))))

(defun scalpello-mail-core--nat=? (a_535 a_536) (= a_535 a_536))

(defun scalpello-mail-core--Ran.output (a_537)
  (cond
    ((and (consp a_537) (eq (car a_537) 'ran)) (let* ((s_539 (nth 2 a_537))) s_539))
    (t (error "bottega: Ran.output has no case for these arguments"))))

(defun scalpello-mail-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-mail-core--running (a_542 a_543)
  (let* ((s_544 a_542) (s_545 a_543))
    (scalpello-mail-core--read-as
      (lambda (a_546) (scalpello-mail-core--ran-from a_546))
      "the end of a process"
      (list 'ask (list 'run-process s_544 s_545)))))

(defun scalpello-mail-core--asking (a_547 a_548 a_549)
  (let* ((s_552 a_547) (s_553 a_548) (s_554 a_549))
    (list
      'perform
      (list
        'recover
        (scalpello-mail-core--as s_553 s_552)
        (lambda (why_555) (list 'ret (funcall s_554 why_555)))))))

(defun scalpello-mail-core--move-letter (a_556 a_557 a_558 a_559)
  (let* ((s_560 a_556) (s_561 a_557) (s_562 a_558) (s_563 a_559))
    (scalpello-mail-core--as
      (lambda (_x_564)
        (list
          'stored
          s_562
          "cur"
          (scalpello-mail-core--flagged (scalpello-mail-core--Stored.name s_561) s_563)))
      (list 'ask (scalpello-mail-core--moving s_560 s_561 s_562 s_563)))))

(defun scalpello-mail-core--find-letter (a_565 a_566 a_567)
  (let* ((s_568 a_565) (s_569 a_566) (s_570 a_567))
    (scalpello-mail-core--as
      (lambda (ss_571) (scalpello-mail-core--with-id s_570 ss_571))
      (list
        'bind
        (scalpello-mail-core--each
          (scalpello-mail-core--map
            (lambda (a_572) (scalpello-mail-core--stored-in s_568 a_572))
            s_569))
        (lambda (sss_573) (list 'ret (scalpello-mail-core--concat-all sss_573)))))))

(defun scalpello-mail-core--guard (a_574 a_575 a_576 a_577)
  (let* ((s_580 a_574) (s_581 a_575) (s_582 a_576) (s_583 a_577))
    (list
      'bind
      s_580
      (lambda (a_584) (if (funcall s_581 a_584) (funcall s_583 a_584) (list 'fail s_582))))))

(defun scalpello-mail-core--then (a_585 a_586)
  (let* ((s_589 a_585) (s_590 a_586)) (list 'bind s_589 (lambda (_x_591) s_590))))

(defun scalpello-mail-core--concat (a b) (concat a b))

(defun scalpello-mail-core--composed (a_594 a_595 a_596 a_597 a_598)
  (let* ((s_599 a_594) (s_600 a_595) (s_601 a_596) (s_602 a_597) (s_603 a_598))
    (scalpello-mail-core--read-as
      (lambda (a_604) (scalpello-mail-core--text-of a_604))
      "a letter"
      (list 'ask (list 'compose-letter s_599 s_600 s_601 s_602 s_603)))))

(defun scalpello-mail-core--put-letter (a_605 a_606 a_607 a_608)
  (let* ((s_609 a_605) (s_610 a_606) (s_611 a_607) (s_612 a_608))
    (list
      'bind
      (scalpello-mail-core--a-fresh-name)
      (lambda (n_613)
        (scalpello-mail-core--as
          (lambda (_x_614)
            (list
              'stored
              s_610
              "cur"
              (scalpello-mail-core--concat n_613 (scalpello-mail-core--concat ":2," s_611))))
          (scalpello-mail-core--written
            (list
              'place
              s_609
              (scalpello-mail-core--++
                s_610
                (cons
                  "cur"
                  (cons
                    (scalpello-mail-core--concat
                      n_613
                      (scalpello-mail-core--concat ":2," s_611))
                    nil))))
            s_612))))))

(defun scalpello-mail-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-mail-core--Parsed.from (a_618)
  (cond
    ((and (consp a_618) (eq (car a_618) 'parsed)) (let* ((s_619 (nth 1 a_618))) s_619))
    (t (error "bottega: Parsed.from has no case for these arguments"))))

(defun scalpello-mail-core--worded (a_626)
  (let* ((s_627 a_626))
    (list
      'bind
      s_627
      (lambda (d_628) (scalpello-mail-core--worded/match1443 s_627 d_628 d_628)))))

(defun scalpello-mail-core--Parsed.subject (a_629)
  (cond
    ((and (consp a_629) (eq (car a_629) 'parsed)) (let* ((s_632 (nth 3 a_629))) s_632))
    (t (error "bottega: Parsed.subject has no case for these arguments"))))

(defun scalpello-mail-core--Parsed.message-id (a_637)
  (cond
    ((and (consp a_637) (eq (car a_637) 'parsed)) (let* ((s_643 (nth 6 a_637))) s_643))
    (t (error "bottega: Parsed.message-id has no case for these arguments"))))

(defun scalpello-mail-core--place-of (a_645 a_646)
  (let* ((s_647 a_645) (s_648 a_646))
    (list
      'place
      s_647
      (scalpello-mail-core--++
        (scalpello-mail-core--Stored.folder s_648)
        (cons
          (scalpello-mail-core--Stored.sub s_648)
          (cons (scalpello-mail-core--Stored.name s_648) nil))))))

(defun scalpello-mail-core--moving (a_649 a_650 a_651 a_652)
  (let* ((s_653 a_649) (s_654 a_650) (s_655 a_651) (s_656 a_652))
    (list
      'move-file
      s_653
      (scalpello-mail-core--++
        (scalpello-mail-core--Stored.folder s_654)
        (cons
          (scalpello-mail-core--Stored.sub s_654)
          (cons (scalpello-mail-core--Stored.name s_654) nil)))
      (scalpello-mail-core--++
        s_655
        (cons
          "cur"
          (cons
            (scalpello-mail-core--flagged (scalpello-mail-core--Stored.name s_654) s_656)
            nil))))))

(defun scalpello-mail-core--parsed-from (a_657)
  (cond
    ((and (consp a_657) (eq (car a_657) 'cell) (consp (nth 1 a_657)) (eq (car (nth 1 a_657)) 'text) (consp (nth 2 a_657)) (eq (car (nth 2 a_657)) 'cell) (consp (nth 2 (nth 2 a_657))) (eq (car (nth 2 (nth 2 a_657))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_657)))) (eq (car (nth 1 (nth 2 (nth 2 a_657)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_657)))) (eq (car (nth 2 (nth 2 (nth 2 a_657)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_657))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_657))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_657))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_657))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))))) 'none))
      (let* ((s_658 (nth 1 (nth 1 a_657))) (s_659 (nth 1 (nth 2 a_657))) (s_660 (nth 1 (nth 1 (nth 2 (nth 2 a_657))))) (s_661 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_657)))))) (s_662 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))) (s_663 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657)))))))) (s_664 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_657))))))))))
        (scalpello-mail-core--parsed-with
          s_658
          (scalpello-mail-core--texts-of s_659)
          s_660
          s_661
          s_662
          s_663
          s_664)))
    (t nil)))

(defun scalpello-mail-core--still-to?/match6622 (a_666 _a_667 a_668)
  (cond
    ((null a_668) nil)
    ((consp a_668)
      (let* ((s_671 a_666) (s_673 (car a_668)))
        (scalpello-mail-core-same-texts? (scalpello-mail-core--Parsed.to s_673) s_671)))
    (t (error "bottega: still-to?/match6622 has no case for these arguments"))))

(defun scalpello-mail-core--same-datum? (a_674 a_675)
  (cond
    ((and (consp a_674) (eq (car a_674) 'none) (consp a_675) (eq (car a_675) 'none)) t)
    ((and (consp a_674) (eq (car a_674) 'text) (consp a_675) (eq (car a_675) 'text))
      (let* ((s_676 (nth 1 a_674)) (s_677 (nth 1 a_675)))
        (scalpello-mail-core--same? s_676 s_677)))
    ((and (consp a_674) (eq (car a_674) 'number) (consp a_675) (eq (car a_675) 'number))
      (let* ((s_678 (nth 1 a_674)) (s_679 (nth 1 a_675)))
        (scalpello-mail-core--nat=? s_678 s_679)))
    ((and (consp a_674) (eq (car a_674) 'cell) (consp a_675) (eq (car a_675) 'cell))
      (let* ((s_680 (nth 1 a_674)) (s_681 (nth 2 a_674)) (s_682 (nth 1 a_675)) (s_683 (nth 2 a_675)))
        (if (scalpello-mail-core--same-datum? s_680 s_682)
          (scalpello-mail-core--same-datum? s_681 s_683)
          nil)))
    (t nil)))

(defun scalpello-mail-core--Parsed.to (a_686)
  (cond
    ((and (consp a_686) (eq (car a_686) 'parsed)) (let* ((s_688 (nth 2 a_686))) s_688))
    (t (error "bottega: Parsed.to has no case for these arguments"))))

(defun scalpello-mail-core--known (a_694)
  (cond
    ((and (consp a_694) (eq (car a_694) 'fresh)) (let* ((s_696 (nth 1 a_694))) (list s_696)))
    ((and (consp a_694) (eq (car a_694) 'stale)) (let* ((s_698 (nth 1 a_694))) (list s_698)))
    (t nil)))

(defun scalpello-mail-core--in-the-mail/match6703 (_a_702 a_703)
  (cond
    ((null a_703) nil)
    ((consp a_703)
      (let* ((s_706 (car a_703)))
        (scalpello-mail-core--++
          (scalpello-mail-core-Mailbox.inbox s_706)
          (scalpello-mail-core-Mailbox.drafts s_706))))
    (t (error "bottega: in-the-mail/match6703 has no case for these arguments"))))

(defun scalpello-mail-core--with-letter/match6913 (a_707 _a_708 a_709 a_710)
  (cond
    ((null a_710) (let* ((s_711 a_707)) (list 'step s_711 nil)))
    ((consp a_710) (let* ((s_716 a_709) (s_717 (car a_710))) (funcall s_716 s_717)))
    (t (error "bottega: with-letter/match6913 has no case for these arguments"))))

(defun scalpello-mail-core--toggle (a_718 a_719)
  (cond
    ((null a_719) (let* ((s_720 a_718)) (list s_720)))
    ((consp a_719)
      (let* ((s_721 a_718) (s_722 (car a_719)))
        (if (scalpello-mail-core--same? s_722 s_721) nil (list s_721))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-mail-core--Stored.folder (a_723)
  (cond
    ((and (consp a_723) (eq (car a_723) 'stored)) (let* ((s_724 (nth 1 a_723))) s_724))
    (t (error "bottega: Stored.folder has no case for these arguments"))))

(defun scalpello-mail-core--to-send/match7031 (a_727 a_728 a_729 a_730)
  (cond
    ((null a_730)
      (let* ((s_732 a_728)) (scalpello-mail-core-saying s_732 "the draft has no recipient")))
    (t
      (let* ((s_734 a_727) (s_735 a_728) (s_736 a_729))
        (scalpello-mail-core-doing s_735 (scalpello-mail-core-sending s_734 s_736))))))

(defun scalpello-mail-core--now (a_738 _a_739) (let* ((s_741 a_738)) (list 'fresh s_741)))

(defun scalpello-mail-core--lost (a_743 a_744)
  (cond
    ((and (consp a_744) (eq (car a_744) 'fresh))
      (let* ((s_746 a_743) (s_747 (nth 1 a_744))) (list 'stale s_747 s_746)))
    ((and (consp a_744) (eq (car a_744) 'stale))
      (let* ((s_749 a_743) (s_750 (nth 1 a_744))) (list 'stale s_750 s_749)))
    (t (let* ((s_753 a_743)) (list 'unread s_753)))))

(defun scalpello-mail-core--amend (a_755 a_756)
  (cond
    ((and (consp a_756) (eq (car a_756) 'fresh))
      (let* ((s_758 a_755) (s_759 (nth 1 a_756))) (list 'fresh (funcall s_758 s_759))))
    ((and (consp a_756) (eq (car a_756) 'stale))
      (let* ((s_761 a_755) (s_762 (nth 1 a_756)) (s_763 (nth 2 a_756)))
        (list 'stale (funcall s_761 s_762) s_763)))
    (t (let* ((s_766 a_756)) s_766))))

(defun scalpello-mail-core--edited (a_767)
  (let* ((s_768 a_767)) (list 'ask (list 'edit-file s_768))))

(defun scalpello-mail-core--toned (a_769 a_770)
  (let* ((s_771 a_769) (s_772 a_770)) (list 'span s_771 s_772)))

(defun scalpello-mail-core--show (n) (number-to-string n))

(defun scalpello-mail-core--plain (a_774)
  (let* ((s_775 a_774)) (list 'span (list 'neutral) s_775)))

(defun scalpello-mail-core--Parsed.body (a_776)
  (cond
    ((and (consp a_776) (eq (car a_776) 'parsed)) (let* ((s_783 (nth 7 a_776))) s_783))
    (t (error "bottega: Parsed.body has no case for these arguments"))))

(defun scalpello-mail-core--Parsed.date (a_784)
  (cond
    ((and (consp a_784) (eq (car a_784) 'parsed)) (let* ((s_788 (nth 4 a_784))) s_788))
    (t (error "bottega: Parsed.date has no case for these arguments"))))

(defun scalpello-mail-core--length (a_792)
  (cond
    ((null a_792) 0)
    ((consp a_792)
      (let* ((s_796 (cdr a_792)))
        (scalpello-mail-core--+ 1 (scalpello-mail-core--length s_796))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-mail-core--blocks/match7609 (a_797 a_798)
  (cond
    ((and (consp a_798) (eq (car a_798) 'waiting))
      (cons (list 'heading (scalpello-mail-core--toned (list 'muted) "Mail: reading...")) nil))
    ((and (consp a_798) (eq (car a_798) 'unread))
      (let* ((s_801 (nth 1 a_798)))
        (cons
          (list
            'heading
            (scalpello-mail-core--toned
              (list 'bad)
              (scalpello-mail-core--concat "The mail cannot be read: " s_801)))
          nil)))
    ((and (consp a_798) (eq (car a_798) 'fresh))
      (let* ((s_802 a_797) (s_803 (nth 1 a_798)))
        (scalpello-mail-core-mail-blocks
          s_803
          (scalpello-mail-core-Model.warning s_802)
          (scalpello-mail-core-Model.opened s_802))))
    ((and (consp a_798) (eq (car a_798) 'stale))
      (let* ((s_804 a_797) (s_805 (nth 1 a_798)) (s_806 (nth 2 a_798)))
        (scalpello-mail-core-mail-blocks
          s_805
          (list s_806)
          (scalpello-mail-core-Model.opened s_804))))
    (t (error "bottega: blocks/match7609 has no case for these arguments"))))

(defun scalpello-mail-core--lay-out (a_807)
  (let* ((s_809 a_807))
    (list
      'page
      (scalpello-mail-core--lay-blocks (scalpello-mail-core--Layout.blocks s_809))
      (scalpello-mail-core--Layout.anywhere s_809))))

(defun scalpello-mail-core--++ (a_810 a_811)
  (cond
    ((null a_810) (let* ((s_813 a_811)) s_813))
    ((consp a_810)
      (let* ((s_815 (car a_810)) (s_816 (cdr a_810)) (s_817 a_811))
        (cons s_815 (scalpello-mail-core--++ s_816 s_817))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-mail-core--on-revert (a_818)
  (let* ((s_819 a_818)) (list 'listen s_819 "emacs/revert" nil)))

(defun scalpello-mail-core--items-datum (a_820)
  (cond
    ((null a_820) (list 'none))
    ((consp a_820)
      (let* ((s_821 (car a_820)) (s_822 (cdr a_820)))
        (list 'cell s_821 (scalpello-mail-core--items-datum s_822))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-mail-core--Place.steps (a_823)
  (cond
    ((and (consp a_823) (eq (car a_823) 'place)) (let* ((s_825 (nth 2 a_823))) s_825))
    (t (error "bottega: Place.steps has no case for these arguments"))))

(defun scalpello-mail-core--Stored.name (a_826)
  (cond
    ((and (consp a_826) (eq (car a_826) 'stored)) (let* ((s_829 (nth 3 a_826))) s_829))
    (t (error "bottega: Stored.name has no case for these arguments"))))

(defun scalpello-mail-core--id-of (a_830)
  (let* ((s_831 a_830))
    (scalpello-mail-core--id-of/match2484 s_831 (scalpello-mail-core--split s_831 ":2,"))))

(defun scalpello-mail-core--Stored.sub (a_832)
  (cond
    ((and (consp a_832) (eq (car a_832) 'stored)) (let* ((s_834 (nth 2 a_832))) s_834))
    (t (error "bottega: Stored.sub has no case for these arguments"))))

(defun scalpello-mail-core--flags-of (a_836)
  (let* ((s_837 a_836))
    (scalpello-mail-core--flags-of/match2496 s_837 (scalpello-mail-core--split s_837 ":2,"))))

(defun scalpello-mail-core--contains? (s x) (and (string-search x s) t))

(defun scalpello-mail-core--text-in (a_840)
  (let* ((s_841 a_840))
    (scalpello-mail-core--read-as
      (lambda (a_842) (scalpello-mail-core--text-of a_842))
      "a text"
      (list 'ask (list 'read-file s_841)))))

(defun scalpello-mail-core--letter-in (a_843)
  (let* ((s_844 a_843))
    (scalpello-mail-core--read-as
      (lambda (a_845) (scalpello-mail-core--parsed-from a_845))
      "a letter"
      (list 'ask (list 'parse-letter s_844)))))

(defun scalpello-mail-core--names-in (a_846)
  (let* ((s_847 a_846))
    (scalpello-mail-core--read-as
      (lambda (a_848) (scalpello-mail-core--texts-of a_848))
      "a list of names"
      (list 'ask (list 'list-files s_847)))))

(defun scalpello-mail-core--in-sub (a_849 a_850 a_851)
  (cond
    ((null a_851) nil)
    ((consp a_851)
      (let* ((s_854 a_849) (s_855 a_850) (s_856 (car a_851)) (s_857 (cdr a_851)))
        (cons (list 'stored s_854 s_855 s_856) (scalpello-mail-core--in-sub s_854 s_855 s_857))))
    (t (error "bottega: in-sub has no case for these arguments"))))

(defun scalpello-mail-core--distinct? (a b) (not (string= a b)))

(defun scalpello-mail-core--not (a_860)
  (cond (a_860 nil) ((not a_860) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-mail-core--ran-from (a_861)
  (cond
    ((and (consp a_861) (eq (car a_861) 'cell) (consp (nth 1 a_861)) (eq (car (nth 1 a_861)) 'number) (consp (nth 2 a_861)) (eq (car (nth 2 a_861)) 'cell) (consp (nth 1 (nth 2 a_861))) (eq (car (nth 1 (nth 2 a_861))) 'text) (consp (nth 2 (nth 2 a_861))) (eq (car (nth 2 (nth 2 a_861))) 'none))
      (let* ((s_862 (nth 1 (nth 1 a_861))) (s_863 (nth 1 (nth 1 (nth 2 a_861)))))
        (list (list 'ran s_862 s_863))))
    (t nil)))

(defun scalpello-mail-core--read-as (a_865 a_866 a_867)
  (let* ((s_869 a_865) (s_870 a_866) (s_871 a_867))
    (list
      'bind
      s_871
      (lambda (d_872)
        (scalpello-mail-core--read-as/match1488 s_869 s_870 s_871 d_872 (funcall s_869 d_872))))))

(defun scalpello-mail-core--flagged (a_873 a_874)
  (let* ((s_875 a_873) (s_876 a_874))
    (scalpello-mail-core--concat
      (scalpello-mail-core--id-of s_875)
      (scalpello-mail-core--concat
        ":2,"
        (scalpello-mail-core--keep-flags
          (scalpello-mail-core--flags-of s_875)
          s_876
          (scalpello-mail-core--flag-order))))))

(defun scalpello-mail-core--with-id (a_877 a_878)
  (cond
    ((null a_878) nil)
    ((consp a_878)
      (let* ((s_880 a_877) (s_881 (car a_878)) (s_882 (cdr a_878)))
        (if (scalpello-mail-core--same? s_880 (scalpello-mail-core--stored-id s_881))
          (list s_881)
          (scalpello-mail-core--with-id s_880 s_882))))
    (t (error "bottega: with-id has no case for these arguments"))))

(defun scalpello-mail-core--concat-all (a_883)
  (cond
    ((null a_883) nil)
    ((consp a_883)
      (let* ((s_884 (car a_883)) (s_885 (cdr a_883)))
        (scalpello-mail-core--++ s_884 (scalpello-mail-core--concat-all s_885))))
    (t (error "bottega: concat-all has no case for these arguments"))))

(defun scalpello-mail-core--text-of (a_886)
  (cond
    ((and (consp a_886) (eq (car a_886) 'text)) (let* ((s_887 (nth 1 a_886))) (list s_887)))
    (t nil)))

(defun scalpello-mail-core--a-fresh-name ()
  (scalpello-mail-core--read-as
    (lambda (a_889) (scalpello-mail-core--text-of a_889))
    "a name"
    (list 'ask (list 'fresh-name))))

(defun scalpello-mail-core--written (a_890 a_891)
  (let* ((s_892 a_890) (s_893 a_891)) (list 'ask (list 'write-file s_892 s_893))))

(defun scalpello-mail-core--worded/match1443 (_a_894 _a_895 a_896)
  (cond
    ((and (consp a_896) (eq (car a_896) 'text))
      (let* ((s_899 (nth 1 a_896))) (list 'ret s_899)))
    (t (list 'fail "an answer in words was expected"))))

(defun scalpello-mail-core--texts-of (a_903)
  (cond
    ((and (consp a_903) (eq (car a_903) 'none)) (list nil))
    ((and (consp a_903) (eq (car a_903) 'cell) (consp (nth 1 a_903)) (eq (car (nth 1 a_903)) 'text))
      (let* ((s_904 (nth 1 (nth 1 a_903))) (s_905 (nth 2 a_903)))
        (scalpello-mail-core--texts-of/match1173
          s_904
          s_905
          (list 'cell (list 'text s_904) s_905)
          (scalpello-mail-core--texts-of s_905))))
    (t nil)))

(defun scalpello-mail-core--parsed-with (a_907 a_908 a_909 a_910 a_911 a_912 a_913)
  (cond
    ((null a_908) nil)
    ((consp a_908)
      (let* ((s_920 a_907) (s_921 (car a_908)) (s_922 a_909) (s_923 a_910) (s_924 a_911) (s_925 a_912) (s_926 a_913))
        (list (list 'parsed s_920 s_921 s_922 s_923 s_924 s_925 s_926))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(defun scalpello-mail-core--+ (a_927 a_928) (+ a_927 a_928))

(defun scalpello-mail-core--Layout.blocks (a_929)
  (cond
    ((and (consp a_929) (eq (car a_929) 'layout)) (let* ((s_931 (nth 1 a_929))) s_931))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-mail-core--lay-blocks (a_933)
  (cond
    ((null a_933) nil)
    ((consp a_933)
      (let* ((s_936 (car a_933)) (s_937 (cdr a_933)))
        (scalpello-mail-core--++
          (scalpello-mail-core--lay-block s_936)
          (scalpello-mail-core--lay-blocks s_937))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-mail-core--Layout.anywhere (a_938)
  (cond
    ((and (consp a_938) (eq (car a_938) 'layout)) (let* ((s_941 (nth 2 a_938))) s_941))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-mail-core--id-of/match2484 (a_942 a_943)
  (cond
    ((null a_943) (let* ((s_944 a_942)) s_944))
    ((consp a_943) (let* ((s_946 (car a_943))) s_946))
    (t (error "bottega: id-of/match2484 has no case for these arguments"))))

(defun scalpello-mail-core--flags-of/match2496 (_a_948 a_949)
  (cond
    ((and (consp a_949) (consp (cdr a_949))) (let* ((s_952 (car (cdr a_949)))) s_952))
    (t "")))

(defun scalpello-mail-core--read-as/match1488 (_a_956 a_957 _a_958 _a_959 a_960)
  (cond
    ((null a_960)
      (let* ((s_963 a_957))
        (list 'fail (scalpello-mail-core--concat "the answer is not " s_963))))
    ((consp a_960) (let* ((s_971 (car a_960))) (list 'ret s_971)))
    (t (error "bottega: read-as/match1488 has no case for these arguments"))))

(defun scalpello-mail-core--flag-order ()
  (cons "D" (cons "F" (cons "P" (cons "R" (cons "S" (cons "T" nil)))))))

(defun scalpello-mail-core--keep-flags (a_972 a_973 a_974)
  (cond
    ((null a_974) "")
    ((consp a_974)
      (let* ((s_977 a_972) (s_978 a_973) (s_979 (car a_974)) (s_980 (cdr a_974)))
        (scalpello-mail-core--concat
          (if (if (scalpello-mail-core--contains? s_977 s_979) t (scalpello-mail-core--same? s_979 s_978))
            s_979
            "")
          (scalpello-mail-core--keep-flags s_977 s_978 s_980))))
    (t (error "bottega: keep-flags has no case for these arguments"))))

(defun scalpello-mail-core--texts-of/match1173 (a_981 _a_982 _a_983 a_984)
  (cond
    ((null a_984) nil)
    ((consp a_984) (let* ((s_988 a_981) (s_991 (car a_984))) (list (cons s_988 s_991))))
    (t (error "bottega: texts-of/match1173 has no case for these arguments"))))

(defun scalpello-mail-core--lay-block (a_992)
  (cond
    ((and (consp a_992) (eq (car a_992) 'heading))
      (let* ((s_994 (nth 1 a_992)))
        (cons (list 'laid (list 'heading-line) nil (cons s_994 nil) nil) nil)))
    ((and (consp a_992) (eq (car a_992) 'note))
      (let* ((s_996 (nth 1 a_992)))
        (cons (list 'laid (list 'note-line) nil (cons s_996 nil) nil) nil)))
    ((and (consp a_992) (eq (car a_992) 'table))
      (let* ((s_998 (nth 1 a_992)) (s_999 (nth 2 a_992)) (s_1000 (nth 3 a_992)))
        (scalpello-mail-core--++
          (scalpello-mail-core--header-if
            (scalpello-mail-core--none-left? s_998)
            (scalpello-mail-core--fill
              (scalpello-mail-core--widen
                (scalpello-mail-core--widths (scalpello-mail-core--items-of s_999))
                (scalpello-mail-core--lengths s_998))
              s_998))
          (scalpello-mail-core--lay-entries
            (scalpello-mail-core--widen
              (scalpello-mail-core--widths (scalpello-mail-core--items-of s_999))
              (scalpello-mail-core--lengths s_998))
            s_1000
            s_999))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-mail-core--none-left? (a_1001)
  (cond
    ((null a_1001) t)
    ((consp a_1001) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-mail-core--items-of (a_1004)
  (cond
    ((null a_1004) nil)
    ((consp a_1004)
      (let* ((s_1007 (car a_1004)) (s_1008 (cdr a_1004)))
        (cons (scalpello-mail-core--Entry.item s_1007) (scalpello-mail-core--items-of s_1008))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-mail-core--widths (a_1009)
  (cond
    ((null a_1009) nil)
    ((consp a_1009)
      (let* ((s_1012 (car a_1009)) (s_1013 (cdr a_1009)))
        (scalpello-mail-core--widen
          (scalpello-mail-core--widths s_1013)
          (scalpello-mail-core--lengths (scalpello-mail-core--Item.cells s_1012)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-mail-core--lengths (a_1014)
  (cond
    ((null a_1014) nil)
    ((consp a_1014)
      (let* ((s_1015 (car a_1014)) (s_1016 (cdr a_1014)))
        (cons
          (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_1015))
          (scalpello-mail-core--lengths s_1016))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-mail-core--widen (a_1017 a_1018)
  (cond
    ((null a_1017) (let* ((s_1019 a_1018)) s_1019))
    ((and (consp a_1017) (null a_1018))
      (let* ((s_1020 (car a_1017)) (s_1021 (cdr a_1017))) (cons s_1020 s_1021)))
    ((and (consp a_1017) (consp a_1018))
      (let* ((s_1022 (car a_1017)) (s_1023 (cdr a_1017)) (s_1024 (car a_1018)) (s_1025 (cdr a_1018)))
        (cons
          (scalpello-mail-core--larger s_1022 s_1024)
          (scalpello-mail-core--widen s_1023 s_1025))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-mail-core--fill (a_1026 a_1027)
  (cond
    ((null a_1027) nil)
    ((consp a_1027)
      (let* ((s_1029 a_1026) (s_1030 (car a_1027)) (s_1031 (cdr a_1027)))
        (cons
          (scalpello-mail-core--filled
            (scalpello-mail-core--none-left? s_1031)
            (scalpello-mail-core--first-width s_1029)
            s_1030)
          (scalpello-mail-core--fill (scalpello-mail-core--other-widths s_1029) s_1031))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-mail-core--header-if (a_1032 a_1033)
  (cond
    (a_1032 nil)
    ((not a_1032)
      (let* ((s_1037 a_1033)) (cons (list 'laid (list 'header-line) nil s_1037 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-mail-core--lay-entries (a_1038 a_1039 a_1040)
  (cond
    ((null a_1040) nil)
    ((consp a_1040)
      (let* ((s_1045 a_1038) (s_1046 a_1039) (s_1047 (car a_1040)) (s_1048 (cdr a_1040)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_1047)))
            (scalpello-mail-core--fill
              s_1045
              (scalpello-mail-core--Item.cells (scalpello-mail-core--Entry.item s_1047)))
            (scalpello-mail-core--Item.actions (scalpello-mail-core--Entry.item s_1047)))
          (scalpello-mail-core--++
            (scalpello-mail-core--details-if
              (scalpello-mail-core--open?
                (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_1047))
                s_1046)
              (scalpello-mail-core--Entry.details s_1047))
            (scalpello-mail-core--lay-entries s_1045 s_1046 s_1048)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-mail-core--Entry.item (a_1049)
  (cond
    ((and (consp a_1049) (eq (car a_1049) 'entry)) (let* ((s_1051 (nth 1 a_1049))) s_1051))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-mail-core--Item.cells (a_1053)
  (cond
    ((and (consp a_1053) (eq (car a_1053) 'item)) (let* ((s_1056 (nth 2 a_1053))) s_1056))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-mail-core--Span.text (a_1058)
  (cond
    ((and (consp a_1058) (eq (car a_1058) 'span)) (let* ((s_1060 (nth 2 a_1058))) s_1060))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-mail-core--string-length (s) (length s))

(defun scalpello-mail-core--larger (a_1062 a_1063)
  (let* ((s_1064 a_1062) (s_1065 a_1063))
    (if (scalpello-mail-core--≤? s_1064 s_1065) s_1065 s_1064)))

(defun scalpello-mail-core--first-width (a_1066)
  (cond
    ((null a_1066) 0)
    ((consp a_1066) (let* ((s_1067 (car a_1066))) s_1067))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-mail-core--filled (a_1069 a_1070 a_1071)
  (cond
    (a_1069 (let* ((s_1073 a_1071)) s_1073))
    ((not a_1069)
      (let* ((s_1074 a_1070) (s_1075 a_1071))
        (list
          'span
          (scalpello-mail-core--Span.tone s_1075)
          (scalpello-mail-core--concat
            (scalpello-mail-core--Span.text s_1075)
            (scalpello-mail-core--spaces
              (scalpello-mail-core--+
                (scalpello-mail-core--gap)
                (scalpello-mail-core--∸
                  s_1074
                  (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_1075)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-mail-core--other-widths (a_1076)
  (cond
    ((null a_1076) nil)
    ((consp a_1076) (let* ((s_1078 (cdr a_1076))) s_1078))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-mail-core--Item.id (a_1079)
  (cond
    ((and (consp a_1079) (eq (car a_1079) 'item)) (let* ((s_1081 (nth 1 a_1079))) s_1081))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-mail-core--Item.actions (a_1084)
  (cond
    ((and (consp a_1084) (eq (car a_1084) 'item)) (let* ((s_1088 (nth 3 a_1084))) s_1088))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-mail-core--open? (a_1089 a_1090)
  (cond
    ((null a_1090) nil)
    ((consp a_1090)
      (let* ((s_1092 a_1089) (s_1093 (car a_1090))) (scalpello-mail-core--same? s_1093 s_1092)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-mail-core--Entry.details (a_1094)
  (cond
    ((and (consp a_1094) (eq (car a_1094) 'entry)) (let* ((s_1097 (nth 2 a_1094))) s_1097))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-mail-core--details-if (a_1098 a_1099)
  (cond
    (a_1098
      (let* ((s_1101 a_1099))
        (scalpello-mail-core--lay-details (scalpello-mail-core--widths s_1101) s_1101)))
    ((not a_1098) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-mail-core--≤? (a_1104 a_1105) (<= a_1104 a_1105))

(defun scalpello-mail-core--Span.tone (a_1106)
  (cond
    ((and (consp a_1106) (eq (car a_1106) 'span)) (let* ((s_1107 (nth 1 a_1106))) s_1107))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-mail-core--gap () 2)

(defun scalpello-mail-core--∸ (a_1109 a_1110) (max 0 (- a_1109 a_1110)))

(defun scalpello-mail-core--spaces (a_1111)
  (cond
    ((eql a_1111 0) "")
    ((> a_1111 0)
      (let* ((s_1112 (1- a_1111)))
        (scalpello-mail-core--concat " " (scalpello-mail-core--spaces s_1112))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-mail-core--lay-details (a_1113 a_1114)
  (cond
    ((null a_1114) nil)
    ((consp a_1114)
      (let* ((s_1118 a_1113) (s_1119 (car a_1114)) (s_1120 (cdr a_1114)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-mail-core--Item.id s_1119))
            (cons
              (scalpello-mail-core--indent)
              (scalpello-mail-core--fill s_1118 (scalpello-mail-core--Item.cells s_1119)))
            (scalpello-mail-core--Item.actions s_1119))
          (scalpello-mail-core--lay-details s_1118 s_1120))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-mail-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-mail-core)
;;; scalpello-mail-core.el ends here
