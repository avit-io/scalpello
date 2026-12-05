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
    (scalpello-mail-core--still-to?/match6483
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
    (scalpello-mail-core--in-the-mail/match6564 s_144 (scalpello-mail-core--known s_144))))

(defun scalpello-mail-core-marked (a_145 a_146)
  (let* ((s_147 a_145) (s_148 a_146))
    (if (scalpello-mail-core--same? s_147 (scalpello-mail-core-letter-id s_148))
      (list
        'letter
        (scalpello-mail-core-Letter.stored s_148)
        (scalpello-mail-core-Letter.parsed s_148)
        t)
      s_148)))

(defun scalpello-mail-core-mark-in (a_149 a_150)
  (let* ((s_151 a_149) (s_152 a_150))
    (scalpello-mail-core--map (lambda (a_153) (scalpello-mail-core-marked s_151 a_153)) s_152)))

(defun scalpello-mail-core-without (a_154 a_155)
  (cond
    ((null a_155) nil)
    ((consp a_155)
      (let* ((s_157 a_154) (s_158 (car a_155)) (s_159 (cdr a_155)))
        (if (scalpello-mail-core--same? s_157 (scalpello-mail-core-letter-id s_158))
          (scalpello-mail-core-without s_157 s_159)
          (cons s_158 (scalpello-mail-core-without s_157 s_159)))))
    (t (error "bottega: without has no case for these arguments"))))

(defun scalpello-mail-core-on-inbox (a_160 a_161)
  (let* ((s_162 a_160) (s_163 a_161))
    (list
      'mailbox
      (funcall s_162 (scalpello-mail-core-Mailbox.inbox s_163))
      (scalpello-mail-core-Mailbox.drafts s_163))))

(defun scalpello-mail-core-with-mail (a_164 a_165)
  (let* ((s_166 a_164) (s_167 a_165))
    (list
      'model
      s_167
      (scalpello-mail-core-Model.warning s_166)
      (scalpello-mail-core-Model.opened s_166))))

(defun scalpello-mail-core-saying (a_168 a_169)
  (let* ((s_170 a_168) (s_171 a_169)) (list 'step s_170 (cons (list 'say s_171) nil))))

