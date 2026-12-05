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

(defun scalpello-jira-core-together (a_40 a_41)
  (cond
    ((and (consp a_40) (consp a_41))
      (let* ((s_42 (car a_40)) (s_43 (car a_41))) (list (cons s_42 s_43))))
    (t nil)))

(defun scalpello-jira-core-list-from (a_46)
  (cond
    ((and (consp a_46) (eq (car a_46) 'none)) (list nil))
    ((and (consp a_46) (eq (car a_46) 'cell))
      (let* ((s_47 (nth 1 a_46)) (s_48 (nth 2 a_46)))
        (scalpello-jira-core-together
          (scalpello-jira-core-issue-from s_47)
          (scalpello-jira-core-list-from s_48))))
    (t nil)))

(defun scalpello-jira-core-find (a_50 a_51)
  (cond
    ((null a_51) nil)
    ((consp a_51)
      (let* ((s_53 a_50) (s_54 (car a_51)) (s_55 (cdr a_51)))
        (if (scalpello-jira-core--same? s_53 (scalpello-jira-core-Issue.id s_54))
          (list s_54)
          (scalpello-jira-core-find s_53 s_55))))
    (t (error "bottega: find has no case for these arguments"))))

(defun scalpello-jira-core-from-list (a_56)
  (let* ((s_57 a_56))
    (scalpello-jira-core--from-list/match2656 s_57 (scalpello-jira-core-list-from s_57))))

(defun scalpello-jira-core-from-choice (a_58)
  (cond
    ((and (consp a_58) (eq (car a_58) 'text)) (let* ((s_59 (nth 1 a_58))) (list 'chosen s_59)))
    (t (list 'not-understood "the choice"))))

(defun scalpello-jira-core-from-moved (a_61)
  (cond
    ((and (consp a_61) (eq (car a_61) 'cell) (consp (nth 1 a_61)) (eq (car (nth 1 a_61)) 'text) (consp (nth 2 a_61)) (eq (car (nth 2 a_61)) 'cell) (consp (nth 1 (nth 2 a_61))) (eq (car (nth 1 (nth 2 a_61))) 'text) (consp (nth 2 (nth 2 a_61))) (eq (car (nth 2 (nth 2 a_61))) 'none))
      (let* ((s_62 (nth 1 (nth 1 a_61))) (s_63 (nth 1 (nth 1 (nth 2 a_61)))))
        (list 'moved s_62 s_63)))
    (t (list 'not-understood "the confirmation of the move"))))

(defun scalpello-jira-core-from-world (a_65 a_66)
  (let* ((s_67 a_65) (s_68 a_66))
    (if (scalpello-jira-core--same? s_67 "list")
      (scalpello-jira-core-from-list s_68)
      (if (scalpello-jira-core--same? s_67 "choice")
        (scalpello-jira-core-from-choice s_68)
        (if (scalpello-jira-core--same? s_67 "moved")
          (scalpello-jira-core-from-moved s_68)
          (list 'not-understood s_67))))))

(defun scalpello-jira-core-resting (a_69) (let* ((s_70 a_69)) (list 'step s_70 nil)))

(defun scalpello-jira-core-saying (a_71 a_72)
  (let* ((s_73 a_71) (s_74 a_72)) (list 'step s_73 (cons (list 'say s_74) nil))))

(defun scalpello-jira-core-toggle (a_75 a_76)
  (cond
    ((null a_76) (let* ((s_77 a_75)) (list s_77)))
    ((consp a_76)
      (let* ((s_78 a_75) (s_79 (car a_76)))
        (if (scalpello-jira-core--same? s_79 s_78) nil (list s_78))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core-quoted (a_80)
  (let* ((s_81 a_80))
    (scalpello-jira-core--concat
      "«"
      (scalpello-jira-core--concat (scalpello-jira-core-name-of s_81) "»"))))

(defun scalpello-jira-core-ask-where (a_82 a_83 a_84)
  (cond
    ((null a_84)
      (let* ((s_85 a_82) (s_86 a_83))
        (scalpello-jira-core-saying
          s_85
          (scalpello-jira-core--concat
            (scalpello-jira-core-Issue.id s_86)
            (scalpello-jira-core--concat
              " is "
              (scalpello-jira-core--concat
                (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_86))
                ": it does not move any more"))))))
    ((consp a_84)
      (let* ((s_87 a_82) (s_88 a_83) (s_89 (car a_84)) (s_90 (cdr a_84)))
        (list
          'step
          (list
            'model
            (scalpello-jira-core-Model.items s_87)
            (scalpello-jira-core-Model.opened s_87)
            (list (scalpello-jira-core-Issue.id s_88)))
          (cons
            (list
              'ask
              "choice"
              (scalpello-jira-core--concat
                "Move "
                (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_88) " to"))
              (scalpello-jira-core--map
                (lambda (a_91) (scalpello-jira-core-name-of a_91))
                (cons s_89 s_90)))
            nil))))
    (t (error "bottega: ask-where has no case for these arguments"))))

(defun scalpello-jira-core-ask-to-move (a_92 a_93)
  (let* ((s_94 a_92) (s_95 a_93))
    (list
      'call
      "moved"
      "jira/move"
      (cons
        (scalpello-jira-core-Issue.id s_94)
        (cons (scalpello-jira-core-name-of (scalpello-jira-core-Transition.to s_95)) nil)))))

(defun scalpello-jira-core-if-admitted (a_96 a_97 a_98 a_99)
  (cond
    ((null a_99)
      (let* ((s_100 a_96) (s_101 a_97) (s_102 a_98))
        (scalpello-jira-core-saying
          s_100
          (scalpello-jira-core--concat
            "from "
            (scalpello-jira-core--concat
              (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_101))
              (scalpello-jira-core--concat
                " one cannot go to "
                (scalpello-jira-core-quoted s_102)))))))
    ((consp a_99)
      (let* ((s_103 a_96) (s_104 a_97) (s_106 (car a_99)))
        (list 'step s_103 (cons (scalpello-jira-core-ask-to-move s_104 s_106) nil))))
    (t (error "bottega: if-admitted has no case for these arguments"))))

(defun scalpello-jira-core-towards (a_107 a_108 a_109 a_110)
  (cond
    ((null a_110)
      (let* ((s_111 a_107) (s_113 a_109))
        (scalpello-jira-core-saying
          s_111
          (scalpello-jira-core--concat
            "«"
            (scalpello-jira-core--concat s_113 "» is not a status")))))
    ((consp a_110)
      (let* ((s_114 a_107) (s_115 a_108) (s_117 (car a_110)))
        (scalpello-jira-core-if-admitted
          s_114
          s_115
          s_117
          (scalpello-jira-core-transition? (scalpello-jira-core-Issue.status s_115) s_117))))
    (t (error "bottega: towards has no case for these arguments"))))

(defun scalpello-jira-core-with-the-issue (a_118 a_119 a_120)
  (cond
    ((null a_120) (let* ((s_121 a_118)) (scalpello-jira-core-resting s_121)))
    ((consp a_120)
      (let* ((s_123 a_118) (s_124 a_119) (s_125 (car a_120)))
        (scalpello-jira-core-towards s_123 s_125 s_124 (scalpello-jira-core-status-from s_124))))
    (t (error "bottega: with-the-issue has no case for these arguments"))))

(defun scalpello-jira-core-with-the-choice (a_126 a_127 a_128)
  (cond
    ((null a_128) (let* ((s_129 a_126)) (scalpello-jira-core-resting s_129)))
    ((consp a_128)
      (let* ((s_131 a_126) (s_132 a_127) (s_133 (car a_128)))
        (scalpello-jira-core-with-the-issue
          (list
            'model
            (scalpello-jira-core-Model.items s_131)
            (scalpello-jira-core-Model.opened s_131)
            nil)
          s_132
          (scalpello-jira-core-find s_133 (scalpello-jira-core-Model.items s_131)))))
    (t (error "bottega: with-the-choice has no case for these arguments"))))

(defun scalpello-jira-core-to-move (a_134 a_135)
  (cond
    ((null a_135) (let* ((s_136 a_134)) (scalpello-jira-core-resting s_136)))
    ((consp a_135)
      (let* ((s_137 a_134) (s_138 (car a_135)))
        (scalpello-jira-core-ask-where
          s_137
          s_138
          (scalpello-jira-core-next-statuses (scalpello-jira-core-Issue.status s_138)))))
    (t (error "bottega: to-move has no case for these arguments"))))

(defun scalpello-jira-core-with-status (a_139 a_140 a_141)
  (let* ((s_142 a_139) (s_143 a_140) (s_144 a_141))
    (if (scalpello-jira-core--same? s_142 (scalpello-jira-core-Issue.id s_144))
      (list
        'issue
        (scalpello-jira-core-Issue.id s_144)
        (scalpello-jira-core-Issue.title s_144)
        s_143
        (scalpello-jira-core-Issue.description s_144))
      s_144)))

(defun scalpello-jira-core-confirmed (a_145 a_146 a_147)
  (cond
    ((null a_147)
      (let* ((s_148 a_145))
        (scalpello-jira-core-saying s_148 "did not understand the new status")))
    ((consp a_147)
      (let* ((s_150 a_145) (s_151 a_146) (s_152 (car a_147)))
        (list
          'step
          (list
            'model
            (scalpello-jira-core--map
              (lambda (a_153) (scalpello-jira-core-with-status s_151 s_152 a_153))
              (scalpello-jira-core-Model.items s_150))
            (scalpello-jira-core-Model.opened s_150)
            nil)
          (cons
            (list
              'say
              (scalpello-jira-core--concat
                s_151
                (scalpello-jira-core--concat ": now " (scalpello-jira-core-quoted s_152))))
            nil))))
    (t (error "bottega: confirmed has no case for these arguments"))))

(defun scalpello-jira-core-update (a_154 a_155)
  (cond
    ((and (consp a_155) (eq (car a_155) 'arrived))
      (let* ((s_156 a_154) (s_157 (nth 1 a_155)))
        (scalpello-jira-core-resting
          (list 'model s_157 (scalpello-jira-core-Model.opened s_156) nil))))
    ((and (consp a_155) (eq (car a_155) 'not-understood))
      (let* ((s_158 a_154) (s_159 (nth 1 a_155)))
        (scalpello-jira-core-saying
          s_158
          (scalpello-jira-core--concat "did not understand " s_159))))
    ((and (consp a_155) (eq (car a_155) 'open))
      (let* ((s_160 a_154) (s_161 (nth 1 a_155)))
        (scalpello-jira-core-resting
          (list
            'model
            (scalpello-jira-core-Model.items s_160)
            (scalpello-jira-core-toggle s_161 (scalpello-jira-core-Model.opened s_160))
            (scalpello-jira-core-Model.moving s_160)))))
    ((and (consp a_155) (eq (car a_155) 'move))
      (let* ((s_162 a_154) (s_163 (nth 1 a_155)))
        (scalpello-jira-core-to-move
          s_162
          (scalpello-jira-core-find s_163 (scalpello-jira-core-Model.items s_162)))))
    ((and (consp a_155) (eq (car a_155) 'chosen))
      (let* ((s_164 a_154) (s_165 (nth 1 a_155)))
        (scalpello-jira-core-with-the-choice
          s_164
          s_165
          (scalpello-jira-core-Model.moving s_164))))
    ((and (consp a_155) (eq (car a_155) 'moved))
      (let* ((s_166 a_154) (s_167 (nth 1 a_155)) (s_168 (nth 2 a_155)))
        (scalpello-jira-core-confirmed s_166 s_167 (scalpello-jira-core-status-from s_168))))
    ((and (consp a_155) (eq (car a_155) 'reload))
      (let* ((s_169 a_154)) (list 'step s_169 (cons (list 'call "list" "jira/list" nil) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-jira-core-pad (a_170 a_171)
  (let* ((s_172 a_170) (s_173 a_171))
    (scalpello-jira-core--concat
      s_172
      (scalpello-jira-core--substring
        "                    "
        0
        (scalpello-jira-core--∸ s_173 (scalpello-jira-core--string-length s_172))))))

(defun scalpello-jira-core-rows-of-issue (a_174 a_175)
  (let* ((s_176 a_174) (s_177 a_175))
    (cons
      (list
        'row
        (scalpello-jira-core-Issue.id s_176)
        (scalpello-jira-core--concat
          (scalpello-jira-core-pad (scalpello-jira-core-Issue.id s_176) 6)
          (scalpello-jira-core--concat
            (scalpello-jira-core-pad
              (scalpello-jira-core-name-of (scalpello-jira-core-Issue.status s_176))
              14)
            (scalpello-jira-core-Issue.title s_176)))
        (cons
          (list 'action "RET" "open" (list 'open (scalpello-jira-core-Issue.id s_176)))
          (cons (list 'action "s" "move" (list 'move (scalpello-jira-core-Issue.id s_176))) nil)))
      (scalpello-jira-core--rows-of-issue/match3127 s_176 s_177 s_177))))

(defun scalpello-jira-core-rows-of (a_178 a_179)
  (cond
    ((null a_178) nil)
    ((consp a_178)
      (let* ((s_181 (car a_178)) (s_182 (cdr a_178)) (s_183 a_179))
        (scalpello-jira-core--++
          (scalpello-jira-core-rows-of-issue s_181 s_183)
          (scalpello-jira-core-rows-of s_182 s_183))))
    (t (error "bottega: rows-of has no case for these arguments"))))

(defun scalpello-jira-core-render (a_184)
  (let* ((s_185 a_184))
    (list
      'screen
      "My issues"
      (scalpello-jira-core-rows-of
        (scalpello-jira-core-Model.items s_185)
        (scalpello-jira-core-Model.opened s_185))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (list 'call "list" "jira/list" nil) nil))
    (lambda (a_186) (lambda (a_187) (scalpello-jira-core-update a_186 a_187)))
    (lambda (a_188) (scalpello-jira-core-render a_188))
    (lambda (a_189) (lambda (a_190) (scalpello-jira-core-from-world a_189 a_190)))))

(defun scalpello-jira-core-entry (a_191 a_192 a_193 a_194)
  (let* ((s_195 a_191) (s_196 a_192) (s_197 a_193) (s_198 a_194))
    (list
      'cell
      (list 'text s_195)
      (list
        'cell
        (list 'text s_196)
        (list 'cell (list 'text s_197) (list 'cell (list 'text s_198) (list 'none)))))))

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

(defun scalpello-jira-core-confirm (a_199)
  (cond
    ((and (consp a_199) (consp (cdr a_199)) (null (cdr (cdr a_199))))
      (let* ((s_200 (car a_199)) (s_201 (car (cdr a_199))))
        (list (list 'cell (list 'text s_200) (list 'cell (list 'text s_201) (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_203)
  (cond
    ((null a_203) nil)
    ((consp a_203) (let* ((s_204 (car a_203))) (list (list 'text s_204))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_206)
  (cond
    ((and (consp a_206) (eq (car a_206) 'call))
      (let* ((s_208 (nth 2 a_206)) (s_209 (nth 3 a_206)))
        (if (scalpello-jira-core--same? s_208 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_208 "jira/move")
            (scalpello-jira-core-confirm s_209)
            nil))))
    ((and (consp a_206) (eq (car a_206) 'ask))
      (let* ((s_212 (nth 3 a_206))) (scalpello-jira-core-first-choice s_212)))
    ((and (consp a_206) (eq (car a_206) 'say)) nil)
    (t (error "bottega: fake-jira has no case for these arguments"))))

(defun scalpello-jira-core-stubborn-jira (a_214)
  (cond
    ((and (consp a_214) (eq (car a_214) 'ask)) (list (list 'text "done")))
    (t (let* ((s_218 a_214)) (scalpello-jira-core-fake-jira s_218)))))

(defun scalpello-jira-core-Issue.description (a_219)
  (cond
    ((and (consp a_219) (eq (car a_219) 'issue)) (let* ((s_223 (nth 4 a_219))) s_223))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_224)
  (cond
    ((and (consp a_224) (eq (car a_224) 'issue)) (let* ((s_225 (nth 1 a_224))) s_225))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_229)
  (cond
    ((and (consp a_229) (eq (car a_229) 'issue)) (let* ((s_232 (nth 3 a_229))) s_232))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_234)
  (cond
    ((and (consp a_234) (eq (car a_234) 'issue)) (let* ((s_236 (nth 2 a_234))) s_236))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_239)
  (cond
    ((and (consp a_239) (eq (car a_239) 'model)) (let* ((s_240 (nth 1 a_239))) s_240))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.moving (a_243)
  (cond
    ((and (consp a_243) (eq (car a_243) 'model)) (let* ((s_246 (nth 3 a_243))) s_246))
    (t (error "bottega: Model.moving has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_247)
  (cond
    ((and (consp a_247) (eq (car a_247) 'model)) (let* ((s_249 (nth 2 a_247))) s_249))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'to-do)) "to-do")
    ((and (consp a_251) (eq (car a_251) 'in-progress)) "in-progress")
    ((and (consp a_251) (eq (car a_251) 'in-review)) "in-review")
    ((and (consp a_251) (eq (car a_251) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_252)
  (cond
    ((and (consp a_252) (eq (car a_252) 'transition)) (let* ((s_253 (nth 1 a_252))) s_253))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_256)
  (cond
    ((and (consp a_256) (eq (car a_256) 'transition)) (let* ((s_258 (nth 2 a_256))) s_258))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_260 a_261 a_262)
  (cond
    (a_260 (let* ((s_264 a_261)) (funcall s_264 (list 'tt))))
    ((not a_260) (let* ((s_268 a_262)) (funcall s_268 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_269 a_270)
  (cond
    ((null a_270) nil)
    ((consp a_270)
      (let* ((s_274 a_269) (s_275 (car a_270)) (s_276 (cdr a_270)))
        (if (funcall s_274 s_275)
          (cons s_275 (scalpello-jira-core--filter s_274 s_276))
          (scalpello-jira-core--filter s_274 s_276))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_277 a_278)
  (let* ((s_279 a_277) (s_280 a_278))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_279 s_280))))

(defun scalpello-jira-core--from-list/match2656 (_a_281 a_282)
  (cond
    ((null a_282) (list 'not-understood "the list of issues"))
    ((consp a_282) (let* ((s_285 (car a_282))) (list 'arrived s_285)))
    (t (error "bottega: from-list/match2656 has no case for these arguments"))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--map (a_288 a_289)
  (cond
    ((null a_289) nil)
    ((consp a_289)
      (let* ((s_295 a_288) (s_296 (car a_289)) (s_297 (cdr a_289)))
        (cons (funcall s_295 s_296) (scalpello-jira-core--map s_295 s_297))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--∸ (a_299 a_300) (max 0 (- a_299 a_300)))

(defun scalpello-jira-core--substring (s a b)
  (let* ((n (length s)) (a (min a n))) (substring s a (max a (min b n)))))

(defun scalpello-jira-core--rows-of-issue/match3127 (a_304 _a_305 a_306)
  (cond
    ((null a_306) nil)
    ((consp a_306)
      (let* ((s_309 a_304) (s_311 (car a_306)))
        (if (scalpello-jira-core--same? s_311 (scalpello-jira-core-Issue.id s_309))
          (cons
            (list
              'row
              (scalpello-jira-core--concat s_311 "/description")
              (scalpello-jira-core--concat
                "      "
                (scalpello-jira-core-Issue.description s_309))
              nil)
            nil)
          nil)))
    (t (error "bottega: rows-of-issue/match3127 has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_312 a_313)
  (cond
    ((null a_312) (let* ((s_315 a_313)) s_315))
    ((consp a_312)
      (let* ((s_317 (car a_312)) (s_318 (cdr a_312)) (s_319 a_313))
        (cons s_317 (scalpello-jira-core--++ s_318 s_319))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_322)
  (cond (a_322 nil) ((not a_322) t) (t (error "bottega: not has no case for these arguments"))))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
