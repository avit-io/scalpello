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
    (scalpello-jira-core--from-list/match4108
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
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-jira-core-render (a_163)
  (let* ((s_164 a_163)) (scalpello-jira-core--lay-out (scalpello-jira-core-view s_164))))

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (list 'call "list" "jira/list" nil) nil))
    (lambda (a_165) (lambda (a_166) (scalpello-jira-core-update a_165 a_166)))
    (lambda (a_167) (scalpello-jira-core-render a_167))
    (lambda (a_168) (lambda (a_169) (scalpello-jira-core-from-world a_168 a_169)))))

(defun scalpello-jira-core-entry (a_170 a_171 a_172 a_173)
  (let* ((s_174 a_170) (s_175 a_171) (s_176 a_172) (s_177 a_173))
    (list
      'cell
      (list 'text s_174)
      (list
        'cell
        (list 'text s_175)
        (list 'cell (list 'text s_176) (list 'cell (list 'text s_177) (list 'none)))))))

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

(defun scalpello-jira-core-confirm (a_178)
  (cond
    ((and (consp a_178) (consp (cdr a_178)) (null (cdr (cdr a_178))))
      (let* ((s_179 (car a_178)) (s_180 (car (cdr a_178))))
        (list (list 'cell (list 'text s_179) (list 'cell (list 'text s_180) (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_182)
  (cond
    ((null a_182) nil)
    ((consp a_182) (let* ((s_183 (car a_182))) (list (list 'text s_183))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_185)
  (cond
    ((and (consp a_185) (eq (car a_185) 'call))
      (let* ((s_187 (nth 2 a_185)) (s_188 (nth 3 a_185)))
        (if (scalpello-jira-core--same? s_187 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_187 "jira/move")
            (scalpello-jira-core-confirm s_188)
            nil))))
    ((and (consp a_185) (eq (car a_185) 'ask))
      (let* ((s_191 (nth 3 a_185))) (scalpello-jira-core-first-choice s_191)))
    ((and (consp a_185) (eq (car a_185) 'say)) nil)
    (t (error "bottega: fake-jira has no case for these arguments"))))

(defun scalpello-jira-core-stubborn-jira (a_193)
  (cond
    ((and (consp a_193) (eq (car a_193) 'ask)) (list (list 'text "done")))
    (t (let* ((s_197 a_193)) (scalpello-jira-core-fake-jira s_197)))))

(defun scalpello-jira-core-Issue.description (a_198)
  (cond
    ((and (consp a_198) (eq (car a_198) 'issue)) (let* ((s_202 (nth 4 a_198))) s_202))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_203)
  (cond
    ((and (consp a_203) (eq (car a_203) 'issue)) (let* ((s_204 (nth 1 a_203))) s_204))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_208)
  (cond
    ((and (consp a_208) (eq (car a_208) 'issue)) (let* ((s_211 (nth 3 a_208))) s_211))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_213)
  (cond
    ((and (consp a_213) (eq (car a_213) 'issue)) (let* ((s_215 (nth 2 a_213))) s_215))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_218)
  (cond
    ((and (consp a_218) (eq (car a_218) 'model)) (let* ((s_219 (nth 1 a_218))) s_219))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.moving (a_222)
  (cond
    ((and (consp a_222) (eq (car a_222) 'model)) (let* ((s_225 (nth 3 a_222))) s_225))
    (t (error "bottega: Model.moving has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_226)
  (cond
    ((and (consp a_226) (eq (car a_226) 'model)) (let* ((s_228 (nth 2 a_226))) s_228))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_230)
  (cond
    ((and (consp a_230) (eq (car a_230) 'to-do)) "to-do")
    ((and (consp a_230) (eq (car a_230) 'in-progress)) "in-progress")
    ((and (consp a_230) (eq (car a_230) 'in-review)) "in-review")
    ((and (consp a_230) (eq (car a_230) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_231)
  (cond
    ((and (consp a_231) (eq (car a_231) 'transition)) (let* ((s_232 (nth 1 a_231))) s_232))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_235)
  (cond
    ((and (consp a_235) (eq (car a_235) 'transition)) (let* ((s_237 (nth 2 a_235))) s_237))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_239 a_240 a_241)
  (cond
    (a_239 (let* ((s_243 a_240)) (funcall s_243 (list 'tt))))
    ((not a_239) (let* ((s_247 a_241)) (funcall s_247 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_248 a_249)
  (cond
    ((null a_249) nil)
    ((consp a_249)
      (let* ((s_253 a_248) (s_254 (car a_249)) (s_255 (cdr a_249)))
        (if (funcall s_253 s_254)
          (cons s_254 (scalpello-jira-core--filter s_253 s_255))
          (scalpello-jira-core--filter s_253 s_255))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_256 a_257)
  (let* ((s_258 a_256) (s_259 a_257))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_258 s_259))))

(defun scalpello-jira-core--all-of (a_260 a_261)
  (cond
    ((and (consp a_261) (eq (car a_261) 'none)) (list nil))
    ((and (consp a_261) (eq (car a_261) 'cell))
      (let* ((s_265 a_260) (s_266 (nth 1 a_261)) (s_267 (nth 2 a_261)))
        (scalpello-jira-core--together
          (funcall s_265 s_266)
          (scalpello-jira-core--all-of s_265 s_267))))
    (t nil)))

(defun scalpello-jira-core--from-list/match4108 (_a_271 a_272)
  (cond
    ((null a_272) (list 'not-understood "the list of issues"))
    ((consp a_272) (let* ((s_275 (car a_272))) (list 'arrived s_275)))
    (t (error "bottega: from-list/match4108 has no case for these arguments"))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--map (a_278 a_279)
  (cond
    ((null a_279) nil)
    ((consp a_279)
      (let* ((s_285 a_278) (s_286 (car a_279)) (s_287 (cdr a_279)))
        (cons (funcall s_285 s_286) (scalpello-jira-core--map s_285 s_287))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--toggle (a_288 a_289)
  (cond
    ((null a_289) (let* ((s_290 a_288)) (list s_290)))
    ((consp a_289)
      (let* ((s_291 a_288) (s_292 (car a_289)))
        (if (scalpello-jira-core--same? s_292 s_291) nil (list s_291))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core--plain (a_293)
  (let* ((s_294 a_293)) (list 'span (list 'neutral) s_294)))

(defun scalpello-jira-core--toned (a_295 a_296)
  (let* ((s_297 a_295) (s_298 a_296)) (list 'span s_297 s_298)))

(defun scalpello-jira-core--lay-out (a_299)
  (let* ((s_301 a_299))
    (list
      'page
      (scalpello-jira-core--lay-blocks (scalpello-jira-core--Layout.blocks s_301))
      (scalpello-jira-core--Layout.anywhere s_301))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_304)
  (cond (a_304 nil) ((not a_304) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_305 a_306)
  (cond
    ((and (consp a_305) (consp a_306))
      (let* ((s_308 (car a_305)) (s_309 (car a_306))) (list (cons s_308 s_309))))
    (t nil)))

(defun scalpello-jira-core--Layout.blocks (a_313)
  (cond
    ((and (consp a_313) (eq (car a_313) 'layout)) (let* ((s_315 (nth 1 a_313))) s_315))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-jira-core--lay-blocks (a_317)
  (cond
    ((null a_317) nil)
    ((consp a_317)
      (let* ((s_320 (car a_317)) (s_321 (cdr a_317)))
        (scalpello-jira-core--++
          (scalpello-jira-core--lay-block s_320)
          (scalpello-jira-core--lay-blocks s_321))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-jira-core--Layout.anywhere (a_322)
  (cond
    ((and (consp a_322) (eq (car a_322) 'layout)) (let* ((s_325 (nth 2 a_322))) s_325))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-jira-core--lay-block (a_326)
  (cond
    ((and (consp a_326) (eq (car a_326) 'heading))
      (let* ((s_328 (nth 1 a_326)))
        (cons (list 'laid (list 'heading-line) nil (cons s_328 nil) nil) nil)))
    ((and (consp a_326) (eq (car a_326) 'note))
      (let* ((s_330 (nth 1 a_326)))
        (cons (list 'laid (list 'note-line) nil (cons s_330 nil) nil) nil)))
    ((and (consp a_326) (eq (car a_326) 'table))
      (let* ((s_332 (nth 1 a_326)) (s_333 (nth 2 a_326)) (s_334 (nth 3 a_326)))
        (scalpello-jira-core--++
          (scalpello-jira-core--header-if
            (scalpello-jira-core--none-left? s_332)
            (scalpello-jira-core--fill
              (scalpello-jira-core--widen
                (scalpello-jira-core--widths (scalpello-jira-core--items-of s_333))
                (scalpello-jira-core--lengths s_332))
              s_332))
          (scalpello-jira-core--lay-entries
            (scalpello-jira-core--widen
              (scalpello-jira-core--widths (scalpello-jira-core--items-of s_333))
              (scalpello-jira-core--lengths s_332))
            s_334
            s_333))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_335 a_336)
  (cond
    ((null a_335) (let* ((s_338 a_336)) s_338))
    ((consp a_335)
      (let* ((s_340 (car a_335)) (s_341 (cdr a_335)) (s_342 a_336))
        (cons s_340 (scalpello-jira-core--++ s_341 s_342))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--none-left? (a_343)
  (cond
    ((null a_343) t)
    ((consp a_343) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-jira-core--items-of (a_346)
  (cond
    ((null a_346) nil)
    ((consp a_346)
      (let* ((s_349 (car a_346)) (s_350 (cdr a_346)))
        (cons (scalpello-jira-core--Entry.item s_349) (scalpello-jira-core--items-of s_350))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-jira-core--widths (a_351)
  (cond
    ((null a_351) nil)
    ((consp a_351)
      (let* ((s_354 (car a_351)) (s_355 (cdr a_351)))
        (scalpello-jira-core--widen
          (scalpello-jira-core--widths s_355)
          (scalpello-jira-core--lengths (scalpello-jira-core--Item.cells s_354)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-jira-core--lengths (a_356)
  (cond
    ((null a_356) nil)
    ((consp a_356)
      (let* ((s_357 (car a_356)) (s_358 (cdr a_356)))
        (cons
          (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_357))
          (scalpello-jira-core--lengths s_358))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-jira-core--widen (a_359 a_360)
  (cond
    ((null a_359) (let* ((s_361 a_360)) s_361))
    ((and (consp a_359) (null a_360))
      (let* ((s_362 (car a_359)) (s_363 (cdr a_359))) (cons s_362 s_363)))
    ((and (consp a_359) (consp a_360))
      (let* ((s_364 (car a_359)) (s_365 (cdr a_359)) (s_366 (car a_360)) (s_367 (cdr a_360)))
        (cons
          (scalpello-jira-core--larger s_364 s_366)
          (scalpello-jira-core--widen s_365 s_367))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-jira-core--fill (a_368 a_369)
  (cond
    ((null a_369) nil)
    ((consp a_369)
      (let* ((s_371 a_368) (s_372 (car a_369)) (s_373 (cdr a_369)))
        (cons
          (scalpello-jira-core--filled
            (scalpello-jira-core--none-left? s_373)
            (scalpello-jira-core--first-width s_371)
            s_372)
          (scalpello-jira-core--fill (scalpello-jira-core--other-widths s_371) s_373))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-jira-core--header-if (a_374 a_375)
  (cond
    (a_374 nil)
    ((not a_374)
      (let* ((s_379 a_375)) (cons (list 'laid (list 'header-line) nil s_379 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-jira-core--lay-entries (a_380 a_381 a_382)
  (cond
    ((null a_382) nil)
    ((consp a_382)
      (let* ((s_387 a_380) (s_388 a_381) (s_389 (car a_382)) (s_390 (cdr a_382)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_389)))
            (scalpello-jira-core--fill
              s_387
              (scalpello-jira-core--Item.cells (scalpello-jira-core--Entry.item s_389)))
            (scalpello-jira-core--Item.actions (scalpello-jira-core--Entry.item s_389)))
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--open?
                (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_389))
                s_388)
              (scalpello-jira-core--Entry.details s_389))
            (scalpello-jira-core--lay-entries s_387 s_388 s_390)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-jira-core--Entry.item (a_391)
  (cond
    ((and (consp a_391) (eq (car a_391) 'entry)) (let* ((s_393 (nth 1 a_391))) s_393))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-jira-core--Item.cells (a_395)
  (cond
    ((and (consp a_395) (eq (car a_395) 'item)) (let* ((s_398 (nth 2 a_395))) s_398))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-jira-core--Span.text (a_400)
  (cond
    ((and (consp a_400) (eq (car a_400) 'span)) (let* ((s_402 (nth 2 a_400))) s_402))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--larger (a_404 a_405)
  (let* ((s_406 a_404) (s_407 a_405)) (if (scalpello-jira-core--≤? s_406 s_407) s_407 s_406)))

(defun scalpello-jira-core--first-width (a_408)
  (cond
    ((null a_408) 0)
    ((consp a_408) (let* ((s_409 (car a_408))) s_409))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-jira-core--filled (a_411 a_412 a_413)
  (cond
    (a_411 (let* ((s_415 a_413)) s_415))
    ((not a_411)
      (let* ((s_416 a_412) (s_417 a_413))
        (list
          'span
          (scalpello-jira-core--Span.tone s_417)
          (scalpello-jira-core--concat
            (scalpello-jira-core--Span.text s_417)
            (scalpello-jira-core--spaces
              (scalpello-jira-core--+
                (scalpello-jira-core--gap)
                (scalpello-jira-core--∸
                  s_416
                  (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_417)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-jira-core--other-widths (a_418)
  (cond
    ((null a_418) nil)
    ((consp a_418) (let* ((s_420 (cdr a_418))) s_420))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-jira-core--Item.id (a_421)
  (cond
    ((and (consp a_421) (eq (car a_421) 'item)) (let* ((s_423 (nth 1 a_421))) s_423))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-jira-core--Item.actions (a_426)
  (cond
    ((and (consp a_426) (eq (car a_426) 'item)) (let* ((s_430 (nth 3 a_426))) s_430))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-jira-core--open? (a_431 a_432)
  (cond
    ((null a_432) nil)
    ((consp a_432)
      (let* ((s_434 a_431) (s_435 (car a_432))) (scalpello-jira-core--same? s_435 s_434)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-jira-core--Entry.details (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'entry)) (let* ((s_439 (nth 2 a_436))) s_439))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_440 a_441)
  (cond
    (a_440
      (let* ((s_443 a_441))
        (scalpello-jira-core--lay-details (scalpello-jira-core--widths s_443) s_443)))
    ((not a_440) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--≤? (a_446 a_447) (<= a_446 a_447))

(defun scalpello-jira-core--Span.tone (a_448)
  (cond
    ((and (consp a_448) (eq (car a_448) 'span)) (let* ((s_449 (nth 1 a_448))) s_449))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-jira-core--gap () 2)

(defun scalpello-jira-core--∸ (a_451 a_452) (max 0 (- a_451 a_452)))

(defun scalpello-jira-core--+ (a_453 a_454) (+ a_453 a_454))

(defun scalpello-jira-core--spaces (a_455)
  (cond
    ((eql a_455 0) "")
    ((> a_455 0)
      (let* ((s_456 (1- a_455)))
        (scalpello-jira-core--concat " " (scalpello-jira-core--spaces s_456))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-jira-core--lay-details (a_457 a_458)
  (cond
    ((null a_458) nil)
    ((consp a_458)
      (let* ((s_462 a_457) (s_463 (car a_458)) (s_464 (cdr a_458)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-jira-core--Item.id s_463))
            (cons
              (scalpello-jira-core--indent)
              (scalpello-jira-core--fill s_462 (scalpello-jira-core--Item.cells s_463)))
            (scalpello-jira-core--Item.actions s_463))
          (scalpello-jira-core--lay-details s_462 s_464))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-jira-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
