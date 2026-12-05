;;; scalpello-stacks-view-core.el --- compiled by bottega from stacks-view.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit stacks-view.rkt and compile it again with
;;   racket -l bottega/elisp -- stacks-view.rkt scalpello-stacks-view-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   every-pledge-holds : (≡ (session fleet a-good-day nil) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging")
;;   what-is-not-guaranteed : (≡ (session fleet maintenance nil) "1 warning, on 1 stack\n\nshop\n  does not undertake «sell»: paused checkout\n          eu       us\napi       aligned  aligned\ncheckout  resting  resting\nqueue     aligned  -")
;;   one-opened : (≡ (session fleet a-good-day (:: (open "shop/queue") nil)) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n    eu  production  declared queue:0.9, 1 replicas  observed queue:0.9, 1 ready  aligned\n    us  production  declared queue:0.9, 1 replicas  observed queue:0.9, 0 ready  converging")
;;   unreadable-says-where : (≡ (session fleet a-latest nil) "The stacks cannot be read: shop, eu: api, in git: «api:latest» cannot be declared: an image needs a real version, not «latest»\n» the stacks cannot be read: shop, eu: api, in git: «api:latest» cannot be declared: an image needs a real version, not «latest»")
;;   the-page-follows : (≡ (session fleet a-good-day (:: (changed "us" "queue" (items-datum (:: (text "queue:0.9") (:: (number 1) nil))) (items-datum (:: (number 1) (:: (text "queue:0.9") nil)))) nil)) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  aligned")
;;   old-is-said-old : (≡ (session fleet a-good-day (:: (watch-ended "the watch on us ended") nil)) "1 stack: every pledge holds (stale: the watch on us ended)\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» no longer listening: the watch on us ended")
;;   listens-once-read : (≡ (listening (model #:stacks (fresh (:: (stack-of "shop" nil (:: (on-cluster "eu" "production" nil) (:: (on-cluster "us" "production" nil) nil))) nil)) #:watching true #:opened nothing)) (:: (on-revert "reload") (:: (listen "changes" "stacks/watch" (:: "eu" nil)) (:: (listen "changes" "stacks/watch" (:: "us" nil)) nil))))
;;   not-before-reading : (≡ (listening (model #:stacks waiting #:watching false #:opened nothing)) (:: (on-revert "reload") nil))

;;; Code:

(defun scalpello-stacks-view-core-both (a_1 a_2)
  (cond
    ((and (consp a_1) (eq (car a_1) 'read) (consp a_2) (eq (car a_2) 'read))
      (let* ((s_4 (nth 1 a_1)) (s_5 (nth 1 a_2))) (list 'read (cons s_4 s_5))))
    ((and (consp a_1) (eq (car a_1) 'unreadable))
      (let* ((s_7 (nth 1 a_1))) (list 'unreadable s_7)))
    ((and (consp a_2) (eq (car a_2) 'unreadable))
      (let* ((s_11 (nth 1 a_2))) (list 'unreadable s_11)))
    (t (error "bottega: both has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-read (a_12 a_13)
  (cond
    ((and (consp a_13) (eq (car a_13) 'none)) (list 'read nil))
    ((and (consp a_13) (eq (car a_13) 'cell))
      (let* ((s_17 a_12) (s_18 (nth 1 a_13)) (s_19 (nth 2 a_13)))
        (scalpello-stacks-view-core-both
          (funcall s_17 s_18)
          (scalpello-stacks-view-core-all-read s_17 s_19))))
    (t (list 'unreadable "a list was expected"))))

(defun scalpello-stacks-view-core-component-from (a_23)
  (cond
    ((and (consp a_23) (eq (car a_23) 'cell) (consp (nth 1 a_23)) (eq (car (nth 1 a_23)) 'text) (consp (nth 2 a_23)) (eq (car (nth 2 a_23)) 'cell) (consp (nth 1 (nth 2 a_23))) (eq (car (nth 1 (nth 2 a_23))) 'text) (consp (nth 2 (nth 2 a_23))) (eq (car (nth 2 (nth 2 a_23))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_23)))) (eq (car (nth 2 (nth 2 (nth 2 a_23)))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_23))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_23))))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_23)))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 (nth 2 a_23)))))) 'none))
      (let* ((s_24 (nth 1 (nth 1 a_23))) (s_25 (nth 1 (nth 1 (nth 2 a_23)))) (s_26 (nth 1 (nth 2 (nth 2 a_23)))) (s_27 (nth 1 (nth 2 (nth 2 (nth 2 a_23))))) (s_28 (nth 1 (nth 2 (nth 2 (nth 2 (nth 2 a_23)))))))
        (scalpello-stacks-view-core--read-component s_24 s_25 s_26 s_27 s_28)))
    (t (list 'unreadable "a component needs its name, its kind, and three states"))))

(defun scalpello-stacks-view-core-placed (a_30 a_31 a_32)
  (cond
    ((and (consp a_32) (eq (car a_32) 'read))
      (let* ((s_33 a_30) (s_34 a_31) (s_35 (nth 1 a_32)))
        (list 'read (scalpello-stacks-view-core--on-cluster s_33 s_34 s_35))))
    ((and (consp a_32) (eq (car a_32) 'unreadable))
      (let* ((s_36 a_30) (s_38 (nth 1 a_32)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_36
            (scalpello-stacks-view-core--concat ": " s_38)))))
    (t (error "bottega: placed has no case for these arguments"))))

(defun scalpello-stacks-view-core-placement-from (a_39)
  (cond
    ((and (consp a_39) (eq (car a_39) 'cell) (consp (nth 1 a_39)) (eq (car (nth 1 a_39)) 'text) (consp (nth 2 a_39)) (eq (car (nth 2 a_39)) 'cell) (consp (nth 1 (nth 2 a_39))) (eq (car (nth 1 (nth 2 a_39))) 'text) (consp (nth 2 (nth 2 a_39))) (eq (car (nth 2 (nth 2 a_39))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_39)))) (eq (car (nth 2 (nth 2 (nth 2 a_39)))) 'none))
      (let* ((s_40 (nth 1 (nth 1 a_39))) (s_41 (nth 1 (nth 1 (nth 2 a_39)))) (s_42 (nth 1 (nth 2 (nth 2 a_39)))))
        (scalpello-stacks-view-core-placed
          s_40
          s_41
          (scalpello-stacks-view-core-all-read
            (lambda (a_43) (scalpello-stacks-view-core-component-from a_43))
            s_42))))
    (t (list 'unreadable "a cluster needs its name, its environment, and its components"))))

(defun scalpello-stacks-view-core-pledge-with (a_45)
  (cond
    ((and (consp a_45) (consp (car a_45)))
      (let* ((s_46 (car (car a_45))) (s_47 (cdr (car a_45))))
        (list 'read (scalpello-stacks-view-core--pledge-of s_46 s_47))))
    (t (list 'unreadable "a pledge needs its name, and the components it requires"))))

(defun scalpello-stacks-view-core-pledge-from (a_49)
  (let* ((s_50 a_49))
    (scalpello-stacks-view-core-pledge-with
      (scalpello-stacks-view-core--all-of
        (lambda (a_51) (scalpello-stacks-view-core--text-from a_51))
        s_50))))

(defun scalpello-stacks-view-core-stack-with (a_52 a_53 a_54)
  (cond
    ((and (consp a_53) (eq (car a_53) 'read) (consp a_54) (eq (car a_54) 'read))
      (let* ((s_55 a_52) (s_56 (nth 1 a_53)) (s_57 (nth 1 a_54)))
        (list 'read (scalpello-stacks-view-core--stack-of s_55 s_56 s_57))))
    ((and (consp a_53) (eq (car a_53) 'unreadable))
      (let* ((s_58 a_52) (s_59 (nth 1 a_53)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_58
            (scalpello-stacks-view-core--concat ": " s_59)))))
    ((and (consp a_54) (eq (car a_54) 'unreadable))
      (let* ((s_61 a_52) (s_63 (nth 1 a_54)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_61
            (scalpello-stacks-view-core--concat ", " s_63)))))
    (t (error "bottega: stack-with has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-from (a_64)
  (cond
    ((and (consp a_64) (eq (car a_64) 'cell) (consp (nth 1 a_64)) (eq (car (nth 1 a_64)) 'text) (consp (nth 2 a_64)) (eq (car (nth 2 a_64)) 'cell) (consp (nth 2 (nth 2 a_64))) (eq (car (nth 2 (nth 2 a_64))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_64)))) (eq (car (nth 2 (nth 2 (nth 2 a_64)))) 'none))
      (let* ((s_65 (nth 1 (nth 1 a_64))) (s_66 (nth 1 (nth 2 a_64))) (s_67 (nth 1 (nth 2 (nth 2 a_64)))))
        (scalpello-stacks-view-core-stack-with
          s_65
          (scalpello-stacks-view-core-all-read
            (lambda (a_68) (scalpello-stacks-view-core-pledge-from a_68))
            s_66)
          (scalpello-stacks-view-core-all-read
            (lambda (a_69) (scalpello-stacks-view-core-placement-from a_69))
            s_67))))
    (t (list 'unreadable "a stack needs its name, its pledges, and where it runs"))))

(defun scalpello-stacks-view-core-from-stacks (a_71)
  (cond
    ((and (consp a_71) (eq (car a_71) 'read)) (let* ((s_72 (nth 1 a_71))) (list 'arrived s_72)))
    ((and (consp a_71) (eq (car a_71) 'unreadable))
      (let* ((s_73 (nth 1 a_71))) (list 'failed-to-read s_73)))
    (t (error "bottega: from-stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-from-change (a_74)
  (cond
    ((and (consp a_74) (eq (car a_74) 'text))
      (let* ((s_75 (nth 1 a_74))) (list 'watch-ended s_75)))
    ((and (consp a_74) (eq (car a_74) 'cell) (consp (nth 1 a_74)) (eq (car (nth 1 a_74)) 'text) (consp (nth 2 a_74)) (eq (car (nth 2 a_74)) 'cell) (consp (nth 1 (nth 2 a_74))) (eq (car (nth 1 (nth 2 a_74))) 'text) (consp (nth 2 (nth 2 a_74))) (eq (car (nth 2 (nth 2 a_74))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_74)))) (eq (car (nth 2 (nth 2 (nth 2 a_74)))) 'cell) (consp (nth 2 (nth 2 (nth 2 (nth 2 a_74))))) (eq (car (nth 2 (nth 2 (nth 2 (nth 2 a_74))))) 'none))
      (let* ((s_76 (nth 1 (nth 1 a_74))) (s_77 (nth 1 (nth 1 (nth 2 a_74)))) (s_78 (nth 1 (nth 2 (nth 2 a_74)))) (s_79 (nth 1 (nth 2 (nth 2 (nth 2 a_74))))))
        (list 'changed s_76 s_77 s_78 s_79)))
    (t (list 'watch-ended "a change that cannot be understood"))))

(defun scalpello-stacks-view-core-from-world (a_81 a_82)
  (let* ((s_83 a_81) (s_84 a_82))
    (if (scalpello-stacks-view-core--same? s_83 "reload")
      (list 'reload)
      (if (scalpello-stacks-view-core--same? s_83 "changes")
        (scalpello-stacks-view-core-from-change s_84)
        (scalpello-stacks-view-core--from-world/match6923 s_83 s_84 s_84)))))

(defun scalpello-stacks-view-core-read-again () (list 'call "stacks" "stacks/read" nil))

(defun scalpello-stacks-view-core-renewed (a_85 a_86 a_87)
  (let* ((s_88 a_85) (s_89 a_86) (s_90 a_87))
    (scalpello-stacks-view-core--renewed/match6964
      s_88
      s_89
      s_90
      (scalpello-stacks-view-core--component-read
        (scalpello-stacks-view-core--Component.name s_90)
        (scalpello-stacks-view-core--Component.kind s_90)
        (list 'read (scalpello-stacks-view-core--Component.declared s_90))
        (scalpello-stacks-view-core--declared-from
          (scalpello-stacks-view-core--Component.kind s_90)
          s_88)
        (scalpello-stacks-view-core--observed-from
          (scalpello-stacks-view-core--Component.kind s_90)
          s_89)))))

(defun scalpello-stacks-view-core-renew-named (a_91 a_92 a_93 a_94)
  (let* ((s_95 a_91) (s_96 a_92) (s_97 a_93) (s_98 a_94))
    (if (scalpello-stacks-view-core--same? s_95 (scalpello-stacks-view-core--Component.name s_98))
      (scalpello-stacks-view-core-renewed s_96 s_97 s_98)
      s_98)))

(defun scalpello-stacks-view-core-renew-on (a_99 a_100 a_101 a_102 a_103)
  (let* ((s_104 a_99) (s_105 a_100) (s_106 a_101) (s_107 a_102) (s_108 a_103))
    (if (scalpello-stacks-view-core--same? s_104 (scalpello-stacks-view-core--Placement.cluster s_108))
      (list
        'placement
        (scalpello-stacks-view-core--Placement.cluster s_108)
        (scalpello-stacks-view-core--Placement.environment s_108)
        (scalpello-stacks-view-core--map
          (lambda (a_109) (scalpello-stacks-view-core-renew-named s_105 s_106 s_107 a_109))
          (scalpello-stacks-view-core--Placement.components s_108)))
      s_108)))

(defun scalpello-stacks-view-core-renew-in (a_110 a_111 a_112 a_113 a_114)
  (let* ((s_115 a_110) (s_116 a_111) (s_117 a_112) (s_118 a_113) (s_119 a_114))
    (list
      'stack
      (scalpello-stacks-view-core--Stack.name s_119)
      (scalpello-stacks-view-core--Stack.pledges s_119)
      (scalpello-stacks-view-core--map
        (lambda (a_120) (scalpello-stacks-view-core-renew-on s_115 s_116 s_117 s_118 a_120))
        (scalpello-stacks-view-core--Stack.placements s_119)))))

(defun scalpello-stacks-view-core-renew-all (a_121 a_122 a_123 a_124 a_125)
  (let* ((s_126 a_121) (s_127 a_122) (s_128 a_123) (s_129 a_124) (s_130 a_125))
    (scalpello-stacks-view-core--map
      (lambda (a_131) (scalpello-stacks-view-core-renew-in s_126 s_127 s_128 s_129 a_131))
      s_130)))

(defun scalpello-stacks-view-core-update (a_132 a_133)
  (cond
    ((and (consp a_133) (eq (car a_133) 'arrived))
      (let* ((s_134 a_132) (s_135 (nth 1 a_133)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--now
              s_135
              (scalpello-stacks-view-core-Model.stacks s_134))
            t
            (scalpello-stacks-view-core-Model.opened s_134))
          nil)))
    ((and (consp a_133) (eq (car a_133) 'failed-to-read))
      (let* ((s_136 a_132) (s_137 (nth 1 a_133)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--lost
              s_137
              (scalpello-stacks-view-core-Model.stacks s_136))
            (scalpello-stacks-view-core-Model.watching s_136)
            (scalpello-stacks-view-core-Model.opened s_136))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "the stacks cannot be read: " s_137))
            nil))))
    ((and (consp a_133) (eq (car a_133) 'changed))
      (let* ((s_138 a_132) (s_139 (nth 1 a_133)) (s_140 (nth 2 a_133)) (s_141 (nth 3 a_133)) (s_142 (nth 4 a_133)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--amend
              (lambda (a_143)
                (scalpello-stacks-view-core-renew-all s_139 s_140 s_141 s_142 a_143))
              (scalpello-stacks-view-core-Model.stacks s_138))
            (scalpello-stacks-view-core-Model.watching s_138)
            (scalpello-stacks-view-core-Model.opened s_138))
          nil)))
    ((and (consp a_133) (eq (car a_133) 'watch-ended))
      (let* ((s_144 a_132) (s_145 (nth 1 a_133)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--lost
              s_145
              (scalpello-stacks-view-core-Model.stacks s_144))
            nil
            (scalpello-stacks-view-core-Model.opened s_144))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "no longer listening: " s_145))
            nil))))
    ((and (consp a_133) (eq (car a_133) 'open))
      (let* ((s_146 a_132) (s_147 (nth 1 a_133)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_146)
            (scalpello-stacks-view-core-Model.watching s_146)
            (scalpello-stacks-view-core--toggle
              s_147
              (scalpello-stacks-view-core-Model.opened s_146)))
          nil)))
    ((and (consp a_133) (eq (car a_133) 'reload))
      (let* ((s_148 a_132))
        (list 'step s_148 (cons (scalpello-stacks-view-core-read-again) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-stacks-view-core-kind-word (a_149)
  (cond
    ((and (consp a_149) (eq (car a_149) 'service)) "service")
    ((and (consp a_149) (eq (car a_149) 'worker)) "worker")
    ((and (consp a_149) (eq (car a_149) 'job)) "job")
    (t (error "bottega: kind-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-environment-word (a_150)
  (cond
    ((and (consp a_150) (eq (car a_150) 'production)) "production")
    ((and (consp a_150) (eq (car a_150) 'staging)) "staging")
    (t (error "bottega: environment-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-presence-words (a_151)
  (cond
    ((and (consp a_151) (eq (car a_151) 'active))
      (let* ((s_152 (nth 1 a_151)))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show s_152)
          " replicas")))
    ((and (consp a_151) (eq (car a_151) 'paused))
      (let* ((s_153 (nth 1 a_151))) (scalpello-stacks-view-core--concat "paused: " s_153)))
    (t (error "bottega: presence-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-steady-words (a_154)
  (let* ((s_155 a_154))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_155))
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-presence-words
          (scalpello-stacks-view-core--Steady.presence s_155))))))

(defun scalpello-stacks-view-core-pause-words (a_156)
  (cond
    ((null a_156) "")
    ((consp a_156)
      (let* ((s_157 (car a_156))) (scalpello-stacks-view-core--concat ", paused: " s_157)))
    (t (error "bottega: pause-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-one-shot-words (a_158)
  (let* ((s_159 a_158))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_159))
      (scalpello-stacks-view-core-pause-words (scalpello-stacks-view-core--OneShot.pause s_159)))))

(defun scalpello-stacks-view-core-declared-words (a_160 a_161)
  (cond
    ((and (consp a_160) (eq (car a_160) 'service))
      (let* ((s_162 a_161)) (scalpello-stacks-view-core-steady-words s_162)))
    ((and (consp a_160) (eq (car a_160) 'worker))
      (let* ((s_163 a_161)) (scalpello-stacks-view-core-steady-words s_163)))
    ((and (consp a_160) (eq (car a_160) 'job))
      (let* ((s_164 a_161)) (scalpello-stacks-view-core-one-shot-words s_164)))
    (t (error "bottega: declared-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-live-words (a_165)
  (let* ((s_166 a_165))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Live.image s_166)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show (scalpello-stacks-view-core--Live.ready s_166))
          " ready")))))

(defun scalpello-stacks-view-core-outcome-word (a_167)
  (cond
    ((and (consp a_167) (eq (car a_167) 'never-ran)) "never ran")
    ((and (consp a_167) (eq (car a_167) 'in-progress)) "in progress")
    ((and (consp a_167) (eq (car a_167) 'succeeded)) "succeeded")
    ((and (consp a_167) (eq (car a_167) 'failed)) "failed")
    (t (error "bottega: outcome-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-last-run-words (a_168)
  (let* ((s_169 a_168))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--LastRun.image s_169)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-outcome-word
          (scalpello-stacks-view-core--LastRun.outcome s_169))))))

(defun scalpello-stacks-view-core-observed-words (a_170 a_171)
  (cond
    ((and (consp a_170) (eq (car a_170) 'service))
      (let* ((s_172 a_171)) (scalpello-stacks-view-core-live-words s_172)))
    ((and (consp a_170) (eq (car a_170) 'worker))
      (let* ((s_173 a_171)) (scalpello-stacks-view-core-live-words s_173)))
    ((and (consp a_170) (eq (car a_170) 'job))
      (let* ((s_174 a_171)) (scalpello-stacks-view-core-last-run-words s_174)))
    (t (error "bottega: observed-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-tone (a_175)
  (cond
    ((and (consp a_175) (eq (car a_175) 'aligned)) (list 'good))
    ((and (consp a_175) (eq (car a_175) 'resting)) (list 'muted))
    ((and (consp a_175) (eq (car a_175) 'unsynced)) (list 'caution))
    ((and (consp a_175) (eq (car a_175) 'converging)) (list 'caution))
    ((and (consp a_175) (eq (car a_175) 'broken)) (list 'bad))
    (t (error "bottega: health-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-cell (a_176)
  (let* ((s_177 a_176))
    (scalpello-stacks-view-core--toned
      (scalpello-stacks-view-core-health-tone (scalpello-stacks-view-core--health s_177))
      (scalpello-stacks-view-core--health-in-words s_177))))

(defun scalpello-stacks-view-core-member? (a_178 a_179)
  (cond
    ((null a_179) nil)
    ((consp a_179)
      (let* ((s_181 a_178) (s_182 (car a_179)) (s_183 (cdr a_179)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same? s_181 s_182)
          (scalpello-stacks-view-core-member? s_181 s_183))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-stacks-view-core-add-new (a_184 a_185)
  (let* ((s_186 a_184) (s_187 a_185))
    (if (scalpello-stacks-view-core-member? s_186 s_187)
      s_187
      (scalpello-stacks-view-core--++ s_187 (cons s_186 nil)))))

(defun scalpello-stacks-view-core-names-in (a_188 a_189)
  (cond
    ((null a_188) (let* ((s_190 a_189)) s_190))
    ((consp a_188)
      (let* ((s_191 (car a_188)) (s_192 (cdr a_188)) (s_193 a_189))
        (scalpello-stacks-view-core-names-in
          s_192
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Component.name s_191)
            s_193))))
    (t (error "bottega: names-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-names-across (a_194 a_195)
  (cond
    ((null a_194) (let* ((s_196 a_195)) s_196))
    ((consp a_194)
      (let* ((s_197 (car a_194)) (s_198 (cdr a_194)) (s_199 a_195))
        (scalpello-stacks-view-core-names-across
          s_198
          (scalpello-stacks-view-core-names-in
            (scalpello-stacks-view-core--Placement.components s_197)
            s_199))))
    (t (error "bottega: names-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-find-component (a_200 a_201)
  (cond
    ((null a_201) nil)
    ((consp a_201)
      (let* ((s_203 a_200) (s_204 (car a_201)) (s_205 (cdr a_201)))
        (if (scalpello-stacks-view-core--same? s_203 (scalpello-stacks-view-core--Component.name s_204))
          (list s_204)
          (scalpello-stacks-view-core-find-component s_203 s_205))))
    (t (error "bottega: find-component has no case for these arguments"))))

(defun scalpello-stacks-view-core-cell-of (a_206)
  (cond
    ((null a_206) (scalpello-stacks-view-core--toned (list 'muted) "-"))
    ((consp a_206) (let* ((s_207 (car a_206))) (scalpello-stacks-view-core-health-cell s_207)))
    (t (error "bottega: cell-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-cells-across (a_208 a_209)
  (cond
    ((null a_209) nil)
    ((consp a_209)
      (let* ((s_211 a_208) (s_212 (car a_209)) (s_213 (cdr a_209)))
        (cons
          (scalpello-stacks-view-core-cell-of
            (scalpello-stacks-view-core-find-component
              s_211
              (scalpello-stacks-view-core--Placement.components s_212)))
          (scalpello-stacks-view-core-cells-across s_211 s_213))))
    (t (error "bottega: cells-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-cluster-names (a_214)
  (cond
    ((null a_214) nil)
    ((consp a_214)
      (let* ((s_215 (car a_214)) (s_216 (cdr a_214)))
        (cons
          (scalpello-stacks-view-core--toned
            (list 'muted)
            (scalpello-stacks-view-core--Placement.cluster s_215))
          (scalpello-stacks-view-core-cluster-names s_216))))
    (t (error "bottega: cluster-names has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-item (a_217 a_218 a_219)
  (cond
    ((null a_219) nil)
    ((consp a_219)
      (let* ((s_222 a_217) (s_223 a_218) (s_224 (car a_219)))
        (cons
          (list
            'item
            (scalpello-stacks-view-core--concat
              s_222
              (scalpello-stacks-view-core--concat
                "@"
                (scalpello-stacks-view-core--Placement.cluster s_223)))
            (cons
              (scalpello-stacks-view-core--plain
                (scalpello-stacks-view-core--Placement.cluster s_223))
              (cons
                (scalpello-stacks-view-core--toned
                  (list 'muted)
                  (scalpello-stacks-view-core-environment-word
                    (scalpello-stacks-view-core--Placement.environment s_223)))
                (cons
                  (scalpello-stacks-view-core--plain
                    (scalpello-stacks-view-core--concat
                      "declared "
                      (scalpello-stacks-view-core-declared-words
                        (scalpello-stacks-view-core--Component.kind s_224)
                        (scalpello-stacks-view-core--Component.declared s_224))))
                  (cons
                    (scalpello-stacks-view-core--plain
                      (scalpello-stacks-view-core--concat
                        "observed "
                        (scalpello-stacks-view-core-observed-words
                          (scalpello-stacks-view-core--Component.kind s_224)
                          (scalpello-stacks-view-core--Component.observed s_224))))
                    (cons (scalpello-stacks-view-core-health-cell s_224) nil)))))
            nil)
          nil)))
    (t (error "bottega: state-item has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-items (a_225 a_226 a_227)
  (cond
    ((null a_227) nil)
    ((consp a_227)
      (let* ((s_230 a_225) (s_231 a_226) (s_232 (car a_227)) (s_233 (cdr a_227)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-state-item
            s_230
            s_232
            (scalpello-stacks-view-core-find-component
              s_231
              (scalpello-stacks-view-core--Placement.components s_232)))
          (scalpello-stacks-view-core-state-items s_230 s_231 s_233))))
    (t (error "bottega: state-items has no case for these arguments"))))

(defun scalpello-stacks-view-core-component-entry (a_234 a_235 a_236)
  (let* ((s_237 a_234) (s_238 a_235) (s_239 a_236))
    (list
      'entry
      (list
        'item
        (scalpello-stacks-view-core--concat
          s_237
          (scalpello-stacks-view-core--concat "/" s_239))
        (cons
          (scalpello-stacks-view-core--plain s_239)
          (scalpello-stacks-view-core-cells-across s_239 s_238))
        (cons
          (list
            'action
            "RET"
            "states"
            (list
              'open
              (scalpello-stacks-view-core--concat
                s_237
                (scalpello-stacks-view-core--concat "/" s_239))))
          nil))
      (scalpello-stacks-view-core-state-items
        (scalpello-stacks-view-core--concat
          s_237
          (scalpello-stacks-view-core--concat "/" s_239))
        s_239
        s_238))))

(defun scalpello-stacks-view-core-warning-notes (a_240)
  (cond
    ((null a_240) nil)
    ((consp a_240)
      (let* ((s_241 (car a_240)) (s_242 (cdr a_240)))
        (cons
          (list
            'note
            (scalpello-stacks-view-core--toned
              (list 'bad)
              (scalpello-stacks-view-core--concat "  " s_241)))
          (scalpello-stacks-view-core-warning-notes s_242))))
    (t (error "bottega: warning-notes has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-tone (a_243)
  (cond
    ((null a_243) (list 'neutral))
    ((consp a_243) (list 'bad))
    (t (error "bottega: stack-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-blocks (a_246 a_247)
  (let* ((s_248 a_246) (s_249 a_247))
    (cons
      (list 'note (scalpello-stacks-view-core--plain ""))
      (cons
        (list
          'heading
          (scalpello-stacks-view-core--toned
            (scalpello-stacks-view-core-stack-tone (scalpello-stacks-view-core--warnings s_249))
            (scalpello-stacks-view-core--Stack.name s_249)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-warning-notes
            (scalpello-stacks-view-core--warnings s_249))
          (cons
            (list
              'table
              (cons
                (scalpello-stacks-view-core--plain "")
                (scalpello-stacks-view-core-cluster-names
                  (scalpello-stacks-view-core--Stack.placements s_249)))
              (scalpello-stacks-view-core--map
                (let ((p_250 (scalpello-stacks-view-core--Stack.name s_249)) (p_251 (scalpello-stacks-view-core--Stack.placements s_249)))
                  (lambda (a_252)
                    (scalpello-stacks-view-core-component-entry p_250 p_251 a_252)))
                (scalpello-stacks-view-core-names-across
                  (scalpello-stacks-view-core--Stack.placements s_249)
                  nil))
              s_248)
            nil))))))

(defun scalpello-stacks-view-core-all-blocks (a_253 a_254)
  (cond
    ((null a_254) nil)
    ((consp a_254)
      (let* ((s_256 a_253) (s_257 (car a_254)) (s_258 (cdr a_254)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-stack-blocks s_256 s_257)
          (scalpello-stacks-view-core-all-blocks s_256 s_258))))
    (t (error "bottega: all-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-warnings (a_259)
  (cond
    ((null a_259) nil)
    ((consp a_259)
      (let* ((s_260 (car a_259)) (s_261 (cdr a_259)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warnings s_260)
          (scalpello-stacks-view-core-all-warnings s_261))))
    (t (error "bottega: all-warnings has no case for these arguments"))))

(defun scalpello-stacks-view-core-counted (a_262 a_263)
  (let* ((s_264 a_262) (s_265 a_263))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--show s_264)
      (scalpello-stacks-view-core--concat
        " "
        (if (scalpello-stacks-view-core--nat=? s_264 1)
          s_265
          (scalpello-stacks-view-core--concat s_265 "s"))))))

(defun scalpello-stacks-view-core-headline-of (a_266 a_267)
  (cond
    ((null a_267)
      (let* ((s_268 a_266))
        (scalpello-stacks-view-core--toned
          (list 'good)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted s_268 "stack")
            ": every pledge holds"))))
    ((consp a_267)
      (let* ((s_269 a_266) (s_270 (car a_267)) (s_271 (cdr a_267)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted
              (scalpello-stacks-view-core--length (cons s_270 s_271))
              "warning")
            (scalpello-stacks-view-core--concat
              ", on "
              (scalpello-stacks-view-core-counted s_269 "stack"))))))
    (t (error "bottega: headline-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-headline (a_272)
  (let* ((s_273 a_272))
    (scalpello-stacks-view-core--headline/match7784
      s_273
      (scalpello-stacks-view-core-Model.stacks s_273))))

(defun scalpello-stacks-view-core-stacks-or-none (a_274)
  (cond
    ((null a_274) nil)
    ((consp a_274) (let* ((s_275 (car a_274))) s_275))
    (t (error "bottega: stacks-or-none has no case for these arguments"))))

(defun scalpello-stacks-view-core-view (a_276)
  (let* ((s_277 a_276))
    (list
      'layout
      (cons
        (list 'heading (scalpello-stacks-view-core-headline s_277))
        (scalpello-stacks-view-core-all-blocks
          (scalpello-stacks-view-core-Model.opened s_277)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_277)))))
      nil)))

(defun scalpello-stacks-view-core-render (a_278)
  (let* ((s_279 a_278))
    (scalpello-stacks-view-core--lay-out (scalpello-stacks-view-core-view s_279))))

(defun scalpello-stacks-view-core-clusters-in (a_280 a_281)
  (cond
    ((null a_280) (let* ((s_282 a_281)) s_282))
    ((consp a_280)
      (let* ((s_283 (car a_280)) (s_284 (cdr a_280)) (s_285 a_281))
        (scalpello-stacks-view-core-clusters-in
          s_284
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Placement.cluster s_283)
            s_285))))
    (t (error "bottega: clusters-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-clusters-of (a_286 a_287)
  (cond
    ((null a_286) (let* ((s_288 a_287)) s_288))
    ((consp a_286)
      (let* ((s_289 (car a_286)) (s_290 (cdr a_286)) (s_291 a_287))
        (scalpello-stacks-view-core-clusters-of
          s_290
          (scalpello-stacks-view-core-clusters-in
            (scalpello-stacks-view-core--Stack.placements s_289)
            s_291))))
    (t (error "bottega: clusters-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-watch-of (a_292)
  (let* ((s_293 a_292)) (list 'listen "changes" "stacks/watch" (cons s_293 nil))))

(defun scalpello-stacks-view-core-watches (a_294 a_295)
  (cond
    (a_294
      (let* ((s_296 a_295))
        (scalpello-stacks-view-core--map
          (lambda (a_297) (scalpello-stacks-view-core-watch-of a_297))
          (scalpello-stacks-view-core-clusters-of s_296 nil))))
    ((not a_294) nil)
    (t (error "bottega: watches has no case for these arguments"))))

(defun scalpello-stacks-view-core-listening (a_299)
  (let* ((s_300 a_299))
    (cons
      (scalpello-stacks-view-core--on-revert "reload")
      (scalpello-stacks-view-core-watches
        (scalpello-stacks-view-core-Model.watching s_300)
        (scalpello-stacks-view-core-stacks-or-none
          (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_300)))))))

(defun scalpello-stacks-view-core-fleet ()
  (list
    'app
    (list
      'step
      (list 'model (list 'waiting) nil nil)
      (cons (scalpello-stacks-view-core-read-again) nil))
    (lambda (a_301) (lambda (a_302) (scalpello-stacks-view-core-update a_301 a_302)))
    (lambda (a_303) (scalpello-stacks-view-core-render a_303))
    (lambda (a_304) (lambda (a_305) (scalpello-stacks-view-core-from-world a_304 a_305)))
    (lambda (a_306) (scalpello-stacks-view-core-listening a_306))))

(defun scalpello-stacks-view-core-items-datum (a_307)
  (cond
    ((null a_307) (list 'none))
    ((consp a_307)
      (let* ((s_308 (car a_307)) (s_309 (cdr a_307)))
        (list 'cell s_308 (scalpello-stacks-view-core-items-datum s_309))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-texts-datum (a_310)
  (cond
    ((null a_310) (list 'none))
    ((consp a_310)
      (let* ((s_311 (car a_310)) (s_312 (cdr a_310)))
        (list 'cell (list 'text s_311) (scalpello-stacks-view-core-texts-datum s_312))))
    (t (error "bottega: texts-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-running (a_313 a_314 a_315 a_316 a_317)
  (let* ((s_318 a_313) (s_319 a_314) (s_320 a_315) (s_321 a_316) (s_322 a_317))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_318)
        (cons
          (list 'text s_319)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_320) (cons (list 'number s_321) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_320) (cons (list 'number s_321) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number s_322) (cons (list 'text s_320) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-pausing (a_323 a_324 a_325 a_326)
  (let* ((s_327 a_323) (s_328 a_324) (s_329 a_325) (s_330 a_326))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_327)
        (cons
          (list 'text s_328)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_329) (cons (list 'text s_330) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_329) (cons (list 'text s_330) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number 0) (cons (list 'text s_329) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-on (a_331 a_332)
  (let* ((s_333 a_331) (s_334 a_332))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_333)
        (cons
          (list 'text "production")
          (cons (scalpello-stacks-view-core-items-datum s_334) nil))))))

(defun scalpello-stacks-view-core-shop-on (a_335 a_336)
  (let* ((s_337 a_335) (s_338 a_336))
    (scalpello-stacks-view-core-items-datum
      (cons
        (scalpello-stacks-view-core-items-datum
          (cons
            (list 'text "shop")
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons
                  (scalpello-stacks-view-core-texts-datum
                    (cons "sell" (cons "api" (cons "checkout" nil))))
                  nil))
              (cons (scalpello-stacks-view-core-items-datum (cons s_337 (cons s_338 nil))) nil))))
        nil))))

(defun scalpello-stacks-view-core-answering (a_339 a_340)
  (cond
    ((and (consp a_340) (eq (car a_340) 'call)) (let* ((s_341 a_339)) (list s_341)))
    (t nil)))

(defun scalpello-stacks-view-core-a-good-day (a_347)
  (let* ((s_348 a_347))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons
            (scalpello-stacks-view-core-running "api" "service" "api:1.4.2" 3 3)
            (cons
              (scalpello-stacks-view-core-running "checkout" "service" "checkout:2.0" 2 2)
              (cons (scalpello-stacks-view-core-running "queue" "worker" "queue:0.9" 1 1) nil))))
        (scalpello-stacks-view-core-on
          "us"
          (cons
            (scalpello-stacks-view-core-running "api" "service" "api:1.4.2" 3 3)
            (cons
              (scalpello-stacks-view-core-running "checkout" "service" "checkout:2.0" 2 2)
              (cons (scalpello-stacks-view-core-running "queue" "worker" "queue:0.9" 1 0) nil)))))
      s_348)))

(defun scalpello-stacks-view-core-maintenance (a_349)
  (let* ((s_350 a_349))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons
            (scalpello-stacks-view-core-running "api" "service" "api:1.4.2" 3 3)
            (cons
              (scalpello-stacks-view-core-pausing
                "checkout"
                "service"
                "checkout:2.0"
                "maintenance")
              (cons (scalpello-stacks-view-core-running "queue" "worker" "queue:0.9" 1 1) nil))))
        (scalpello-stacks-view-core-on
          "us"
          (cons
            (scalpello-stacks-view-core-running "api" "service" "api:1.4.2" 3 3)
            (cons
              (scalpello-stacks-view-core-pausing
                "checkout"
                "service"
                "checkout:2.0"
                "maintenance")
              nil))))
      s_350)))

(defun scalpello-stacks-view-core-a-latest (a_351)
  (let* ((s_352 a_351))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons (scalpello-stacks-view-core-running "api" "service" "api:latest" 3 3) nil))
        (scalpello-stacks-view-core-on "us" nil))
      s_352)))

(defun scalpello-stacks-view-core-Model.opened (a_353)
  (cond
    ((and (consp a_353) (eq (car a_353) 'model)) (let* ((s_356 (nth 3 a_353))) s_356))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.stacks (a_357)
  (cond
    ((and (consp a_357) (eq (car a_357) 'model)) (let* ((s_358 (nth 1 a_357))) s_358))
    (t (error "bottega: Model.stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.watching (a_361)
  (cond
    ((and (consp a_361) (eq (car a_361) 'model)) (let* ((s_363 (nth 2 a_361))) s_363))
    (t (error "bottega: Model.watching has no case for these arguments"))))

(defun scalpello-stacks-view-core--read-component (a_365 a_366 a_367 a_368 a_369)
  (let* ((s_370 a_365) (s_371 a_366) (s_372 a_367) (s_373 a_368) (s_374 a_369))
    (scalpello-stacks-view-core--of-kind
      s_370
      (scalpello-stacks-view-core--kind-from s_371)
      s_372
      s_373
      s_374)))

(defun scalpello-stacks-view-core--on-cluster (a_375 a_376 a_377)
  (let* ((s_378 a_375) (s_379 a_376) (s_380 a_377))
    (list 'placement s_378 (scalpello-stacks-view-core--environment-from s_379) s_380)))

(defun scalpello-stacks-view-core--concat (a b) (concat a b))

(defun scalpello-stacks-view-core--pledge-of (a_383 a_384)
  (let* ((s_385 a_383) (s_386 a_384)) (list 'pledge s_385 s_386)))

(defun scalpello-stacks-view-core--text-from (a_387)
  (cond
    ((and (consp a_387) (eq (car a_387) 'text)) (let* ((s_388 (nth 1 a_387))) (list s_388)))
    (t nil)))

(defun scalpello-stacks-view-core--all-of (a_390 a_391)
  (cond
    ((and (consp a_391) (eq (car a_391) 'none)) (list nil))
    ((and (consp a_391) (eq (car a_391) 'cell))
      (let* ((s_395 a_390) (s_396 (nth 1 a_391)) (s_397 (nth 2 a_391)))
        (scalpello-stacks-view-core--together
          (funcall s_395 s_396)
          (scalpello-stacks-view-core--all-of s_395 s_397))))
    (t nil)))

(defun scalpello-stacks-view-core--stack-of (a_401 a_402 a_403)
  (let* ((s_404 a_401) (s_405 a_402) (s_406 a_403)) (list 'stack s_404 s_405 s_406)))

(defun scalpello-stacks-view-core--same? (a_407 a_408)
  (let* ((s_409 a_407) (s_410 a_408))
    (scalpello-stacks-view-core--not (scalpello-stacks-view-core--distinct? s_409 s_410))))

(defun scalpello-stacks-view-core--from-world/match6923 (_a_411 a_412 a_413)
  (cond
    ((and (consp a_413) (eq (car a_413) 'text))
      (let* ((s_416 (nth 1 a_413))) (list 'failed-to-read s_416)))
    (t
      (let* ((s_418 a_412))
        (scalpello-stacks-view-core-from-stacks
          (scalpello-stacks-view-core-all-read
            (lambda (a_420) (scalpello-stacks-view-core-stack-from a_420))
            s_418))))))

(defun scalpello-stacks-view-core--Component.name (a_421)
  (cond
    ((and (consp a_421) (eq (car a_421) 'component)) (let* ((s_422 (nth 1 a_421))) s_422))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.kind (a_427)
  (cond
    ((and (consp a_427) (eq (car a_427) 'component)) (let* ((s_429 (nth 2 a_427))) s_429))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.declared (a_433)
  (cond
    ((and (consp a_433) (eq (car a_433) 'component)) (let* ((s_436 (nth 3 a_433))) s_436))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-from (a_439 a_440)
  (cond
    ((and (consp a_439) (eq (car a_439) 'service))
      (let* ((s_441 a_440)) (scalpello-stacks-view-core--steady-from s_441)))
    ((and (consp a_439) (eq (car a_439) 'worker))
      (let* ((s_442 a_440)) (scalpello-stacks-view-core--steady-from s_442)))
    ((and (consp a_439) (eq (car a_439) 'job))
      (let* ((s_443 a_440)) (scalpello-stacks-view-core--one-shot-from s_443)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-from (a_444 a_445)
  (cond
    ((and (consp a_444) (eq (car a_444) 'service))
      (let* ((s_446 a_445)) (scalpello-stacks-view-core--live-from s_446)))
    ((and (consp a_444) (eq (car a_444) 'worker))
      (let* ((s_447 a_445)) (scalpello-stacks-view-core--live-from s_447)))
    ((and (consp a_444) (eq (car a_444) 'job))
      (let* ((s_448 a_445)) (scalpello-stacks-view-core--last-run-from s_448)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--component-read (a_449 a_450 a_451 a_452 a_453)
  (cond
    ((and (consp a_451) (eq (car a_451) 'read) (consp a_452) (eq (car a_452) 'read) (consp a_453) (eq (car a_453) 'read))
      (let* ((s_454 a_449) (s_455 a_450) (s_456 (nth 1 a_451)) (s_457 (nth 1 a_452)) (s_458 (nth 1 a_453)))
        (list
          'read
          (list
            'component
            s_454
            s_455
            s_456
            (scalpello-stacks-view-core--empty?
              (scalpello-stacks-view-core--touched s_455 s_456 s_457))
            s_458))))
    ((and (consp a_451) (eq (car a_451) 'unreadable))
      (let* ((s_459 a_449) (s_461 (nth 1 a_451)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_459
            (scalpello-stacks-view-core--concat ", in git: " s_461)))))
    ((and (consp a_452) (eq (car a_452) 'unreadable))
      (let* ((s_464 a_449) (s_467 (nth 1 a_452)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_464
            (scalpello-stacks-view-core--concat ", on the cluster: " s_467)))))
    ((and (consp a_453) (eq (car a_453) 'unreadable))
      (let* ((s_469 a_449) (s_473 (nth 1 a_453)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_469
            (scalpello-stacks-view-core--concat ", observed: " s_473)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--renewed/match6964 (_a_474 _a_475 a_476 a_477)
  (cond
    ((and (consp a_477) (eq (car a_477) 'read)) (let* ((s_481 (nth 1 a_477))) s_481))
    ((and (consp a_477) (eq (car a_477) 'unreadable)) (let* ((s_484 a_476)) s_484))
    (t (error "bottega: renewed/match6964 has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.cluster (a_486)
  (cond
    ((and (consp a_486) (eq (car a_486) 'placement)) (let* ((s_487 (nth 1 a_486))) s_487))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.environment (a_490)
  (cond
    ((and (consp a_490) (eq (car a_490) 'placement)) (let* ((s_492 (nth 2 a_490))) s_492))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.components (a_494)
  (cond
    ((and (consp a_494) (eq (car a_494) 'placement)) (let* ((s_497 (nth 3 a_494))) s_497))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-view-core--map (a_498 a_499)
  (cond
    ((null a_499) nil)
    ((consp a_499)
      (let* ((s_505 a_498) (s_506 (car a_499)) (s_507 (cdr a_499)))
        (cons (funcall s_505 s_506) (scalpello-stacks-view-core--map s_505 s_507))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.name (a_508)
  (cond
    ((and (consp a_508) (eq (car a_508) 'stack)) (let* ((s_509 (nth 1 a_508))) s_509))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.pledges (a_512)
  (cond
    ((and (consp a_512) (eq (car a_512) 'stack)) (let* ((s_514 (nth 2 a_512))) s_514))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.placements (a_516)
  (cond
    ((and (consp a_516) (eq (car a_516) 'stack)) (let* ((s_519 (nth 3 a_516))) s_519))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-view-core--now (a_520 _a_521)
  (let* ((s_523 a_520)) (list 'fresh s_523)))

(defun scalpello-stacks-view-core--lost (a_525 a_526)
  (cond
    ((and (consp a_526) (eq (car a_526) 'fresh))
      (let* ((s_528 a_525) (s_529 (nth 1 a_526))) (list 'stale s_529 s_528)))
    ((and (consp a_526) (eq (car a_526) 'stale))
      (let* ((s_531 a_525) (s_532 (nth 1 a_526))) (list 'stale s_532 s_531)))
    (t (let* ((s_535 a_525)) (list 'unread s_535)))))

(defun scalpello-stacks-view-core--amend (a_537 a_538)
  (cond
    ((and (consp a_538) (eq (car a_538) 'fresh))
      (let* ((s_540 a_537) (s_541 (nth 1 a_538))) (list 'fresh (funcall s_540 s_541))))
    ((and (consp a_538) (eq (car a_538) 'stale))
      (let* ((s_543 a_537) (s_544 (nth 1 a_538)) (s_545 (nth 2 a_538)))
        (list 'stale (funcall s_543 s_544) s_545)))
    (t (let* ((s_548 a_538)) s_548))))

(defun scalpello-stacks-view-core--toggle (a_549 a_550)
  (cond
    ((null a_550) (let* ((s_551 a_549)) (list s_551)))
    ((consp a_550)
      (let* ((s_552 a_549) (s_553 (car a_550)))
        (if (scalpello-stacks-view-core--same? s_553 s_552) nil (list s_552))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-stacks-view-core--show (n) (number-to-string n))

(defun scalpello-stacks-view-core--Steady.image (a_555)
  (cond
    ((and (consp a_555) (eq (car a_555) 'steady)) (let* ((s_556 (nth 1 a_555))) s_556))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-text (a_558)
  (let* ((s_559 a_558))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Image.name s_559)
      (scalpello-stacks-view-core--concat ":" (scalpello-stacks-view-core--Image.version s_559)))))

(defun scalpello-stacks-view-core--Steady.presence (a_560)
  (cond
    ((and (consp a_560) (eq (car a_560) 'steady)) (let* ((s_562 (nth 2 a_560))) s_562))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.image (a_563)
  (cond
    ((and (consp a_563) (eq (car a_563) 'oneShot)) (let* ((s_564 (nth 1 a_563))) s_564))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.pause (a_566)
  (cond
    ((and (consp a_566) (eq (car a_566) 'oneShot)) (let* ((s_568 (nth 2 a_566))) s_568))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.image (a_569)
  (cond
    ((and (consp a_569) (eq (car a_569) 'live)) (let* ((s_571 (nth 2 a_569))) s_571))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.ready (a_572)
  (cond
    ((and (consp a_572) (eq (car a_572) 'live)) (let* ((s_573 (nth 1 a_572))) s_573))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.image (a_575)
  (cond
    ((and (consp a_575) (eq (car a_575) 'lastRun)) (let* ((s_577 (nth 2 a_575))) s_577))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.outcome (a_578)
  (cond
    ((and (consp a_578) (eq (car a_578) 'lastRun)) (let* ((s_579 (nth 1 a_578))) s_579))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-view-core--health (a_581)
  (let* ((s_582 a_581))
    (if (scalpello-stacks-view-core--Component.synced s_582)
      (scalpello-stacks-view-core--health-by-kind
        (scalpello-stacks-view-core--Component.kind s_582)
        (scalpello-stacks-view-core--Component.declared s_582)
        (scalpello-stacks-view-core--Component.observed s_582))
      (list 'unsynced))))

(defun scalpello-stacks-view-core--health-in-words (a_583)
  (let* ((s_584 a_583))
    (scalpello-stacks-view-core--health-in-words/match5867
      s_584
      (scalpello-stacks-view-core--health s_584))))

(defun scalpello-stacks-view-core--toned (a_585 a_586)
  (let* ((s_587 a_585) (s_588 a_586)) (list 'span s_587 s_588)))

(defun scalpello-stacks-view-core--or (a_589 a_590)
  (cond
    (a_589 t)
    ((not a_589) (let* ((s_592 a_590)) s_592))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-view-core--++ (a_593 a_594)
  (cond
    ((null a_593) (let* ((s_596 a_594)) s_596))
    ((consp a_593)
      (let* ((s_598 (car a_593)) (s_599 (cdr a_593)) (s_600 a_594))
        (cons s_598 (scalpello-stacks-view-core--++ s_599 s_600))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-view-core--plain (a_601)
  (let* ((s_602 a_601)) (list 'span (list 'neutral) s_602)))

(defun scalpello-stacks-view-core--Component.observed (a_603)
  (cond
    ((and (consp a_603) (eq (car a_603) 'component)) (let* ((s_608 (nth 5 a_603))) s_608))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings (a_609)
  (let* ((s_610 a_609))
    (scalpello-stacks-view-core--warnings-of
      (scalpello-stacks-view-core--Stack.pledges s_610)
      (scalpello-stacks-view-core--Stack.placements s_610))))

(defun scalpello-stacks-view-core--nat=? (a_611 a_612) (= a_611 a_612))

(defun scalpello-stacks-view-core--length (a_613)
  (cond
    ((null a_613) 0)
    ((consp a_613)
      (let* ((s_617 (cdr a_613)))
        (scalpello-stacks-view-core--+ 1 (scalpello-stacks-view-core--length s_617))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-stacks-view-core--headline/match7784 (_a_618 a_619)
  (cond
    ((and (consp a_619) (eq (car a_619) 'waiting))
      (scalpello-stacks-view-core--toned (list 'muted) "Stacks: reading..."))
    ((and (consp a_619) (eq (car a_619) 'unread))
      (let* ((s_622 (nth 1 a_619)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat "The stacks cannot be read: " s_622))))
    ((and (consp a_619) (eq (car a_619) 'fresh))
      (let* ((s_624 (nth 1 a_619)))
        (scalpello-stacks-view-core-headline-of
          (scalpello-stacks-view-core--length s_624)
          (scalpello-stacks-view-core-all-warnings s_624))))
    ((and (consp a_619) (eq (car a_619) 'stale))
      (let* ((s_626 (nth 1 a_619)) (s_627 (nth 2 a_619)))
        (scalpello-stacks-view-core--toned
          (list 'caution)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text
              (scalpello-stacks-view-core-headline-of
                (scalpello-stacks-view-core--length s_626)
                (scalpello-stacks-view-core-all-warnings s_626)))
            (scalpello-stacks-view-core--concat
              " (stale: "
              (scalpello-stacks-view-core--concat s_627 ")"))))))
    (t (error "bottega: headline/match7784 has no case for these arguments"))))

(defun scalpello-stacks-view-core--known (a_628)
  (cond
    ((and (consp a_628) (eq (car a_628) 'fresh)) (let* ((s_630 (nth 1 a_628))) (list s_630)))
    ((and (consp a_628) (eq (car a_628) 'stale)) (let* ((s_632 (nth 1 a_628))) (list s_632)))
    (t nil)))

(defun scalpello-stacks-view-core--lay-out (a_636)
  (let* ((s_638 a_636))
    (list
      'page
      (scalpello-stacks-view-core--lay-blocks (scalpello-stacks-view-core--Layout.blocks s_638))
      (scalpello-stacks-view-core--Layout.anywhere s_638))))

(defun scalpello-stacks-view-core--on-revert (a_639)
  (let* ((s_640 a_639)) (list 'listen s_640 "emacs/revert" nil)))

(defun scalpello-stacks-view-core--kind-from (a_641)
  (let* ((s_642 a_641))
    (if (scalpello-stacks-view-core--same? s_642 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-view-core--same? s_642 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-view-core--same? s_642 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-view-core--concat
              "«"
              (scalpello-stacks-view-core--concat
                s_642
                "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-view-core--of-kind (a_643 a_644 a_645 a_646 a_647)
  (cond
    ((and (consp a_644) (eq (car a_644) 'unreadable))
      (let* ((s_648 a_643) (s_649 (nth 1 a_644)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_648
            (scalpello-stacks-view-core--concat ": " s_649)))))
    ((and (consp a_644) (eq (car a_644) 'read))
      (let* ((s_653 a_643) (s_654 (nth 1 a_644)) (s_655 a_645) (s_656 a_646) (s_657 a_647))
        (scalpello-stacks-view-core--component-read
          s_653
          s_654
          (scalpello-stacks-view-core--declared-from s_654 s_655)
          (scalpello-stacks-view-core--declared-from s_654 s_656)
          (scalpello-stacks-view-core--observed-from s_654 s_657))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--environment-from (a_658)
  (let* ((s_659 a_658))
    (if (scalpello-stacks-view-core--same? s_659 "production")
      (list 'production)
      (list 'staging))))

(defun scalpello-stacks-view-core--together (a_660 a_661)
  (cond
    ((and (consp a_660) (consp a_661))
      (let* ((s_663 (car a_660)) (s_664 (car a_661))) (list (cons s_663 s_664))))
    (t nil)))

(defun scalpello-stacks-view-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-view-core--not (a_670)
  (cond (a_670 nil) ((not a_670) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-view-core--steady-from (a_671)
  (cond
    ((and (consp a_671) (eq (car a_671) 'cell) (consp (nth 1 a_671)) (eq (car (nth 1 a_671)) 'text) (consp (nth 2 a_671)) (eq (car (nth 2 a_671)) 'cell) (consp (nth 1 (nth 2 a_671))) (eq (car (nth 1 (nth 2 a_671))) 'number) (consp (nth 2 (nth 2 a_671))) (eq (car (nth 2 (nth 2 a_671))) 'none))
      (let* ((s_672 (nth 1 (nth 1 a_671))) (s_673 (nth 1 (nth 1 (nth 2 a_671)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_672
            (scalpello-stacks-view-core--image-from s_672))
          (list 'active s_673))))
    ((and (consp a_671) (eq (car a_671) 'cell) (consp (nth 1 a_671)) (eq (car (nth 1 a_671)) 'text) (consp (nth 2 a_671)) (eq (car (nth 2 a_671)) 'cell) (consp (nth 1 (nth 2 a_671))) (eq (car (nth 1 (nth 2 a_671))) 'text) (consp (nth 2 (nth 2 a_671))) (eq (car (nth 2 (nth 2 a_671))) 'none))
      (let* ((s_674 (nth 1 (nth 1 a_671))) (s_675 (nth 1 (nth 1 (nth 2 a_671)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_674
            (scalpello-stacks-view-core--image-from s_674))
          (list 'paused s_675))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-view-core--one-shot-from (a_677)
  (cond
    ((and (consp a_677) (eq (car a_677) 'cell) (consp (nth 1 a_677)) (eq (car (nth 1 a_677)) 'text) (consp (nth 2 a_677)) (eq (car (nth 2 a_677)) 'none))
      (let* ((s_678 (nth 1 (nth 1 a_677))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_678
            (scalpello-stacks-view-core--image-from s_678))
          nil)))
    ((and (consp a_677) (eq (car a_677) 'cell) (consp (nth 1 a_677)) (eq (car (nth 1 a_677)) 'text) (consp (nth 2 a_677)) (eq (car (nth 2 a_677)) 'cell) (consp (nth 1 (nth 2 a_677))) (eq (car (nth 1 (nth 2 a_677))) 'text) (consp (nth 2 (nth 2 a_677))) (eq (car (nth 2 (nth 2 a_677))) 'none))
      (let* ((s_679 (nth 1 (nth 1 a_677))) (s_680 (nth 1 (nth 1 (nth 2 a_677)))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_679
            (scalpello-stacks-view-core--image-from s_679))
          (list s_680))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-view-core--live-from (a_682)
  (cond
    ((and (consp a_682) (eq (car a_682) 'cell) (consp (nth 1 a_682)) (eq (car (nth 1 a_682)) 'number) (consp (nth 2 a_682)) (eq (car (nth 2 a_682)) 'cell) (consp (nth 1 (nth 2 a_682))) (eq (car (nth 1 (nth 2 a_682))) 'text) (consp (nth 2 (nth 2 a_682))) (eq (car (nth 2 (nth 2 a_682))) 'none))
      (let* ((s_683 (nth 1 (nth 1 a_682))) (s_684 (nth 1 (nth 1 (nth 2 a_682)))))
        (list 'read (list 'live s_683 s_684))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-view-core--last-run-from (a_686)
  (cond
    ((and (consp a_686) (eq (car a_686) 'cell) (consp (nth 1 a_686)) (eq (car (nth 1 a_686)) 'text) (consp (nth 2 a_686)) (eq (car (nth 2 a_686)) 'cell) (consp (nth 1 (nth 2 a_686))) (eq (car (nth 1 (nth 2 a_686))) 'text) (consp (nth 2 (nth 2 a_686))) (eq (car (nth 2 (nth 2 a_686))) 'none))
      (let* ((s_687 (nth 1 (nth 1 a_686))) (s_688 (nth 1 (nth 1 (nth 2 a_686)))))
        (list 'read (list 'lastRun (scalpello-stacks-view-core--outcome-from s_687) s_688))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-view-core--touched (a_690 a_691 a_692)
  (cond
    ((and (consp a_690) (eq (car a_690) 'service))
      (let* ((s_693 a_691) (s_694 a_692))
        (scalpello-stacks-view-core--touched-steady s_693 s_694)))
    ((and (consp a_690) (eq (car a_690) 'worker))
      (let* ((s_695 a_691) (s_696 a_692))
        (scalpello-stacks-view-core--touched-steady s_695 s_696)))
    ((and (consp a_690) (eq (car a_690) 'job))
      (let* ((s_697 a_691) (s_698 a_692))
        (scalpello-stacks-view-core--touched-one-shot s_697 s_698)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--empty? (a_699)
  (cond
    ((null a_699) t)
    ((consp a_699) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.name (a_702)
  (cond
    ((and (consp a_702) (eq (car a_702) 'image)) (let* ((s_703 (nth 1 a_702))) s_703))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.version (a_706)
  (cond
    ((and (consp a_706) (eq (car a_706) 'image)) (let* ((s_708 (nth 2 a_706))) s_708))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.synced (a_710)
  (cond
    ((and (consp a_710) (eq (car a_710) 'component)) (let* ((s_714 (nth 4 a_710))) s_714))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-by-kind (a_716 a_717 a_718)
  (cond
    ((and (consp a_716) (eq (car a_716) 'service))
      (let* ((s_719 a_717) (s_720 a_718))
        (scalpello-stacks-view-core--health-steady s_719 s_720)))
    ((and (consp a_716) (eq (car a_716) 'worker))
      (let* ((s_721 a_717) (s_722 a_718))
        (scalpello-stacks-view-core--health-steady s_721 s_722)))
    ((and (consp a_716) (eq (car a_716) 'job))
      (let* ((s_723 a_717) (s_724 a_718))
        (scalpello-stacks-view-core--health-one-shot s_723 s_724)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-in-words/match5867 (_a_725 a_726)
  (cond
    ((and (consp a_726) (eq (car a_726) 'aligned)) "aligned")
    ((and (consp a_726) (eq (car a_726) 'resting)) "resting")
    ((and (consp a_726) (eq (car a_726) 'unsynced)) "unsynced")
    ((and (consp a_726) (eq (car a_726) 'converging)) "converging")
    ((and (consp a_726) (eq (car a_726) 'broken)) "broken")
    (t (error "bottega: health-in-words/match5867 has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings-of (a_732 a_733)
  (cond
    ((null a_732) nil)
    ((consp a_732)
      (let* ((s_735 (car a_732)) (s_736 (cdr a_732)) (s_737 a_733))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warning-from
            (scalpello-stacks-view-core--Pledge.name s_735)
            (scalpello-stacks-view-core--missing
              (lambda (a_738) (scalpello-stacks-view-core--pledged? a_738))
              (scalpello-stacks-view-core--Pledge.requires s_735)
              s_737)
            (scalpello-stacks-view-core--missing
              (lambda (a_739) (scalpello-stacks-view-core--kept? a_739))
              (scalpello-stacks-view-core--Pledge.requires s_735)
              s_737))
          (scalpello-stacks-view-core--warnings-of s_736 s_737))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--+ (a_740 a_741) (+ a_740 a_741))

(defun scalpello-stacks-view-core--Span.text (a_742)
  (cond
    ((and (consp a_742) (eq (car a_742) 'span)) (let* ((s_744 (nth 2 a_742))) s_744))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.blocks (a_745)
  (cond
    ((and (consp a_745) (eq (car a_745) 'layout)) (let* ((s_747 (nth 1 a_745))) s_747))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-blocks (a_749)
  (cond
    ((null a_749) nil)
    ((consp a_749)
      (let* ((s_752 (car a_749)) (s_753 (cdr a_749)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--lay-block s_752)
          (scalpello-stacks-view-core--lay-blocks s_753))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.anywhere (a_754)
  (cond
    ((and (consp a_754) (eq (car a_754) 'layout)) (let* ((s_757 (nth 2 a_754))) s_757))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-from (a_758)
  (let* ((s_759 a_758))
    (scalpello-stacks-view-core--image-from-parts (scalpello-stacks-view-core--split s_759 ":"))))

(defun scalpello-stacks-view-core--image-read (a_760 a_761)
  (cond
    ((consp a_761) (let* ((s_763 (car a_761))) (list 'read s_763)))
    ((null a_761)
      (let* ((s_764 a_760))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            "«"
            (scalpello-stacks-view-core--concat
              s_764
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-presence (a_765 a_766)
  (cond
    ((and (consp a_765) (eq (car a_765) 'read))
      (let* ((s_767 (nth 1 a_765)) (s_768 a_766)) (list 'read (list 'steady s_767 s_768))))
    ((and (consp a_765) (eq (car a_765) 'unreadable))
      (let* ((s_769 (nth 1 a_765))) (list 'unreadable s_769)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-pause (a_771 a_772)
  (cond
    ((and (consp a_771) (eq (car a_771) 'read))
      (let* ((s_773 (nth 1 a_771)) (s_774 a_772)) (list 'read (list 'oneShot s_773 s_774))))
    ((and (consp a_771) (eq (car a_771) 'unreadable))
      (let* ((s_775 (nth 1 a_771))) (list 'unreadable s_775)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--outcome-from (a_777)
  (let* ((s_778 a_777))
    (if (scalpello-stacks-view-core--same? s_778 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-view-core--same? s_778 "failed")
        (list 'failed)
        (if (scalpello-stacks-view-core--same? s_778 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-view-core--touched-steady (a_779 a_780)
  (let* ((s_781 a_779) (s_782 a_780))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--Steady.image s_781)
          (scalpello-stacks-view-core--Steady.image s_782)))
      (list 'the-image)
      (scalpello-stacks-view-core--presence-touched
        (scalpello-stacks-view-core--Steady.presence s_781)
        (scalpello-stacks-view-core--Steady.presence s_782)))))

(defun scalpello-stacks-view-core--touched-one-shot (a_783 a_784)
  (let* ((s_785 a_783) (s_786 a_784))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--OneShot.image s_785)
          (scalpello-stacks-view-core--OneShot.image s_786)))
      (list 'the-image)
      (scalpello-stacks-view-core--add-if
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--same-pause?
            (scalpello-stacks-view-core--OneShot.pause s_785)
            (scalpello-stacks-view-core--OneShot.pause s_786)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-view-core--health-steady (a_787 a_788)
  (let* ((s_789 a_787) (s_790 a_788))
    (scalpello-stacks-view-core--health-steady/match4310
      s_789
      s_790
      (scalpello-stacks-view-core--Steady.presence s_789))))

(defun scalpello-stacks-view-core--health-one-shot (a_791 a_792)
  (let* ((s_793 a_791) (s_794 a_792))
    (scalpello-stacks-view-core--health-one-shot/match4341
      s_793
      s_794
      (scalpello-stacks-view-core--LastRun.outcome s_794))))

(defun scalpello-stacks-view-core--Pledge.name (a_795)
  (cond
    ((and (consp a_795) (eq (car a_795) 'pledge)) (let* ((s_796 (nth 1 a_795))) s_796))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--pledged? (a_798)
  (let* ((s_799 a_798))
    (scalpello-stacks-view-core--declared-active?
      (scalpello-stacks-view-core--Component.kind s_799)
      (scalpello-stacks-view-core--Component.declared s_799))))

(defun scalpello-stacks-view-core--Pledge.requires (a_800)
  (cond
    ((and (consp a_800) (eq (car a_800) 'pledge)) (let* ((s_802 (nth 2 a_800))) s_802))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-view-core--missing (a_803 a_804 a_805)
  (cond
    ((null a_804) nil)
    ((consp a_804)
      (let* ((s_808 a_803) (s_809 (car a_804)) (s_810 (cdr a_804)) (s_811 a_805))
        (scalpello-stacks-view-core--keeping
          (scalpello-stacks-view-core--not
            (scalpello-stacks-view-core--somewhere? s_808 s_809 s_811))
          s_809
          (scalpello-stacks-view-core--missing s_808 s_810 s_811))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-view-core--kept? (a_812)
  (let* ((s_813 a_812))
    (scalpello-stacks-view-core--observed-alive?
      (scalpello-stacks-view-core--Component.kind s_813)
      (scalpello-stacks-view-core--Component.observed s_813))))

(defun scalpello-stacks-view-core--warning-from (a_814 a_815 a_816)
  (cond
    ((and (null a_815) (null a_816)) nil)
    ((consp a_815)
      (let* ((s_818 a_814) (s_819 (car a_815)) (s_820 (cdr a_815)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not undertake «"
            (scalpello-stacks-view-core--concat
              s_818
              (scalpello-stacks-view-core--concat
                "»: paused "
                (scalpello-stacks-view-core--enumerate (cons s_819 s_820)))))
          nil)))
    ((and (null a_815) (consp a_816))
      (let* ((s_822 a_814) (s_823 (car a_816)) (s_824 (cdr a_816)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not deliver «"
            (scalpello-stacks-view-core--concat
              s_822
              (scalpello-stacks-view-core--concat
                "»: not answering "
                (scalpello-stacks-view-core--enumerate (cons s_823 s_824)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-block (a_825)
  (cond
    ((and (consp a_825) (eq (car a_825) 'heading))
      (let* ((s_827 (nth 1 a_825)))
        (cons (list 'laid (list 'heading-line) nil (cons s_827 nil) nil) nil)))
    ((and (consp a_825) (eq (car a_825) 'note))
      (let* ((s_829 (nth 1 a_825)))
        (cons (list 'laid (list 'note-line) nil (cons s_829 nil) nil) nil)))
    ((and (consp a_825) (eq (car a_825) 'table))
      (let* ((s_831 (nth 1 a_825)) (s_832 (nth 2 a_825)) (s_833 (nth 3 a_825)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--header-if
            (scalpello-stacks-view-core--none-left? s_831)
            (scalpello-stacks-view-core--fill
              (scalpello-stacks-view-core--widen
                (scalpello-stacks-view-core--widths
                  (scalpello-stacks-view-core--items-of s_832))
                (scalpello-stacks-view-core--lengths s_831))
              s_831))
          (scalpello-stacks-view-core--lay-entries
            (scalpello-stacks-view-core--widen
              (scalpello-stacks-view-core--widths (scalpello-stacks-view-core--items-of s_832))
              (scalpello-stacks-view-core--lengths s_831))
            s_833
            s_832))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-stacks-view-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-view-core--image-from-parts (a_836)
  (cond
    ((and (consp a_836) (consp (cdr a_836)) (null (cdr (cdr a_836))))
      (let* ((s_837 (car a_836)) (s_838 (car (cdr a_836))))
        (scalpello-stacks-view-core--with-version s_837 s_838)))
    (t nil)))

(defun scalpello-stacks-view-core--same-image? (a_840 a_841)
  (let* ((s_842 a_840) (s_843 a_841))
    (scalpello-stacks-view-core--same?
      (scalpello-stacks-view-core--image-text s_842)
      (scalpello-stacks-view-core--image-text s_843))))

(defun scalpello-stacks-view-core--presence-touched (a_844 a_845)
  (cond
    ((and (consp a_844) (eq (car a_844) 'active) (consp a_845) (eq (car a_845) 'active))
      (let* ((s_846 (nth 1 a_844)) (s_847 (nth 1 a_845)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--nat=? s_846 s_847))
          (list 'the-replicas)
          nil)))
    ((and (consp a_844) (eq (car a_844) 'paused) (consp a_845) (eq (car a_845) 'paused))
      (let* ((s_848 (nth 1 a_844)) (s_849 (nth 1 a_845)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_848 s_849))
          (list 'the-pause)
          nil)))
    ((and (consp a_844) (eq (car a_844) 'active) (consp a_845) (eq (car a_845) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_844) (eq (car a_844) 'paused) (consp a_845) (eq (car a_845) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--add-if (a_854 a_855 a_856)
  (cond
    (a_854 (let* ((s_857 a_855) (s_858 a_856)) (cons s_857 s_858)))
    ((not a_854) (let* ((s_860 a_856)) s_860))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-pause? (a_861 a_862)
  (cond
    ((and (null a_861) (null a_862)) t)
    ((and (consp a_861) (consp a_862))
      (let* ((s_863 (car a_861)) (s_864 (car a_862)))
        (scalpello-stacks-view-core--same? s_863 s_864)))
    (t nil)))

(defun scalpello-stacks-view-core--health-steady/match4310 (a_867 a_868 a_869)
  (cond
    ((and (consp a_869) (eq (car a_869) 'paused))
      (let* ((s_871 a_868))
        (if (scalpello-stacks-view-core--nat=? (scalpello-stacks-view-core--Live.ready s_871) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_869) (eq (car a_869) 'active))
      (let* ((s_873 a_867) (s_874 a_868) (s_875 (nth 1 a_869)))
        (if (scalpello-stacks-view-core--and (scalpello-stacks-view-core--nat=? s_875 (scalpello-stacks-view-core--Live.ready s_874)) (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_873)) (scalpello-stacks-view-core--Live.image s_874)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match4310 has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4341 (a_876 a_877 a_878)
  (cond
    ((and (consp a_878) (eq (car a_878) 'failed)) (list 'broken))
    ((and (consp a_878) (eq (car a_878) 'in-progress)) (list 'converging))
    ((and (consp a_878) (eq (car a_878) 'succeeded))
      (let* ((s_883 a_876) (s_884 a_877))
        (if (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_883)) (scalpello-stacks-view-core--LastRun.image s_884))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_878) (eq (car a_878) 'never-ran))
      (let* ((s_885 a_876) (s_886 a_877))
        (scalpello-stacks-view-core--health-one-shot/match4341/match4352
          s_885
          s_886
          (scalpello-stacks-view-core--OneShot.pause s_885))))
    (t (error "bottega: health-one-shot/match4341 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active? (a_887 a_888)
  (cond
    ((and (consp a_887) (eq (car a_887) 'service))
      (let* ((s_889 a_888))
        (scalpello-stacks-view-core--declared-active?/match4627
          s_889
          (list 'service)
          (scalpello-stacks-view-core--Steady.presence s_889))))
    ((and (consp a_887) (eq (car a_887) 'worker))
      (let* ((s_890 a_888))
        (scalpello-stacks-view-core--declared-active?/match4640
          s_890
          (list 'worker)
          (scalpello-stacks-view-core--Steady.presence s_890))))
    ((and (consp a_887) (eq (car a_887) 'job))
      (let* ((s_891 a_888))
        (scalpello-stacks-view-core--declared-active?/match4653
          s_891
          (list 'job)
          (scalpello-stacks-view-core--OneShot.pause s_891))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-view-core--somewhere? (a_892 a_893 a_894)
  (cond
    ((null a_894) nil)
    ((consp a_894)
      (let* ((s_897 a_892) (s_898 a_893) (s_899 (car a_894)) (s_900 (cdr a_894)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--production?
              (scalpello-stacks-view-core--Placement.environment s_899))
            (scalpello-stacks-view-core--among-these?
              s_897
              s_898
              (scalpello-stacks-view-core--Placement.components s_899)))
          (scalpello-stacks-view-core--somewhere? s_897 s_898 s_900))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-view-core--keeping (a_901 a_902 a_903)
  (cond
    (a_901 (let* ((s_904 a_902) (s_905 a_903)) (cons s_904 s_905)))
    ((not a_901) (let* ((s_907 a_903)) s_907))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-alive? (a_908 a_909)
  (cond
    ((and (consp a_908) (eq (car a_908) 'service))
      (let* ((s_910 a_909))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_910))))
    ((and (consp a_908) (eq (car a_908) 'worker))
      (let* ((s_911 a_909))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_911))))
    ((and (consp a_908) (eq (car a_908) 'job))
      (let* ((s_912 a_909))
        (scalpello-stacks-view-core--observed-alive?/match4678
          s_912
          (list 'job)
          (scalpello-stacks-view-core--LastRun.outcome s_912))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-view-core--enumerate (a_913)
  (cond
    ((null a_913) "")
    ((and (consp a_913) (null (cdr a_913))) (let* ((s_914 (car a_913))) s_914))
    ((consp a_913)
      (let* ((s_915 (car a_913)) (s_916 (cdr a_913)))
        (scalpello-stacks-view-core--concat
          s_915
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--enumerate s_916)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-view-core--none-left? (a_917)
  (cond
    ((null a_917) t)
    ((consp a_917) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-stacks-view-core--items-of (a_920)
  (cond
    ((null a_920) nil)
    ((consp a_920)
      (let* ((s_923 (car a_920)) (s_924 (cdr a_920)))
        (cons
          (scalpello-stacks-view-core--Entry.item s_923)
          (scalpello-stacks-view-core--items-of s_924))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--widths (a_925)
  (cond
    ((null a_925) nil)
    ((consp a_925)
      (let* ((s_928 (car a_925)) (s_929 (cdr a_925)))
        (scalpello-stacks-view-core--widen
          (scalpello-stacks-view-core--widths s_929)
          (scalpello-stacks-view-core--lengths (scalpello-stacks-view-core--Item.cells s_928)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--lengths (a_930)
  (cond
    ((null a_930) nil)
    ((consp a_930)
      (let* ((s_931 (car a_930)) (s_932 (cdr a_930)))
        (cons
          (scalpello-stacks-view-core--string-length
            (scalpello-stacks-view-core--Span.text s_931))
          (scalpello-stacks-view-core--lengths s_932))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-stacks-view-core--widen (a_933 a_934)
  (cond
    ((null a_933) (let* ((s_935 a_934)) s_935))
    ((and (consp a_933) (null a_934))
      (let* ((s_936 (car a_933)) (s_937 (cdr a_933))) (cons s_936 s_937)))
    ((and (consp a_933) (consp a_934))
      (let* ((s_938 (car a_933)) (s_939 (cdr a_933)) (s_940 (car a_934)) (s_941 (cdr a_934)))
        (cons
          (scalpello-stacks-view-core--larger s_938 s_940)
          (scalpello-stacks-view-core--widen s_939 s_941))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-stacks-view-core--fill (a_942 a_943)
  (cond
    ((null a_943) nil)
    ((consp a_943)
      (let* ((s_945 a_942) (s_946 (car a_943)) (s_947 (cdr a_943)))
        (cons
          (scalpello-stacks-view-core--filled
            (scalpello-stacks-view-core--none-left? s_947)
            (scalpello-stacks-view-core--first-width s_945)
            s_946)
          (scalpello-stacks-view-core--fill
            (scalpello-stacks-view-core--other-widths s_945)
            s_947))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-stacks-view-core--header-if (a_948 a_949)
  (cond
    (a_948 nil)
    ((not a_948)
      (let* ((s_953 a_949)) (cons (list 'laid (list 'header-line) nil s_953 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-entries (a_954 a_955 a_956)
  (cond
    ((null a_956) nil)
    ((consp a_956)
      (let* ((s_961 a_954) (s_962 a_955) (s_963 (car a_956)) (s_964 (cdr a_956)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list
              (scalpello-stacks-view-core--Item.id
                (scalpello-stacks-view-core--Entry.item s_963)))
            (scalpello-stacks-view-core--fill
              s_961
              (scalpello-stacks-view-core--Item.cells
                (scalpello-stacks-view-core--Entry.item s_963)))
            (scalpello-stacks-view-core--Item.actions
              (scalpello-stacks-view-core--Entry.item s_963)))
          (scalpello-stacks-view-core--++
            (scalpello-stacks-view-core--details-if
              (scalpello-stacks-view-core--open?
                (scalpello-stacks-view-core--Item.id
                  (scalpello-stacks-view-core--Entry.item s_963))
                s_962)
              (scalpello-stacks-view-core--Entry.details s_963))
            (scalpello-stacks-view-core--lay-entries s_961 s_962 s_964)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-version (a_965 a_966)
  (let* ((s_967 a_965) (s_968 a_966))
    (scalpello-stacks-view-core--decide
      (scalpello-stacks-view-core--real-version? s_968)
      (lambda (yes_969) (list (list 'image s_967 s_968 yes_969)))
      (lambda (_x_970) nil))))

(defun scalpello-stacks-view-core--and (a_971 a_972)
  (cond
    (a_971 (let* ((s_973 a_972)) s_973))
    ((not a_971) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4341/match4352 (_a_975 _a_976 a_977)
  (cond
    ((null a_977) (list 'converging))
    ((consp a_977) (list 'resting))
    (t (error "bottega: health-one-shot/match4341/match4352 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4627 (_a_983 _a_984 a_985)
  (cond
    ((and (consp a_985) (eq (car a_985) 'active))
      (let* ((s_988 (nth 1 a_985))) (scalpello-stacks-view-core--≤? 1 s_988)))
    ((and (consp a_985) (eq (car a_985) 'paused)) nil)
    (t (error "bottega: declared-active?/match4627 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4640 (_a_992 _a_993 a_994)
  (cond
    ((and (consp a_994) (eq (car a_994) 'active))
      (let* ((s_997 (nth 1 a_994))) (scalpello-stacks-view-core--≤? 1 s_997)))
    ((and (consp a_994) (eq (car a_994) 'paused)) nil)
    (t (error "bottega: declared-active?/match4640 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4653 (_a_1001 _a_1002 a_1003)
  (cond
    ((null a_1003) t)
    ((consp a_1003) nil)
    (t (error "bottega: declared-active?/match4653 has no case for these arguments"))))

(defun scalpello-stacks-view-core--production? (a_1009)
  (cond
    ((and (consp a_1009) (eq (car a_1009) 'production)) t)
    ((and (consp a_1009) (eq (car a_1009) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-these? (a_1010 a_1011 a_1012)
  (cond
    ((null a_1012) nil)
    ((consp a_1012)
      (let* ((s_1015 a_1010) (s_1016 a_1011) (s_1017 (car a_1012)) (s_1018 (cdr a_1012)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--same?
              s_1016
              (scalpello-stacks-view-core--Component.name s_1017))
            (funcall s_1015 s_1017))
          (scalpello-stacks-view-core--among-these? s_1015 s_1016 s_1018))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-view-core--≤? (a_1019 a_1020) (<= a_1019 a_1020))

(defun scalpello-stacks-view-core--observed-alive?/match4678 (_a_1021 _a_1022 a_1023)
  (cond ((and (consp a_1023) (eq (car a_1023) 'failed)) nil) (t t)))

(defun scalpello-stacks-view-core--Entry.item (a_1029)
  (cond
    ((and (consp a_1029) (eq (car a_1029) 'entry)) (let* ((s_1031 (nth 1 a_1029))) s_1031))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.cells (a_1033)
  (cond
    ((and (consp a_1033) (eq (car a_1033) 'item)) (let* ((s_1036 (nth 2 a_1033))) s_1036))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-stacks-view-core--string-length (s) (length s))

(defun scalpello-stacks-view-core--larger (a_1039 a_1040)
  (let* ((s_1041 a_1039) (s_1042 a_1040))
    (if (scalpello-stacks-view-core--≤? s_1041 s_1042) s_1042 s_1041)))

(defun scalpello-stacks-view-core--first-width (a_1043)
  (cond
    ((null a_1043) 0)
    ((consp a_1043) (let* ((s_1044 (car a_1043))) s_1044))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-stacks-view-core--filled (a_1046 a_1047 a_1048)
  (cond
    (a_1046 (let* ((s_1050 a_1048)) s_1050))
    ((not a_1046)
      (let* ((s_1051 a_1047) (s_1052 a_1048))
        (list
          'span
          (scalpello-stacks-view-core--Span.tone s_1052)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text s_1052)
            (scalpello-stacks-view-core--spaces
              (scalpello-stacks-view-core--+
                (scalpello-stacks-view-core--gap)
                (scalpello-stacks-view-core--∸
                  s_1051
                  (scalpello-stacks-view-core--string-length
                    (scalpello-stacks-view-core--Span.text s_1052)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-stacks-view-core--other-widths (a_1053)
  (cond
    ((null a_1053) nil)
    ((consp a_1053) (let* ((s_1055 (cdr a_1053))) s_1055))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.id (a_1056)
  (cond
    ((and (consp a_1056) (eq (car a_1056) 'item)) (let* ((s_1058 (nth 1 a_1056))) s_1058))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.actions (a_1061)
  (cond
    ((and (consp a_1061) (eq (car a_1061) 'item)) (let* ((s_1065 (nth 3 a_1061))) s_1065))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-stacks-view-core--open? (a_1066 a_1067)
  (cond
    ((null a_1067) nil)
    ((consp a_1067)
      (let* ((s_1069 a_1066) (s_1070 (car a_1067)))
        (scalpello-stacks-view-core--same? s_1070 s_1069)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Entry.details (a_1071)
  (cond
    ((and (consp a_1071) (eq (car a_1071) 'entry)) (let* ((s_1074 (nth 2 a_1071))) s_1074))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-stacks-view-core--details-if (a_1075 a_1076)
  (cond
    (a_1075
      (let* ((s_1078 a_1076))
        (scalpello-stacks-view-core--lay-details
          (scalpello-stacks-view-core--widths s_1078)
          s_1078)))
    ((not a_1075) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--real-version? (a_1081)
  (let* ((s_1082 a_1081))
    (scalpello-stacks-view-core--and
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1082 ""))
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1082 "latest")))))

(defun scalpello-stacks-view-core--decide (a_1083 a_1084 a_1085)
  (cond
    (a_1083 (let* ((s_1087 a_1084)) (funcall s_1087 (list 'tt))))
    ((not a_1083) (let* ((s_1091 a_1085)) (funcall s_1091 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-view-core--Span.tone (a_1092)
  (cond
    ((and (consp a_1092) (eq (car a_1092) 'span)) (let* ((s_1093 (nth 1 a_1092))) s_1093))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-stacks-view-core--gap () 2)

(defun scalpello-stacks-view-core--∸ (a_1095 a_1096) (max 0 (- a_1095 a_1096)))

(defun scalpello-stacks-view-core--spaces (a_1097)
  (cond
    ((eql a_1097 0) "")
    ((> a_1097 0)
      (let* ((s_1098 (1- a_1097)))
        (scalpello-stacks-view-core--concat " " (scalpello-stacks-view-core--spaces s_1098))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-details (a_1099 a_1100)
  (cond
    ((null a_1100) nil)
    ((consp a_1100)
      (let* ((s_1104 a_1099) (s_1105 (car a_1100)) (s_1106 (cdr a_1100)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-stacks-view-core--Item.id s_1105))
            (cons
              (scalpello-stacks-view-core--indent)
              (scalpello-stacks-view-core--fill
                s_1104
                (scalpello-stacks-view-core--Item.cells s_1105)))
            (scalpello-stacks-view-core--Item.actions s_1105))
          (scalpello-stacks-view-core--lay-details s_1104 s_1106))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-stacks-view-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
