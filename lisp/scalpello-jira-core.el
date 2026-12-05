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
    (scalpello-jira-core--from-list/match5865
      s_47
      (scalpello-jira-core--all-of (lambda (a_48) (scalpello-jira-core-issue-from a_48)) s_47))))

(defun scalpello-jira-core-from-moved (a_49)
  (cond
    ((and (consp a_49) (eq (car a_49) 'cell) (consp (nth 1 a_49)) (eq (car (nth 1 a_49)) 'text) (consp (nth 2 a_49)) (eq (car (nth 2 a_49)) 'cell) (consp (nth 1 (nth 2 a_49))) (eq (car (nth 1 (nth 2 a_49))) 'text) (consp (nth 2 (nth 2 a_49))) (eq (car (nth 2 (nth 2 a_49))) 'none))
      (let* ((s_50 (nth 1 (nth 1 a_49))) (s_51 (nth 1 (nth 1 (nth 2 a_49)))))
        (list 'moved s_50 s_51)))
    (t (list 'not-understood "the confirmation of the move"))))

(defun scalpello-jira-core-heard (_a_53 _a_54) (list 'reload))

(defun scalpello-jira-core-read-the-list ()
  (scalpello-jira-core--asking
    (list 'ask (list 'call "jira/list" nil))
    (lambda (a_57) (scalpello-jira-core-from-list a_57))
    (lambda (a_58) (list 'refused a_58))))

(defun scalpello-jira-core-resting (a_59) (let* ((s_60 a_59)) (list 'step s_60 nil)))

(defun scalpello-jira-core-saying (a_61 a_62)
  (let* ((s_63 a_61) (s_64 a_62)) (list 'step s_63 (cons (list 'say s_64) nil))))

(defun scalpello-jira-core-quoted (a_65)
  (let* ((s_66 a_65))
    (scalpello-jira-core--concat
      "«"
      (scalpello-jira-core--concat (scalpello-jira-core-name-of s_66) "»"))))

(defun scalpello-jira-core-ask-to-move (a_67 a_68)
  (let* ((s_69 a_67) (s_70 a_68))
    (scalpello-jira-core--as
      (lambda (a_71) (scalpello-jira-core-from-moved a_71))
      (list
        'ask
        (list
          'call
          "jira/move"
          (cons
            (list 'text (scalpello-jira-core-Issue.id s_69))
            (cons
              (list
                'text
                (scalpello-jira-core-name-of (scalpello-jira-core-Transition.to s_70)))
              nil)))))))

(defun scalpello-jira-core-if-admitted (a_72 a_73 a_74)
  (cond
    ((null a_74)
      (let* ((s_75 a_72) (s_76 a_73))
        (list
          'ret
          (list
            'refused
            (scalpello-jira-core--concat
              "from "
              (scalpello-jira-core--concat
                (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_75))
                (scalpello-jira-core--concat
                  " one cannot go to "
                  (scalpello-jira-core-quoted s_76))))))))
    ((consp a_74)
      (let* ((s_77 a_72) (s_79 (car a_74))) (scalpello-jira-core-ask-to-move s_77 s_79)))
    (t (error "bottega: if-admitted has no case for these arguments"))))

(defun scalpello-jira-core-towards (a_80 a_81 a_82)
  (cond
    ((null a_82)
      (let* ((s_84 a_81))
        (list
          'ret
          (list
            'refused
            (scalpello-jira-core--concat
              "«"
              (scalpello-jira-core--concat s_84 "» is not a status"))))))
    ((consp a_82)
      (let* ((s_85 a_80) (s_87 (car a_82)))
        (scalpello-jira-core-if-admitted
          s_85
          s_87
          (scalpello-jira-core-transition? (scalpello-jira-core-Issue.status s_85) s_87))))
    (t (error "bottega: towards has no case for these arguments"))))

(defun scalpello-jira-core-after-the-choice (a_88 a_89)
  (cond
    ((and (consp a_89) (eq (car a_89) 'text))
      (let* ((s_90 a_88) (s_91 (nth 1 a_89)))
        (scalpello-jira-core-towards s_90 s_91 (scalpello-jira-core-status-from s_91))))
    (t (list 'ret (list 'not-understood "the choice")))))

(defun scalpello-jira-core-ask-where (a_94 a_95 a_96)
  (cond
    ((null a_96)
      (let* ((s_97 a_94) (s_98 a_95))
        (scalpello-jira-core-saying
          s_97
          (scalpello-jira-core--concat
            (scalpello-jira-core-Issue.id s_98)
            (scalpello-jira-core--concat
              " is "
              (scalpello-jira-core--concat
                (scalpello-jira-core-quoted (scalpello-jira-core-Issue.status s_98))
                ": it does not move any more"))))))
    ((consp a_96)
      (let* ((s_99 a_94) (s_100 a_95) (s_101 (car a_96)) (s_102 (cdr a_96)))
        (list
          'step
          s_99
          (cons
            (list
              'perform
              (list
                'recover
                (list
                  'bind
                  (list
                    'ask
                    (list
                      'choose
                      (scalpello-jira-core--concat
                        "Move "
                        (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_100) " to"))
                      (scalpello-jira-core--map
                        (lambda (a_103) (scalpello-jira-core-name-of a_103))
                        (cons s_101 s_102))))
                  (lambda (a_104) (scalpello-jira-core-after-the-choice s_100 a_104)))
                (lambda (why_105) (list 'ret (list 'refused why_105)))))
            nil))))
    (t (error "bottega: ask-where has no case for these arguments"))))

(defun scalpello-jira-core-to-move (a_106 a_107)
  (cond
    ((null a_107) (let* ((s_108 a_106)) (scalpello-jira-core-resting s_108)))
    ((consp a_107)
      (let* ((s_109 a_106) (s_110 (car a_107)))
        (scalpello-jira-core-ask-where
          s_109
          s_110
          (scalpello-jira-core-next-statuses (scalpello-jira-core-Issue.status s_110)))))
    (t (error "bottega: to-move has no case for these arguments"))))

(defun scalpello-jira-core-with-status (a_111 a_112 a_113)
  (let* ((s_114 a_111) (s_115 a_112) (s_116 a_113))
    (if (scalpello-jira-core--same? s_114 (scalpello-jira-core-Issue.id s_116))
      (list
        'issue
        (scalpello-jira-core-Issue.id s_116)
        (scalpello-jira-core-Issue.title s_116)
        s_115
        (scalpello-jira-core-Issue.description s_116))
      s_116)))

(defun scalpello-jira-core-confirmed (a_117 a_118 a_119)
  (cond
    ((null a_119)
      (let* ((s_120 a_117))
        (scalpello-jira-core-saying s_120 "did not understand the new status")))
    ((consp a_119)
      (let* ((s_122 a_117) (s_123 a_118) (s_124 (car a_119)))
        (list
          'step
          (list
            'model
            (scalpello-jira-core--map
              (lambda (a_125) (scalpello-jira-core-with-status s_123 s_124 a_125))
              (scalpello-jira-core-Model.items s_122))
            (scalpello-jira-core-Model.opened s_122))
          (cons
            (list
              'say
              (scalpello-jira-core--concat
                s_123
                (scalpello-jira-core--concat ": now " (scalpello-jira-core-quoted s_124))))
            nil))))
    (t (error "bottega: confirmed has no case for these arguments"))))

(defun scalpello-jira-core-update (a_126 a_127)
  (cond
    ((and (consp a_127) (eq (car a_127) 'arrived))
      (let* ((s_128 a_126) (s_129 (nth 1 a_127)))
        (scalpello-jira-core-resting
          (list 'model s_129 (scalpello-jira-core-Model.opened s_128)))))
    ((and (consp a_127) (eq (car a_127) 'not-understood))
      (let* ((s_130 a_126) (s_131 (nth 1 a_127)))
        (scalpello-jira-core-saying
          s_130
          (scalpello-jira-core--concat "did not understand " s_131))))
    ((and (consp a_127) (eq (car a_127) 'refused))
      (let* ((s_132 a_126) (s_133 (nth 1 a_127))) (scalpello-jira-core-saying s_132 s_133)))
    ((and (consp a_127) (eq (car a_127) 'open))
      (let* ((s_134 a_126) (s_135 (nth 1 a_127)))
        (scalpello-jira-core-resting
          (list
            'model
            (scalpello-jira-core-Model.items s_134)
            (scalpello-jira-core--toggle s_135 (scalpello-jira-core-Model.opened s_134))))))
    ((and (consp a_127) (eq (car a_127) 'move))
      (let* ((s_136 a_126) (s_137 (nth 1 a_127)))
        (scalpello-jira-core-to-move
          s_136
          (scalpello-jira-core-find s_137 (scalpello-jira-core-Model.items s_136)))))
    ((and (consp a_127) (eq (car a_127) 'moved))
      (let* ((s_138 a_126) (s_139 (nth 1 a_127)) (s_140 (nth 2 a_127)))
        (scalpello-jira-core-confirmed s_138 s_139 (scalpello-jira-core-status-from s_140))))
    ((and (consp a_127) (eq (car a_127) 'reload))
      (let* ((s_141 a_126)) (list 'step s_141 (cons (scalpello-jira-core-read-the-list) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-jira-core-status-tone (a_142)
  (cond ((and (consp a_142) (eq (car a_142) 'done)) (list 'good)) (t (list 'neutral))))

(defun scalpello-jira-core-issue-entry (a_144)
  (let* ((s_145 a_144))
    (list
      'entry
      (list
        'item
        (scalpello-jira-core-Issue.id s_145)
        (cons
          (scalpello-jira-core--plain (scalpello-jira-core-Issue.id s_145))
          (cons
            (scalpello-jira-core--toned
              (scalpello-jira-core-status-tone (scalpello-jira-core-Issue.status s_145))
              (scalpello-jira-core-name-of (scalpello-jira-core-Issue.status s_145)))
            (cons (scalpello-jira-core--plain (scalpello-jira-core-Issue.title s_145)) nil)))
        (cons
          (list 'action "RET" "open" (list 'open (scalpello-jira-core-Issue.id s_145)))
          (cons (list 'action "s" "move" (list 'move (scalpello-jira-core-Issue.id s_145))) nil)))
      (cons
        (list
          'item
          (scalpello-jira-core--concat (scalpello-jira-core-Issue.id s_145) "/description")
          (cons (scalpello-jira-core--plain (scalpello-jira-core-Issue.description s_145)) nil)
          nil)
        nil))))

(defun scalpello-jira-core-view (a_146)
  (let* ((s_147 a_146))
    (list
      'layout
      (cons
        (list 'heading (scalpello-jira-core--plain "My issues"))
        (cons
          (list
            'table
            nil
            (scalpello-jira-core--map
              (lambda (a_148) (scalpello-jira-core-issue-entry a_148))
              (scalpello-jira-core-Model.items s_147))
            (scalpello-jira-core-Model.opened s_147))
          nil))
      nil)))

(defun scalpello-jira-core-listening (_a_149)
  (cons (scalpello-jira-core--on-revert "reload") nil))

(defun scalpello-jira-core-render (a_151)
  (let* ((s_152 a_151)) (scalpello-jira-core--lay-out (scalpello-jira-core-view s_152))))

(defun scalpello-jira-core-jira ()
  (list
    'app
    (list 'step (list 'model nil nil) (cons (scalpello-jira-core-read-the-list) nil))
    (lambda (a_153) (lambda (a_154) (scalpello-jira-core-update a_153 a_154)))
    (lambda (a_155) (scalpello-jira-core-render a_155))
    (lambda (a_156) (lambda (a_157) (scalpello-jira-core-heard a_156 a_157)))
    (lambda (a_158) (scalpello-jira-core-listening a_158))))

(defun scalpello-jira-core-entry (a_159 a_160 a_161 a_162)
  (let* ((s_163 a_159) (s_164 a_160) (s_165 a_161) (s_166 a_162))
    (list
      'cell
      (list 'text s_163)
      (list
        'cell
        (list 'text s_164)
        (list 'cell (list 'text s_165) (list 'cell (list 'text s_166) (list 'none)))))))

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

(defun scalpello-jira-core-confirm (a_167)
  (cond
    ((and (consp a_167) (consp (cdr a_167)) (null (cdr (cdr a_167))))
      (let* ((s_168 (car a_167)) (s_169 (car (cdr a_167))))
        (list (list 'cell s_168 (list 'cell s_169 (list 'none))))))
    (t nil)))

(defun scalpello-jira-core-first-choice (a_171)
  (cond
    ((null a_171) nil)
    ((consp a_171) (let* ((s_172 (car a_171))) (list (list 'text s_172))))
    (t (error "bottega: first-choice has no case for these arguments"))))

(defun scalpello-jira-core-fake-jira (a_174)
  (let* ((s_175 a_174))
    (scalpello-jira-core--given (scalpello-jira-core--fake-jira/match6558 s_175 s_175))))

(defun scalpello-jira-core-stubborn-jira (a_176)
  (cond
    ((and (consp a_176) (eq (car a_176) 'choose)) (list (list 'gives (list 'text "done"))))
    (t (let* ((s_179 a_176)) (scalpello-jira-core-fake-jira s_179)))))

(defun scalpello-jira-core-Issue.description (a_180)
  (cond
    ((and (consp a_180) (eq (car a_180) 'issue)) (let* ((s_184 (nth 4 a_180))) s_184))
    (t (error "bottega: Issue.description has no case for these arguments"))))

(defun scalpello-jira-core-Issue.id (a_185)
  (cond
    ((and (consp a_185) (eq (car a_185) 'issue)) (let* ((s_186 (nth 1 a_185))) s_186))
    (t (error "bottega: Issue.id has no case for these arguments"))))

(defun scalpello-jira-core-Issue.status (a_190)
  (cond
    ((and (consp a_190) (eq (car a_190) 'issue)) (let* ((s_193 (nth 3 a_190))) s_193))
    (t (error "bottega: Issue.status has no case for these arguments"))))

(defun scalpello-jira-core-Issue.title (a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'issue)) (let* ((s_197 (nth 2 a_195))) s_197))
    (t (error "bottega: Issue.title has no case for these arguments"))))

(defun scalpello-jira-core-Model.items (a_200)
  (cond
    ((and (consp a_200) (eq (car a_200) 'model)) (let* ((s_201 (nth 1 a_200))) s_201))
    (t (error "bottega: Model.items has no case for these arguments"))))

(defun scalpello-jira-core-Model.opened (a_203)
  (cond
    ((and (consp a_203) (eq (car a_203) 'model)) (let* ((s_205 (nth 2 a_203))) s_205))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-jira-core-Status.name (a_206)
  (cond
    ((and (consp a_206) (eq (car a_206) 'to-do)) "to-do")
    ((and (consp a_206) (eq (car a_206) 'in-progress)) "in-progress")
    ((and (consp a_206) (eq (car a_206) 'in-review)) "in-review")
    ((and (consp a_206) (eq (car a_206) 'done)) "done")
    (t (error "bottega: Status.name has no case for these arguments"))))

(defun scalpello-jira-core-Transition.from (a_207)
  (cond
    ((and (consp a_207) (eq (car a_207) 'transition)) (let* ((s_208 (nth 1 a_207))) s_208))
    (t (error "bottega: Transition.from has no case for these arguments"))))

(defun scalpello-jira-core-Transition.to (a_211)
  (cond
    ((and (consp a_211) (eq (car a_211) 'transition)) (let* ((s_213 (nth 2 a_211))) s_213))
    (t (error "bottega: Transition.to has no case for these arguments"))))

(defun scalpello-jira-core--decide (a_215 a_216 a_217)
  (cond
    (a_215 (let* ((s_219 a_216)) (funcall s_219 (list 'tt))))
    ((not a_215) (let* ((s_223 a_217)) (funcall s_223 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-jira-core--filter (a_224 a_225)
  (cond
    ((null a_225) nil)
    ((consp a_225)
      (let* ((s_229 a_224) (s_230 (car a_225)) (s_231 (cdr a_225)))
        (if (funcall s_229 s_230)
          (cons s_230 (scalpello-jira-core--filter s_229 s_231))
          (scalpello-jira-core--filter s_229 s_231))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-jira-core--same? (a_232 a_233)
  (let* ((s_234 a_232) (s_235 a_233))
    (scalpello-jira-core--not (scalpello-jira-core--distinct? s_234 s_235))))

(defun scalpello-jira-core--all-of (a_236 a_237)
  (cond
    ((and (consp a_237) (eq (car a_237) 'none)) (list nil))
    ((and (consp a_237) (eq (car a_237) 'cell))
      (let* ((s_241 a_236) (s_242 (nth 1 a_237)) (s_243 (nth 2 a_237)))
        (scalpello-jira-core--together
          (funcall s_241 s_242)
          (scalpello-jira-core--all-of s_241 s_243))))
    (t nil)))

(defun scalpello-jira-core--from-list/match5865 (_a_247 a_248)
  (cond
    ((null a_248) (list 'not-understood "the list of issues"))
    ((consp a_248) (let* ((s_251 (car a_248))) (list 'arrived s_251)))
    (t (error "bottega: from-list/match5865 has no case for these arguments"))))

(defun scalpello-jira-core--asking (a_252 a_253 a_254)
  (let* ((s_257 a_252) (s_258 a_253) (s_259 a_254))
    (list
      'perform
      (list
        'recover
        (scalpello-jira-core--as s_258 s_257)
        (lambda (why_260) (list 'ret (funcall s_259 why_260)))))))

(defun scalpello-jira-core--concat (a b) (concat a b))

(defun scalpello-jira-core--as (a_263 a_264)
  (let* ((s_267 a_263) (s_268 a_264))
    (list 'bind s_268 (lambda (a_269) (list 'ret (funcall s_267 a_269))))))

(defun scalpello-jira-core--map (a_270 a_271)
  (cond
    ((null a_271) nil)
    ((consp a_271)
      (let* ((s_277 a_270) (s_278 (car a_271)) (s_279 (cdr a_271)))
        (cons (funcall s_277 s_278) (scalpello-jira-core--map s_277 s_279))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-jira-core--toggle (a_280 a_281)
  (cond
    ((null a_281) (let* ((s_282 a_280)) (list s_282)))
    ((consp a_281)
      (let* ((s_283 a_280) (s_284 (car a_281)))
        (if (scalpello-jira-core--same? s_284 s_283) nil (list s_283))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-jira-core--plain (a_285)
  (let* ((s_286 a_285)) (list 'span (list 'neutral) s_286)))

(defun scalpello-jira-core--toned (a_287 a_288)
  (let* ((s_289 a_287) (s_290 a_288)) (list 'span s_289 s_290)))

(defun scalpello-jira-core--on-revert (a_291)
  (let* ((s_292 a_291)) (list 'listen s_292 "emacs/revert" nil)))

(defun scalpello-jira-core--lay-out (a_293)
  (let* ((s_295 a_293))
    (list
      'page
      (scalpello-jira-core--lay-blocks (scalpello-jira-core--Layout.blocks s_295))
      (scalpello-jira-core--Layout.anywhere s_295))))

(defun scalpello-jira-core--fake-jira/match6558 (_a_296 a_297)
  (cond
    ((and (consp a_297) (eq (car a_297) 'call))
      (let* ((s_299 (nth 1 a_297)) (s_300 (nth 2 a_297)))
        (if (scalpello-jira-core--same? s_299 "jira/list")
          (list (scalpello-jira-core-three-issues))
          (if (scalpello-jira-core--same? s_299 "jira/move")
            (scalpello-jira-core-confirm s_300)
            nil))))
    ((and (consp a_297) (eq (car a_297) 'choose))
      (let* ((s_303 (nth 2 a_297))) (scalpello-jira-core-first-choice s_303)))
    (t nil)))

(defun scalpello-jira-core--given (a_306)
  (cond
    ((null a_306) nil)
    ((consp a_306) (let* ((s_307 (car a_306))) (list (list 'gives s_307))))
    (t (error "bottega: given has no case for these arguments"))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_310)
  (cond (a_310 nil) ((not a_310) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_311 a_312)
  (cond
    ((and (consp a_311) (consp a_312))
      (let* ((s_314 (car a_311)) (s_315 (car a_312))) (list (cons s_314 s_315))))
    (t nil)))

(defun scalpello-jira-core--Layout.blocks (a_319)
  (cond
    ((and (consp a_319) (eq (car a_319) 'layout)) (let* ((s_321 (nth 1 a_319))) s_321))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-jira-core--lay-blocks (a_323)
  (cond
    ((null a_323) nil)
    ((consp a_323)
      (let* ((s_326 (car a_323)) (s_327 (cdr a_323)))
        (scalpello-jira-core--++
          (scalpello-jira-core--lay-block s_326)
          (scalpello-jira-core--lay-blocks s_327))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-jira-core--Layout.anywhere (a_328)
  (cond
    ((and (consp a_328) (eq (car a_328) 'layout)) (let* ((s_331 (nth 2 a_328))) s_331))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-jira-core--lay-block (a_332)
  (cond
    ((and (consp a_332) (eq (car a_332) 'heading))
      (let* ((s_334 (nth 1 a_332)))
        (cons (list 'laid (list 'heading-line) nil (cons s_334 nil) nil) nil)))
    ((and (consp a_332) (eq (car a_332) 'note))
      (let* ((s_336 (nth 1 a_332)))
        (cons (list 'laid (list 'note-line) nil (cons s_336 nil) nil) nil)))
    ((and (consp a_332) (eq (car a_332) 'table))
      (let* ((s_338 (nth 1 a_332)) (s_339 (nth 2 a_332)) (s_340 (nth 3 a_332)))
        (scalpello-jira-core--++
          (scalpello-jira-core--header-if
            (scalpello-jira-core--none-left? s_338)
            (scalpello-jira-core--fill
              (scalpello-jira-core--widen
                (scalpello-jira-core--widths (scalpello-jira-core--items-of s_339))
                (scalpello-jira-core--lengths s_338))
              s_338))
          (scalpello-jira-core--lay-entries
            (scalpello-jira-core--widen
              (scalpello-jira-core--widths (scalpello-jira-core--items-of s_339))
              (scalpello-jira-core--lengths s_338))
            s_340
            s_339))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_341 a_342)
  (cond
    ((null a_341) (let* ((s_344 a_342)) s_344))
    ((consp a_341)
      (let* ((s_346 (car a_341)) (s_347 (cdr a_341)) (s_348 a_342))
        (cons s_346 (scalpello-jira-core--++ s_347 s_348))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--none-left? (a_349)
  (cond
    ((null a_349) t)
    ((consp a_349) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-jira-core--items-of (a_352)
  (cond
    ((null a_352) nil)
    ((consp a_352)
      (let* ((s_355 (car a_352)) (s_356 (cdr a_352)))
        (cons (scalpello-jira-core--Entry.item s_355) (scalpello-jira-core--items-of s_356))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-jira-core--widths (a_357)
  (cond
    ((null a_357) nil)
    ((consp a_357)
      (let* ((s_360 (car a_357)) (s_361 (cdr a_357)))
        (scalpello-jira-core--widen
          (scalpello-jira-core--widths s_361)
          (scalpello-jira-core--lengths (scalpello-jira-core--Item.cells s_360)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-jira-core--lengths (a_362)
  (cond
    ((null a_362) nil)
    ((consp a_362)
      (let* ((s_363 (car a_362)) (s_364 (cdr a_362)))
        (cons
          (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_363))
          (scalpello-jira-core--lengths s_364))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-jira-core--widen (a_365 a_366)
  (cond
    ((null a_365) (let* ((s_367 a_366)) s_367))
    ((and (consp a_365) (null a_366))
      (let* ((s_368 (car a_365)) (s_369 (cdr a_365))) (cons s_368 s_369)))
    ((and (consp a_365) (consp a_366))
      (let* ((s_370 (car a_365)) (s_371 (cdr a_365)) (s_372 (car a_366)) (s_373 (cdr a_366)))
        (cons
          (scalpello-jira-core--larger s_370 s_372)
          (scalpello-jira-core--widen s_371 s_373))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-jira-core--fill (a_374 a_375)
  (cond
    ((null a_375) nil)
    ((consp a_375)
      (let* ((s_377 a_374) (s_378 (car a_375)) (s_379 (cdr a_375)))
        (cons
          (scalpello-jira-core--filled
            (scalpello-jira-core--none-left? s_379)
            (scalpello-jira-core--first-width s_377)
            s_378)
          (scalpello-jira-core--fill (scalpello-jira-core--other-widths s_377) s_379))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-jira-core--header-if (a_380 a_381)
  (cond
    (a_380 nil)
    ((not a_380)
      (let* ((s_385 a_381)) (cons (list 'laid (list 'header-line) nil s_385 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-jira-core--lay-entries (a_386 a_387 a_388)
  (cond
    ((null a_388) nil)
    ((consp a_388)
      (let* ((s_393 a_386) (s_394 a_387) (s_395 (car a_388)) (s_396 (cdr a_388)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_395)))
            (scalpello-jira-core--fill
              s_393
              (scalpello-jira-core--Item.cells (scalpello-jira-core--Entry.item s_395)))
            (scalpello-jira-core--Item.actions (scalpello-jira-core--Entry.item s_395)))
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--open?
                (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_395))
                s_394)
              (scalpello-jira-core--Entry.details s_395))
            (scalpello-jira-core--lay-entries s_393 s_394 s_396)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-jira-core--Entry.item (a_397)
  (cond
    ((and (consp a_397) (eq (car a_397) 'entry)) (let* ((s_399 (nth 1 a_397))) s_399))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-jira-core--Item.cells (a_401)
  (cond
    ((and (consp a_401) (eq (car a_401) 'item)) (let* ((s_404 (nth 2 a_401))) s_404))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-jira-core--Span.text (a_406)
  (cond
    ((and (consp a_406) (eq (car a_406) 'span)) (let* ((s_408 (nth 2 a_406))) s_408))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--larger (a_410 a_411)
  (let* ((s_412 a_410) (s_413 a_411)) (if (scalpello-jira-core--≤? s_412 s_413) s_413 s_412)))

(defun scalpello-jira-core--first-width (a_414)
  (cond
    ((null a_414) 0)
    ((consp a_414) (let* ((s_415 (car a_414))) s_415))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-jira-core--filled (a_417 a_418 a_419)
  (cond
    (a_417 (let* ((s_421 a_419)) s_421))
    ((not a_417)
      (let* ((s_422 a_418) (s_423 a_419))
        (list
          'span
          (scalpello-jira-core--Span.tone s_423)
          (scalpello-jira-core--concat
            (scalpello-jira-core--Span.text s_423)
            (scalpello-jira-core--spaces
              (scalpello-jira-core--+
                (scalpello-jira-core--gap)
                (scalpello-jira-core--∸
                  s_422
                  (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_423)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-jira-core--other-widths (a_424)
  (cond
    ((null a_424) nil)
    ((consp a_424) (let* ((s_426 (cdr a_424))) s_426))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-jira-core--Item.id (a_427)
  (cond
    ((and (consp a_427) (eq (car a_427) 'item)) (let* ((s_429 (nth 1 a_427))) s_429))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-jira-core--Item.actions (a_432)
  (cond
    ((and (consp a_432) (eq (car a_432) 'item)) (let* ((s_436 (nth 3 a_432))) s_436))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-jira-core--open? (a_437 a_438)
  (cond
    ((null a_438) nil)
    ((consp a_438)
      (let* ((s_440 a_437) (s_441 (car a_438))) (scalpello-jira-core--same? s_441 s_440)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-jira-core--Entry.details (a_442)
  (cond
    ((and (consp a_442) (eq (car a_442) 'entry)) (let* ((s_445 (nth 2 a_442))) s_445))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_446 a_447)
  (cond
    (a_446
      (let* ((s_449 a_447))
        (scalpello-jira-core--lay-details (scalpello-jira-core--widths s_449) s_449)))
    ((not a_446) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--≤? (a_452 a_453) (<= a_452 a_453))

(defun scalpello-jira-core--Span.tone (a_454)
  (cond
    ((and (consp a_454) (eq (car a_454) 'span)) (let* ((s_455 (nth 1 a_454))) s_455))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-jira-core--gap () 2)

(defun scalpello-jira-core--∸ (a_457 a_458) (max 0 (- a_457 a_458)))

(defun scalpello-jira-core--+ (a_459 a_460) (+ a_459 a_460))

(defun scalpello-jira-core--spaces (a_461)
  (cond
    ((eql a_461 0) "")
    ((> a_461 0)
      (let* ((s_462 (1- a_461)))
        (scalpello-jira-core--concat " " (scalpello-jira-core--spaces s_462))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-jira-core--lay-details (a_463 a_464)
  (cond
    ((null a_464) nil)
    ((consp a_464)
      (let* ((s_468 a_463) (s_469 (car a_464)) (s_470 (cdr a_464)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-jira-core--Item.id s_469))
            (cons
              (scalpello-jira-core--indent)
              (scalpello-jira-core--fill s_468 (scalpello-jira-core--Item.cells s_469)))
            (scalpello-jira-core--Item.actions s_469))
          (scalpello-jira-core--lay-details s_468 s_470))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-jira-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
