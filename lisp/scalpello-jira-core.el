;;; scalpello-jira-core.el --- compiled by bottega from jira.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit jira.rkt and compile it again with
;;   racket -l bottega/elisp -- jira.rkt scalpello-jira-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   at-start-up : (≡ (session jira fake-jira nil) "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README")
;;   one-opened : (≡ (session jira fake-jira (:: (open "AV-2") nil)) "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\n      The sphere sticks out of the block.\nAV-3  done          Write the README")
;;   one-moved : (≡ (session jira fake-jira (:: (move "AV-1") nil)) "My issues\nAV-1  in progress   The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» AV-1: now «in progress»")
;;   no-skipping : (≡ (session jira stubborn-jira (:: (move "AV-1") nil)) "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» from «to do» one cannot go to «done»")
;;   done-stays-done : (≡ (session jira fake-jira (:: (move "AV-3") nil)) "My issues\nAV-1  to do         The site does not build\nAV-2  in progress   The logo is crooked\nAV-3  done          Write the README\n» AV-3 is «done»: it does not move any more")
;;   Transition.admitted : (Π ((%r Transition)) (So (legal? (Transition.from %r) (Transition.to %r))))

;;; Code:

(defun scalpello-jira-core-legal? (a_1 a_2)
  (cond
    ((and (consp a_1) (eq (car a_1) 'to-do) (consp a_2) (eq (car a_2) 'in-progress)) t)
    ((and (consp a_1) (eq (car a_1) 'in-progress) (consp a_2) (eq (car a_2) 'in-review)) t)
    ((and (consp a_1) (eq (car a_1) 'in-progress) (consp a_2) (eq (car a_2) 'to-do)) t)
    ((and (consp a_1) (eq (car a_1) 'in-review) (consp a_2) (eq (car a_2) 'done)) t)
    ((and (consp a_1) (eq (car a_1) 'in-review) (consp a_2) (eq (car a_2) 'in-progress)) t)
    (t nil)))

