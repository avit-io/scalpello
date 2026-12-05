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
    (scalpello-jira-core--from-list/match5228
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
    (scalpello-jira-core--given (scalpello-jira-core--fake-jira/match5921 s_175 s_175))))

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

(defun scalpello-jira-core--from-list/match5228 (_a_247 a_248)
  (cond
    ((null a_248) (list 'not-understood "the list of issues"))
    ((consp a_248) (let* ((s_251 (car a_248))) (list 'arrived s_251)))
    (t (error "bottega: from-list/match5228 has no case for these arguments"))))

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

(defun scalpello-jira-core--fake-jira/match5921 (_a_296 a_297)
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
    (t (error "bottega: fake-jira/match5921 has no case for these arguments"))))

(defun scalpello-jira-core--given (a_304)
  (cond
    ((null a_304) nil)
    ((consp a_304) (let* ((s_305 (car a_304))) (list (list 'gives s_305))))
    (t (error "bottega: given has no case for these arguments"))))

(defun scalpello-jira-core--distinct? (a b) (not (string= a b)))

(defun scalpello-jira-core--not (a_308)
  (cond (a_308 nil) ((not a_308) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-jira-core--together (a_309 a_310)
  (cond
    ((and (consp a_309) (consp a_310))
      (let* ((s_312 (car a_309)) (s_313 (car a_310))) (list (cons s_312 s_313))))
    (t nil)))

(defun scalpello-jira-core--Layout.blocks (a_317)
  (cond
    ((and (consp a_317) (eq (car a_317) 'layout)) (let* ((s_319 (nth 1 a_317))) s_319))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-jira-core--lay-blocks (a_321)
  (cond
    ((null a_321) nil)
    ((consp a_321)
      (let* ((s_324 (car a_321)) (s_325 (cdr a_321)))
        (scalpello-jira-core--++
          (scalpello-jira-core--lay-block s_324)
          (scalpello-jira-core--lay-blocks s_325))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-jira-core--Layout.anywhere (a_326)
  (cond
    ((and (consp a_326) (eq (car a_326) 'layout)) (let* ((s_329 (nth 2 a_326))) s_329))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-jira-core--lay-block (a_330)
  (cond
    ((and (consp a_330) (eq (car a_330) 'heading))
      (let* ((s_332 (nth 1 a_330)))
        (cons (list 'laid (list 'heading-line) nil (cons s_332 nil) nil) nil)))
    ((and (consp a_330) (eq (car a_330) 'note))
      (let* ((s_334 (nth 1 a_330)))
        (cons (list 'laid (list 'note-line) nil (cons s_334 nil) nil) nil)))
    ((and (consp a_330) (eq (car a_330) 'table))
      (let* ((s_336 (nth 1 a_330)) (s_337 (nth 2 a_330)) (s_338 (nth 3 a_330)))
        (scalpello-jira-core--++
          (scalpello-jira-core--header-if
            (scalpello-jira-core--none-left? s_336)
            (scalpello-jira-core--fill
              (scalpello-jira-core--widen
                (scalpello-jira-core--widths (scalpello-jira-core--items-of s_337))
                (scalpello-jira-core--lengths s_336))
              s_336))
          (scalpello-jira-core--lay-entries
            (scalpello-jira-core--widen
              (scalpello-jira-core--widths (scalpello-jira-core--items-of s_337))
              (scalpello-jira-core--lengths s_336))
            s_338
            s_337))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-jira-core--++ (a_339 a_340)
  (cond
    ((null a_339) (let* ((s_342 a_340)) s_342))
    ((consp a_339)
      (let* ((s_344 (car a_339)) (s_345 (cdr a_339)) (s_346 a_340))
        (cons s_344 (scalpello-jira-core--++ s_345 s_346))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-jira-core--none-left? (a_347)
  (cond
    ((null a_347) t)
    ((consp a_347) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-jira-core--items-of (a_350)
  (cond
    ((null a_350) nil)
    ((consp a_350)
      (let* ((s_353 (car a_350)) (s_354 (cdr a_350)))
        (cons (scalpello-jira-core--Entry.item s_353) (scalpello-jira-core--items-of s_354))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-jira-core--widths (a_355)
  (cond
    ((null a_355) nil)
    ((consp a_355)
      (let* ((s_358 (car a_355)) (s_359 (cdr a_355)))
        (scalpello-jira-core--widen
          (scalpello-jira-core--widths s_359)
          (scalpello-jira-core--lengths (scalpello-jira-core--Item.cells s_358)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-jira-core--lengths (a_360)
  (cond
    ((null a_360) nil)
    ((consp a_360)
      (let* ((s_361 (car a_360)) (s_362 (cdr a_360)))
        (cons
          (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_361))
          (scalpello-jira-core--lengths s_362))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-jira-core--widen (a_363 a_364)
  (cond
    ((null a_363) (let* ((s_365 a_364)) s_365))
    ((and (consp a_363) (null a_364))
      (let* ((s_366 (car a_363)) (s_367 (cdr a_363))) (cons s_366 s_367)))
    ((and (consp a_363) (consp a_364))
      (let* ((s_368 (car a_363)) (s_369 (cdr a_363)) (s_370 (car a_364)) (s_371 (cdr a_364)))
        (cons
          (scalpello-jira-core--larger s_368 s_370)
          (scalpello-jira-core--widen s_369 s_371))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-jira-core--fill (a_372 a_373)
  (cond
    ((null a_373) nil)
    ((consp a_373)
      (let* ((s_375 a_372) (s_376 (car a_373)) (s_377 (cdr a_373)))
        (cons
          (scalpello-jira-core--filled
            (scalpello-jira-core--none-left? s_377)
            (scalpello-jira-core--first-width s_375)
            s_376)
          (scalpello-jira-core--fill (scalpello-jira-core--other-widths s_375) s_377))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-jira-core--header-if (a_378 a_379)
  (cond
    (a_378 nil)
    ((not a_378)
      (let* ((s_383 a_379)) (cons (list 'laid (list 'header-line) nil s_383 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-jira-core--lay-entries (a_384 a_385 a_386)
  (cond
    ((null a_386) nil)
    ((consp a_386)
      (let* ((s_391 a_384) (s_392 a_385) (s_393 (car a_386)) (s_394 (cdr a_386)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_393)))
            (scalpello-jira-core--fill
              s_391
              (scalpello-jira-core--Item.cells (scalpello-jira-core--Entry.item s_393)))
            (scalpello-jira-core--Item.actions (scalpello-jira-core--Entry.item s_393)))
          (scalpello-jira-core--++
            (scalpello-jira-core--details-if
              (scalpello-jira-core--open?
                (scalpello-jira-core--Item.id (scalpello-jira-core--Entry.item s_393))
                s_392)
              (scalpello-jira-core--Entry.details s_393))
            (scalpello-jira-core--lay-entries s_391 s_392 s_394)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-jira-core--Entry.item (a_395)
  (cond
    ((and (consp a_395) (eq (car a_395) 'entry)) (let* ((s_397 (nth 1 a_395))) s_397))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-jira-core--Item.cells (a_399)
  (cond
    ((and (consp a_399) (eq (car a_399) 'item)) (let* ((s_402 (nth 2 a_399))) s_402))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-jira-core--Span.text (a_404)
  (cond
    ((and (consp a_404) (eq (car a_404) 'span)) (let* ((s_406 (nth 2 a_404))) s_406))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-jira-core--string-length (s) (length s))

(defun scalpello-jira-core--larger (a_408 a_409)
  (let* ((s_410 a_408) (s_411 a_409)) (if (scalpello-jira-core--≤? s_410 s_411) s_411 s_410)))

(defun scalpello-jira-core--first-width (a_412)
  (cond
    ((null a_412) 0)
    ((consp a_412) (let* ((s_413 (car a_412))) s_413))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-jira-core--filled (a_415 a_416 a_417)
  (cond
    (a_415 (let* ((s_419 a_417)) s_419))
    ((not a_415)
      (let* ((s_420 a_416) (s_421 a_417))
        (list
          'span
          (scalpello-jira-core--Span.tone s_421)
          (scalpello-jira-core--concat
            (scalpello-jira-core--Span.text s_421)
            (scalpello-jira-core--spaces
              (scalpello-jira-core--+
                (scalpello-jira-core--gap)
                (scalpello-jira-core--∸
                  s_420
                  (scalpello-jira-core--string-length (scalpello-jira-core--Span.text s_421)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-jira-core--other-widths (a_422)
  (cond
    ((null a_422) nil)
    ((consp a_422) (let* ((s_424 (cdr a_422))) s_424))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-jira-core--Item.id (a_425)
  (cond
    ((and (consp a_425) (eq (car a_425) 'item)) (let* ((s_427 (nth 1 a_425))) s_427))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-jira-core--Item.actions (a_430)
  (cond
    ((and (consp a_430) (eq (car a_430) 'item)) (let* ((s_434 (nth 3 a_430))) s_434))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-jira-core--open? (a_435 a_436)
  (cond
    ((null a_436) nil)
    ((consp a_436)
      (let* ((s_438 a_435) (s_439 (car a_436))) (scalpello-jira-core--same? s_439 s_438)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-jira-core--Entry.details (a_440)
  (cond
    ((and (consp a_440) (eq (car a_440) 'entry)) (let* ((s_443 (nth 2 a_440))) s_443))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-jira-core--details-if (a_444 a_445)
  (cond
    (a_444
      (let* ((s_447 a_445))
        (scalpello-jira-core--lay-details (scalpello-jira-core--widths s_447) s_447)))
    ((not a_444) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-jira-core--≤? (a_450 a_451) (<= a_450 a_451))

(defun scalpello-jira-core--Span.tone (a_452)
  (cond
    ((and (consp a_452) (eq (car a_452) 'span)) (let* ((s_453 (nth 1 a_452))) s_453))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-jira-core--gap () 2)

(defun scalpello-jira-core--∸ (a_455 a_456) (max 0 (- a_455 a_456)))

(defun scalpello-jira-core--+ (a_457 a_458) (+ a_457 a_458))

(defun scalpello-jira-core--spaces (a_459)
  (cond
    ((eql a_459 0) "")
    ((> a_459 0)
      (let* ((s_460 (1- a_459)))
        (scalpello-jira-core--concat " " (scalpello-jira-core--spaces s_460))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-jira-core--lay-details (a_461 a_462)
  (cond
    ((null a_462) nil)
    ((consp a_462)
      (let* ((s_466 a_461) (s_467 (car a_462)) (s_468 (cdr a_462)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-jira-core--Item.id s_467))
            (cons
              (scalpello-jira-core--indent)
              (scalpello-jira-core--fill s_466 (scalpello-jira-core--Item.cells s_467)))
            (scalpello-jira-core--Item.actions s_467))
          (scalpello-jira-core--lay-details s_466 s_468))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-jira-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-jira-core)
;;; scalpello-jira-core.el ends here