(defun scalpello-mail-core-doing (a_172 a_173)
  (let* ((s_174 a_172) (s_175 a_173))
    (list
      'step
      s_174
      (cons
        (scalpello-mail-core--asking
          s_175
          (lambda (a_176) (list 'said a_176))
          (lambda (a_177) (list 'said a_177)))
        nil))))

(defun scalpello-mail-core-with-letter (a_178 a_179 a_180)
  (let* ((s_181 a_178) (s_182 a_179) (s_183 a_180))
    (scalpello-mail-core--with-letter/match6796
      s_181
      s_182
      s_183
      (scalpello-mail-core-find-in
        s_182
        (scalpello-mail-core-in-the-mail (scalpello-mail-core-Model.mail s_181))))))

(defun scalpello-mail-core-opening (a_184 a_185 a_186 a_187)
  (let* ((s_188 a_184) (s_189 a_185) (s_190 a_186) (s_191 a_187))
    (list
      'step
      (list
        'model
        (scalpello-mail-core-Model.mail s_189)
        (scalpello-mail-core-Model.warning s_189)
        (scalpello-mail-core--toggle s_190 (scalpello-mail-core-Model.opened s_189)))
      (if (scalpello-mail-core-Letter.seen s_191)
        nil
        (cons
          (scalpello-mail-core--asking
            (scalpello-mail-core--move-letter
              (scalpello-mail-core-Config.root s_188)
              (scalpello-mail-core-Letter.stored s_191)
              (scalpello-mail-core--Stored.folder (scalpello-mail-core-Letter.stored s_191))
              "S")
            (lambda (_x_192) (list 'marked-seen s_190))
            (lambda (a_193) (list 'said a_193)))
          nil)))))

(defun scalpello-mail-core-to-send (a_194 a_195 a_196)
  (let* ((s_197 a_194) (s_198 a_195) (s_199 a_196))
    (scalpello-mail-core--to-send/match6914
      s_197
      s_198
      s_199
      (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_199)))))

(defun scalpello-mail-core-update (a_200 a_201 a_202)
  (cond
    ((and (consp a_202) (eq (car a_202) 'arrived))
      (let* ((s_204 a_201) (s_205 (nth 1 a_202)) (s_206 (nth 2 a_202)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_205 (scalpello-mail-core-Model.mail s_204))
            s_206
            (scalpello-mail-core-Model.opened s_204))
          nil)))
    ((and (consp a_202) (eq (car a_202) 're-read))
      (let* ((s_208 a_201) (s_209 (nth 1 a_202)))
        (list
          'step
          (list
            'model
            (scalpello-mail-core--now s_209 (scalpello-mail-core-Model.mail s_208))
            (scalpello-mail-core-Model.warning s_208)
            (scalpello-mail-core-Model.opened s_208))
          nil)))
    ((and (consp a_202) (eq (car a_202) 'not-read))
      (let* ((s_211 a_201) (s_212 (nth 1 a_202)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_211
            (scalpello-mail-core--lost s_212 (scalpello-mail-core-Model.mail s_211)))
          (scalpello-mail-core--concat "the mail cannot be read: " s_212))))
    ((and (consp a_202) (eq (car a_202) 'open))
      (let* ((s_213 a_200) (s_214 a_201) (s_215 (nth 1 a_202)))
        (scalpello-mail-core-with-letter
          s_214
          s_215
          (lambda (a_216) (scalpello-mail-core-opening s_213 s_214 s_215 a_216)))))
    ((and (consp a_202) (eq (car a_202) 'marked-seen))
      (let* ((s_218 a_201) (s_219 (nth 1 a_202)))
        (list
          'step
          (scalpello-mail-core-with-mail
            s_218
            (scalpello-mail-core--amend
              (let ((p_221 (lambda (a_220) (scalpello-mail-core-mark-in s_219 a_220))))
                (lambda (a_222) (scalpello-mail-core-on-inbox p_221 a_222)))
              (scalpello-mail-core-Model.mail s_218)))
          nil)))
    ((and (consp a_202) (eq (car a_202) 'archive))
      (let* ((s_223 a_200) (s_224 a_201) (s_225 (nth 1 a_202)))
        (scalpello-mail-core-with-letter
          s_224
          s_225
          (lambda (l_226)
            (list
              'step
              s_224
              (cons
                (scalpello-mail-core--asking
                  (scalpello-mail-core-archiving
                    s_223
                    (scalpello-mail-core-Letter.stored l_226))
                  (lambda (a_227) (list 'archived a_227))
                  (lambda (a_228) (list 'said a_228)))
                nil))))))
    ((and (consp a_202) (eq (car a_202) 'archived))
      (let* ((s_230 a_201) (s_231 (nth 1 a_202)))
        (scalpello-mail-core-saying
          (scalpello-mail-core-with-mail
            s_230
            (scalpello-mail-core--amend
              (let ((p_233 (lambda (a_232) (scalpello-mail-core-without s_231 a_232))))
                (lambda (a_234) (scalpello-mail-core-on-inbox p_233 a_234)))
              (scalpello-mail-core-Model.mail s_230)))
          "archived")))
    ((and (consp a_202) (eq (car a_202) 'reply))
      (let* ((s_235 a_200) (s_236 a_201) (s_237 (nth 1 a_202)))
        (scalpello-mail-core-with-letter
          s_236
          s_237
          (lambda (l_238)
            (scalpello-mail-core-doing s_236 (scalpello-mail-core-replying s_235 l_238))))))
    ((and (consp a_202) (eq (car a_202) 'write))
      (let* ((s_239 a_200) (s_240 a_201))
        (scalpello-mail-core-doing s_240 (scalpello-mail-core-writing s_239))))
    ((and (consp a_202) (eq (car a_202) 'edit))
      (let* ((s_241 a_200) (s_242 a_201) (s_243 (nth 1 a_202)))
        (scalpello-mail-core-with-letter
          s_242
          s_243
          (lambda (l_244)
            (list
              'step
              s_242
              (cons
                (scalpello-mail-core--asking
                  (scalpello-mail-core--edited
                    (scalpello-mail-core--place-of
                      (scalpello-mail-core-Config.root s_241)
                      (scalpello-mail-core-Letter.stored l_244)))
                  (lambda (_x_245) (list 'said ""))
                  (lambda (a_246) (list 'said a_246)))
                nil))))))
    ((and (consp a_202) (eq (car a_202) 'send))
      (let* ((s_247 a_200) (s_248 a_201) (s_249 (nth 1 a_202)))
        (scalpello-mail-core-with-letter
          s_248
          s_249
          (lambda (a_250) (scalpello-mail-core-to-send s_247 s_248 a_250)))))
    ((and (consp a_202) (eq (car a_202) 'said))
      (let* ((s_252 a_201) (s_253 (nth 1 a_202)))
        (if (scalpello-mail-core--same? s_253 "")
          (list 'step s_252 nil)
          (scalpello-mail-core-saying s_252 s_253))))
    ((and (consp a_202) (eq (car a_202) 'changed))
      (let* ((s_254 a_200) (s_255 a_201))
        (list 'step s_255 (cons (scalpello-mail-core-read-again s_254) nil))))
    ((and (consp a_202) (eq (car a_202) 'reload))
      (let* ((s_256 a_200) (s_257 a_201))
        (list 'step s_257 (cons (scalpello-mail-core-sync-and-read s_256) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-mail-core-body-items (a_258 a_259 a_260)
  (cond
    ((null a_260) nil)
    ((consp a_260)
      (let* ((s_263 a_258) (s_264 a_259) (s_265 (car a_260)) (s_266 (cdr a_260)))
        (if (scalpello-mail-core--nat=? s_264 41)
          (cons
            (list
              'item
              (scalpello-mail-core--concat s_263 "/more")
              (cons (scalpello-mail-core--toned (list 'muted) "...") nil)
              nil)
            nil)
          (cons
            (list
              'item
              (scalpello-mail-core--concat
                s_263
                (scalpello-mail-core--concat "/" (scalpello-mail-core--show s_264)))
              (cons (scalpello-mail-core--plain s_265) nil)
              nil)
            (scalpello-mail-core-body-items s_263 (1+ s_264) s_266)))))
    (t (error "bottega: body-items has no case for these arguments"))))

(defun scalpello-mail-core-the-text (a_267)
  (let* ((s_268 a_267))
    (scalpello-mail-core-body-items
      (scalpello-mail-core-letter-id s_268)
      1
      (scalpello-mail-core--split
        (scalpello-mail-core--Parsed.body (scalpello-mail-core-Letter.parsed s_268))
        "\n"))))

(defun scalpello-mail-core-seen-tone (a_269)
  (let* ((s_270 a_269)) (if s_270 (list 'muted) (list 'neutral))))

(defun scalpello-mail-core-letter-entry (a_271)
  (let* ((s_272 a_271))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-letter-id s_272)
        (cons
          (scalpello-mail-core--toned
            (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_272))
            (scalpello-mail-core--Parsed.date (scalpello-mail-core-Letter.parsed s_272)))
          (cons
            (scalpello-mail-core--toned
              (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_272))
              (scalpello-mail-core--Parsed.from (scalpello-mail-core-Letter.parsed s_272)))
            (cons
              (scalpello-mail-core--toned
                (scalpello-mail-core-seen-tone (scalpello-mail-core-Letter.seen s_272))
                (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_272)))
              nil)))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-letter-id s_272)))
          (cons
            (list 'action "a" "archive" (list 'archive (scalpello-mail-core-letter-id s_272)))
            (cons
              (list 'action "r" "reply" (list 'reply (scalpello-mail-core-letter-id s_272)))
              nil))))
      (scalpello-mail-core-the-text s_272))))

(defun scalpello-mail-core-draft-entry (a_273)
  (let* ((s_274 a_273))
    (list
      'entry
      (list
        'item
        (scalpello-mail-core-letter-id s_274)
        (cons
          (scalpello-mail-core--plain
            (scalpello-mail-core-joined
              (scalpello-mail-core--Parsed.to (scalpello-mail-core-Letter.parsed s_274))))
          (cons
            (scalpello-mail-core--plain
              (scalpello-mail-core--Parsed.subject (scalpello-mail-core-Letter.parsed s_274)))
            nil))
        (cons
          (list 'action "RET" "read" (list 'open (scalpello-mail-core-letter-id s_274)))
          (cons
            (list 'action "e" "edit" (list 'edit (scalpello-mail-core-letter-id s_274)))
            (cons
              (list 'action "s" "send" (list 'send (scalpello-mail-core-letter-id s_274)))
              nil))))
      (scalpello-mail-core-the-text s_274))))

(defun scalpello-mail-core-unseen (a_275)
  (cond
    ((null a_275) 0)
    ((consp a_275)
      (let* ((s_276 (car a_275)) (s_277 (cdr a_275)))
        (if (scalpello-mail-core-Letter.seen s_276)
          (scalpello-mail-core-unseen s_277)
          (1+ (scalpello-mail-core-unseen s_277)))))
    (t (error "bottega: unseen has no case for these arguments"))))

(defun scalpello-mail-core-warned (a_278 a_279)
  (cond
    ((null a_279) (let* ((s_280 a_278)) s_280))
    ((consp a_279)
      (let* ((s_281 a_278) (s_282 (car a_279)))
        (scalpello-mail-core--concat
          s_281
          (scalpello-mail-core--concat
            " (not synchronized: "
            (scalpello-mail-core--concat s_282 ")")))))
    (t (error "bottega: warned has no case for these arguments"))))

(defun scalpello-mail-core-headline (a_283 a_284)
  (let* ((s_285 a_283) (s_286 a_284))
    (scalpello-mail-core--toned
      (if (scalpello-mail-core--nat=? (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_285)) 0)
        (list 'muted)
        (list 'neutral))
      (scalpello-mail-core-warned
        (scalpello-mail-core--concat
          "Inbox: "
          (scalpello-mail-core--concat
            (scalpello-mail-core--show
              (scalpello-mail-core-unseen (scalpello-mail-core-Mailbox.inbox s_285)))
            (scalpello-mail-core--concat
              " unseen, of "
              (scalpello-mail-core--show
                (scalpello-mail-core--length (scalpello-mail-core-Mailbox.inbox s_285))))))
        s_286))))

(defun scalpello-mail-core-drafts-blocks (a_287 a_288)
  (cond
    ((null a_287) nil)
    (t
      (let* ((s_290 a_287) (s_291 a_288))
        (cons
          (list 'heading (scalpello-mail-core--plain "Drafts"))
          (cons
            (list
              'table
              nil
              (scalpello-mail-core--map
                (lambda (a_292) (scalpello-mail-core-draft-entry a_292))
                s_290)
              s_291)
            nil))))))

(defun scalpello-mail-core-mail-blocks (a_293 a_294 a_295)
  (let* ((s_296 a_293) (s_297 a_294) (s_298 a_295))
    (cons
      (list 'heading (scalpello-mail-core-headline s_296 s_297))
      (cons
        (list
          'table
          nil
          (scalpello-mail-core--map
            (lambda (a_299) (scalpello-mail-core-letter-entry a_299))
            (scalpello-mail-core-Mailbox.inbox s_296))
          s_298)
        (scalpello-mail-core-drafts-blocks (scalpello-mail-core-Mailbox.drafts s_296) s_298)))))

(defun scalpello-mail-core-blocks (a_300)
  (let* ((s_301 a_300))
    (scalpello-mail-core--blocks/match7486 s_301 (scalpello-mail-core-Model.mail s_301))))

(defun scalpello-mail-core-render (a_302)
  (let* ((s_303 a_302))
    (scalpello-mail-core--lay-out
      (list
        'layout
        (scalpello-mail-core-blocks s_303)
        (cons (list 'action "w" "write" (list 'write)) nil)))))

(defun scalpello-mail-core-folder-watch (a_304 a_305 a_306)
  (let* ((s_307 a_304) (s_308 a_305) (s_309 a_306))
    (list
      'listen
      "changed"
      "files/watch"
      (cons s_307 (scalpello-mail-core--++ s_308 (cons s_309 nil))))))

(defun scalpello-mail-core-listening (a_310 _a_311)
  (let* ((s_312 a_310))
    (cons
      (scalpello-mail-core--on-revert "reload")
      (cons
        (scalpello-mail-core-folder-watch
          (scalpello-mail-core-Config.root s_312)
          (scalpello-mail-core-Config.inbox s_312)
          "new")
        (cons
          (scalpello-mail-core-folder-watch
            (scalpello-mail-core-Config.root s_312)
            (scalpello-mail-core-Config.inbox s_312)
            "cur")
          (cons
            (scalpello-mail-core-folder-watch
              (scalpello-mail-core-Config.root s_312)
              (scalpello-mail-core-Config.drafts s_312)
              "cur")
            nil))))))

(defun scalpello-mail-core-heard (a_314 _a_315)
  (let* ((s_316 a_314))
    (if (scalpello-mail-core--same? s_316 "reload") (list 'reload) (list 'changed))))

(defun scalpello-mail-core-mail-for (a_318)
  (let* ((s_319 a_318))
    (list
      'app
      (list
        'step
        (list 'model (list 'waiting) nil nil)
        (cons (scalpello-mail-core-sync-and-read s_319) nil))
      (lambda (a_320) (lambda (a_321) (scalpello-mail-core-update s_319 a_320 a_321)))
      (lambda (a_322) (scalpello-mail-core-render a_322))
      (lambda (a_323) (lambda (a_324) (scalpello-mail-core-heard a_323 a_324)))
      (lambda (a_325) (scalpello-mail-core-listening s_319 a_325)))))

(defun scalpello-mail-core-mail-on (a_326 a_327 a_328 a_329 a_330 a_331 a_332)
  (let* ((s_333 a_326) (s_334 a_327) (s_335 a_328) (s_336 a_329) (s_337 a_330) (s_338 a_331) (s_339 a_332))
    (scalpello-mail-core-mail-for (list 'config s_333 s_334 s_335 s_336 s_337 s_338 s_339))))

(defun scalpello-mail-core-asked-whether (a_340 a_341)
  (let* ((s_342 a_340) (s_343 a_341))
    (list
      'in-person
      (scalpello-mail-core-send-question s_342 s_343)
      (cons "send" (cons "keep" nil)))))

(defun scalpello-mail-core-reading-draft (a_344 a_345)
  (let* ((s_346 a_344) (s_347 a_345))
    (list 'read-file (scalpello-mail-core--place-of s_346 s_347))))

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

(defun scalpello-mail-core-names (a_348)
  (let* ((s_349 a_348))
    (scalpello-mail-core--items-datum
      (scalpello-mail-core--map (lambda (a_350) (list 'text a_350)) s_349))))

(defun scalpello-mail-core-a-parsed (a_351 a_352 a_353 a_354 a_355 a_356 a_357)
  (let* ((s_358 a_351) (s_359 a_352) (s_360 a_353) (s_361 a_354) (s_362 a_355) (s_363 a_356) (s_364 a_357))
    (scalpello-mail-core--items-datum
      (cons
        (list 'text s_358)
        (cons
          (scalpello-mail-core-names (cons s_359 nil))
          (cons
            (list 'text s_360)
            (cons
              (list 'text s_361)
              (cons
                (list 'number s_362)
                (cons (list 'text s_363) (cons (list 'text s_364) nil))))))))))

(defun scalpello-mail-core-listing (a_365)
  (let* ((s_366 a_365))
    (if (scalpello-mail-core-same-texts? s_366 (cons "INBOX" (cons "new" nil)))
      (scalpello-mail-core-names (cons "1.a.host" nil))
      (if (scalpello-mail-core-same-texts? s_366 (cons "INBOX" (cons "cur" nil)))
        (scalpello-mail-core-names (cons "2.b.host:2,S" nil))
        (if (scalpello-mail-core-same-texts? s_366 (cons "Drafts" (cons "cur" nil)))
          (scalpello-mail-core-names (cons "9.c.host:2,DS" nil))
          (if (scalpello-mail-core-same-texts? s_366 (cons "Archive" (cons "cur" nil)))
            (scalpello-mail-core-names (cons "2.b.host:2,S" nil))
            (list 'none)))))))

(defun scalpello-mail-core-parsing (a_367)
  (let* ((s_368 a_367))
    (if (scalpello-mail-core--same? s_368 "the fresco")
      (scalpello-mail-core-a-parsed
        "anna@bottega.it"
        "me@avit.io"
        "The fresco"
        "Dec 05"
        2
        "<fresco@bottega.it>"
        "The plaster is ready.\nCome tomorrow.")
      (if (scalpello-mail-core--same? s_368 "the run")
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

(defun scalpello-mail-core-file-text (a_369)
  (let* ((s_370 a_369))
    (list
      'text
      (if (scalpello-mail-core--same? s_370 "1.a.host")
        "the fresco"
        (if (scalpello-mail-core--same? s_370 "2.b.host:2,S") "the run" "the draft")))))

(defun scalpello-mail-core-last-step (a_371)
  (cond
    ((null a_371) "")
    ((and (consp a_371) (null (cdr a_371))) (let* ((s_372 (car a_371))) s_372))
    ((consp a_371) (let* ((s_374 (cdr a_371))) (scalpello-mail-core-last-step s_374)))
    (t (error "bottega: last-step has no case for these arguments"))))

(defun scalpello-mail-core-a-morning (a_375)
  (cond
    ((and (consp a_375) (eq (car a_375) 'list-files))
      (let* ((s_376 (nth 1 a_375)))
        (list
          (list 'gives (scalpello-mail-core-listing (scalpello-mail-core--Place.steps s_376))))))
    ((and (consp a_375) (eq (car a_375) 'read-file))
      (let* ((s_377 (nth 1 a_375)))
        (list
          (list
            'gives
            (scalpello-mail-core-file-text
              (scalpello-mail-core-last-step (scalpello-mail-core--Place.steps s_377)))))))
    ((and (consp a_375) (eq (car a_375) 'parse-letter))
      (let* ((s_378 (nth 1 a_375))) (list (list 'gives (scalpello-mail-core-parsing s_378)))))
    ((and (consp a_375) (eq (car a_375) 'compose-letter))
      (list (list 'gives (list 'text "the reply"))))
    ((and (consp a_375) (eq (car a_375) 'fresh-name))
      (list (list 'gives (list 'text "10.d.host"))))
    ((and (consp a_375) (eq (car a_375) 'enter))
      (let* ((s_384 (nth 1 a_375)))
        (list (list 'gives (list 'text (scalpello-mail-core--concat "an answer to " s_384))))))
    ((and (consp a_375) (eq (car a_375) 'in-person) (null (nth 2 a_375))) nil)
    ((and (consp a_375) (eq (car a_375) 'in-person) (consp (nth 2 a_375)))
      (let* ((s_387 (car (nth 2 a_375)))) (list (list 'gives (list 'text s_387)))))
    (t (list (list 'gives (list 'none))))))

(defun scalpello-mail-core-offline-agent (a_390)
  (cond
    ((and (consp a_390) (eq (car a_390) 'in-person))
      (let* ((s_391 (nth 1 a_390)))
        (list
          (list
            'refuses
            (scalpello-mail-core--concat
              "only a person can answer «"
              (scalpello-mail-core--concat s_391 "»"))))))
    ((and (consp a_390) (eq (car a_390) 'run-process))
      (list
        (list
          'gives
          (scalpello-mail-core--items-datum
            (cons (list 'number 1) (cons (list 'text "connecting\nno route to host\n") nil))))))
    (t (let* ((s_395 a_390)) (scalpello-mail-core-a-morning s_395)))))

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

(defun scalpello-mail-core-Config.archive (a_396)
  (cond
    ((and (consp a_396) (eq (car a_396) 'config)) (let* ((s_399 (nth 3 a_396))) s_399))
    (t (error "bottega: Config.archive has no case for these arguments"))))

(defun scalpello-mail-core-Config.drafts (a_404)
  (cond
    ((and (consp a_404) (eq (car a_404) 'config)) (let* ((s_408 (nth 4 a_404))) s_408))
    (t (error "bottega: Config.drafts has no case for these arguments"))))

(defun scalpello-mail-core-Config.inbox (a_412)
  (cond
    ((and (consp a_412) (eq (car a_412) 'config)) (let* ((s_414 (nth 2 a_412))) s_414))
    (t (error "bottega: Config.inbox has no case for these arguments"))))

(defun scalpello-mail-core-Config.me (a_420)
  (cond
    ((and (consp a_420) (eq (car a_420) 'config)) (let* ((s_426 (nth 6 a_420))) s_426))
    (t (error "bottega: Config.me has no case for these arguments"))))

(defun scalpello-mail-core-Config.root (a_428)
  (cond
    ((and (consp a_428) (eq (car a_428) 'config)) (let* ((s_429 (nth 1 a_428))) s_429))
    (t (error "bottega: Config.root has no case for these arguments"))))

(defun scalpello-mail-core-Config.sent (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'config)) (let* ((s_441 (nth 5 a_436))) s_441))
    (t (error "bottega: Config.sent has no case for these arguments"))))

(defun scalpello-mail-core-Config.sync (a_444)
  (cond
    ((and (consp a_444) (eq (car a_444) 'config)) (let* ((s_451 (nth 7 a_444))) s_451))
    (t (error "bottega: Config.sync has no case for these arguments"))))

(defun scalpello-mail-core-Letter.parsed (a_452)
  (cond
    ((and (consp a_452) (eq (car a_452) 'letter)) (let* ((s_454 (nth 2 a_452))) s_454))
    (t (error "bottega: Letter.parsed has no case for these arguments"))))

(defun scalpello-mail-core-Letter.seen (a_456)
  (cond
    ((and (consp a_456) (eq (car a_456) 'letter)) (let* ((s_459 (nth 3 a_456))) s_459))
    (t (error "bottega: Letter.seen has no case for these arguments"))))

(defun scalpello-mail-core-Letter.stored (a_460)
  (cond
    ((and (consp a_460) (eq (car a_460) 'letter)) (let* ((s_461 (nth 1 a_460))) s_461))
    (t (error "bottega: Letter.stored has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.drafts (a_464)
  (cond
    ((and (consp a_464) (eq (car a_464) 'mailbox)) (let* ((s_466 (nth 2 a_464))) s_466))
    (t (error "bottega: Mailbox.drafts has no case for these arguments"))))

(defun scalpello-mail-core-Mailbox.inbox (a_467)
  (cond
    ((and (consp a_467) (eq (car a_467) 'mailbox)) (let* ((s_468 (nth 1 a_467))) s_468))
    (t (error "bottega: Mailbox.inbox has no case for these arguments"))))

(defun scalpello-mail-core-Model.mail (a_470)
  (cond
    ((and (consp a_470) (eq (car a_470) 'model)) (let* ((s_471 (nth 1 a_470))) s_471))
    (t (error "bottega: Model.mail has no case for these arguments"))))

(defun scalpello-mail-core-Model.opened (a_474)
  (cond
    ((and (consp a_474) (eq (car a_474) 'model)) (let* ((s_477 (nth 3 a_474))) s_477))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-mail-core-Model.warning (a_478)
  (cond
    ((and (consp a_478) (eq (car a_478) 'model)) (let* ((s_480 (nth 2 a_478))) s_480))
    (t (error "bottega: Model.warning has no case for these arguments"))))

(defun scalpello-mail-core--stored-id (a_482)
  (let* ((s_483 a_482)) (scalpello-mail-core--id-of (scalpello-mail-core--Stored.name s_483))))

(defun scalpello-mail-core--Parsed.time (a_484)
  (cond
    ((and (consp a_484) (eq (car a_484) 'parsed)) (let* ((s_489 (nth 5 a_484))) s_489))
    (t (error "bottega: Parsed.time has no case for these arguments"))))

(defun scalpello-mail-core--<? (a_492 a_493) (< a_492 a_493))

(defun scalpello-mail-core--seen-stored? (a_494)
  (let* ((s_495 a_494))
    (if (scalpello-mail-core--same? (scalpello-mail-core--Stored.sub s_495) "cur")
      (scalpello-mail-core--contains?
        (scalpello-mail-core--flags-of (scalpello-mail-core--Stored.name s_495))
        "S")
      nil)))

(defun scalpello-mail-core--read-letter (a_496 a_497)
  (let* ((s_498 a_496) (s_499 a_497))
    (list
      'bind
      (scalpello-mail-core--text-in (scalpello-mail-core--place-of s_498 s_499))
      (lambda (a_500) (scalpello-mail-core--letter-in a_500)))))

(defun scalpello-mail-core--as (a_501 a_502)
  (let* ((s_505 a_501) (s_506 a_502))
    (list 'bind s_506 (lambda (a_507) (list 'ret (funcall s_505 a_507))))))

(defun scalpello-mail-core--stored-in (a_508 a_509)
  (let* ((s_510 a_508) (s_511 a_509))
    (list
      'bind
      (scalpello-mail-core--names-in
        (list 'place s_510 (scalpello-mail-core--++ s_511 (cons "new" nil))))
      (lambda (fresh_512)
        (scalpello-mail-core--as
          (lambda (looked_513)
            (scalpello-mail-core--++
              (scalpello-mail-core--in-sub s_511 "new" fresh_512)
              (scalpello-mail-core--in-sub s_511 "cur" looked_513)))
          (scalpello-mail-core--names-in
            (list 'place s_510 (scalpello-mail-core--++ s_511 (cons "cur" nil)))))))))

(defun scalpello-mail-core--map (a_514 a_515)
  (cond
    ((null a_515) nil)
    ((consp a_515)
      (let* ((s_521 a_514) (s_522 (car a_515)) (s_523 (cdr a_515)))
        (cons (funcall s_521 s_522) (scalpello-mail-core--map s_521 s_523))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-mail-core--each (a_524)
  (cond
    ((null a_524) (list 'ret nil))
    ((consp a_524)
      (let* ((s_527 (car a_524)) (s_528 (cdr a_524)))
        (list
          'bind
          s_527
          (lambda (a_529)
            (scalpello-mail-core--as
              (lambda (more_530) (cons a_529 more_530))
              (scalpello-mail-core--each s_528))))))
    (t (error "bottega: each has no case for these arguments"))))

(defun scalpello-mail-core--same? (a_531 a_532)
  (let* ((s_533 a_531) (s_534 a_532))
    (scalpello-mail-core--not (scalpello-mail-core--distinct? s_533 s_534))))

(defun scalpello-mail-core--Ran.code (a_535)
  (cond
    ((and (consp a_535) (eq (car a_535) 'ran)) (let* ((s_536 (nth 1 a_535))) s_536))
    (t (error "bottega: Ran.code has no case for these arguments"))))

(defun scalpello-mail-core--nat=? (a_538 a_539) (= a_538 a_539))

(defun scalpello-mail-core--Ran.output (a_540)
  (cond
    ((and (consp a_540) (eq (car a_540) 'ran)) (let* ((s_542 (nth 2 a_540))) s_542))
    (t (error "bottega: Ran.output has no case for these arguments"))))

(defun scalpello-mail-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-mail-core--running (a_545 a_546)
  (let* ((s_547 a_545) (s_548 a_546))
    (scalpello-mail-core--read-as
      (lambda (a_549) (scalpello-mail-core--ran-from a_549))
      "the end of a process"
      (list 'ask (list 'run-process s_547 s_548)))))

(defun scalpello-mail-core--asking (a_550 a_551 a_552)
  (let* ((s_555 a_550) (s_556 a_551) (s_557 a_552))
    (list
      'perform
      (list
        'recover
        (scalpello-mail-core--as s_556 s_555)
        (lambda (why_558) (list 'ret (funcall s_557 why_558)))))))

(defun scalpello-mail-core--move-letter (a_559 a_560 a_561 a_562)
  (let* ((s_563 a_559) (s_564 a_560) (s_565 a_561) (s_566 a_562))
    (scalpello-mail-core--as
      (lambda (_x_567)
        (list
          'stored
          s_565
          "cur"
          (scalpello-mail-core--flagged (scalpello-mail-core--Stored.name s_564) s_566)))
      (list 'ask (scalpello-mail-core--moving s_563 s_564 s_565 s_566)))))

(defun scalpello-mail-core--find-letter (a_568 a_569 a_570)
  (let* ((s_571 a_568) (s_572 a_569) (s_573 a_570))
    (scalpello-mail-core--as
      (lambda (ss_574) (scalpello-mail-core--with-id s_573 ss_574))
      (list
        'bind
        (scalpello-mail-core--each
          (scalpello-mail-core--map
            (lambda (a_575) (scalpello-mail-core--stored-in s_571 a_575))
            s_572))
        (lambda (sss_576) (list 'ret (scalpello-mail-core--concat-all sss_576)))))))

(defun scalpello-mail-core--guard (a_577 a_578 a_579 a_580)
  (let* ((s_583 a_577) (s_584 a_578) (s_585 a_579) (s_586 a_580))
    (list
      'bind
      s_583
      (lambda (a_587) (if (funcall s_584 a_587) (funcall s_586 a_587) (list 'fail s_585))))))

(defun scalpello-mail-core--then (a_588 a_589)
  (let* ((s_592 a_588) (s_593 a_589)) (list 'bind s_592 (lambda (_x_594) s_593))))

(defun scalpello-mail-core--concat (a b) (concat a b))

(defun scalpello-mail-core--composed (a_597 a_598 a_599 a_600 a_601)
  (let* ((s_602 a_597) (s_603 a_598) (s_604 a_599) (s_605 a_600) (s_606 a_601))
    (scalpello-mail-core--read-as
      (lambda (a_607) (scalpello-mail-core--text-of a_607))
      "a letter"
      (list 'ask (list 'compose-letter s_602 s_603 s_604 s_605 s_606)))))

(defun scalpello-mail-core--put-letter (a_608 a_609 a_610 a_611)
  (let* ((s_612 a_608) (s_613 a_609) (s_614 a_610) (s_615 a_611))
    (list
      'bind
      (scalpello-mail-core--a-fresh-name)
      (lambda (n_616)
        (scalpello-mail-core--as
          (lambda (_x_617)
            (list
              'stored
              s_613
              "cur"
              (scalpello-mail-core--concat n_616 (scalpello-mail-core--concat ":2," s_614))))
          (scalpello-mail-core--written
            (list
              'place
              s_612
              (scalpello-mail-core--++
                s_613
                (cons
                  "cur"
                  (cons
                    (scalpello-mail-core--concat
                      n_616
                      (scalpello-mail-core--concat ":2," s_614))
                    nil))))
            s_615))))))

(defun scalpello-mail-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-mail-core--Parsed.from (a_621)
  (cond
    ((and (consp a_621) (eq (car a_621) 'parsed)) (let* ((s_622 (nth 1 a_621))) s_622))
    (t (error "bottega: Parsed.from has no case for these arguments"))))

(defun scalpello-mail-core--worded (a_629)
  (let* ((s_630 a_629))
    (list
      'bind
      s_630
      (lambda (d_631) (scalpello-mail-core--worded/match1425 s_630 d_631 d_631)))))

(defun scalpello-mail-core--Parsed.subject (a_632)
  (cond
    ((and (consp a_632) (eq (car a_632) 'parsed)) (let* ((s_635 (nth 3 a_632))) s_635))
    (t (error "bottega: Parsed.subject has no case for these arguments"))))

(defun scalpello-mail-core--Parsed.message-id (a_640)
  (cond
    ((and (consp a_640) (eq (car a_640) 'parsed)) (let* ((s_646 (nth 6 a_640))) s_646))
    (t (error "bottega: Parsed.message-id has no case for these arguments"))))

(defun scalpello-mail-core--place-of (a_648 a_649)
  (let* ((s_650 a_648) (s_651 a_649))
    (list
      'place
      s_650
      (scalpello-mail-core--++
        (scalpello-mail-core--Stored.folder s_651)
        (cons
          (scalpello-mail-core--Stored.sub s_651)
          (cons (scalpello-mail-core--Stored.name s_651) nil))))))

(defun scalpello-mail-core--moving (a_652 a_653 a_654 a_655)
  (let* ((s_656 a_652) (s_657 a_653) (s_658 a_654) (s_659 a_655))
    (list
      'move-file
      s_656
      (scalpello-mail-core--++
        (scalpello-mail-core--Stored.folder s_657)
        (cons
          (scalpello-mail-core--Stored.sub s_657)
          (cons (scalpello-mail-core--Stored.name s_657) nil)))
      (scalpello-mail-core--++
        s_658
        (cons
          "cur"
          (cons
            (scalpello-mail-core--flagged (scalpello-mail-core--Stored.name s_657) s_659)
            nil))))))

(defun scalpello-mail-core--parsed-from (a_660)
  (cond
    ((and (consp a_660) (eq (car a_660) 'cell) (consp (nth 1 a_660)) (eq (car (nth 1 a_660)) 'text) (consp (nth 2 a_660)) (eq (car (nth 2 a_660)) 'cell) (consp (nth 2 (nth 2 a_660))) (eq (car (nth 2 (nth 2 a_660))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_660)))) (eq (car (nth 1 (nth 2 (nth 2 a_660)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_660)))) (eq (car (nth 2 (nth 2 (nth 2 a_660)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_660))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_660))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_660))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_660))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))) 'number) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))))) 'none))
      (let* ((s_661 (nth 1 (nth 1 a_660))) (s_662 (nth 1 (nth 2 a_660))) (s_663 (nth 1 (nth 1 (nth 2 (nth 2 a_660))))) (s_664 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_660)))))) (s_665 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))) (s_666 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660)))))))) (s_667 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_660))))))))))
        (scalpello-mail-core--parsed-with
          s_661
          (scalpello-mail-core--texts-of s_662)
          s_663
          s_664
          s_665
          s_666
          s_667)))
    (t nil)))

(defun scalpello-mail-core--still-to?/match6483 (a_669 _a_670 a_671)
  (cond
    ((null a_671) nil)
    ((consp a_671)
      (let* ((s_674 a_669) (s_676 (car a_671)))
        (scalpello-mail-core-same-texts? (scalpello-mail-core--Parsed.to s_676) s_674)))
    (t (error "bottega: still-to?/match6483 has no case for these arguments"))))

(defun scalpello-mail-core--same-datum? (a_677 a_678)
  (cond
    ((and (consp a_677) (eq (car a_677) 'none) (consp a_678) (eq (car a_678) 'none)) t)
    ((and (consp a_677) (eq (car a_677) 'text) (consp a_678) (eq (car a_678) 'text))
      (let* ((s_679 (nth 1 a_677)) (s_680 (nth 1 a_678)))
        (scalpello-mail-core--same? s_679 s_680)))
    ((and (consp a_677) (eq (car a_677) 'number) (consp a_678) (eq (car a_678) 'number))
      (let* ((s_681 (nth 1 a_677)) (s_682 (nth 1 a_678)))
        (scalpello-mail-core--nat=? s_681 s_682)))
    ((and (consp a_677) (eq (car a_677) 'cell) (consp a_678) (eq (car a_678) 'cell))
      (let* ((s_683 (nth 1 a_677)) (s_684 (nth 2 a_677)) (s_685 (nth 1 a_678)) (s_686 (nth 2 a_678)))
        (if (scalpello-mail-core--same-datum? s_683 s_685)
          (scalpello-mail-core--same-datum? s_684 s_686)
          nil)))
    (t nil)))

(defun scalpello-mail-core--Parsed.to (a_689)
  (cond
    ((and (consp a_689) (eq (car a_689) 'parsed)) (let* ((s_691 (nth 2 a_689))) s_691))
    (t (error "bottega: Parsed.to has no case for these arguments"))))

(defun scalpello-mail-core--known (a_697)
  (cond
    ((and (consp a_697) (eq (car a_697) 'fresh)) (let* ((s_699 (nth 1 a_697))) (list s_699)))
    ((and (consp a_697) (eq (car a_697) 'stale)) (let* ((s_701 (nth 1 a_697))) (list s_701)))
    (t nil)))

(defun scalpello-mail-core--in-the-mail/match6564 (_a_705 a_706)
  (cond
    ((null a_706) nil)
    ((consp a_706)
      (let* ((s_709 (car a_706)))
        (scalpello-mail-core--++
          (scalpello-mail-core-Mailbox.inbox s_709)
          (scalpello-mail-core-Mailbox.drafts s_709))))
    (t (error "bottega: in-the-mail/match6564 has no case for these arguments"))))

(defun scalpello-mail-core--with-letter/match6796 (a_710 _a_711 a_712 a_713)
  (cond
    ((null a_713) (let* ((s_714 a_710)) (list 'step s_714 nil)))
    ((consp a_713) (let* ((s_719 a_712) (s_720 (car a_713))) (funcall s_719 s_720)))
    (t (error "bottega: with-letter/match6796 has no case for these arguments"))))

(defun scalpello-mail-core--toggle (a_721 a_722)
  (cond
    ((null a_722) (let* ((s_723 a_721)) (list s_723)))
    ((consp a_722)
      (let* ((s_724 a_721) (s_725 (car a_722)))
        (if (scalpello-mail-core--same? s_725 s_724) nil (list s_724))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-mail-core--Stored.folder (a_726)
  (cond
    ((and (consp a_726) (eq (car a_726) 'stored)) (let* ((s_727 (nth 1 a_726))) s_727))
    (t (error "bottega: Stored.folder has no case for these arguments"))))

(defun scalpello-mail-core--to-send/match6914 (a_730 a_731 a_732 a_733)
  (cond
    ((null a_733)
      (let* ((s_735 a_731)) (scalpello-mail-core-saying s_735 "the draft has no recipient")))
    (t
      (let* ((s_737 a_730) (s_738 a_731) (s_739 a_732))
        (scalpello-mail-core-doing s_738 (scalpello-mail-core-sending s_737 s_739))))))

(defun scalpello-mail-core--now (a_741 _a_742) (let* ((s_744 a_741)) (list 'fresh s_744)))

(defun scalpello-mail-core--lost (a_746 a_747)
  (cond
    ((and (consp a_747) (eq (car a_747) 'fresh))
      (let* ((s_749 a_746) (s_750 (nth 1 a_747))) (list 'stale s_750 s_749)))
    ((and (consp a_747) (eq (car a_747) 'stale))
      (let* ((s_752 a_746) (s_753 (nth 1 a_747))) (list 'stale s_753 s_752)))
    (t (let* ((s_756 a_746)) (list 'unread s_756)))))

(defun scalpello-mail-core--amend (a_758 a_759)
  (cond
    ((and (consp a_759) (eq (car a_759) 'fresh))
      (let* ((s_761 a_758) (s_762 (nth 1 a_759))) (list 'fresh (funcall s_761 s_762))))
    ((and (consp a_759) (eq (car a_759) 'stale))
      (let* ((s_764 a_758) (s_765 (nth 1 a_759)) (s_766 (nth 2 a_759)))
        (list 'stale (funcall s_764 s_765) s_766)))
    (t (let* ((s_769 a_759)) s_769))))

(defun scalpello-mail-core--edited (a_770)
  (let* ((s_771 a_770)) (list 'ask (list 'edit-file s_771))))

(defun scalpello-mail-core--toned (a_772 a_773)
  (let* ((s_774 a_772) (s_775 a_773)) (list 'span s_774 s_775)))

(defun scalpello-mail-core--show (n) (number-to-string n))

(defun scalpello-mail-core--plain (a_777)
  (let* ((s_778 a_777)) (list 'span (list 'neutral) s_778)))

(defun scalpello-mail-core--Parsed.body (a_779)
  (cond
    ((and (consp a_779) (eq (car a_779) 'parsed)) (let* ((s_786 (nth 7 a_779))) s_786))
    (t (error "bottega: Parsed.body has no case for these arguments"))))

(defun scalpello-mail-core--Parsed.date (a_787)
  (cond
    ((and (consp a_787) (eq (car a_787) 'parsed)) (let* ((s_791 (nth 4 a_787))) s_791))
    (t (error "bottega: Parsed.date has no case for these arguments"))))

(defun scalpello-mail-core--length (a_795)
  (cond
    ((null a_795) 0)
    ((consp a_795)
      (let* ((s_799 (cdr a_795)))
        (scalpello-mail-core--+ 1 (scalpello-mail-core--length s_799))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-mail-core--blocks/match7486 (a_800 a_801)
  (cond
    ((and (consp a_801) (eq (car a_801) 'waiting))
      (cons (list 'heading (scalpello-mail-core--toned (list 'muted) "Mail: reading...")) nil))
    ((and (consp a_801) (eq (car a_801) 'unread))
      (let* ((s_804 (nth 1 a_801)))
        (cons
          (list
            'heading
            (scalpello-mail-core--toned
              (list 'bad)
              (scalpello-mail-core--concat "The mail cannot be read: " s_804)))
          nil)))
    ((and (consp a_801) (eq (car a_801) 'fresh))
      (let* ((s_805 a_800) (s_806 (nth 1 a_801)))
        (scalpello-mail-core-mail-blocks
          s_806
          (scalpello-mail-core-Model.warning s_805)
          (scalpello-mail-core-Model.opened s_805))))
    ((and (consp a_801) (eq (car a_801) 'stale))
      (let* ((s_807 a_800) (s_808 (nth 1 a_801)) (s_809 (nth 2 a_801)))
        (scalpello-mail-core-mail-blocks
          s_808
          (list s_809)
          (scalpello-mail-core-Model.opened s_807))))
    (t (error "bottega: blocks/match7486 has no case for these arguments"))))

(defun scalpello-mail-core--lay-out (a_810)
  (let* ((s_812 a_810))
    (list
      'page
      (scalpello-mail-core--lay-blocks (scalpello-mail-core--Layout.blocks s_812))
      (scalpello-mail-core--Layout.anywhere s_812))))

(defun scalpello-mail-core--++ (a_813 a_814)
  (cond
    ((null a_813) (let* ((s_816 a_814)) s_816))
    ((consp a_813)
      (let* ((s_818 (car a_813)) (s_819 (cdr a_813)) (s_820 a_814))
        (cons s_818 (scalpello-mail-core--++ s_819 s_820))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-mail-core--on-revert (a_821)
  (let* ((s_822 a_821)) (list 'listen s_822 "emacs/revert" nil)))

(defun scalpello-mail-core--items-datum (a_823)
  (cond
    ((null a_823) (list 'none))
    ((consp a_823)
      (let* ((s_824 (car a_823)) (s_825 (cdr a_823)))
        (list 'cell s_824 (scalpello-mail-core--items-datum s_825))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-mail-core--Place.steps (a_826)
  (cond
    ((and (consp a_826) (eq (car a_826) 'place)) (let* ((s_828 (nth 2 a_826))) s_828))
    (t (error "bottega: Place.steps has no case for these arguments"))))

(defun scalpello-mail-core--Stored.name (a_829)
  (cond
    ((and (consp a_829) (eq (car a_829) 'stored)) (let* ((s_832 (nth 3 a_829))) s_832))
    (t (error "bottega: Stored.name has no case for these arguments"))))

(defun scalpello-mail-core--id-of (a_833)
  (let* ((s_834 a_833))
    (scalpello-mail-core--id-of/match2364 s_834 (scalpello-mail-core--split s_834 ":2,"))))

(defun scalpello-mail-core--Stored.sub (a_835)
  (cond
    ((and (consp a_835) (eq (car a_835) 'stored)) (let* ((s_837 (nth 2 a_835))) s_837))
    (t (error "bottega: Stored.sub has no case for these arguments"))))

(defun scalpello-mail-core--flags-of (a_839)
  (let* ((s_840 a_839))
    (scalpello-mail-core--flags-of/match2376 s_840 (scalpello-mail-core--split s_840 ":2,"))))

(defun scalpello-mail-core--contains? (s x) (and (string-search x s) t))

(defun scalpello-mail-core--text-in (a_843)
  (let* ((s_844 a_843))
    (scalpello-mail-core--read-as
      (lambda (a_845) (scalpello-mail-core--text-of a_845))
      "a text"
      (list 'ask (list 'read-file s_844)))))

(defun scalpello-mail-core--letter-in (a_846)
  (let* ((s_847 a_846))
    (scalpello-mail-core--read-as
      (lambda (a_848) (scalpello-mail-core--parsed-from a_848))
      "a letter"
      (list 'ask (list 'parse-letter s_847)))))

(defun scalpello-mail-core--names-in (a_849)
  (let* ((s_850 a_849))
    (scalpello-mail-core--read-as
      (lambda (a_851) (scalpello-mail-core--texts-of a_851))
      "a list of names"
      (list 'ask (list 'list-files s_850)))))

(defun scalpello-mail-core--in-sub (a_852 a_853 a_854)
  (cond
    ((null a_854) nil)
    ((consp a_854)
      (let* ((s_857 a_852) (s_858 a_853) (s_859 (car a_854)) (s_860 (cdr a_854)))
        (cons (list 'stored s_857 s_858 s_859) (scalpello-mail-core--in-sub s_857 s_858 s_860))))
    (t (error "bottega: in-sub has no case for these arguments"))))

(defun scalpello-mail-core--distinct? (a b) (not (string= a b)))

(defun scalpello-mail-core--not (a_863)
  (cond (a_863 nil) ((not a_863) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-mail-core--ran-from (a_864)
  (cond
    ((and (consp a_864) (eq (car a_864) 'cell) (consp (nth 1 a_864)) (eq (car (nth 1 a_864)) 'number) (consp (nth 2 a_864)) (eq (car (nth 2 a_864)) 'cell) (consp (nth 1 (nth 2 a_864))) (eq (car (nth 1 (nth 2 a_864))) 'text) (consp (nth 2 (nth 2 a_864))) (eq (car (nth 2 (nth 2 a_864))) 'none))
      (let* ((s_865 (nth 1 (nth 1 a_864))) (s_866 (nth 1 (nth 1 (nth 2 a_864)))))
        (list (list 'ran s_865 s_866))))
    (t nil)))

(defun scalpello-mail-core--read-as (a_868 a_869 a_870)
  (let* ((s_872 a_868) (s_873 a_869) (s_874 a_870))
    (list
      'bind
      s_874
      (lambda (d_875)
        (scalpello-mail-core--read-as/match1470 s_872 s_873 s_874 d_875 (funcall s_872 d_875))))))

(defun scalpello-mail-core--flagged (a_876 a_877)
  (let* ((s_878 a_876) (s_879 a_877))
    (scalpello-mail-core--concat
      (scalpello-mail-core--id-of s_878)
      (scalpello-mail-core--concat
        ":2,"
        (scalpello-mail-core--keep-flags
          (scalpello-mail-core--flags-of s_878)
          s_879
          (scalpello-mail-core--flag-order))))))

(defun scalpello-mail-core--with-id (a_880 a_881)
  (cond
    ((null a_881) nil)
    ((consp a_881)
      (let* ((s_883 a_880) (s_884 (car a_881)) (s_885 (cdr a_881)))
        (if (scalpello-mail-core--same? s_883 (scalpello-mail-core--stored-id s_884))
          (list s_884)
          (scalpello-mail-core--with-id s_883 s_885))))
    (t (error "bottega: with-id has no case for these arguments"))))

(defun scalpello-mail-core--concat-all (a_886)
  (cond
    ((null a_886) nil)
    ((consp a_886)
      (let* ((s_887 (car a_886)) (s_888 (cdr a_886)))
        (scalpello-mail-core--++ s_887 (scalpello-mail-core--concat-all s_888))))
    (t (error "bottega: concat-all has no case for these arguments"))))

(defun scalpello-mail-core--text-of (a_889)
  (cond
    ((and (consp a_889) (eq (car a_889) 'text)) (let* ((s_890 (nth 1 a_889))) (list s_890)))
    (t nil)))

(defun scalpello-mail-core--a-fresh-name ()
  (scalpello-mail-core--read-as
    (lambda (a_892) (scalpello-mail-core--text-of a_892))
    "a name"
    (list 'ask (list 'fresh-name))))

(defun scalpello-mail-core--written (a_893 a_894)
  (let* ((s_895 a_893) (s_896 a_894)) (list 'ask (list 'write-file s_895 s_896))))

(defun scalpello-mail-core--worded/match1425 (_a_897 _a_898 a_899)
  (cond
    ((and (consp a_899) (eq (car a_899) 'text))
      (let* ((s_902 (nth 1 a_899))) (list 'ret s_902)))
    (t (list 'fail "an answer in words was expected"))))

(defun scalpello-mail-core--texts-of (a_906)
  (cond
    ((and (consp a_906) (eq (car a_906) 'none)) (list nil))
    ((and (consp a_906) (eq (car a_906) 'cell) (consp (nth 1 a_906)) (eq (car (nth 1 a_906)) 'text))
      (let* ((s_907 (nth 1 (nth 1 a_906))) (s_908 (nth 2 a_906)))
        (scalpello-mail-core--texts-of/match1168
          s_907
          s_908
          (list 'cell (list 'text s_907) s_908)
          (scalpello-mail-core--texts-of s_908))))
    (t nil)))

(defun scalpello-mail-core--parsed-with (a_910 a_911 a_912 a_913 a_914 a_915 a_916)
  (cond
    ((null a_911) nil)
    ((consp a_911)
      (let* ((s_923 a_910) (s_924 (car a_911)) (s_925 a_912) (s_926 a_913) (s_927 a_914) (s_928 a_915) (s_929 a_916))
        (list (list 'parsed s_923 s_924 s_925 s_926 s_927 s_928 s_929))))
    (t (error "bottega: parsed-with has no case for these arguments"))))

(defun scalpello-mail-core--+ (a_930 a_931) (+ a_930 a_931))

(defun scalpello-mail-core--Layout.blocks (a_932)
  (cond
    ((and (consp a_932) (eq (car a_932) 'layout)) (let* ((s_934 (nth 1 a_932))) s_934))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-mail-core--lay-blocks (a_936)
  (cond
    ((null a_936) nil)
    ((consp a_936)
      (let* ((s_939 (car a_936)) (s_940 (cdr a_936)))
        (scalpello-mail-core--++
          (scalpello-mail-core--lay-block s_939)
          (scalpello-mail-core--lay-blocks s_940))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-mail-core--Layout.anywhere (a_941)
  (cond
    ((and (consp a_941) (eq (car a_941) 'layout)) (let* ((s_944 (nth 2 a_941))) s_944))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-mail-core--id-of/match2364 (a_945 a_946)
  (cond
    ((null a_946) (let* ((s_947 a_945)) s_947))
    ((consp a_946) (let* ((s_949 (car a_946))) s_949))
    (t (error "bottega: id-of/match2364 has no case for these arguments"))))

(defun scalpello-mail-core--flags-of/match2376 (_a_951 a_952)
  (cond
    ((and (consp a_952) (consp (cdr a_952))) (let* ((s_955 (car (cdr a_952)))) s_955))
    (t "")))

(defun scalpello-mail-core--read-as/match1470 (_a_959 a_960 _a_961 _a_962 a_963)
  (cond
    ((null a_963)
      (let* ((s_966 a_960))
        (list 'fail (scalpello-mail-core--concat "the answer is not " s_966))))
    ((consp a_963) (let* ((s_974 (car a_963))) (list 'ret s_974)))
    (t (error "bottega: read-as/match1470 has no case for these arguments"))))

(defun scalpello-mail-core--flag-order ()
  (cons "D" (cons "F" (cons "P" (cons "R" (cons "S" (cons "T" nil)))))))

(defun scalpello-mail-core--keep-flags (a_975 a_976 a_977)
  (cond
    ((null a_977) "")
    ((consp a_977)
      (let* ((s_980 a_975) (s_981 a_976) (s_982 (car a_977)) (s_983 (cdr a_977)))
        (scalpello-mail-core--concat
          (if (if (scalpello-mail-core--contains? s_980 s_982) t (scalpello-mail-core--same? s_982 s_981))
            s_982
            "")
          (scalpello-mail-core--keep-flags s_980 s_981 s_983))))
    (t (error "bottega: keep-flags has no case for these arguments"))))

(defun scalpello-mail-core--texts-of/match1168 (a_984 _a_985 _a_986 a_987)
  (cond
    ((null a_987) nil)
    ((consp a_987) (let* ((s_991 a_984) (s_994 (car a_987))) (list (cons s_991 s_994))))
    (t (error "bottega: texts-of/match1168 has no case for these arguments"))))

(defun scalpello-mail-core--lay-block (a_995)
  (cond
    ((and (consp a_995) (eq (car a_995) 'heading))
      (let* ((s_997 (nth 1 a_995)))
        (cons (list 'laid (list 'heading-line) nil (cons s_997 nil) nil) nil)))
    ((and (consp a_995) (eq (car a_995) 'note))
      (let* ((s_999 (nth 1 a_995)))
        (cons (list 'laid (list 'note-line) nil (cons s_999 nil) nil) nil)))
    ((and (consp a_995) (eq (car a_995) 'table))
      (let* ((s_1001 (nth 1 a_995)) (s_1002 (nth 2 a_995)) (s_1003 (nth 3 a_995)))
        (scalpello-mail-core--++
          (scalpello-mail-core--header-if
            (scalpello-mail-core--none-left? s_1001)
            (scalpello-mail-core--fill
              (scalpello-mail-core--widen
                (scalpello-mail-core--widths (scalpello-mail-core--items-of s_1002))
                (scalpello-mail-core--lengths s_1001))
              s_1001))
          (scalpello-mail-core--lay-entries
            (scalpello-mail-core--widen
              (scalpello-mail-core--widths (scalpello-mail-core--items-of s_1002))
              (scalpello-mail-core--lengths s_1001))
            s_1003
            s_1002))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-mail-core--none-left? (a_1004)
  (cond
    ((null a_1004) t)
    ((consp a_1004) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-mail-core--items-of (a_1007)
  (cond
    ((null a_1007) nil)
    ((consp a_1007)
      (let* ((s_1010 (car a_1007)) (s_1011 (cdr a_1007)))
        (cons (scalpello-mail-core--Entry.item s_1010) (scalpello-mail-core--items-of s_1011))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-mail-core--widths (a_1012)
  (cond
    ((null a_1012) nil)
    ((consp a_1012)
      (let* ((s_1015 (car a_1012)) (s_1016 (cdr a_1012)))
        (scalpello-mail-core--widen
          (scalpello-mail-core--widths s_1016)
          (scalpello-mail-core--lengths (scalpello-mail-core--Item.cells s_1015)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-mail-core--lengths (a_1017)
  (cond
    ((null a_1017) nil)
    ((consp a_1017)
      (let* ((s_1018 (car a_1017)) (s_1019 (cdr a_1017)))
        (cons
          (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_1018))
          (scalpello-mail-core--lengths s_1019))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-mail-core--widen (a_1020 a_1021)
  (cond
    ((null a_1020) (let* ((s_1022 a_1021)) s_1022))
    ((and (consp a_1020) (null a_1021))
      (let* ((s_1023 (car a_1020)) (s_1024 (cdr a_1020))) (cons s_1023 s_1024)))
    ((and (consp a_1020) (consp a_1021))
      (let* ((s_1025 (car a_1020)) (s_1026 (cdr a_1020)) (s_1027 (car a_1021)) (s_1028 (cdr a_1021)))
        (cons
          (scalpello-mail-core--larger s_1025 s_1027)
          (scalpello-mail-core--widen s_1026 s_1028))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-mail-core--fill (a_1029 a_1030)
  (cond
    ((null a_1030) nil)
    ((consp a_1030)
      (let* ((s_1032 a_1029) (s_1033 (car a_1030)) (s_1034 (cdr a_1030)))
        (cons
          (scalpello-mail-core--filled
            (scalpello-mail-core--none-left? s_1034)
            (scalpello-mail-core--first-width s_1032)
            s_1033)
          (scalpello-mail-core--fill (scalpello-mail-core--other-widths s_1032) s_1034))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-mail-core--header-if (a_1035 a_1036)
  (cond
    (a_1035 nil)
    ((not a_1035)
      (let* ((s_1040 a_1036)) (cons (list 'laid (list 'header-line) nil s_1040 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-mail-core--lay-entries (a_1041 a_1042 a_1043)
  (cond
    ((null a_1043) nil)
    ((consp a_1043)
      (let* ((s_1048 a_1041) (s_1049 a_1042) (s_1050 (car a_1043)) (s_1051 (cdr a_1043)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_1050)))
            (scalpello-mail-core--fill
              s_1048
              (scalpello-mail-core--Item.cells (scalpello-mail-core--Entry.item s_1050)))
            (scalpello-mail-core--Item.actions (scalpello-mail-core--Entry.item s_1050)))
          (scalpello-mail-core--++
            (scalpello-mail-core--details-if
              (scalpello-mail-core--open?
                (scalpello-mail-core--Item.id (scalpello-mail-core--Entry.item s_1050))
                s_1049)
              (scalpello-mail-core--Entry.details s_1050))
            (scalpello-mail-core--lay-entries s_1048 s_1049 s_1051)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-mail-core--Entry.item (a_1052)
  (cond
    ((and (consp a_1052) (eq (car a_1052) 'entry)) (let* ((s_1054 (nth 1 a_1052))) s_1054))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-mail-core--Item.cells (a_1056)
  (cond
    ((and (consp a_1056) (eq (car a_1056) 'item)) (let* ((s_1059 (nth 2 a_1056))) s_1059))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-mail-core--Span.text (a_1061)
  (cond
    ((and (consp a_1061) (eq (car a_1061) 'span)) (let* ((s_1063 (nth 2 a_1061))) s_1063))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-mail-core--string-length (s) (length s))

(defun scalpello-mail-core--larger (a_1065 a_1066)
  (let* ((s_1067 a_1065) (s_1068 a_1066))
    (if (scalpello-mail-core--≤? s_1067 s_1068) s_1068 s_1067)))

(defun scalpello-mail-core--first-width (a_1069)
  (cond
    ((null a_1069) 0)
    ((consp a_1069) (let* ((s_1070 (car a_1069))) s_1070))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-mail-core--filled (a_1072 a_1073 a_1074)
  (cond
    (a_1072 (let* ((s_1076 a_1074)) s_1076))
    ((not a_1072)
      (let* ((s_1077 a_1073) (s_1078 a_1074))
        (list
          'span
          (scalpello-mail-core--Span.tone s_1078)
          (scalpello-mail-core--concat
            (scalpello-mail-core--Span.text s_1078)
            (scalpello-mail-core--spaces
              (scalpello-mail-core--+
                (scalpello-mail-core--gap)
                (scalpello-mail-core--∸
                  s_1077
                  (scalpello-mail-core--string-length (scalpello-mail-core--Span.text s_1078)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-mail-core--other-widths (a_1079)
  (cond
    ((null a_1079) nil)
    ((consp a_1079) (let* ((s_1081 (cdr a_1079))) s_1081))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-mail-core--Item.id (a_1082)
  (cond
    ((and (consp a_1082) (eq (car a_1082) 'item)) (let* ((s_1084 (nth 1 a_1082))) s_1084))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-mail-core--Item.actions (a_1087)
  (cond
    ((and (consp a_1087) (eq (car a_1087) 'item)) (let* ((s_1091 (nth 3 a_1087))) s_1091))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-mail-core--open? (a_1092 a_1093)
  (cond
    ((null a_1093) nil)
    ((consp a_1093)
      (let* ((s_1095 a_1092) (s_1096 (car a_1093))) (scalpello-mail-core--same? s_1096 s_1095)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-mail-core--Entry.details (a_1097)
  (cond
    ((and (consp a_1097) (eq (car a_1097) 'entry)) (let* ((s_1100 (nth 2 a_1097))) s_1100))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-mail-core--details-if (a_1101 a_1102)
  (cond
    (a_1101
      (let* ((s_1104 a_1102))
        (scalpello-mail-core--lay-details (scalpello-mail-core--widths s_1104) s_1104)))
    ((not a_1101) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-mail-core--≤? (a_1107 a_1108) (<= a_1107 a_1108))

(defun scalpello-mail-core--Span.tone (a_1109)
  (cond
    ((and (consp a_1109) (eq (car a_1109) 'span)) (let* ((s_1110 (nth 1 a_1109))) s_1110))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-mail-core--gap () 2)

(defun scalpello-mail-core--∸ (a_1112 a_1113) (max 0 (- a_1112 a_1113)))

(defun scalpello-mail-core--spaces (a_1114)
  (cond
    ((eql a_1114 0) "")
    ((> a_1114 0)
      (let* ((s_1115 (1- a_1114)))
        (scalpello-mail-core--concat " " (scalpello-mail-core--spaces s_1115))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-mail-core--lay-details (a_1116 a_1117)
  (cond
    ((null a_1117) nil)
    ((consp a_1117)
      (let* ((s_1121 a_1116) (s_1122 (car a_1117)) (s_1123 (cdr a_1117)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-mail-core--Item.id s_1122))
            (cons
              (scalpello-mail-core--indent)
              (scalpello-mail-core--fill s_1121 (scalpello-mail-core--Item.cells s_1122)))
            (scalpello-mail-core--Item.actions s_1122))
          (scalpello-mail-core--lay-details s_1121 s_1123))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-mail-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-mail-core)
;;; scalpello-mail-core.el ends here