(defun scalpello-jira-core-transition? (a_5 a_6)
  (let* ((s_7 a_5) (s_8 a_6))
    (scalpello-jira-core--decide
      (scalpello-jira-core-legal? s_7 s_8)
      (lambda (yes_9) (list (list 'transition s_7 s_8 yes_9)))
      (lambda (_x_10) nil))))

(defun scalpello-jira-core-all-statuses ()
  (cons
    (list 'to-do)
    (cons (list 'in-progress) (cons (list 'in-review) (cons (list 'done) nil)))))

(defun scalpello-jira-core-next-statuses (a_11)
  (let* ((s_12 a_11))
    (scalpello-jira-core--filter
      (lambda (a_13) (scalpello-jira-core-legal? s_12 a_13))
      (scalpello-jira-core-all-statuses))))

(defun scalpello-jira-core-name-of (a_14)
  (cond
    ((and (consp a_14) (eq (car a_14) 'to-do)) "to do")
    ((and (consp a_14) (eq (car a_14) 'in-progress)) "in progress")
    ((and (consp a_14) (eq (car a_14) 'in-review)) "in review")
    ((and (consp a_14) (eq (car a_14) 'done)) "done")
    (t (error "bottega: name-of has no case for these arguments"))))

(defun scalpello-jira-core-find-status (a_15 a_16)
  (cond
    ((null a_16) nil)
    ((consp a_16)
      (let* ((s_18 a_15) (s_19 (car a_16)) (s_20 (cdr a_16)))
        (if (scalpello-jira-core--same? s_18 (scalpello-jira-core-name-of s_19))
          (list s_19)
          (scalpello-jira-core-find-status s_18 s_20))))
    (t (error "bottega: find-status has no case for these arguments"))))

(defun scalpello-jira-core-status-from (a_21)
  (let* ((s_22 a_21)) (scalpello-jira-core-find-status s_22 (scalpello-jira-core-all-statuses))))

(defun scalpello-jira-core-issue-with (a_23 a_24 a_25 a_26)
  (cond
    ((null a_26) nil)
    ((consp a_26)
      (let* ((s_30 a_23) (s_31 a_24) (s_32 a_25) (s_33 (car a_26)))
        (list (list 'issue s_30 s_31 s_33 s_32))))
    (t (error "bottega: issue-with has no case for these arguments"))))

(defun scalpello-jira-core-issue-from (a_34)
  (cond
    ((and (consp a_34) (eq (car a_34) 'cell) (consp (nth 1 a_34)) (eq (car (nth 1 a_34)) 'text) (consp (nth 2 a_34)) (eq (car (nth 2 a_34)) 'cell) (consp (nth 1 (nth 2 a_34))) (eq (car (nth 1 (nth 2 a_34))) 'text) (consp (nth 2 (nth 2 a_34))) (eq (car (nth 2 (nth 2 a_34))) 'cell) (consp (nth 1 (nth 2 (nth 2 a_34)))) (eq (car (nth 1 (nth 2 (nth 2 a_34)))) 'text) (consp (nth 2 (nth 2 (nth 2 a_34)))) (eq (car (nth 2 (nth 2 (nth 2 a_34)))) 'cell) (consp (nth 1 (nth 2 (nth 2 (nth 2 a_34))))) (eq (car (nth 1 (nth 2 (nth 2 (nth 2 a_34))))) 'text) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_34))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_34))))) 'none))
      (let* ((s_35 (nth 1 (nth 1 a_34))) (s_36 (nth 1 (nth 1 (nth 2 a_34)))) (s_37 (nth 1 (nth 1 (nth 2 (nth 2 a_34))))) (s_38 (nth 1 (nth 1 (nth 2 (nth 2 (nth 2 a_34)))))))
        (scalpello-jira-core-issue-with s_35 s_36 s_38 (scalpello-jira-core-status-from s_37))))
    (t nil)))

(defun scalpello-jira-core-find (a_40 a_41)
  (cond
    ((null a_41) nil)
    ((consp a_41)
      (let* ((s_43 a_40) (s_44 (car a_41)) (s_45 (cdr a_41)))
        (if (scalpello-jira-core--same? s_43 (scalpello-jira-core-Issue.id s_44))
          (list s_44)
          (scalpello-jira-core-find s_43 s_45))))
    (t (error "bottega: find has no case for these arguments"))))

(defun scalpello-jira-core-from-list (a_46)
  (let* ((s_47 a_46))
    (scalpello-jira-core--from-list/match3516
      s_47
      (scalpello-jira-core--all-of (lambda (a_48) (scalpello-jira-core-issue-from a_48)) s_47))))

(defun scalpello-jira-core-from-choice (a_49)
  (cond
    ((and (consp a_49) (eq (car a_49) 'text)) (let* ((s_50 (nth 1 a_49))) (list 'chosen s_50)))
    (t (list 'not-understood "the choice"))))

(defun scalpello-jira-core-from-moved (a_52)
  (cond
    ((and (consp a_52) (eq (car a_52) 'cell) (consp (nth 1 a_52)) (eq (car (nth 1 a_52)) 'text) (consp (nth 2 a_52)) (eq (car (nth 2 a_52)) 'cell) (consp (nth 1 (nth 2 a_52))) (eq (car (nth 1 (nth 2 a_52))) 'text) (consp (nth 2 (nth 2 a_52))) (eq (car (nth 2 (nth 2 a_52))) 'none))
      (let* ((s_53 (nth 1 (nth 1 a_52))) (s_54 (nth 1 (nth 1 (nth 2 a_52)))))
        (list 'moved s_53 s_54)))
    (t (list 'not-understood "the confirmation of the move"))))

(defun scalpello-jira-core-from-world (a_56 a_57)
  (let* ((s_58 a_56) (s_59 a_57))
    (if (scalpello-jira-core--same? s_58 "list")
      (scalpello-jira-core-from-list s_59)
      (if (scalpello-jira-core--same? s_58 "choice")
        (scalpello-jira-core-from-choice s_59)
        (if (scalpello-jira-core--same? s_58 "moved")
          (scalpello-jira-core-from-moved s_59)
          (list 'not-understood s_58))))))

(defun scalpello-jira-core-resting (a_60) (let* ((s_61 a_60)) (list 'step s_61 nil)))

(defun scalpello-jira-core-saying (a_62 a_63)
  (let* ((s_64 a_62) (s_65 a_63)) (list 'step s_64 (cons (list 'say s_65) nil))))

(defun scalpello-jira-core-quoted (a_66)
  (let* ((s_67 a_66))
    (scalpello-jira-core--concat
      "«"
      (scalpello-jira-core--concat (scalpello-jira-core-name-of s_67) "»"))))

(defun scalpello-jira-core-ask-where (a_68 a_69 a_70)
  (cond
    ((null a_70)
      (let* ((s_71 a_68) (s_72 a_69))
        (scalpello-jira-core-saying
          s_71
          (scalpello-jira-core--concat
            (scalpello-jira-core-Issue.id s_72)
            (scalpello-jira-core--concat
              " is "
              (scalpello-jira-core--concat
                (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_72))
                ": it does not move any more"))))))
    ((consp a_70)
      (let* ((s_73 a_68) (s_74 a_69) (s_75 (car a_70)) (s_76 (cdr a_70)))
        (list
          'step
          (list
            'model
            (scalpello-jira-core-Model.items s_73)
            (scalpello-jira-core-Model.opened s_73)
            (list (scalpello-jira-core-Issue.id s_74)))
          (cons
            (list
              'ask
              "choice"
              (scalpello-jira-core--concat
                "Move "
                (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_74) " to"))
              (scalpello-jira-core--map
                (lambda (a_77) (scalpello-jira-core-name-of a_77))
                (cons s_75 s_76)))
            nil))))
    (t (error "bottega: ask-where has no case for these arguments"))))

(defun scalpello-jira-core-ask-to-move (a_78 a_79)
  (let* ((s_80 a_78) (s_81 a_79))
    (list
      'call
      "moved"
      "jira/move"
      (cons
        (scalpello-jira-core-Issue.id s_80)
        (cons (scalpello-jira-core-name-of (scalpello-jira-core-Transition.to s_81)) nil)))))

(defun scalpello-jira-core-if-admitted (a_82 a_83 a_84 a_85)
  (cond
    ((null a_85)
      (let* ((s_86 a_82) (s_87 a_83) (s_88 a_84))
        (scalpello-jira-core-saying
          s_86
          (scalpello-jira-core--concat
            "from "
            (scalpello-jira-core--concat
              (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_87))
              (scalpello-jira-core--concat
                " one cannot go to "
                (scalpello-jira-core-quoted s_88)))))))
    ((consp a_85)
      (let* ((s_89 a_82) (s_90 a_83) (s_92 (car a_85)))
        (list 'step s_89 (cons (scalpello-jira-core-ask-to-move s_90 s_92) nil))))
    (t (error "bottega: if-admitted has no case for these arguments"))))

(defun scalpello-jira-core-towards (a_93 a_94 a_95 a_96)
  (cond
    ((null a_96)
      (let* ((s_97 a_93) (s_99 a_95))
        (scalpello-jira-core-saying
          s_97
          (scalpello-jira-core--concat
            "«"
            (scalpello-jira-core--concat s_99 "» is not a status")))))
    ((consp a_96)
      (let* ((s_100 a_93) (s_101 a_94) (s_103 (car a_96)))
        (scalpello-jira-core-if-admitted
          s_100
          s_101
          s_103
          (scalpello-jira-core-transition? (scalpello-jira-core-Issue.status s_101) s_103))))
    (t (error "bottega: towards has no case for these arguments"))))

(defun scalpello-jira-core-with-the-issue (a_104 a_105 a_106)
  (cond
    ((null a_106) (let* ((s_107 a_104)) (scalpello-jira-core-resting s_107)))
    ((consp a_106)
      (let* ((s_109 a_104) (s_110 a_105) (s_111 (car a_106)))
        (scalpello-jira-core-towards s_109 s_111 s_110 (scalpello-jira-core-status-from s_110))))
    (t (error "bottega: with-the-issue has no case for these arguments"))))

(defun scalpello-jira-core-with-the-choice (a_112 a_113 a_114)
  (cond
    ((null a_114) (let* ((s_115 a_112)) (scalpello-jira-core-resting s_115)))
    ((consp a_114)
      (let* ((s_117 a_112) (s_118 a_113) (s_119 (car a_114)))
        (scalpello-jira-core-with-the-issue
          (list
            'model
            (scalpello-jira-core-Model.items s_117)
            (scalpello-jira-core-Model.opened s_117)
            nil)
          s_118
          (scalpello-jira-core-find s_119 (scalpello-jira-core-Model.items s_117)))))
    (t (error "bottega: with-the-choice has no case for these arguments"))))

(defun scalpello-jira-core-to-move (a_120 a_121)
  (cond
    ((null a_121) (let* ((s_122 a_120)) (scalpello-jira-core-resting s_122)))
    ((consp a_121)
      (let* ((s_123 a_120) (s_124 (car a_121)))
        (scalpello-jira-core-ask-where
          s_123
          s_124
          (scalpello-jira-core-next-statuses (scalpello-jira-core-Issue.status s_124)))))
    (t (error "bottega: to-move has no case for these arguments"))))

(defun scalpello-jira-core-with-status (a_125 a_126 a_127)
  (let* ((s_128 a_125) (s_129 a_126) (s_130 a_127))
    (if (scalpello-jira-core--same? s_128 (scalpello-jira-core-Issue.id s_130))
      (list
        'issue
        (scalpello-jira-core-Issue.id s_130)
        (scalpello-jira-core-Issue.title s_130)
        s_129
        (scalpello-jira-core-Issue.description s_130))
      s_130)))

(defun scalpello-jira-core-confirmed (a_131 a_132 a_133)
  (cond
    ((null a_133)
      (let* ((s_134 a_131))
        (scalpello-jira-core-saying s_134 "did not understand the new status")))
    ((consp a_133)
      (let* ((s_136 a_131) (s_137 a_132) (s_138 (car a_133)))
        (list
          'step
          (list
            'model
            (scalpello-jira-core--map
              (lambda (a_139) (scalpello-jira-core-with-status s_137 s_138 a_139))
              (scalpello-jira-core-Model.items s_136))
            (scalpello-jira-core-Model.opened s_136)
            nil)
          (cons
            (list
              'say
              (scalpello-jira-core--concat
                s_137
                (scalpello-jira-core--concat ": now " (scalpello-jira-core-quoted s_138))))
            nil))))
    (t (error "bottega: confirmed has no case for these arguments"))))

(defun scalpello-jira-core-update (a_140 a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'arrived))
      (let* ((s_142 a_140) (s_143 (nth 1 a_141)))
        (scalpello-jira-core-resting
          (list 'model s_143 (scalpello-jira-core-Model.opened s_142) nil))))
    ((and (consp a_141) (eq (car a_141) 'not-understood))
      (let* ((s_144 a_140) (s_145 (nth 1 a_141)))
        (scalpello-jira-core-saying
          s_144
          (scalpello-jira-core--concat "did not understand " s_145))))
    ((and (consp a_141) (eq (car a_141) 'open))
      (let* ((s_146 a_140) (s_147 (nth 1 a_141)))
        (scalpello-jira-core-resting
          (list
            'model
            (scalpello-jira-core-Model.items s_146)
            (scalpello-jira-core--toggle s_147 (scalpello-jira-core-Model.opened s_146))
            (scalpello-jira-core-Model.moving s_146)))))
    ((and (consp a_141) (eq (car a_141) 'move))
      (let* ((s_148 a_140) (s_149 (nth 1 a_141)))
        (scalpello-jira-core-to-move
          s_148
          (scalpello-jira-core-find s_149 (scalpello-jira-core-Model.items s_148)))))
    ((and (consp a_141) (eq (car a_141) 'chosen))
      (let* ((s_150 a_140) (s_151 (nth 1 a_141)))
        (scalpello-jira-core-with-the-choice
          s_150
          s_151
          (scalpello-jira-core-Model.moving s_150))))
    ((and (consp a_141) (eq (car a_141) 'moved))
      (let* ((s_152 a_140) (s_153 (nth 1 a_141)) (s_154 (nth 2 a_141)))
        (scalpello-jira-core-confirmed s_152 s_153 (scalpello-jira-core-status-from s_154))))
    ((and (consp a_141) (eq (car a_141) 'reload))
      (let* ((s_155 a_140)) (list 'step s_155 (cons (list 'call "list" "jira/list" nil) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-jira-core-issue-row (a_156)
  (let* ((s_157 a_156))
    (list
      'row
      (scalpello-jira-core-Issue.id s_157)
      (scalpello-jira-core--concat
        (scalpello-jira-core--pad (scalpello-jira-core-Issue.id s_157) 6)
        (scalpello-jira-core--concat
          (scalpello-jira-core--pad
            (scalpello-jira-core-name-of (scalpello-jira-core-Issue.status s_157))
            14)
          (scalpello-jira-core-Issue.title s_157)))
      (cons
        (list 'action "RET" "open" (list 'open (scalpello-jira-core-Issue.id s_157)))
        (cons (list 'action "s" "move" (list 'move (scalpello-jira-core-Issue.id s_157))) nil)))))

(defun scalpello-jira-core-issue-details (a_158)
  (let* ((s_159 a_158))
    (cons
      (list
        'row
        (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_159) "/description")
        (scalpello-jira-core--concat "      " (scalpello-jira-core-Issue.description s_159))
        nil)
      nil)))

(defun scalpello-jira-core-issue-id (a_160)
  (let* ((s_161 a_160)) (scalpello-jira-core-Issue.id s_161)))

(defun scalpello-jira-core-render (a_162)
  (let* ((s_163 a_162))
    (list
      'screen
      "My issues"
      (scalpello-jira-core--listing
        (lambda (a_164) (scalpello-jira-core-issue-id a_164))
        (lambda (a_165) (scalpello-jira-core-issue-row a_165))
        (lambda (a_166) (scalpello-jira-core-issue-details a_166))
        (scalpello-jira-core-Model.items s_163)
        (scalpello-jira-core-Model.opened s_163))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-jira-core-render-page (a_167)
  (let* ((s_168 a_167)) (scalpello-jira-core--screen-page (scalpello-jira-core-render s_168))))

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (list 'call "list" "jira/list" nil) nil))
    (lambda (a_169) (lambda (a_170) (scalpello-jira-core-update a_169 a_170)))
    (lambda (a_171) (scalpello-jira-core-render-page a_171))
    (lambda (a_172) (lambda (a_173) (scalpello-jira-core-from-world a_172 a_173)))))

(defun scalpello-jira-core-entry (a_174 a_175 a_176 a_177)
  (let* ((s_178 a_174) (s_179 a_175) (s_180 a_176) (s_181 a_177))
    (list
      'cell
      (list 'text s_178)
      (list
        'cell
        (list 'text s_179)
        (list 'cell (list 'text s_180) (list 'cell (list 'text s_181) (list 'none)))))))

(defun scalpello-jira-core-three-issues ()
  (list
    'cell
    (scalpello-jira-core-entry
      "AV-1"
      "The site does not build"
      "to do"
      "The flake.lock is missing.")
    (list
      'cell
      (scalpello-jira-core-entry
        "AV-2"
        "The logo is crooked"
        "in progress"
        "The sphere sticks out of the block.")
      (list
        'cell
        (scalpello-jira-core-entry "AV-3" "Write the README" "done" "Done in December.")
        (list 'none)))))

(defun scalpello-jira-core-confirm (a_182)
  (cond
    ((and (consp a_182) (consp (cdr a_182)) (null (cdr (cdr a_182))))
      (let* ((s_183 (car a_182)) (s_184 (car (cdr a_182))))
        (list (list 'cell (list 'text s_183) (list 'cell (list 'text s_184) (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_186)
  (cond
    ((null a_186) nil)
    ((consp a_186) (let* ((s_187 (car a_186))) (list (list 'text s_187))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_189)
  (cond
    ((and (consp a_189) (eq (car a_189) 'call))
      (let* ((s_191 (nth 2 a_189)) (s_192 (nth 3 a_189)))
        (if (scalpello-jira-core--same? s_191 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_191 "jira/move")
            (scalpello-jira-core-confirm s_192)
            nil))))
    ((and (consp a_189) (eq (car a_189) 'ask))
      (let* ((s_195 (nth 3 a_189))) (scalpello-jira-core-first-choice s_195)))
    ((and (consp a_189) (eq (car a_189) 'say)) nil)
    (t (error "bottega: fake-jira has no case for these arguments"))))

(defun scalpello-jira-core-stubborn-jira (a_197)
  (cond
    ((and (consp a_197) (eq (car a_197) 'ask)) (list (list 'text "done")))
    (t (let* ((s_201 a_197)) (scalpello-jira-core-fake-jira s_201)))))

(defun scalpello-jira-core-Issue.description (a_202)
  (cond
    ((and (consp a_202) (eq (car a_202) 'issue)) (let* ((s_206 (nth 4 a_202))) s_206))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_207)
  (cond
    ((and (consp a_207) (eq (car a_207) 'issue)) (let* ((s_208 (nth 1 a_207))) s_208))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_212)
  (cond
    ((and (consp a_212) (eq (car a_212) 'issue)) (let* ((s_215 (nth 3 a_212))) s_215))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_217)
  (cond
    ((and (consp a_217) (eq (car a_217) 'issue)) (let* ((s_219 (nth 2 a_217))) s_219))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_222)
  (cond
    ((and (consp a_222) (eq (car a_222) 'model)) (let* ((s_223 (nth 1 a_222))) s_223))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.moving (a_226)
  (cond
    ((and (consp a_226) (eq (car a_226) 'model)) (let* ((s_229 (nth 3 a_226))) s_229))
    (t (error "bottega: Model.moving has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_230)
  (cond
    ((and (consp a_230) (eq (car a_230) 'model)) (let* ((s_232 (nth 2 a_230))) s_232))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_234)
  (cond
    ((and (consp a_234) (eq (car a_234) 'to-do)) "to-do")
    ((and (consp a_234) (eq (car a_234) 'in-progress)) "in-progress")
    ((and (consp a_234) (eq (car a_234) 'in-review)) "in-review")
    ((and (consp a_234) (eq (car a_234) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_235)
  (cond
    ((and (consp a_235) (eq (car a_235) 'transition)) (let* ((s_236 (nth 1 a_235))) s_236))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_239)
  (cond
    ((and (consp a_239) (eq (car a_239) 'transition)) (let* ((s_241 (nth 2 a_239))) s_241))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_243 a_244 a_245)
  (cond
    (a_243 (let* ((s_247 a_244)) (funcall s_247 (list 'tt))))
    ((not a_243) (let* ((s_251 a_245)) (funcall s_251 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_252 a_253)
  (cond
    ((null a_253) nil)
    ((consp a_253)
      (let* ((s_257 a_252) (s_258 (car a_253)) (s_259 (cdr a_253)))
        (if (funcall s_257 s_258)
          (cons s_258 (scalpello-jira-core--filter s_257 s_259))
          (scalpello-jira-core--filter s_257 s_259))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_260 a_261)
  (let* ((s_262 a_260) (s_263 a_261))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_262 s_263))))

(defun scalpello-jira-core--all-of (a_264 a_265)
  (cond
    ((and (consp a_265) (eq (car a_265) 'none)) (list nil))
    ((and (consp a_265) (eq (car a_265) 'cell))
      (let* ((s_269 a_264) (s_270 (nth 1 a_265)) (s_271 (nth 2 a_265)))
        (scalpello-jira-core--together
          (funcall s_269 s_270)
          (scalpello-jira-core--all-of s_269 s_271))))
    (t nil)))

(defun scalpello-jira-core--from-list/match3516 (_a_275 a_276)
  (cond
    ((null a_276) (list 'not-understood "the list of issues"))
    ((consp a_276) (let* ((s_279 (car a_276))) (list 'arrived s_279)))
    (t (error "bottega: from-list/match3516 has no case for these arguments"))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--map (a_282 a_283)
  (cond
    ((null a_283) nil)
    ((consp a_283)
      (let* ((s_289 a_282) (s_290 (car a_283)) (s_291 (cdr a_283)))
        (cons (funcall s_289 s_290) (scalpello-jira-core--map s_289 s_291))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--toggle (a_292 a_293)
  (cond
    ((null a_293) (let* ((s_294 a_292)) (list s_294)))
    ((consp a_293)
      (let* ((s_295 a_292) (s_296 (car a_293)))
        (if (scalpello-jira-core--same? s_296 s_295) nil (list s_295))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core--pad (a_297 a_298)
  (let* ((s_299 a_297) (s_300 a_298))
    (scalpello-jira-core--concat
      s_299
      (scalpello-jira-core--substring
        "                                        "
        0
        (scalpello-jira-core--∸ s_300 (scalpello-jira-core--string-length s_299))))))

(defun scalpello-jira-core--listing (a_301 a_302 a_303 a_304 a_305)
  (cond
    ((null a_304) nil)
    ((consp a_304)
      (let* ((s_314 a_301) (s_315 a_302) (s_316 a_303) (s_317 (car a_304)) (s_318 (cdr a_304)) (s_319 a_305))
        (cons
          (funcall s_315 s_317)
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--opened? (funcall s_314 s_317) s_319)
              (funcall s_316 s_317))
            (scalpello-jira-core--listing s_314 s_315 s_316 s_318 s_319)))))
    (t (error "bottega: listing has no case for these arguments"))))

(defun scalpello-jira-core--screen-page (a_320)
  (let* ((s_322 a_320))
    (list
      'page
      (cons
        (list
          'laid
          (list 'heading-line)
          nil
          (cons (list 'span (list 'neutral) (scalpello-jira-core--Screen.title s_322)) nil)
          nil)
        (scalpello-jira-core--rows-laid (scalpello-jira-core--Screen.rows s_322)))
      (scalpello-jira-core--Screen.anywhere s_322))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_325)
  (cond (a_325 nil) ((not a_325) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_326 a_327)
  (cond
    ((and (consp a_326) (consp a_327))
      (let* ((s_329 (car a_326)) (s_330 (car a_327))) (list (cons s_329 s_330))))
    (t nil)))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--∸ (a_335 a_336) (max 0 (- a_335 a_336)))

(defun scalpello-jira-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-jira-core--opened? (a_340 a_341)
  (cond
    ((null a_341) nil)
    ((consp a_341)
      (let* ((s_343 a_340) (s_344 (car a_341))) (scalpello-jira-core--same? s_344 s_343)))
    (t (error "bottega: opened? has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_345 a_346)
  (cond
    (a_345 (let* ((s_348 a_346)) s_348))
    ((not a_345) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_351 a_352)
  (cond
    ((null a_351) (let* ((s_354 a_352)) s_354))
    ((consp a_351)
      (let* ((s_356 (car a_351)) (s_357 (cdr a_351)) (s_358 a_352))
        (cons s_356 (scalpello-jira-core--++ s_357 s_358))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--Screen.title (a_359)
  (cond
    ((and (consp a_359) (eq (car a_359) 'screen)) (let* ((s_361 (nth 1 a_359))) s_361))
    (t (error "bottega: Screen.title has no case for these arguments"))))

(defun scalpello-jira-core--Screen.rows (a_364)
  (cond
    ((and (consp a_364) (eq (car a_364) 'screen)) (let* ((s_367 (nth 2 a_364))) s_367))
    (t (error "bottega: Screen.rows has no case for these arguments"))))

(defun scalpello-jira-core--rows-laid (a_369)
  (cond
    ((null a_369) nil)
    ((consp a_369)
      (let* ((s_372 (car a_369)) (s_373 (cdr a_369)))
        (cons (scalpello-jira-core--row-laid s_372) (scalpello-jira-core--rows-laid s_373))))
    (t (error "bottega: rows-laid has no case for these arguments"))))

(defun scalpello-jira-core--Screen.anywhere (a_374)
  (cond
    ((and (consp a_374) (eq (car a_374) 'screen)) (let* ((s_378 (nth 3 a_374))) s_378))
    (t (error "bottega: Screen.anywhere has no case for these arguments"))))

(defun scalpello-jira-core--row-laid (a_379)
  (let* ((s_381 a_379))
    (list
      'laid
      (list 'row-line)
      (list (scalpello-jira-core--Row.id s_381))
      (cons (list 'span (list 'neutral) (scalpello-jira-core--Row.caption s_381)) nil)
      (scalpello-jira-core--Row.actions s_381))))

(defun scalpello-jira-core--Row.id (a_382)
  (cond
    ((and (consp a_382) (eq (car a_382) 'row)) (let* ((s_384 (nth 1 a_382))) s_384))
    (t (error "bottega: Row.id has no case for these arguments"))))

(defun scalpello-jira-core--Row.caption (a_387)
  (cond
    ((and (consp a_387) (eq (car a_387) 'row)) (let* ((s_390 (nth 2 a_387))) s_390))
    (t (error "bottega: Row.caption has no case for these arguments"))))

(defun scalpello-jira-core--Row.actions (a_392)
  (cond
    ((and (consp a_392) (eq (car a_392) 'row)) (let* ((s_396 (nth 3 a_392))) s_396))
    (t (error "bottega: Row.actions has no case for these arguments"))))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
