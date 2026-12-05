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
    (scalpello-jira-core--from-list/match3111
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

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (list 'call "list" "jira/list" nil) nil))
    (lambda (a_167) (lambda (a_168) (scalpello-jira-core-update a_167 a_168)))
    (lambda (a_169) (scalpello-jira-core-render a_169))
    (lambda (a_170) (lambda (a_171) (scalpello-jira-core-from-world a_170 a_171)))))

(defun scalpello-jira-core-entry (a_172 a_173 a_174 a_175)
  (let* ((s_176 a_172) (s_177 a_173) (s_178 a_174) (s_179 a_175))
    (list
      'cell
      (list 'text s_176)
      (list
        'cell
        (list 'text s_177)
        (list 'cell (list 'text s_178) (list 'cell (list 'text s_179) (list 'none)))))))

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

(defun scalpello-jira-core-confirm (a_180)
  (cond
    ((and (consp a_180) (consp (cdr a_180)) (null (cdr (cdr a_180))))
      (let* ((s_181 (car a_180)) (s_182 (car (cdr a_180))))
        (list (list 'cell (list 'text s_181) (list 'cell (list 'text s_182) (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_184)
  (cond
    ((null a_184) nil)
    ((consp a_184) (let* ((s_185 (car a_184))) (list (list 'text s_185))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_187)
  (cond
    ((and (consp a_187) (eq (car a_187) 'call))
      (let* ((s_189 (nth 2 a_187)) (s_190 (nth 3 a_187)))
        (if (scalpello-jira-core--same? s_189 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_189 "jira/move")
            (scalpello-jira-core-confirm s_190)
            nil))))
    ((and (consp a_187) (eq (car a_187) 'ask))
      (let* ((s_193 (nth 3 a_187))) (scalpello-jira-core-first-choice s_193)))
    ((and (consp a_187) (eq (car a_187) 'say)) nil)
    (t (error "bottega: fake-jira has no case for these arguments"))))

(defun scalpello-jira-core-stubborn-jira (a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'ask)) (list (list 'text "done")))
    (t (let* ((s_199 a_195)) (scalpello-jira-core-fake-jira s_199)))))

(defun scalpello-jira-core-Issue.description (a_200)
  (cond
    ((and (consp a_200) (eq (car a_200) 'issue)) (let* ((s_204 (nth 4 a_200))) s_204))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_205)
  (cond
    ((and (consp a_205) (eq (car a_205) 'issue)) (let* ((s_206 (nth 1 a_205))) s_206))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_210)
  (cond
    ((and (consp a_210) (eq (car a_210) 'issue)) (let* ((s_213 (nth 3 a_210))) s_213))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_215)
  (cond
    ((and (consp a_215) (eq (car a_215) 'issue)) (let* ((s_217 (nth 2 a_215))) s_217))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_220)
  (cond
    ((and (consp a_220) (eq (car a_220) 'model)) (let* ((s_221 (nth 1 a_220))) s_221))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.moving (a_224)
  (cond
    ((and (consp a_224) (eq (car a_224) 'model)) (let* ((s_227 (nth 3 a_224))) s_227))
    (t (error "bottega: Model.moving has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_228)
  (cond
    ((and (consp a_228) (eq (car a_228) 'model)) (let* ((s_230 (nth 2 a_228))) s_230))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_232)
  (cond
    ((and (consp a_232) (eq (car a_232) 'to-do)) "to-do")
    ((and (consp a_232) (eq (car a_232) 'in-progress)) "in-progress")
    ((and (consp a_232) (eq (car a_232) 'in-review)) "in-review")
    ((and (consp a_232) (eq (car a_232) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_233)
  (cond
    ((and (consp a_233) (eq (car a_233) 'transition)) (let* ((s_234 (nth 1 a_233))) s_234))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_237)
  (cond
    ((and (consp a_237) (eq (car a_237) 'transition)) (let* ((s_239 (nth 2 a_237))) s_239))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_241 a_242 a_243)
  (cond
    (a_241 (let* ((s_245 a_242)) (funcall s_245 (list 'tt))))
    ((not a_241) (let* ((s_249 a_243)) (funcall s_249 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_250 a_251)
  (cond
    ((null a_251) nil)
    ((consp a_251)
      (let* ((s_255 a_250) (s_256 (car a_251)) (s_257 (cdr a_251)))
        (if (funcall s_255 s_256)
          (cons s_256 (scalpello-jira-core--filter s_255 s_257))
          (scalpello-jira-core--filter s_255 s_257))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_258 a_259)
  (let* ((s_260 a_258) (s_261 a_259))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_260 s_261))))

(defun scalpello-jira-core--all-of (a_262 a_263)
  (cond
    ((and (consp a_263) (eq (car a_263) 'none)) (list nil))
    ((and (consp a_263) (eq (car a_263) 'cell))
      (let* ((s_267 a_262) (s_268 (nth 1 a_263)) (s_269 (nth 2 a_263)))
        (scalpello-jira-core--together
          (funcall s_267 s_268)
          (scalpello-jira-core--all-of s_267 s_269))))
    (t nil)))

(defun scalpello-jira-core--from-list/match3111 (_a_273 a_274)
  (cond
    ((null a_274) (list 'not-understood "the list of issues"))
    ((consp a_274) (let* ((s_277 (car a_274))) (list 'arrived s_277)))
    (t (error "bottega: from-list/match3111 has no case for these arguments"))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--map (a_280 a_281)
  (cond
    ((null a_281) nil)
    ((consp a_281)
      (let* ((s_287 a_280) (s_288 (car a_281)) (s_289 (cdr a_281)))
        (cons (funcall s_287 s_288) (scalpello-jira-core--map s_287 s_289))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--toggle (a_290 a_291)
  (cond
    ((null a_291) (let* ((s_292 a_290)) (list s_292)))
    ((consp a_291)
      (let* ((s_293 a_290) (s_294 (car a_291)))
        (if (scalpello-jira-core--same? s_294 s_293) nil (list s_293))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core--pad (a_295 a_296)
  (let* ((s_297 a_295) (s_298 a_296))
    (scalpello-jira-core--concat
      s_297
      (scalpello-jira-core--substring
        "                                        "
        0
        (scalpello-jira-core--∸ s_298 (scalpello-jira-core--string-length s_297))))))

(defun scalpello-jira-core--listing (a_299 a_300 a_301 a_302 a_303)
  (cond
    ((null a_302) nil)
    ((consp a_302)
      (let* ((s_312 a_299) (s_313 a_300) (s_314 a_301) (s_315 (car a_302)) (s_316 (cdr a_302)) (s_317 a_303))
        (cons
          (funcall s_313 s_315)
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--opened? (funcall s_312 s_315) s_317)
              (funcall s_314 s_315))
            (scalpello-jira-core--listing s_312 s_313 s_314 s_316 s_317)))))
    (t (error "bottega: listing has no case for these arguments"))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_320)
  (cond (a_320 nil) ((not a_320) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_321 a_322)
  (cond
    ((and (consp a_321) (consp a_322))
      (let* ((s_324 (car a_321)) (s_325 (car a_322))) (list (cons s_324 s_325))))
    (t nil)))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--∸ (a_330 a_331) (max 0 (- a_330 a_331)))

(defun scalpello-jira-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-jira-core--opened? (a_335 a_336)
  (cond
    ((null a_336) nil)
    ((consp a_336)
      (let* ((s_338 a_335) (s_339 (car a_336))) (scalpello-jira-core--same? s_339 s_338)))
    (t (error "bottega: opened? has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_340 a_341)
  (cond
    (a_340 (let* ((s_343 a_341)) s_343))
    ((not a_340) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_346 a_347)
  (cond
    ((null a_346) (let* ((s_349 a_347)) s_349))
    ((consp a_346)
      (let* ((s_351 (car a_346)) (s_352 (cdr a_346)) (s_353 a_347))
        (cons s_351 (scalpello-jira-core--++ s_352 s_353))))
    (t (error "bottega: ++ has no case for these arguments"))))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
