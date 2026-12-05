;;; scalpello-jira-core.el --- compiled by bottega from jira.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit jira.rkt and compile it again with
;;   racket -l bottega/elisp -- jira.rkt scalpello-jira-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   at-start-up : (≡ (session jira fake-jira nil) "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README")
;;   one-opened : (≡ (session jira fake-jira (:: (open "AV-2") nil)) "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\n    The sphere sticks out of the block.\nAV-3  done         Write the README")
;;   one-moved : (≡ (session jira fake-jira (:: (move "AV-1") nil)) "My issues\nAV-1  in progress  The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» AV-1: now «in progress»")
;;   no-skipping : (≡ (session jira stubborn-jira (:: (move "AV-1") nil)) "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» from «to do» one cannot go to «done»")
;;   done-stays-done : (≡ (session jira fake-jira (:: (move "AV-3") nil)) "My issues\nAV-1  to do        The site does not build\nAV-2  in progress  The logo is crooked\nAV-3  done         Write the README\n» AV-3 is «done»: it does not move any more")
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
    (scalpello-jira-core--from-list/match4200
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
    (if (scalpello-jira-core--same? s_58 "reload")
      (list 'reload)
      (if (scalpello-jira-core--same? s_58 "list")
        (scalpello-jira-core-from-list s_59)
        (if (scalpello-jira-core--same? s_58 "choice")
          (scalpello-jira-core-from-choice s_59)
          (if (scalpello-jira-core--same? s_58 "moved")
            (scalpello-jira-core-from-moved s_59)
            (list 'not-understood s_58)))))))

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

(defun scalpello-jira-core-status-tone (a_156)
  (cond ((and (consp a_156) (eq (car a_156) 'done)) (list 'good)) (t (list 'neutral))))

(defun scalpello-jira-core-issue-entry (a_158)
  (let* ((s_159 a_158))
    (list
      'entry
      (list
        'item
        (scalpello-jira-core-Issue.id s_159)
        (cons
          (scalpello-jira-core--plain (scalpello-jira-core-Issue.id s_159))
          (cons
            (scalpello-jira-core--toned
              (scalpello-jira-core-status-tone (scalpello-jira-core-Issue.status s_159))
              (scalpello-jira-core-name-of (scalpello-jira-core-Issue.status s_159)))
            (cons (scalpello-jira-core--plain (scalpello-jira-core-Issue.title s_159)) nil)))
        (cons
          (list 'action "RET" "open" (list 'open (scalpello-jira-core-Issue.id s_159)))
          (cons (list 'action "s" "move" (list 'move (scalpello-jira-core-Issue.id s_159))) nil)))
      (cons
        (list
          'item
          (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_159) "/description")
          (cons (scalpello-jira-core--plain (scalpello-jira-core-Issue.description s_159)) nil)
          nil)
        nil))))

(defun scalpello-jira-core-view (a_160)
  (let* ((s_161 a_160))
    (list
      'layout
      (cons
        (list 'heading (scalpello-jira-core--plain "My issues"))
        (cons
          (list
            'table
            nil
            (scalpello-jira-core--map
              (lambda (a_162) (scalpello-jira-core-issue-entry a_162))
              (scalpello-jira-core-Model.items s_161))
            (scalpello-jira-core-Model.opened s_161))
          nil))
      nil)))

(defun scalpello-jira-core-listening (_a_163)
  (cons (scalpello-jira-core--on-revert "reload") nil))

(defun scalpello-jira-core-render (a_165)
  (let* ((s_166 a_165)) (scalpello-jira-core--lay-out (scalpello-jira-core-view s_166))))

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (list 'call "list" "jira/list" nil) nil))
    (lambda (a_167) (lambda (a_168) (scalpello-jira-core-update a_167 a_168)))
    (lambda (a_169) (scalpello-jira-core-render a_169))
    (lambda (a_170) (lambda (a_171) (scalpello-jira-core-from-world a_170 a_171)))
    (lambda (a_172) (scalpello-jira-core-listening a_172))))

(defun scalpello-jira-core-entry (a_173 a_174 a_175 a_176)
  (let* ((s_177 a_173) (s_178 a_174) (s_179 a_175) (s_180 a_176))
    (list
      'cell
      (list 'text s_177)
      (list
        'cell
        (list 'text s_178)
        (list 'cell (list 'text s_179) (list 'cell (list 'text s_180) (list 'none)))))))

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

(defun scalpello-jira-core-confirm (a_181)
  (cond
    ((and (consp a_181) (consp (cdr a_181)) (null (cdr (cdr a_181))))
      (let* ((s_182 (car a_181)) (s_183 (car (cdr a_181))))
        (list (list 'cell (list 'text s_182) (list 'cell (list 'text s_183) (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_185)
  (cond
    ((null a_185) nil)
    ((consp a_185) (let* ((s_186 (car a_185))) (list (list 'text s_186))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_188)
  (cond
    ((and (consp a_188) (eq (car a_188) 'call))
      (let* ((s_190 (nth 2 a_188)) (s_191 (nth 3 a_188)))
        (if (scalpello-jira-core--same? s_190 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_190 "jira/move")
            (scalpello-jira-core-confirm s_191)
            nil))))
    ((and (consp a_188) (eq (car a_188) 'ask))
      (let* ((s_194 (nth 3 a_188))) (scalpello-jira-core-first-choice s_194)))
    ((and (consp a_188) (eq (car a_188) 'say)) nil)
    (t (error "bottega: fake-jira has no case for these arguments"))))

(defun scalpello-jira-core-stubborn-jira (a_196)
  (cond
    ((and (consp a_196) (eq (car a_196) 'ask)) (list (list 'text "done")))
    (t (let* ((s_200 a_196)) (scalpello-jira-core-fake-jira s_200)))))

(defun scalpello-jira-core-Issue.description (a_201)
  (cond
    ((and (consp a_201) (eq (car a_201) 'issue)) (let* ((s_205 (nth 4 a_201))) s_205))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_206)
  (cond
    ((and (consp a_206) (eq (car a_206) 'issue)) (let* ((s_207 (nth 1 a_206))) s_207))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_211)
  (cond
    ((and (consp a_211) (eq (car a_211) 'issue)) (let* ((s_214 (nth 3 a_211))) s_214))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_216)
  (cond
    ((and (consp a_216) (eq (car a_216) 'issue)) (let* ((s_218 (nth 2 a_216))) s_218))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_221)
  (cond
    ((and (consp a_221) (eq (car a_221) 'model)) (let* ((s_222 (nth 1 a_221))) s_222))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.moving (a_225)
  (cond
    ((and (consp a_225) (eq (car a_225) 'model)) (let* ((s_228 (nth 3 a_225))) s_228))
    (t (error "bottega: Model.moving has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_229)
  (cond
    ((and (consp a_229) (eq (car a_229) 'model)) (let* ((s_231 (nth 2 a_229))) s_231))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_233)
  (cond
    ((and (consp a_233) (eq (car a_233) 'to-do)) "to-do")
    ((and (consp a_233) (eq (car a_233) 'in-progress)) "in-progress")
    ((and (consp a_233) (eq (car a_233) 'in-review)) "in-review")
    ((and (consp a_233) (eq (car a_233) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_234)
  (cond
    ((and (consp a_234) (eq (car a_234) 'transition)) (let* ((s_235 (nth 1 a_234))) s_235))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_238)
  (cond
    ((and (consp a_238) (eq (car a_238) 'transition)) (let* ((s_240 (nth 2 a_238))) s_240))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_242 a_243 a_244)
  (cond
    (a_242 (let* ((s_246 a_243)) (funcall s_246 (list 'tt))))
    ((not a_242) (let* ((s_250 a_244)) (funcall s_250 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_251 a_252)
  (cond
    ((null a_252) nil)
    ((consp a_252)
      (let* ((s_256 a_251) (s_257 (car a_252)) (s_258 (cdr a_252)))
        (if (funcall s_256 s_257)
          (cons s_257 (scalpello-jira-core--filter s_256 s_258))
          (scalpello-jira-core--filter s_256 s_258))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_259 a_260)
  (let* ((s_261 a_259) (s_262 a_260))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_261 s_262))))

(defun scalpello-jira-core--all-of (a_263 a_264)
  (cond
    ((and (consp a_264) (eq (car a_264) 'none)) (list nil))
    ((and (consp a_264) (eq (car a_264) 'cell))
      (let* ((s_268 a_263) (s_269 (nth 1 a_264)) (s_270 (nth 2 a_264)))
        (scalpello-jira-core--together
          (funcall s_268 s_269)
          (scalpello-jira-core--all-of s_268 s_270))))
    (t nil)))

(defun scalpello-jira-core--from-list/match4200 (_a_274 a_275)
  (cond
    ((null a_275) (list 'not-understood "the list of issues"))
    ((consp a_275) (let* ((s_278 (car a_275))) (list 'arrived s_278)))
    (t (error "bottega: from-list/match4200 has no case for these arguments"))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--map (a_281 a_282)
  (cond
    ((null a_282) nil)
    ((consp a_282)
      (let* ((s_288 a_281) (s_289 (car a_282)) (s_290 (cdr a_282)))
        (cons (funcall s_288 s_289) (scalpello-jira-core--map s_288 s_290))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--toggle (a_291 a_292)
  (cond
    ((null a_292) (let* ((s_293 a_291)) (list s_293)))
    ((consp a_292)
      (let* ((s_294 a_291) (s_295 (car a_292)))
        (if (scalpello-jira-core--same? s_295 s_294) nil (list s_294))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core--plain (a_296)
  (let* ((s_297 a_296)) (list 'span (list 'neutral) s_297)))

(defun scalpello-jira-core--toned (a_298 a_299)
  (let* ((s_300 a_298) (s_301 a_299)) (list 'span s_300 s_301)))

(defun scalpello-jira-core--on-revert (a_302)
  (let* ((s_303 a_302)) (list 'listen s_303 "emacs/revert" nil)))

(defun scalpello-jira-core--lay-out (a_304)
  (let* ((s_306 a_304))
    (list
      'page
      (scalpello-jira-core--lay-blocks (scalpello-jira-core--Layout.blocks s_306))
      (scalpello-jira-core--Layout.anywhere s_306))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_309)
  (cond (a_309 nil) ((not a_309) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_310 a_311)
  (cond
    ((and (consp a_310) (consp a_311))
      (let* ((s_313 (car a_310)) (s_314 (car a_311))) (list (cons s_313 s_314))))
    (t nil)))

(defun scalpello-jira-core--Layout.blocks (a_318)
  (cond
    ((and (consp a_318) (eq (car a_318) 'layout)) (let* ((s_320 (nth 1 a_318))) s_320))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-jira-core--lay-blocks (a_322)
  (cond
    ((null a_322) nil)
    ((consp a_322)
      (let* ((s_325 (car a_322)) (s_326 (cdr a_322)))
        (scalpello-jira-core--++
          (scalpello-jira-core--lay-block s_325)
          (scalpello-jira-core--lay-blocks s_326))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-jira-core--Layout.anywhere (a_327)
  (cond
    ((and (consp a_327) (eq (car a_327) 'layout)) (let* ((s_330 (nth 2 a_327))) s_330))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-jira-core--lay-block (a_331)
  (cond
    ((and (consp a_331) (eq (car a_331) 'heading))
      (let* ((s_333 (nth 1 a_331)))
        (cons (list 'laid (list 'heading-line) nil (cons s_333 nil) nil) nil)))
    ((and (consp a_331) (eq (car a_331) 'note))
      (let* ((s_335 (nth 1 a_331)))
        (cons (list 'laid (list 'note-line) nil (cons s_335 nil) nil) nil)))
    ((and (consp a_331) (eq (car a_331) 'table))
      (let* ((s_337 (nth 1 a_331)) (s_338 (nth 2 a_331)) (s_339 (nth 3 a_331)))
        (scalpello-jira-core--++
          (scalpello-jira-core--header-if
            (scalpello-jira-core--none-left? s_337)
            (scalpello-jira-core--fill
              (scalpello-jira-core--widen
                (scalpello-jira-core--widths (scalpello-jira-core--items-of s_338))
                (scalpello-jira-core--lengths s_337))
              s_337))
          (scalpello-jira-core--lay-entries
            (scalpello-jira-core--widen
              (scalpello-jira-core--widths (scalpello-jira-core--items-of s_338))
              (scalpello-jira-core--lengths s_337))
            s_339
            s_338))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_340 a_341)
  (cond
    ((null a_340) (let* ((s_343 a_341)) s_343))
    ((consp a_340)
      (let* ((s_345 (car a_340)) (s_346 (cdr a_340)) (s_347 a_341))
        (cons s_345 (scalpello-jira-core--++ s_346 s_347))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--none-left? (a_348)
  (cond
    ((null a_348) t)
    ((consp a_348) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-jira-core--items-of (a_351)
  (cond
    ((null a_351) nil)
    ((consp a_351)
      (let* ((s_354 (car a_351)) (s_355 (cdr a_351)))
        (cons (scalpello-jira-core--Entry.item s_354) (scalpello-jira-core--items-of s_355))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-jira-core--widths (a_356)
  (cond
    ((null a_356) nil)
    ((consp a_356)
      (let* ((s_359 (car a_356)) (s_360 (cdr a_356)))
        (scalpello-jira-core--widen
          (scalpello-jira-core--widths s_360)
          (scalpello-jira-core--lengths (scalpello-jira-core--Item.cells s_359)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-jira-core--lengths (a_361)
  (cond
    ((null a_361) nil)
    ((consp a_361)
      (let* ((s_362 (car a_361)) (s_363 (cdr a_361)))
        (cons
          (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_362))
          (scalpello-jira-core--lengths s_363))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-jira-core--widen (a_364 a_365)
  (cond
    ((null a_364) (let* ((s_366 a_365)) s_366))
    ((and (consp a_364) (null a_365))
      (let* ((s_367 (car a_364)) (s_368 (cdr a_364))) (cons s_367 s_368)))
    ((and (consp a_364) (consp a_365))
      (let* ((s_369 (car a_364)) (s_370 (cdr a_364)) (s_371 (car a_365)) (s_372 (cdr a_365)))
        (cons
          (scalpello-jira-core--larger s_369 s_371)
          (scalpello-jira-core--widen s_370 s_372))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-jira-core--fill (a_373 a_374)
  (cond
    ((null a_374) nil)
    ((consp a_374)
      (let* ((s_376 a_373) (s_377 (car a_374)) (s_378 (cdr a_374)))
        (cons
          (scalpello-jira-core--filled
            (scalpello-jira-core--none-left? s_378)
            (scalpello-jira-core--first-width s_376)
            s_377)
          (scalpello-jira-core--fill (scalpello-jira-core--other-widths s_376) s_378))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-jira-core--header-if (a_379 a_380)
  (cond
    (a_379 nil)
    ((not a_379)
      (let* ((s_384 a_380)) (cons (list 'laid (list 'header-line) nil s_384 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-jira-core--lay-entries (a_385 a_386 a_387)
  (cond
    ((null a_387) nil)
    ((consp a_387)
      (let* ((s_392 a_385) (s_393 a_386) (s_394 (car a_387)) (s_395 (cdr a_387)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_394)))
            (scalpello-jira-core--fill
              s_392
              (scalpello-jira-core--Item.cells (scalpello-jira-core--Entry.item s_394)))
            (scalpello-jira-core--Item.actions (scalpello-jira-core--Entry.item s_394)))
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--open?
                (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_394))
                s_393)
              (scalpello-jira-core--Entry.details s_394))
            (scalpello-jira-core--lay-entries s_392 s_393 s_395)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-jira-core--Entry.item (a_396)
  (cond
    ((and (consp a_396) (eq (car a_396) 'entry)) (let* ((s_398 (nth 1 a_396))) s_398))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-jira-core--Item.cells (a_400)
  (cond
    ((and (consp a_400) (eq (car a_400) 'item)) (let* ((s_403 (nth 2 a_400))) s_403))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-jira-core--Span.text (a_405)
  (cond
    ((and (consp a_405) (eq (car a_405) 'span)) (let* ((s_407 (nth 2 a_405))) s_407))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--larger (a_409 a_410)
  (let* ((s_411 a_409) (s_412 a_410)) (if (scalpello-jira-core--≤? s_411 s_412) s_412 s_411)))

(defun scalpello-jira-core--first-width (a_413)
  (cond
    ((null a_413) 0)
    ((consp a_413) (let* ((s_414 (car a_413))) s_414))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-jira-core--filled (a_416 a_417 a_418)
  (cond
    (a_416 (let* ((s_420 a_418)) s_420))
    ((not a_416)
      (let* ((s_421 a_417) (s_422 a_418))
        (list
          'span
          (scalpello-jira-core--Span.tone s_422)
          (scalpello-jira-core--concat
            (scalpello-jira-core--Span.text s_422)
            (scalpello-jira-core--spaces
              (scalpello-jira-core--+
                (scalpello-jira-core--gap)
                (scalpello-jira-core--∸
                  s_421
                  (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_422)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-jira-core--other-widths (a_423)
  (cond
    ((null a_423) nil)
    ((consp a_423) (let* ((s_425 (cdr a_423))) s_425))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-jira-core--Item.id (a_426)
  (cond
    ((and (consp a_426) (eq (car a_426) 'item)) (let* ((s_428 (nth 1 a_426))) s_428))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-jira-core--Item.actions (a_431)
  (cond
    ((and (consp a_431) (eq (car a_431) 'item)) (let* ((s_435 (nth 3 a_431))) s_435))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-jira-core--open? (a_436 a_437)
  (cond
    ((null a_437) nil)
    ((consp a_437)
      (let* ((s_439 a_436) (s_440 (car a_437))) (scalpello-jira-core--same? s_440 s_439)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-jira-core--Entry.details (a_441)
  (cond
    ((and (consp a_441) (eq (car a_441) 'entry)) (let* ((s_444 (nth 2 a_441))) s_444))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_445 a_446)
  (cond
    (a_445
      (let* ((s_448 a_446))
        (scalpello-jira-core--lay-details (scalpello-jira-core--widths s_448) s_448)))
    ((not a_445) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--≤? (a_451 a_452) (<= a_451 a_452))

(defun scalpello-jira-core--Span.tone (a_453)
  (cond
    ((and (consp a_453) (eq (car a_453) 'span)) (let* ((s_454 (nth 1 a_453))) s_454))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-jira-core--gap () 2)

(defun scalpello-jira-core--∸ (a_456 a_457) (max 0 (- a_456 a_457)))

(defun scalpello-jira-core--+ (a_458 a_459) (+ a_458 a_459))

(defun scalpello-jira-core--spaces (a_460)
  (cond
    ((eql a_460 0) "")
    ((> a_460 0)
      (let* ((s_461 (1- a_460)))
        (scalpello-jira-core--concat " " (scalpello-jira-core--spaces s_461))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-jira-core--lay-details (a_462 a_463)
  (cond
    ((null a_463) nil)
    ((consp a_463)
      (let* ((s_467 a_462) (s_468 (car a_463)) (s_469 (cdr a_463)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-jira-core--Item.id s_468))
            (cons
              (scalpello-jira-core--indent)
              (scalpello-jira-core--fill s_467 (scalpello-jira-core--Item.cells s_468)))
            (scalpello-jira-core--Item.actions s_468))
          (scalpello-jira-core--lay-details s_467 s_469))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-jira-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
