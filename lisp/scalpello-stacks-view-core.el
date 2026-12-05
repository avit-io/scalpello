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
;;   listens-once-read : (≡ (listening (model #:stacks (fresh (:: (stack-of "shop" nil (:: (on-cluster "eu" "production" nil) (:: (on-cluster "us" "production" nil) nil))) nil)) #:asking at-rest #:watching true #:opened nothing)) (:: (on-revert "reload") (:: (listen "declared" "stacks/declared" nil) (:: (listen "changes" "stacks/watch" (:: "eu" nil)) (:: (listen "changes" "stacks/watch" (:: "us" nil)) nil)))))
;;   not-before-reading : (≡ (listening (model #:stacks waiting #:asking asked #:watching false #:opened nothing)) (:: (on-revert "reload") (:: (listen "declared" "stacks/declared" nil) nil)))
;;   not-asked-twice : (≡ (Step.orders (update (model #:stacks waiting #:asking asked #:watching false #:opened nothing) declared-changed)) nil)
;;   once-more-after : (≡ (Step.orders (update (model #:stacks waiting #:asking asked-again #:watching false #:opened nothing) (arrived nil))) (:: read-again nil))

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

(defun scalpello-stacks-view-core-heard (a_81 a_82)
  (let* ((s_83 a_81) (s_84 a_82))
    (if (scalpello-stacks-view-core--same? s_83 "reload")
      (list 'reload)
      (if (scalpello-stacks-view-core--same? s_83 "declared")
        (list 'declared-changed)
        (scalpello-stacks-view-core-from-change s_84)))))

(defun scalpello-stacks-view-core-read-again ()
  (scalpello-stacks-view-core--asking
    (list 'ask (list 'call "stacks/read" nil))
    (lambda (d_85)
      (scalpello-stacks-view-core-from-stacks
        (scalpello-stacks-view-core-all-read
          (lambda (a_86) (scalpello-stacks-view-core-stack-from a_86))
          d_85)))
    (lambda (a_87) (list 'failed-to-read a_87))))

(defun scalpello-stacks-view-core-renewed (a_88 a_89 a_90)
  (let* ((s_91 a_88) (s_92 a_89) (s_93 a_90))
    (scalpello-stacks-view-core--renewed/match8672
      s_91
      s_92
      s_93
      (scalpello-stacks-view-core--component-read
        (scalpello-stacks-view-core--Component.name s_93)
        (scalpello-stacks-view-core--Component.kind s_93)
        (list 'read (scalpello-stacks-view-core--Component.declared s_93))
        (scalpello-stacks-view-core--declared-from
          (scalpello-stacks-view-core--Component.kind s_93)
          s_91)
        (scalpello-stacks-view-core--observed-from
          (scalpello-stacks-view-core--Component.kind s_93)
          s_92)))))

(defun scalpello-stacks-view-core-renew-named (a_94 a_95 a_96 a_97)
  (let* ((s_98 a_94) (s_99 a_95) (s_100 a_96) (s_101 a_97))
    (if (scalpello-stacks-view-core--same? s_98 (scalpello-stacks-view-core--Component.name s_101))
      (scalpello-stacks-view-core-renewed s_99 s_100 s_101)
      s_101)))

(defun scalpello-stacks-view-core-renew-on (a_102 a_103 a_104 a_105 a_106)
  (let* ((s_107 a_102) (s_108 a_103) (s_109 a_104) (s_110 a_105) (s_111 a_106))
    (if (scalpello-stacks-view-core--same? s_107 (scalpello-stacks-view-core--Placement.cluster s_111))
      (list
        'placement
        (scalpello-stacks-view-core--Placement.cluster s_111)
        (scalpello-stacks-view-core--Placement.environment s_111)
        (scalpello-stacks-view-core--map
          (lambda (a_112) (scalpello-stacks-view-core-renew-named s_108 s_109 s_110 a_112))
          (scalpello-stacks-view-core--Placement.components s_111)))
      s_111)))

(defun scalpello-stacks-view-core-renew-in (a_113 a_114 a_115 a_116 a_117)
  (let* ((s_118 a_113) (s_119 a_114) (s_120 a_115) (s_121 a_116) (s_122 a_117))
    (list
      'stack
      (scalpello-stacks-view-core--Stack.name s_122)
      (scalpello-stacks-view-core--Stack.pledges s_122)
      (scalpello-stacks-view-core--map
        (lambda (a_123) (scalpello-stacks-view-core-renew-on s_118 s_119 s_120 s_121 a_123))
        (scalpello-stacks-view-core--Stack.placements s_122)))))

(defun scalpello-stacks-view-core-renew-all (a_124 a_125 a_126 a_127 a_128)
  (let* ((s_129 a_124) (s_130 a_125) (s_131 a_126) (s_132 a_127) (s_133 a_128))
    (scalpello-stacks-view-core--map
      (lambda (a_134) (scalpello-stacks-view-core-renew-in s_129 s_130 s_131 s_132 a_134))
      s_133)))

(defun scalpello-stacks-view-core-ask-to-read (a_135)
  (let* ((s_136 a_135))
    (scalpello-stacks-view-core--ask-to-read/match8819
      s_136
      (scalpello-stacks-view-core-Model.asking s_136))))

(defun scalpello-stacks-view-core-answered (a_137 a_138 a_139 a_140 a_141)
  (cond
    ((and (consp a_137) (eq (car a_137) 'asked-again))
      (let* ((s_142 a_138) (s_143 a_139) (s_144 a_140) (s_145 a_141))
        (list
          'step
          (list 'model s_142 (list 'asked) s_143 s_144)
          (scalpello-stacks-view-core--++
            s_145
            (cons (scalpello-stacks-view-core-read-again) nil)))))
    (t
      (let* ((s_147 a_138) (s_148 a_139) (s_149 a_140) (s_150 a_141))
        (list 'step (list 'model s_147 (list 'at-rest) s_148 s_149) s_150)))))

(defun scalpello-stacks-view-core-update (a_151 a_152)
  (cond
    ((and (consp a_152) (eq (car a_152) 'arrived))
      (let* ((s_153 a_151) (s_154 (nth 1 a_152)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_153)
          (scalpello-stacks-view-core--now
            s_154
            (scalpello-stacks-view-core-Model.stacks s_153))
          t
          (scalpello-stacks-view-core-Model.opened s_153)
          nil)))
    ((and (consp a_152) (eq (car a_152) 'failed-to-read))
      (let* ((s_155 a_151) (s_156 (nth 1 a_152)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_155)
          (scalpello-stacks-view-core--lost
            s_156
            (scalpello-stacks-view-core-Model.stacks s_155))
          (scalpello-stacks-view-core-Model.watching s_155)
          (scalpello-stacks-view-core-Model.opened s_155)
          (cons
            (list 'say (scalpello-stacks-view-core--concat "the stacks cannot be read: " s_156))
            nil))))
    ((and (consp a_152) (eq (car a_152) 'changed))
      (let* ((s_157 a_151) (s_158 (nth 1 a_152)) (s_159 (nth 2 a_152)) (s_160 (nth 3 a_152)) (s_161 (nth 4 a_152)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--amend
              (lambda (a_162)
                (scalpello-stacks-view-core-renew-all s_158 s_159 s_160 s_161 a_162))
              (scalpello-stacks-view-core-Model.stacks s_157))
            (scalpello-stacks-view-core-Model.asking s_157)
            (scalpello-stacks-view-core-Model.watching s_157)
            (scalpello-stacks-view-core-Model.opened s_157))
          nil)))
    ((and (consp a_152) (eq (car a_152) 'watch-ended))
      (let* ((s_163 a_151) (s_164 (nth 1 a_152)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--lost
              s_164
              (scalpello-stacks-view-core-Model.stacks s_163))
            (scalpello-stacks-view-core-Model.asking s_163)
            nil
            (scalpello-stacks-view-core-Model.opened s_163))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "no longer listening: " s_164))
            nil))))
    ((and (consp a_152) (eq (car a_152) 'open))
      (let* ((s_165 a_151) (s_166 (nth 1 a_152)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_165)
            (scalpello-stacks-view-core-Model.asking s_165)
            (scalpello-stacks-view-core-Model.watching s_165)
            (scalpello-stacks-view-core--toggle
              s_166
              (scalpello-stacks-view-core-Model.opened s_165)))
          nil)))
    ((and (consp a_152) (eq (car a_152) 'declared-changed))
      (let* ((s_167 a_151)) (scalpello-stacks-view-core-ask-to-read s_167)))
    ((and (consp a_152) (eq (car a_152) 'reload))
      (let* ((s_168 a_151)) (scalpello-stacks-view-core-ask-to-read s_168)))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-stacks-view-core-kind-word (a_169)
  (cond
    ((and (consp a_169) (eq (car a_169) 'service)) "service")
    ((and (consp a_169) (eq (car a_169) 'worker)) "worker")
    ((and (consp a_169) (eq (car a_169) 'job)) "job")
    (t (error "bottega: kind-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-environment-word (a_170)
  (cond
    ((and (consp a_170) (eq (car a_170) 'production)) "production")
    ((and (consp a_170) (eq (car a_170) 'staging)) "staging")
    (t (error "bottega: environment-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-presence-words (a_171)
  (cond
    ((and (consp a_171) (eq (car a_171) 'active))
      (let* ((s_172 (nth 1 a_171)))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show s_172)
          " replicas")))
    ((and (consp a_171) (eq (car a_171) 'paused))
      (let* ((s_173 (nth 1 a_171))) (scalpello-stacks-view-core--concat "paused: " s_173)))
    (t (error "bottega: presence-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-steady-words (a_174)
  (let* ((s_175 a_174))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_175))
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-presence-words
          (scalpello-stacks-view-core--Steady.presence s_175))))))

(defun scalpello-stacks-view-core-pause-words (a_176)
  (cond
    ((null a_176) "")
    ((consp a_176)
      (let* ((s_177 (car a_176))) (scalpello-stacks-view-core--concat ", paused: " s_177)))
    (t (error "bottega: pause-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-one-shot-words (a_178)
  (let* ((s_179 a_178))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_179))
      (scalpello-stacks-view-core-pause-words (scalpello-stacks-view-core--OneShot.pause s_179)))))

(defun scalpello-stacks-view-core-declared-words (a_180 a_181)
  (cond
    ((and (consp a_180) (eq (car a_180) 'service))
      (let* ((s_182 a_181)) (scalpello-stacks-view-core-steady-words s_182)))
    ((and (consp a_180) (eq (car a_180) 'worker))
      (let* ((s_183 a_181)) (scalpello-stacks-view-core-steady-words s_183)))
    ((and (consp a_180) (eq (car a_180) 'job))
      (let* ((s_184 a_181)) (scalpello-stacks-view-core-one-shot-words s_184)))
    (t (error "bottega: declared-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-live-words (a_185)
  (let* ((s_186 a_185))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Live.image s_186)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show (scalpello-stacks-view-core--Live.ready s_186))
          " ready")))))

(defun scalpello-stacks-view-core-outcome-word (a_187)
  (cond
    ((and (consp a_187) (eq (car a_187) 'never-ran)) "never ran")
    ((and (consp a_187) (eq (car a_187) 'in-progress)) "in progress")
    ((and (consp a_187) (eq (car a_187) 'succeeded)) "succeeded")
    ((and (consp a_187) (eq (car a_187) 'failed)) "failed")
    (t (error "bottega: outcome-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-last-run-words (a_188)
  (let* ((s_189 a_188))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--LastRun.image s_189)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-outcome-word
          (scalpello-stacks-view-core--LastRun.outcome s_189))))))

(defun scalpello-stacks-view-core-observed-words (a_190 a_191)
  (cond
    ((and (consp a_190) (eq (car a_190) 'service))
      (let* ((s_192 a_191)) (scalpello-stacks-view-core-live-words s_192)))
    ((and (consp a_190) (eq (car a_190) 'worker))
      (let* ((s_193 a_191)) (scalpello-stacks-view-core-live-words s_193)))
    ((and (consp a_190) (eq (car a_190) 'job))
      (let* ((s_194 a_191)) (scalpello-stacks-view-core-last-run-words s_194)))
    (t (error "bottega: observed-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-tone (a_195)
  (cond
    ((and (consp a_195) (eq (car a_195) 'aligned)) (list 'good))
    ((and (consp a_195) (eq (car a_195) 'resting)) (list 'muted))
    ((and (consp a_195) (eq (car a_195) 'unsynced)) (list 'caution))
    ((and (consp a_195) (eq (car a_195) 'converging)) (list 'caution))
    ((and (consp a_195) (eq (car a_195) 'broken)) (list 'bad))
    (t (error "bottega: health-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-cell (a_196)
  (let* ((s_197 a_196))
    (scalpello-stacks-view-core--toned
      (scalpello-stacks-view-core-health-tone (scalpello-stacks-view-core--health s_197))
      (scalpello-stacks-view-core--health-in-words s_197))))

(defun scalpello-stacks-view-core-member? (a_198 a_199)
  (cond
    ((null a_199) nil)
    ((consp a_199)
      (let* ((s_201 a_198) (s_202 (car a_199)) (s_203 (cdr a_199)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same? s_201 s_202)
          (scalpello-stacks-view-core-member? s_201 s_203))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-stacks-view-core-add-new (a_204 a_205)
  (let* ((s_206 a_204) (s_207 a_205))
    (if (scalpello-stacks-view-core-member? s_206 s_207)
      s_207
      (scalpello-stacks-view-core--++ s_207 (cons s_206 nil)))))

(defun scalpello-stacks-view-core-names-in (a_208 a_209)
  (cond
    ((null a_208) (let* ((s_210 a_209)) s_210))
    ((consp a_208)
      (let* ((s_211 (car a_208)) (s_212 (cdr a_208)) (s_213 a_209))
        (scalpello-stacks-view-core-names-in
          s_212
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Component.name s_211)
            s_213))))
    (t (error "bottega: names-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-names-across (a_214 a_215)
  (cond
    ((null a_214) (let* ((s_216 a_215)) s_216))
    ((consp a_214)
      (let* ((s_217 (car a_214)) (s_218 (cdr a_214)) (s_219 a_215))
        (scalpello-stacks-view-core-names-across
          s_218
          (scalpello-stacks-view-core-names-in
            (scalpello-stacks-view-core--Placement.components s_217)
            s_219))))
    (t (error "bottega: names-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-find-component (a_220 a_221)
  (cond
    ((null a_221) nil)
    ((consp a_221)
      (let* ((s_223 a_220) (s_224 (car a_221)) (s_225 (cdr a_221)))
        (if (scalpello-stacks-view-core--same? s_223 (scalpello-stacks-view-core--Component.name s_224))
          (list s_224)
          (scalpello-stacks-view-core-find-component s_223 s_225))))
    (t (error "bottega: find-component has no case for these arguments"))))

(defun scalpello-stacks-view-core-cell-of (a_226)
  (cond
    ((null a_226) (scalpello-stacks-view-core--toned (list 'muted) "-"))
    ((consp a_226) (let* ((s_227 (car a_226))) (scalpello-stacks-view-core-health-cell s_227)))
    (t (error "bottega: cell-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-cells-across (a_228 a_229)
  (cond
    ((null a_229) nil)
    ((consp a_229)
      (let* ((s_231 a_228) (s_232 (car a_229)) (s_233 (cdr a_229)))
        (cons
          (scalpello-stacks-view-core-cell-of
            (scalpello-stacks-view-core-find-component
              s_231
              (scalpello-stacks-view-core--Placement.components s_232)))
          (scalpello-stacks-view-core-cells-across s_231 s_233))))
    (t (error "bottega: cells-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-cluster-names (a_234)
  (cond
    ((null a_234) nil)
    ((consp a_234)
      (let* ((s_235 (car a_234)) (s_236 (cdr a_234)))
        (cons
          (scalpello-stacks-view-core--toned
            (list 'muted)
            (scalpello-stacks-view-core--Placement.cluster s_235))
          (scalpello-stacks-view-core-cluster-names s_236))))
    (t (error "bottega: cluster-names has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-item (a_237 a_238 a_239)
  (cond
    ((null a_239) nil)
    ((consp a_239)
      (let* ((s_242 a_237) (s_243 a_238) (s_244 (car a_239)))
        (cons
          (list
            'item
            (scalpello-stacks-view-core--concat
              s_242
              (scalpello-stacks-view-core--concat
                "@"
                (scalpello-stacks-view-core--Placement.cluster s_243)))
            (cons
              (scalpello-stacks-view-core--plain
                (scalpello-stacks-view-core--Placement.cluster s_243))
              (cons
                (scalpello-stacks-view-core--toned
                  (list 'muted)
                  (scalpello-stacks-view-core-environment-word
                    (scalpello-stacks-view-core--Placement.environment s_243)))
                (cons
                  (scalpello-stacks-view-core--plain
                    (scalpello-stacks-view-core--concat
                      "declared "
                      (scalpello-stacks-view-core-declared-words
                        (scalpello-stacks-view-core--Component.kind s_244)
                        (scalpello-stacks-view-core--Component.declared s_244))))
                  (cons
                    (scalpello-stacks-view-core--plain
                      (scalpello-stacks-view-core--concat
                        "observed "
                        (scalpello-stacks-view-core-observed-words
                          (scalpello-stacks-view-core--Component.kind s_244)
                          (scalpello-stacks-view-core--Component.observed s_244))))
                    (cons (scalpello-stacks-view-core-health-cell s_244) nil)))))
            nil)
          nil)))
    (t (error "bottega: state-item has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-items (a_245 a_246 a_247)
  (cond
    ((null a_247) nil)
    ((consp a_247)
      (let* ((s_250 a_245) (s_251 a_246) (s_252 (car a_247)) (s_253 (cdr a_247)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-state-item
            s_250
            s_252
            (scalpello-stacks-view-core-find-component
              s_251
              (scalpello-stacks-view-core--Placement.components s_252)))
          (scalpello-stacks-view-core-state-items s_250 s_251 s_253))))
    (t (error "bottega: state-items has no case for these arguments"))))

(defun scalpello-stacks-view-core-component-entry (a_254 a_255 a_256)
  (let* ((s_257 a_254) (s_258 a_255) (s_259 a_256))
    (list
      'entry
      (list
        'item
        (scalpello-stacks-view-core--concat
          s_257
          (scalpello-stacks-view-core--concat "/" s_259))
        (cons
          (scalpello-stacks-view-core--plain s_259)
          (scalpello-stacks-view-core-cells-across s_259 s_258))
        (cons
          (list
            'action
            "RET"
            "states"
            (list
              'open
              (scalpello-stacks-view-core--concat
                s_257
                (scalpello-stacks-view-core--concat "/" s_259))))
          nil))
      (scalpello-stacks-view-core-state-items
        (scalpello-stacks-view-core--concat
          s_257
          (scalpello-stacks-view-core--concat "/" s_259))
        s_259
        s_258))))

(defun scalpello-stacks-view-core-warning-notes (a_260)
  (cond
    ((null a_260) nil)
    ((consp a_260)
      (let* ((s_261 (car a_260)) (s_262 (cdr a_260)))
        (cons
          (list
            'note
            (scalpello-stacks-view-core--toned
              (list 'bad)
              (scalpello-stacks-view-core--concat "  " s_261)))
          (scalpello-stacks-view-core-warning-notes s_262))))
    (t (error "bottega: warning-notes has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-tone (a_263)
  (cond
    ((null a_263) (list 'neutral))
    ((consp a_263) (list 'bad))
    (t (error "bottega: stack-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-blocks (a_266 a_267)
  (let* ((s_268 a_266) (s_269 a_267))
    (cons
      (list 'note (scalpello-stacks-view-core--plain ""))
      (cons
        (list
          'heading
          (scalpello-stacks-view-core--toned
            (scalpello-stacks-view-core-stack-tone (scalpello-stacks-view-core--warnings s_269))
            (scalpello-stacks-view-core--Stack.name s_269)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-warning-notes
            (scalpello-stacks-view-core--warnings s_269))
          (cons
            (list
              'table
              (cons
                (scalpello-stacks-view-core--plain "")
                (scalpello-stacks-view-core-cluster-names
                  (scalpello-stacks-view-core--Stack.placements s_269)))
              (scalpello-stacks-view-core--map
                (let ((p_270 (scalpello-stacks-view-core--Stack.name s_269)) (p_271 (scalpello-stacks-view-core--Stack.placements s_269)))
                  (lambda (a_272)
                    (scalpello-stacks-view-core-component-entry p_270 p_271 a_272)))
                (scalpello-stacks-view-core-names-across
                  (scalpello-stacks-view-core--Stack.placements s_269)
                  nil))
              s_268)
            nil))))))

(defun scalpello-stacks-view-core-all-blocks (a_273 a_274)
  (cond
    ((null a_274) nil)
    ((consp a_274)
      (let* ((s_276 a_273) (s_277 (car a_274)) (s_278 (cdr a_274)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-stack-blocks s_276 s_277)
          (scalpello-stacks-view-core-all-blocks s_276 s_278))))
    (t (error "bottega: all-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-warnings (a_279)
  (cond
    ((null a_279) nil)
    ((consp a_279)
      (let* ((s_280 (car a_279)) (s_281 (cdr a_279)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warnings s_280)
          (scalpello-stacks-view-core-all-warnings s_281))))
    (t (error "bottega: all-warnings has no case for these arguments"))))

(defun scalpello-stacks-view-core-counted (a_282 a_283)
  (let* ((s_284 a_282) (s_285 a_283))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--show s_284)
      (scalpello-stacks-view-core--concat
        " "
        (if (scalpello-stacks-view-core--nat=? s_284 1)
          s_285
          (scalpello-stacks-view-core--concat s_285 "s"))))))

(defun scalpello-stacks-view-core-headline-of (a_286 a_287)
  (cond
    ((null a_287)
      (let* ((s_288 a_286))
        (scalpello-stacks-view-core--toned
          (list 'good)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted s_288 "stack")
            ": every pledge holds"))))
    ((consp a_287)
      (let* ((s_289 a_286) (s_290 (car a_287)) (s_291 (cdr a_287)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted
              (scalpello-stacks-view-core--length (cons s_290 s_291))
              "warning")
            (scalpello-stacks-view-core--concat
              ", on "
              (scalpello-stacks-view-core-counted s_289 "stack"))))))
    (t (error "bottega: headline-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-headline (a_292)
  (let* ((s_293 a_292))
    (scalpello-stacks-view-core--headline/match9627
      s_293
      (scalpello-stacks-view-core-Model.stacks s_293))))

(defun scalpello-stacks-view-core-stacks-or-none (a_294)
  (cond
    ((null a_294) nil)
    ((consp a_294) (let* ((s_295 (car a_294))) s_295))
    (t (error "bottega: stacks-or-none has no case for these arguments"))))

(defun scalpello-stacks-view-core-view (a_296)
  (let* ((s_297 a_296))
    (list
      'layout
      (cons
        (list 'heading (scalpello-stacks-view-core-headline s_297))
        (scalpello-stacks-view-core-all-blocks
          (scalpello-stacks-view-core-Model.opened s_297)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_297)))))
      nil)))

(defun scalpello-stacks-view-core-render (a_298)
  (let* ((s_299 a_298))
    (scalpello-stacks-view-core--lay-out (scalpello-stacks-view-core-view s_299))))

(defun scalpello-stacks-view-core-clusters-in (a_300 a_301)
  (cond
    ((null a_300) (let* ((s_302 a_301)) s_302))
    ((consp a_300)
      (let* ((s_303 (car a_300)) (s_304 (cdr a_300)) (s_305 a_301))
        (scalpello-stacks-view-core-clusters-in
          s_304
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Placement.cluster s_303)
            s_305))))
    (t (error "bottega: clusters-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-clusters-of (a_306 a_307)
  (cond
    ((null a_306) (let* ((s_308 a_307)) s_308))
    ((consp a_306)
      (let* ((s_309 (car a_306)) (s_310 (cdr a_306)) (s_311 a_307))
        (scalpello-stacks-view-core-clusters-of
          s_310
          (scalpello-stacks-view-core-clusters-in
            (scalpello-stacks-view-core--Stack.placements s_309)
            s_311))))
    (t (error "bottega: clusters-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-watch-of (a_312)
  (let* ((s_313 a_312)) (list 'listen "changes" "stacks/watch" (cons s_313 nil))))

(defun scalpello-stacks-view-core-watches (a_314 a_315)
  (cond
    (a_314
      (let* ((s_316 a_315))
        (scalpello-stacks-view-core--map
          (lambda (a_317) (scalpello-stacks-view-core-watch-of a_317))
          (scalpello-stacks-view-core-clusters-of s_316 nil))))
    ((not a_314) nil)
    (t (error "bottega: watches has no case for these arguments"))))

(defun scalpello-stacks-view-core-listening (a_319)
  (let* ((s_320 a_319))
    (cons
      (scalpello-stacks-view-core--on-revert "reload")
      (cons
        (list 'listen "declared" "stacks/declared" nil)
        (scalpello-stacks-view-core-watches
          (scalpello-stacks-view-core-Model.watching s_320)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_320))))))))

(defun scalpello-stacks-view-core-fleet ()
  (list
    'app
    (list
      'step
      (list 'model (list 'waiting) (list 'asked) nil nil)
      (cons (scalpello-stacks-view-core-read-again) nil))
    (lambda (a_321) (lambda (a_322) (scalpello-stacks-view-core-update a_321 a_322)))
    (lambda (a_323) (scalpello-stacks-view-core-render a_323))
    (lambda (a_324) (lambda (a_325) (scalpello-stacks-view-core-heard a_324 a_325)))
    (lambda (a_326) (scalpello-stacks-view-core-listening a_326))))

(defun scalpello-stacks-view-core-items-datum (a_327)
  (cond
    ((null a_327) (list 'none))
    ((consp a_327)
      (let* ((s_328 (car a_327)) (s_329 (cdr a_327)))
        (list 'cell s_328 (scalpello-stacks-view-core-items-datum s_329))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-texts-datum (a_330)
  (cond
    ((null a_330) (list 'none))
    ((consp a_330)
      (let* ((s_331 (car a_330)) (s_332 (cdr a_330)))
        (list 'cell (list 'text s_331) (scalpello-stacks-view-core-texts-datum s_332))))
    (t (error "bottega: texts-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-running (a_333 a_334 a_335 a_336 a_337)
  (let* ((s_338 a_333) (s_339 a_334) (s_340 a_335) (s_341 a_336) (s_342 a_337))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_338)
        (cons
          (list 'text s_339)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_340) (cons (list 'number s_341) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_340) (cons (list 'number s_341) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number s_342) (cons (list 'text s_340) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-pausing (a_343 a_344 a_345 a_346)
  (let* ((s_347 a_343) (s_348 a_344) (s_349 a_345) (s_350 a_346))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_347)
        (cons
          (list 'text s_348)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_349) (cons (list 'text s_350) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_349) (cons (list 'text s_350) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number 0) (cons (list 'text s_349) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-on (a_351 a_352)
  (let* ((s_353 a_351) (s_354 a_352))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_353)
        (cons
          (list 'text "production")
          (cons (scalpello-stacks-view-core-items-datum s_354) nil))))))

(defun scalpello-stacks-view-core-shop-on (a_355 a_356)
  (let* ((s_357 a_355) (s_358 a_356))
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
              (cons (scalpello-stacks-view-core-items-datum (cons s_357 (cons s_358 nil))) nil))))
        nil))))

(defun scalpello-stacks-view-core-answering (a_359 a_360)
  (cond
    ((and (consp a_360) (eq (car a_360) 'call))
      (let* ((s_361 a_359)) (list (list 'gives s_361))))
    (t nil)))

(defun scalpello-stacks-view-core-a-good-day (a_366)
  (let* ((s_367 a_366))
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
      s_367)))

(defun scalpello-stacks-view-core-maintenance (a_368)
  (let* ((s_369 a_368))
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
      s_369)))

(defun scalpello-stacks-view-core-a-latest (a_370)
  (let* ((s_371 a_370))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons (scalpello-stacks-view-core-running "api" "service" "api:latest" 3 3) nil))
        (scalpello-stacks-view-core-on "us" nil))
      s_371)))

(defun scalpello-stacks-view-core-Asking.name (a_372)
  (cond
    ((and (consp a_372) (eq (car a_372) 'at-rest)) "at-rest")
    ((and (consp a_372) (eq (car a_372) 'asked)) "asked")
    ((and (consp a_372) (eq (car a_372) 'asked-again)) "asked-again")
    (t (error "bottega: Asking.name has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.asking (a_373)
  (cond
    ((and (consp a_373) (eq (car a_373) 'model)) (let* ((s_375 (nth 2 a_373))) s_375))
    (t (error "bottega: Model.asking has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.opened (a_378)
  (cond
    ((and (consp a_378) (eq (car a_378) 'model)) (let* ((s_382 (nth 4 a_378))) s_382))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.stacks (a_383)
  (cond
    ((and (consp a_383) (eq (car a_383) 'model)) (let* ((s_384 (nth 1 a_383))) s_384))
    (t (error "bottega: Model.stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.watching (a_388)
  (cond
    ((and (consp a_388) (eq (car a_388) 'model)) (let* ((s_391 (nth 3 a_388))) s_391))
    (t (error "bottega: Model.watching has no case for these arguments"))))

(defun scalpello-stacks-view-core--read-component (a_393 a_394 a_395 a_396 a_397)
  (let* ((s_398 a_393) (s_399 a_394) (s_400 a_395) (s_401 a_396) (s_402 a_397))
    (scalpello-stacks-view-core--of-kind
      s_398
      (scalpello-stacks-view-core--kind-from s_399)
      s_400
      s_401
      s_402)))

(defun scalpello-stacks-view-core--on-cluster (a_403 a_404 a_405)
  (let* ((s_406 a_403) (s_407 a_404) (s_408 a_405))
    (list 'placement s_406 (scalpello-stacks-view-core--environment-from s_407) s_408)))

(defun scalpello-stacks-view-core--concat (a b) (concat a b))

(defun scalpello-stacks-view-core--pledge-of (a_411 a_412)
  (let* ((s_413 a_411) (s_414 a_412)) (list 'pledge s_413 s_414)))

(defun scalpello-stacks-view-core--text-from (a_415)
  (cond
    ((and (consp a_415) (eq (car a_415) 'text)) (let* ((s_416 (nth 1 a_415))) (list s_416)))
    (t nil)))

(defun scalpello-stacks-view-core--all-of (a_418 a_419)
  (cond
    ((and (consp a_419) (eq (car a_419) 'none)) (list nil))
    ((and (consp a_419) (eq (car a_419) 'cell))
      (let* ((s_423 a_418) (s_424 (nth 1 a_419)) (s_425 (nth 2 a_419)))
        (scalpello-stacks-view-core--together
          (funcall s_423 s_424)
          (scalpello-stacks-view-core--all-of s_423 s_425))))
    (t nil)))

(defun scalpello-stacks-view-core--stack-of (a_429 a_430 a_431)
  (let* ((s_432 a_429) (s_433 a_430) (s_434 a_431)) (list 'stack s_432 s_433 s_434)))

(defun scalpello-stacks-view-core--same? (a_435 a_436)
  (let* ((s_437 a_435) (s_438 a_436))
    (scalpello-stacks-view-core--not (scalpello-stacks-view-core--distinct? s_437 s_438))))

(defun scalpello-stacks-view-core--asking (a_439 a_440 a_441)
  (let* ((s_444 a_439) (s_445 a_440) (s_446 a_441))
    (list
      'perform
      (list
        'recover
        (scalpello-stacks-view-core--as s_445 s_444)
        (lambda (why_447) (list 'ret (funcall s_446 why_447)))))))

(defun scalpello-stacks-view-core--Component.name (a_448)
  (cond
    ((and (consp a_448) (eq (car a_448) 'component)) (let* ((s_449 (nth 1 a_448))) s_449))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.kind (a_454)
  (cond
    ((and (consp a_454) (eq (car a_454) 'component)) (let* ((s_456 (nth 2 a_454))) s_456))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.declared (a_460)
  (cond
    ((and (consp a_460) (eq (car a_460) 'component)) (let* ((s_463 (nth 3 a_460))) s_463))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-from (a_466 a_467)
  (cond
    ((and (consp a_466) (eq (car a_466) 'service))
      (let* ((s_468 a_467)) (scalpello-stacks-view-core--steady-from s_468)))
    ((and (consp a_466) (eq (car a_466) 'worker))
      (let* ((s_469 a_467)) (scalpello-stacks-view-core--steady-from s_469)))
    ((and (consp a_466) (eq (car a_466) 'job))
      (let* ((s_470 a_467)) (scalpello-stacks-view-core--one-shot-from s_470)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-from (a_471 a_472)
  (cond
    ((and (consp a_471) (eq (car a_471) 'service))
      (let* ((s_473 a_472)) (scalpello-stacks-view-core--live-from s_473)))
    ((and (consp a_471) (eq (car a_471) 'worker))
      (let* ((s_474 a_472)) (scalpello-stacks-view-core--live-from s_474)))
    ((and (consp a_471) (eq (car a_471) 'job))
      (let* ((s_475 a_472)) (scalpello-stacks-view-core--last-run-from s_475)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--component-read (a_476 a_477 a_478 a_479 a_480)
  (cond
    ((and (consp a_478) (eq (car a_478) 'read) (consp a_479) (eq (car a_479) 'read) (consp a_480) (eq (car a_480) 'read))
      (let* ((s_481 a_476) (s_482 a_477) (s_483 (nth 1 a_478)) (s_484 (nth 1 a_479)) (s_485 (nth 1 a_480)))
        (list
          'read
          (list
            'component
            s_481
            s_482
            s_483
            (scalpello-stacks-view-core--empty?
              (scalpello-stacks-view-core--touched s_482 s_483 s_484))
            s_485))))
    ((and (consp a_478) (eq (car a_478) 'unreadable))
      (let* ((s_486 a_476) (s_488 (nth 1 a_478)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_486
            (scalpello-stacks-view-core--concat ", in git: " s_488)))))
    ((and (consp a_479) (eq (car a_479) 'unreadable))
      (let* ((s_491 a_476) (s_494 (nth 1 a_479)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_491
            (scalpello-stacks-view-core--concat ", on the cluster: " s_494)))))
    ((and (consp a_480) (eq (car a_480) 'unreadable))
      (let* ((s_496 a_476) (s_500 (nth 1 a_480)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_496
            (scalpello-stacks-view-core--concat ", observed: " s_500)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--renewed/match8672 (_a_501 _a_502 a_503 a_504)
  (cond
    ((and (consp a_504) (eq (car a_504) 'read)) (let* ((s_508 (nth 1 a_504))) s_508))
    ((and (consp a_504) (eq (car a_504) 'unreadable)) (let* ((s_511 a_503)) s_511))
    (t (error "bottega: renewed/match8672 has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.cluster (a_513)
  (cond
    ((and (consp a_513) (eq (car a_513) 'placement)) (let* ((s_514 (nth 1 a_513))) s_514))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.environment (a_517)
  (cond
    ((and (consp a_517) (eq (car a_517) 'placement)) (let* ((s_519 (nth 2 a_517))) s_519))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.components (a_521)
  (cond
    ((and (consp a_521) (eq (car a_521) 'placement)) (let* ((s_524 (nth 3 a_521))) s_524))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-view-core--map (a_525 a_526)
  (cond
    ((null a_526) nil)
    ((consp a_526)
      (let* ((s_532 a_525) (s_533 (car a_526)) (s_534 (cdr a_526)))
        (cons (funcall s_532 s_533) (scalpello-stacks-view-core--map s_532 s_534))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.name (a_535)
  (cond
    ((and (consp a_535) (eq (car a_535) 'stack)) (let* ((s_536 (nth 1 a_535))) s_536))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.pledges (a_539)
  (cond
    ((and (consp a_539) (eq (car a_539) 'stack)) (let* ((s_541 (nth 2 a_539))) s_541))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.placements (a_543)
  (cond
    ((and (consp a_543) (eq (car a_543) 'stack)) (let* ((s_546 (nth 3 a_543))) s_546))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-view-core--ask-to-read/match8819 (a_547 a_548)
  (cond
    ((and (consp a_548) (eq (car a_548) 'at-rest))
      (let* ((s_549 a_547))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_549)
            (list 'asked)
            (scalpello-stacks-view-core-Model.watching s_549)
            (scalpello-stacks-view-core-Model.opened s_549))
          (cons (scalpello-stacks-view-core-read-again) nil))))
    (t
      (let* ((s_550 a_547))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_550)
            (list 'asked-again)
            (scalpello-stacks-view-core-Model.watching s_550)
            (scalpello-stacks-view-core-Model.opened s_550))
          nil)))))

(defun scalpello-stacks-view-core--++ (a_552 a_553)
  (cond
    ((null a_552) (let* ((s_555 a_553)) s_555))
    ((consp a_552)
      (let* ((s_557 (car a_552)) (s_558 (cdr a_552)) (s_559 a_553))
        (cons s_557 (scalpello-stacks-view-core--++ s_558 s_559))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-view-core--now (a_560 _a_561)
  (let* ((s_563 a_560)) (list 'fresh s_563)))

(defun scalpello-stacks-view-core--lost (a_565 a_566)
  (cond
    ((and (consp a_566) (eq (car a_566) 'fresh))
      (let* ((s_568 a_565) (s_569 (nth 1 a_566))) (list 'stale s_569 s_568)))
    ((and (consp a_566) (eq (car a_566) 'stale))
      (let* ((s_571 a_565) (s_572 (nth 1 a_566))) (list 'stale s_572 s_571)))
    (t (let* ((s_575 a_565)) (list 'unread s_575)))))

(defun scalpello-stacks-view-core--amend (a_577 a_578)
  (cond
    ((and (consp a_578) (eq (car a_578) 'fresh))
      (let* ((s_580 a_577) (s_581 (nth 1 a_578))) (list 'fresh (funcall s_580 s_581))))
    ((and (consp a_578) (eq (car a_578) 'stale))
      (let* ((s_583 a_577) (s_584 (nth 1 a_578)) (s_585 (nth 2 a_578)))
        (list 'stale (funcall s_583 s_584) s_585)))
    (t (let* ((s_588 a_578)) s_588))))

(defun scalpello-stacks-view-core--toggle (a_589 a_590)
  (cond
    ((null a_590) (let* ((s_591 a_589)) (list s_591)))
    ((consp a_590)
      (let* ((s_592 a_589) (s_593 (car a_590)))
        (if (scalpello-stacks-view-core--same? s_593 s_592) nil (list s_592))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-stacks-view-core--show (n) (number-to-string n))

(defun scalpello-stacks-view-core--Steady.image (a_595)
  (cond
    ((and (consp a_595) (eq (car a_595) 'steady)) (let* ((s_596 (nth 1 a_595))) s_596))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-text (a_598)
  (let* ((s_599 a_598))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Image.name s_599)
      (scalpello-stacks-view-core--concat ":" (scalpello-stacks-view-core--Image.version s_599)))))

(defun scalpello-stacks-view-core--Steady.presence (a_600)
  (cond
    ((and (consp a_600) (eq (car a_600) 'steady)) (let* ((s_602 (nth 2 a_600))) s_602))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.image (a_603)
  (cond
    ((and (consp a_603) (eq (car a_603) 'oneShot)) (let* ((s_604 (nth 1 a_603))) s_604))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.pause (a_606)
  (cond
    ((and (consp a_606) (eq (car a_606) 'oneShot)) (let* ((s_608 (nth 2 a_606))) s_608))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.image (a_609)
  (cond
    ((and (consp a_609) (eq (car a_609) 'live)) (let* ((s_611 (nth 2 a_609))) s_611))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.ready (a_612)
  (cond
    ((and (consp a_612) (eq (car a_612) 'live)) (let* ((s_613 (nth 1 a_612))) s_613))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.image (a_615)
  (cond
    ((and (consp a_615) (eq (car a_615) 'lastRun)) (let* ((s_617 (nth 2 a_615))) s_617))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.outcome (a_618)
  (cond
    ((and (consp a_618) (eq (car a_618) 'lastRun)) (let* ((s_619 (nth 1 a_618))) s_619))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-view-core--health (a_621)
  (let* ((s_622 a_621))
    (if (scalpello-stacks-view-core--Component.synced s_622)
      (scalpello-stacks-view-core--health-by-kind
        (scalpello-stacks-view-core--Component.kind s_622)
        (scalpello-stacks-view-core--Component.declared s_622)
        (scalpello-stacks-view-core--Component.observed s_622))
      (list 'unsynced))))

(defun scalpello-stacks-view-core--health-in-words (a_623)
  (let* ((s_624 a_623))
    (scalpello-stacks-view-core--health-in-words/match6916
      s_624
      (scalpello-stacks-view-core--health s_624))))

(defun scalpello-stacks-view-core--toned (a_625 a_626)
  (let* ((s_627 a_625) (s_628 a_626)) (list 'span s_627 s_628)))

(defun scalpello-stacks-view-core--or (a_629 a_630)
  (cond
    (a_629 t)
    ((not a_629) (let* ((s_632 a_630)) s_632))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-view-core--plain (a_633)
  (let* ((s_634 a_633)) (list 'span (list 'neutral) s_634)))

(defun scalpello-stacks-view-core--Component.observed (a_635)
  (cond
    ((and (consp a_635) (eq (car a_635) 'component)) (let* ((s_640 (nth 5 a_635))) s_640))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings (a_641)
  (let* ((s_642 a_641))
    (scalpello-stacks-view-core--warnings-of
      (scalpello-stacks-view-core--Stack.pledges s_642)
      (scalpello-stacks-view-core--Stack.placements s_642))))

(defun scalpello-stacks-view-core--nat=? (a_643 a_644) (= a_643 a_644))

(defun scalpello-stacks-view-core--length (a_645)
  (cond
    ((null a_645) 0)
    ((consp a_645)
      (let* ((s_649 (cdr a_645)))
        (scalpello-stacks-view-core--+ 1 (scalpello-stacks-view-core--length s_649))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-stacks-view-core--headline/match9627 (_a_650 a_651)
  (cond
    ((and (consp a_651) (eq (car a_651) 'waiting))
      (scalpello-stacks-view-core--toned (list 'muted) "Stacks: reading..."))
    ((and (consp a_651) (eq (car a_651) 'unread))
      (let* ((s_654 (nth 1 a_651)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat "The stacks cannot be read: " s_654))))
    ((and (consp a_651) (eq (car a_651) 'fresh))
      (let* ((s_656 (nth 1 a_651)))
        (scalpello-stacks-view-core-headline-of
          (scalpello-stacks-view-core--length s_656)
          (scalpello-stacks-view-core-all-warnings s_656))))
    ((and (consp a_651) (eq (car a_651) 'stale))
      (let* ((s_658 (nth 1 a_651)) (s_659 (nth 2 a_651)))
        (scalpello-stacks-view-core--toned
          (list 'caution)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text
              (scalpello-stacks-view-core-headline-of
                (scalpello-stacks-view-core--length s_658)
                (scalpello-stacks-view-core-all-warnings s_658)))
            (scalpello-stacks-view-core--concat
              " (stale: "
              (scalpello-stacks-view-core--concat s_659 ")"))))))
    (t (error "bottega: headline/match9627 has no case for these arguments"))))

(defun scalpello-stacks-view-core--known (a_660)
  (cond
    ((and (consp a_660) (eq (car a_660) 'fresh)) (let* ((s_662 (nth 1 a_660))) (list s_662)))
    ((and (consp a_660) (eq (car a_660) 'stale)) (let* ((s_664 (nth 1 a_660))) (list s_664)))
    (t nil)))

(defun scalpello-stacks-view-core--lay-out (a_668)
  (let* ((s_670 a_668))
    (list
      'page
      (scalpello-stacks-view-core--lay-blocks (scalpello-stacks-view-core--Layout.blocks s_670))
      (scalpello-stacks-view-core--Layout.anywhere s_670))))

(defun scalpello-stacks-view-core--on-revert (a_671)
  (let* ((s_672 a_671)) (list 'listen s_672 "emacs/revert" nil)))

(defun scalpello-stacks-view-core--kind-from (a_673)
  (let* ((s_674 a_673))
    (if (scalpello-stacks-view-core--same? s_674 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-view-core--same? s_674 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-view-core--same? s_674 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-view-core--concat
              "«"
              (scalpello-stacks-view-core--concat
                s_674
                "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-view-core--of-kind (a_675 a_676 a_677 a_678 a_679)
  (cond
    ((and (consp a_676) (eq (car a_676) 'unreadable))
      (let* ((s_680 a_675) (s_681 (nth 1 a_676)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_680
            (scalpello-stacks-view-core--concat ": " s_681)))))
    ((and (consp a_676) (eq (car a_676) 'read))
      (let* ((s_685 a_675) (s_686 (nth 1 a_676)) (s_687 a_677) (s_688 a_678) (s_689 a_679))
        (scalpello-stacks-view-core--component-read
          s_685
          s_686
          (scalpello-stacks-view-core--declared-from s_686 s_687)
          (scalpello-stacks-view-core--declared-from s_686 s_688)
          (scalpello-stacks-view-core--observed-from s_686 s_689))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--environment-from (a_690)
  (let* ((s_691 a_690))
    (if (scalpello-stacks-view-core--same? s_691 "production")
      (list 'production)
      (list 'staging))))

(defun scalpello-stacks-view-core--together (a_692 a_693)
  (cond
    ((and (consp a_692) (consp a_693))
      (let* ((s_695 (car a_692)) (s_696 (car a_693))) (list (cons s_695 s_696))))
    (t nil)))

(defun scalpello-stacks-view-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-view-core--not (a_702)
  (cond (a_702 nil) ((not a_702) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-view-core--as (a_703 a_704)
  (let* ((s_707 a_703) (s_708 a_704))
    (list 'bind s_708 (lambda (a_709) (list 'ret (funcall s_707 a_709))))))

(defun scalpello-stacks-view-core--steady-from (a_710)
  (cond
    ((and (consp a_710) (eq (car a_710) 'cell) (consp (nth 1 a_710)) (eq (car (nth 1 a_710)) 'text) (consp (nth 2 a_710)) (eq (car (nth 2 a_710)) 'cell) (consp (nth 1 (nth 2 a_710))) (eq (car (nth 1 (nth 2 a_710))) 'number) (consp (nth 2 (nth 2 a_710))) (eq (car (nth 2 (nth 2 a_710))) 'none))
      (let* ((s_711 (nth 1 (nth 1 a_710))) (s_712 (nth 1 (nth 1 (nth 2 a_710)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_711
            (scalpello-stacks-view-core--image-from s_711))
          (list 'active s_712))))
    ((and (consp a_710) (eq (car a_710) 'cell) (consp (nth 1 a_710)) (eq (car (nth 1 a_710)) 'text) (consp (nth 2 a_710)) (eq (car (nth 2 a_710)) 'cell) (consp (nth 1 (nth 2 a_710))) (eq (car (nth 1 (nth 2 a_710))) 'text) (consp (nth 2 (nth 2 a_710))) (eq (car (nth 2 (nth 2 a_710))) 'none))
      (let* ((s_713 (nth 1 (nth 1 a_710))) (s_714 (nth 1 (nth 1 (nth 2 a_710)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_713
            (scalpello-stacks-view-core--image-from s_713))
          (list 'paused s_714))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-view-core--one-shot-from (a_716)
  (cond
    ((and (consp a_716) (eq (car a_716) 'cell) (consp (nth 1 a_716)) (eq (car (nth 1 a_716)) 'text) (consp (nth 2 a_716)) (eq (car (nth 2 a_716)) 'none))
      (let* ((s_717 (nth 1 (nth 1 a_716))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_717
            (scalpello-stacks-view-core--image-from s_717))
          nil)))
    ((and (consp a_716) (eq (car a_716) 'cell) (consp (nth 1 a_716)) (eq (car (nth 1 a_716)) 'text) (consp (nth 2 a_716)) (eq (car (nth 2 a_716)) 'cell) (consp (nth 1 (nth 2 a_716))) (eq (car (nth 1 (nth 2 a_716))) 'text) (consp (nth 2 (nth 2 a_716))) (eq (car (nth 2 (nth 2 a_716))) 'none))
      (let* ((s_718 (nth 1 (nth 1 a_716))) (s_719 (nth 1 (nth 1 (nth 2 a_716)))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_718
            (scalpello-stacks-view-core--image-from s_718))
          (list s_719))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-view-core--live-from (a_721)
  (cond
    ((and (consp a_721) (eq (car a_721) 'cell) (consp (nth 1 a_721)) (eq (car (nth 1 a_721)) 'number) (consp (nth 2 a_721)) (eq (car (nth 2 a_721)) 'cell) (consp (nth 1 (nth 2 a_721))) (eq (car (nth 1 (nth 2 a_721))) 'text) (consp (nth 2 (nth 2 a_721))) (eq (car (nth 2 (nth 2 a_721))) 'none))
      (let* ((s_722 (nth 1 (nth 1 a_721))) (s_723 (nth 1 (nth 1 (nth 2 a_721)))))
        (list 'read (list 'live s_722 s_723))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-view-core--last-run-from (a_725)
  (cond
    ((and (consp a_725) (eq (car a_725) 'cell) (consp (nth 1 a_725)) (eq (car (nth 1 a_725)) 'text) (consp (nth 2 a_725)) (eq (car (nth 2 a_725)) 'cell) (consp (nth 1 (nth 2 a_725))) (eq (car (nth 1 (nth 2 a_725))) 'text) (consp (nth 2 (nth 2 a_725))) (eq (car (nth 2 (nth 2 a_725))) 'none))
      (let* ((s_726 (nth 1 (nth 1 a_725))) (s_727 (nth 1 (nth 1 (nth 2 a_725)))))
        (list 'read (list 'lastRun (scalpello-stacks-view-core--outcome-from s_726) s_727))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-view-core--touched (a_729 a_730 a_731)
  (cond
    ((and (consp a_729) (eq (car a_729) 'service))
      (let* ((s_732 a_730) (s_733 a_731))
        (scalpello-stacks-view-core--touched-steady s_732 s_733)))
    ((and (consp a_729) (eq (car a_729) 'worker))
      (let* ((s_734 a_730) (s_735 a_731))
        (scalpello-stacks-view-core--touched-steady s_734 s_735)))
    ((and (consp a_729) (eq (car a_729) 'job))
      (let* ((s_736 a_730) (s_737 a_731))
        (scalpello-stacks-view-core--touched-one-shot s_736 s_737)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--empty? (a_738)
  (cond
    ((null a_738) t)
    ((consp a_738) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.name (a_741)
  (cond
    ((and (consp a_741) (eq (car a_741) 'image)) (let* ((s_742 (nth 1 a_741))) s_742))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.version (a_745)
  (cond
    ((and (consp a_745) (eq (car a_745) 'image)) (let* ((s_747 (nth 2 a_745))) s_747))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.synced (a_749)
  (cond
    ((and (consp a_749) (eq (car a_749) 'component)) (let* ((s_753 (nth 4 a_749))) s_753))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-by-kind (a_755 a_756 a_757)
  (cond
    ((and (consp a_755) (eq (car a_755) 'service))
      (let* ((s_758 a_756) (s_759 a_757))
        (scalpello-stacks-view-core--health-steady s_758 s_759)))
    ((and (consp a_755) (eq (car a_755) 'worker))
      (let* ((s_760 a_756) (s_761 a_757))
        (scalpello-stacks-view-core--health-steady s_760 s_761)))
    ((and (consp a_755) (eq (car a_755) 'job))
      (let* ((s_762 a_756) (s_763 a_757))
        (scalpello-stacks-view-core--health-one-shot s_762 s_763)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-in-words/match6916 (_a_764 a_765)
  (cond
    ((and (consp a_765) (eq (car a_765) 'aligned)) "aligned")
    ((and (consp a_765) (eq (car a_765) 'resting)) "resting")
    ((and (consp a_765) (eq (car a_765) 'unsynced)) "unsynced")
    ((and (consp a_765) (eq (car a_765) 'converging)) "converging")
    ((and (consp a_765) (eq (car a_765) 'broken)) "broken")
    (t (error "bottega: health-in-words/match6916 has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings-of (a_771 a_772)
  (cond
    ((null a_771) nil)
    ((consp a_771)
      (let* ((s_774 (car a_771)) (s_775 (cdr a_771)) (s_776 a_772))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warning-from
            (scalpello-stacks-view-core--Pledge.name s_774)
            (scalpello-stacks-view-core--missing
              (lambda (a_777) (scalpello-stacks-view-core--pledged? a_777))
              (scalpello-stacks-view-core--Pledge.requires s_774)
              s_776)
            (scalpello-stacks-view-core--missing
              (lambda (a_778) (scalpello-stacks-view-core--kept? a_778))
              (scalpello-stacks-view-core--Pledge.requires s_774)
              s_776))
          (scalpello-stacks-view-core--warnings-of s_775 s_776))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--+ (a_779 a_780) (+ a_779 a_780))

(defun scalpello-stacks-view-core--Span.text (a_781)
  (cond
    ((and (consp a_781) (eq (car a_781) 'span)) (let* ((s_783 (nth 2 a_781))) s_783))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.blocks (a_784)
  (cond
    ((and (consp a_784) (eq (car a_784) 'layout)) (let* ((s_786 (nth 1 a_784))) s_786))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-blocks (a_788)
  (cond
    ((null a_788) nil)
    ((consp a_788)
      (let* ((s_791 (car a_788)) (s_792 (cdr a_788)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--lay-block s_791)
          (scalpello-stacks-view-core--lay-blocks s_792))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.anywhere (a_793)
  (cond
    ((and (consp a_793) (eq (car a_793) 'layout)) (let* ((s_796 (nth 2 a_793))) s_796))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-from (a_797)
  (let* ((s_798 a_797))
    (scalpello-stacks-view-core--image-from-parts (scalpello-stacks-view-core--split s_798 ":"))))

(defun scalpello-stacks-view-core--image-read (a_799 a_800)
  (cond
    ((consp a_800) (let* ((s_802 (car a_800))) (list 'read s_802)))
    ((null a_800)
      (let* ((s_803 a_799))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            "«"
            (scalpello-stacks-view-core--concat
              s_803
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-presence (a_804 a_805)
  (cond
    ((and (consp a_804) (eq (car a_804) 'read))
      (let* ((s_806 (nth 1 a_804)) (s_807 a_805)) (list 'read (list 'steady s_806 s_807))))
    ((and (consp a_804) (eq (car a_804) 'unreadable))
      (let* ((s_808 (nth 1 a_804))) (list 'unreadable s_808)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-pause (a_810 a_811)
  (cond
    ((and (consp a_810) (eq (car a_810) 'read))
      (let* ((s_812 (nth 1 a_810)) (s_813 a_811)) (list 'read (list 'oneShot s_812 s_813))))
    ((and (consp a_810) (eq (car a_810) 'unreadable))
      (let* ((s_814 (nth 1 a_810))) (list 'unreadable s_814)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--outcome-from (a_816)
  (let* ((s_817 a_816))
    (if (scalpello-stacks-view-core--same? s_817 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-view-core--same? s_817 "failed")
        (list 'failed)
        (if (scalpello-stacks-view-core--same? s_817 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-view-core--touched-steady (a_818 a_819)
  (let* ((s_820 a_818) (s_821 a_819))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--Steady.image s_820)
          (scalpello-stacks-view-core--Steady.image s_821)))
      (list 'the-image)
      (scalpello-stacks-view-core--presence-touched
        (scalpello-stacks-view-core--Steady.presence s_820)
        (scalpello-stacks-view-core--Steady.presence s_821)))))

(defun scalpello-stacks-view-core--touched-one-shot (a_822 a_823)
  (let* ((s_824 a_822) (s_825 a_823))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--OneShot.image s_824)
          (scalpello-stacks-view-core--OneShot.image s_825)))
      (list 'the-image)
      (scalpello-stacks-view-core--add-if
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--same-pause?
            (scalpello-stacks-view-core--OneShot.pause s_824)
            (scalpello-stacks-view-core--OneShot.pause s_825)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-view-core--health-steady (a_826 a_827)
  (let* ((s_828 a_826) (s_829 a_827))
    (scalpello-stacks-view-core--health-steady/match5359
      s_828
      s_829
      (scalpello-stacks-view-core--Steady.presence s_828))))

(defun scalpello-stacks-view-core--health-one-shot (a_830 a_831)
  (let* ((s_832 a_830) (s_833 a_831))
    (scalpello-stacks-view-core--health-one-shot/match5390
      s_832
      s_833
      (scalpello-stacks-view-core--LastRun.outcome s_833))))

(defun scalpello-stacks-view-core--Pledge.name (a_834)
  (cond
    ((and (consp a_834) (eq (car a_834) 'pledge)) (let* ((s_835 (nth 1 a_834))) s_835))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--pledged? (a_837)
  (let* ((s_838 a_837))
    (scalpello-stacks-view-core--declared-active?
      (scalpello-stacks-view-core--Component.kind s_838)
      (scalpello-stacks-view-core--Component.declared s_838))))

(defun scalpello-stacks-view-core--Pledge.requires (a_839)
  (cond
    ((and (consp a_839) (eq (car a_839) 'pledge)) (let* ((s_841 (nth 2 a_839))) s_841))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-view-core--missing (a_842 a_843 a_844)
  (cond
    ((null a_843) nil)
    ((consp a_843)
      (let* ((s_847 a_842) (s_848 (car a_843)) (s_849 (cdr a_843)) (s_850 a_844))
        (scalpello-stacks-view-core--keeping
          (scalpello-stacks-view-core--not
            (scalpello-stacks-view-core--somewhere? s_847 s_848 s_850))
          s_848
          (scalpello-stacks-view-core--missing s_847 s_849 s_850))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-view-core--kept? (a_851)
  (let* ((s_852 a_851))
    (scalpello-stacks-view-core--observed-alive?
      (scalpello-stacks-view-core--Component.kind s_852)
      (scalpello-stacks-view-core--Component.observed s_852))))

(defun scalpello-stacks-view-core--warning-from (a_853 a_854 a_855)
  (cond
    ((and (null a_854) (null a_855)) nil)
    ((consp a_854)
      (let* ((s_857 a_853) (s_858 (car a_854)) (s_859 (cdr a_854)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not undertake «"
            (scalpello-stacks-view-core--concat
              s_857
              (scalpello-stacks-view-core--concat
                "»: paused "
                (scalpello-stacks-view-core--enumerate (cons s_858 s_859)))))
          nil)))
    ((and (null a_854) (consp a_855))
      (let* ((s_861 a_853) (s_862 (car a_855)) (s_863 (cdr a_855)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not deliver «"
            (scalpello-stacks-view-core--concat
              s_861
              (scalpello-stacks-view-core--concat
                "»: not answering "
                (scalpello-stacks-view-core--enumerate (cons s_862 s_863)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-block (a_864)
  (cond
    ((and (consp a_864) (eq (car a_864) 'heading))
      (let* ((s_866 (nth 1 a_864)))
        (cons (list 'laid (list 'heading-line) nil (cons s_866 nil) nil) nil)))
    ((and (consp a_864) (eq (car a_864) 'note))
      (let* ((s_868 (nth 1 a_864)))
        (cons (list 'laid (list 'note-line) nil (cons s_868 nil) nil) nil)))
    ((and (consp a_864) (eq (car a_864) 'table))
      (let* ((s_870 (nth 1 a_864)) (s_871 (nth 2 a_864)) (s_872 (nth 3 a_864)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--header-if
            (scalpello-stacks-view-core--none-left? s_870)
            (scalpello-stacks-view-core--fill
              (scalpello-stacks-view-core--widen
                (scalpello-stacks-view-core--widths
                  (scalpello-stacks-view-core--items-of s_871))
                (scalpello-stacks-view-core--lengths s_870))
              s_870))
          (scalpello-stacks-view-core--lay-entries
            (scalpello-stacks-view-core--widen
              (scalpello-stacks-view-core--widths (scalpello-stacks-view-core--items-of s_871))
              (scalpello-stacks-view-core--lengths s_870))
            s_872
            s_871))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-stacks-view-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-view-core--image-from-parts (a_875)
  (cond
    ((and (consp a_875) (consp (cdr a_875)) (null (cdr (cdr a_875))))
      (let* ((s_876 (car a_875)) (s_877 (car (cdr a_875))))
        (scalpello-stacks-view-core--with-version s_876 s_877)))
    (t nil)))

(defun scalpello-stacks-view-core--same-image? (a_879 a_880)
  (let* ((s_881 a_879) (s_882 a_880))
    (scalpello-stacks-view-core--same?
      (scalpello-stacks-view-core--image-text s_881)
      (scalpello-stacks-view-core--image-text s_882))))

(defun scalpello-stacks-view-core--presence-touched (a_883 a_884)
  (cond
    ((and (consp a_883) (eq (car a_883) 'active) (consp a_884) (eq (car a_884) 'active))
      (let* ((s_885 (nth 1 a_883)) (s_886 (nth 1 a_884)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--nat=? s_885 s_886))
          (list 'the-replicas)
          nil)))
    ((and (consp a_883) (eq (car a_883) 'paused) (consp a_884) (eq (car a_884) 'paused))
      (let* ((s_887 (nth 1 a_883)) (s_888 (nth 1 a_884)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_887 s_888))
          (list 'the-pause)
          nil)))
    ((and (consp a_883) (eq (car a_883) 'active) (consp a_884) (eq (car a_884) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_883) (eq (car a_883) 'paused) (consp a_884) (eq (car a_884) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--add-if (a_893 a_894 a_895)
  (cond
    (a_893 (let* ((s_896 a_894) (s_897 a_895)) (cons s_896 s_897)))
    ((not a_893) (let* ((s_899 a_895)) s_899))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-pause? (a_900 a_901)
  (cond
    ((and (null a_900) (null a_901)) t)
    ((and (consp a_900) (consp a_901))
      (let* ((s_902 (car a_900)) (s_903 (car a_901)))
        (scalpello-stacks-view-core--same? s_902 s_903)))
    (t nil)))

(defun scalpello-stacks-view-core--health-steady/match5359 (a_906 a_907 a_908)
  (cond
    ((and (consp a_908) (eq (car a_908) 'paused))
      (let* ((s_910 a_907))
        (if (scalpello-stacks-view-core--nat=? (scalpello-stacks-view-core--Live.ready s_910) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_908) (eq (car a_908) 'active))
      (let* ((s_912 a_906) (s_913 a_907) (s_914 (nth 1 a_908)))
        (if (scalpello-stacks-view-core--and (scalpello-stacks-view-core--nat=? s_914 (scalpello-stacks-view-core--Live.ready s_913)) (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_912)) (scalpello-stacks-view-core--Live.image s_913)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match5359 has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match5390 (a_915 a_916 a_917)
  (cond
    ((and (consp a_917) (eq (car a_917) 'failed)) (list 'broken))
    ((and (consp a_917) (eq (car a_917) 'in-progress)) (list 'converging))
    ((and (consp a_917) (eq (car a_917) 'succeeded))
      (let* ((s_922 a_915) (s_923 a_916))
        (if (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_922)) (scalpello-stacks-view-core--LastRun.image s_923))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_917) (eq (car a_917) 'never-ran))
      (let* ((s_924 a_915) (s_925 a_916))
        (scalpello-stacks-view-core--health-one-shot/match5390/match5401
          s_924
          s_925
          (scalpello-stacks-view-core--OneShot.pause s_924))))
    (t (error "bottega: health-one-shot/match5390 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active? (a_926 a_927)
  (cond
    ((and (consp a_926) (eq (car a_926) 'service))
      (let* ((s_928 a_927))
        (scalpello-stacks-view-core--declared-active?/match5676
          s_928
          (list 'service)
          (scalpello-stacks-view-core--Steady.presence s_928))))
    ((and (consp a_926) (eq (car a_926) 'worker))
      (let* ((s_929 a_927))
        (scalpello-stacks-view-core--declared-active?/match5689
          s_929
          (list 'worker)
          (scalpello-stacks-view-core--Steady.presence s_929))))
    ((and (consp a_926) (eq (car a_926) 'job))
      (let* ((s_930 a_927))
        (scalpello-stacks-view-core--declared-active?/match5702
          s_930
          (list 'job)
          (scalpello-stacks-view-core--OneShot.pause s_930))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-view-core--somewhere? (a_931 a_932 a_933)
  (cond
    ((null a_933) nil)
    ((consp a_933)
      (let* ((s_936 a_931) (s_937 a_932) (s_938 (car a_933)) (s_939 (cdr a_933)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--production?
              (scalpello-stacks-view-core--Placement.environment s_938))
            (scalpello-stacks-view-core--among-these?
              s_936
              s_937
              (scalpello-stacks-view-core--Placement.components s_938)))
          (scalpello-stacks-view-core--somewhere? s_936 s_937 s_939))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-view-core--keeping (a_940 a_941 a_942)
  (cond
    (a_940 (let* ((s_943 a_941) (s_944 a_942)) (cons s_943 s_944)))
    ((not a_940) (let* ((s_946 a_942)) s_946))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-alive? (a_947 a_948)
  (cond
    ((and (consp a_947) (eq (car a_947) 'service))
      (let* ((s_949 a_948))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_949))))
    ((and (consp a_947) (eq (car a_947) 'worker))
      (let* ((s_950 a_948))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_950))))
    ((and (consp a_947) (eq (car a_947) 'job))
      (let* ((s_951 a_948))
        (scalpello-stacks-view-core--observed-alive?/match5727
          s_951
          (list 'job)
          (scalpello-stacks-view-core--LastRun.outcome s_951))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-view-core--enumerate (a_952)
  (cond
    ((null a_952) "")
    ((and (consp a_952) (null (cdr a_952))) (let* ((s_953 (car a_952))) s_953))
    ((consp a_952)
      (let* ((s_954 (car a_952)) (s_955 (cdr a_952)))
        (scalpello-stacks-view-core--concat
          s_954
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--enumerate s_955)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-view-core--none-left? (a_956)
  (cond
    ((null a_956) t)
    ((consp a_956) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-stacks-view-core--items-of (a_959)
  (cond
    ((null a_959) nil)
    ((consp a_959)
      (let* ((s_962 (car a_959)) (s_963 (cdr a_959)))
        (cons
          (scalpello-stacks-view-core--Entry.item s_962)
          (scalpello-stacks-view-core--items-of s_963))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--widths (a_964)
  (cond
    ((null a_964) nil)
    ((consp a_964)
      (let* ((s_967 (car a_964)) (s_968 (cdr a_964)))
        (scalpello-stacks-view-core--widen
          (scalpello-stacks-view-core--widths s_968)
          (scalpello-stacks-view-core--lengths (scalpello-stacks-view-core--Item.cells s_967)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--lengths (a_969)
  (cond
    ((null a_969) nil)
    ((consp a_969)
      (let* ((s_970 (car a_969)) (s_971 (cdr a_969)))
        (cons
          (scalpello-stacks-view-core--string-length
            (scalpello-stacks-view-core--Span.text s_970))
          (scalpello-stacks-view-core--lengths s_971))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-stacks-view-core--widen (a_972 a_973)
  (cond
    ((null a_972) (let* ((s_974 a_973)) s_974))
    ((and (consp a_972) (null a_973))
      (let* ((s_975 (car a_972)) (s_976 (cdr a_972))) (cons s_975 s_976)))
    ((and (consp a_972) (consp a_973))
      (let* ((s_977 (car a_972)) (s_978 (cdr a_972)) (s_979 (car a_973)) (s_980 (cdr a_973)))
        (cons
          (scalpello-stacks-view-core--larger s_977 s_979)
          (scalpello-stacks-view-core--widen s_978 s_980))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-stacks-view-core--fill (a_981 a_982)
  (cond
    ((null a_982) nil)
    ((consp a_982)
      (let* ((s_984 a_981) (s_985 (car a_982)) (s_986 (cdr a_982)))
        (cons
          (scalpello-stacks-view-core--filled
            (scalpello-stacks-view-core--none-left? s_986)
            (scalpello-stacks-view-core--first-width s_984)
            s_985)
          (scalpello-stacks-view-core--fill
            (scalpello-stacks-view-core--other-widths s_984)
            s_986))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-stacks-view-core--header-if (a_987 a_988)
  (cond
    (a_987 nil)
    ((not a_987)
      (let* ((s_992 a_988)) (cons (list 'laid (list 'header-line) nil s_992 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-entries (a_993 a_994 a_995)
  (cond
    ((null a_995) nil)
    ((consp a_995)
      (let* ((s_1000 a_993) (s_1001 a_994) (s_1002 (car a_995)) (s_1003 (cdr a_995)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list
              (scalpello-stacks-view-core--Item.id
                (scalpello-stacks-view-core--Entry.item s_1002)))
            (scalpello-stacks-view-core--fill
              s_1000
              (scalpello-stacks-view-core--Item.cells
                (scalpello-stacks-view-core--Entry.item s_1002)))
            (scalpello-stacks-view-core--Item.actions
              (scalpello-stacks-view-core--Entry.item s_1002)))
          (scalpello-stacks-view-core--++
            (scalpello-stacks-view-core--details-if
              (scalpello-stacks-view-core--open?
                (scalpello-stacks-view-core--Item.id
                  (scalpello-stacks-view-core--Entry.item s_1002))
                s_1001)
              (scalpello-stacks-view-core--Entry.details s_1002))
            (scalpello-stacks-view-core--lay-entries s_1000 s_1001 s_1003)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-version (a_1004 a_1005)
  (let* ((s_1006 a_1004) (s_1007 a_1005))
    (scalpello-stacks-view-core--decide
      (scalpello-stacks-view-core--real-version? s_1007)
      (lambda (yes_1008) (list (list 'image s_1006 s_1007 yes_1008)))
      (lambda (_x_1009) nil))))

(defun scalpello-stacks-view-core--and (a_1010 a_1011)
  (cond
    (a_1010 (let* ((s_1012 a_1011)) s_1012))
    ((not a_1010) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match5390/match5401 (_a_1014 _a_1015 a_1016)
  (cond
    ((null a_1016) (list 'converging))
    ((consp a_1016) (list 'resting))
    (t (error "bottega: health-one-shot/match5390/match5401 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5676 (_a_1022 _a_1023 a_1024)
  (cond
    ((and (consp a_1024) (eq (car a_1024) 'active))
      (let* ((s_1027 (nth 1 a_1024))) (scalpello-stacks-view-core--≤? 1 s_1027)))
    ((and (consp a_1024) (eq (car a_1024) 'paused)) nil)
    (t (error "bottega: declared-active?/match5676 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5689 (_a_1031 _a_1032 a_1033)
  (cond
    ((and (consp a_1033) (eq (car a_1033) 'active))
      (let* ((s_1036 (nth 1 a_1033))) (scalpello-stacks-view-core--≤? 1 s_1036)))
    ((and (consp a_1033) (eq (car a_1033) 'paused)) nil)
    (t (error "bottega: declared-active?/match5689 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5702 (_a_1040 _a_1041 a_1042)
  (cond
    ((null a_1042) t)
    ((consp a_1042) nil)
    (t (error "bottega: declared-active?/match5702 has no case for these arguments"))))

(defun scalpello-stacks-view-core--production? (a_1048)
  (cond
    ((and (consp a_1048) (eq (car a_1048) 'production)) t)
    ((and (consp a_1048) (eq (car a_1048) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-these? (a_1049 a_1050 a_1051)
  (cond
    ((null a_1051) nil)
    ((consp a_1051)
      (let* ((s_1054 a_1049) (s_1055 a_1050) (s_1056 (car a_1051)) (s_1057 (cdr a_1051)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--same?
              s_1055
              (scalpello-stacks-view-core--Component.name s_1056))
            (funcall s_1054 s_1056))
          (scalpello-stacks-view-core--among-these? s_1054 s_1055 s_1057))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-view-core--≤? (a_1058 a_1059) (<= a_1058 a_1059))

(defun scalpello-stacks-view-core--observed-alive?/match5727 (_a_1060 _a_1061 a_1062)
  (cond ((and (consp a_1062) (eq (car a_1062) 'failed)) nil) (t t)))

(defun scalpello-stacks-view-core--Entry.item (a_1068)
  (cond
    ((and (consp a_1068) (eq (car a_1068) 'entry)) (let* ((s_1070 (nth 1 a_1068))) s_1070))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.cells (a_1072)
  (cond
    ((and (consp a_1072) (eq (car a_1072) 'item)) (let* ((s_1075 (nth 2 a_1072))) s_1075))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-stacks-view-core--string-length (s) (length s))

(defun scalpello-stacks-view-core--larger (a_1078 a_1079)
  (let* ((s_1080 a_1078) (s_1081 a_1079))
    (if (scalpello-stacks-view-core--≤? s_1080 s_1081) s_1081 s_1080)))

(defun scalpello-stacks-view-core--first-width (a_1082)
  (cond
    ((null a_1082) 0)
    ((consp a_1082) (let* ((s_1083 (car a_1082))) s_1083))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-stacks-view-core--filled (a_1085 a_1086 a_1087)
  (cond
    (a_1085 (let* ((s_1089 a_1087)) s_1089))
    ((not a_1085)
      (let* ((s_1090 a_1086) (s_1091 a_1087))
        (list
          'span
          (scalpello-stacks-view-core--Span.tone s_1091)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text s_1091)
            (scalpello-stacks-view-core--spaces
              (scalpello-stacks-view-core--+
                (scalpello-stacks-view-core--gap)
                (scalpello-stacks-view-core--∸
                  s_1090
                  (scalpello-stacks-view-core--string-length
                    (scalpello-stacks-view-core--Span.text s_1091)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-stacks-view-core--other-widths (a_1092)
  (cond
    ((null a_1092) nil)
    ((consp a_1092) (let* ((s_1094 (cdr a_1092))) s_1094))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.id (a_1095)
  (cond
    ((and (consp a_1095) (eq (car a_1095) 'item)) (let* ((s_1097 (nth 1 a_1095))) s_1097))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.actions (a_1100)
  (cond
    ((and (consp a_1100) (eq (car a_1100) 'item)) (let* ((s_1104 (nth 3 a_1100))) s_1104))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-stacks-view-core--open? (a_1105 a_1106)
  (cond
    ((null a_1106) nil)
    ((consp a_1106)
      (let* ((s_1108 a_1105) (s_1109 (car a_1106)))
        (scalpello-stacks-view-core--same? s_1109 s_1108)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Entry.details (a_1110)
  (cond
    ((and (consp a_1110) (eq (car a_1110) 'entry)) (let* ((s_1113 (nth 2 a_1110))) s_1113))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-stacks-view-core--details-if (a_1114 a_1115)
  (cond
    (a_1114
      (let* ((s_1117 a_1115))
        (scalpello-stacks-view-core--lay-details
          (scalpello-stacks-view-core--widths s_1117)
          s_1117)))
    ((not a_1114) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--real-version? (a_1120)
  (let* ((s_1121 a_1120))
    (scalpello-stacks-view-core--and
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1121 ""))
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1121 "latest")))))

(defun scalpello-stacks-view-core--decide (a_1122 a_1123 a_1124)
  (cond
    (a_1122 (let* ((s_1126 a_1123)) (funcall s_1126 (list 'tt))))
    ((not a_1122) (let* ((s_1130 a_1124)) (funcall s_1130 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-view-core--Span.tone (a_1131)
  (cond
    ((and (consp a_1131) (eq (car a_1131) 'span)) (let* ((s_1132 (nth 1 a_1131))) s_1132))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-stacks-view-core--gap () 2)

(defun scalpello-stacks-view-core--∸ (a_1134 a_1135) (max 0 (- a_1134 a_1135)))

(defun scalpello-stacks-view-core--spaces (a_1136)
  (cond
    ((eql a_1136 0) "")
    ((> a_1136 0)
      (let* ((s_1137 (1- a_1136)))
        (scalpello-stacks-view-core--concat " " (scalpello-stacks-view-core--spaces s_1137))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-details (a_1138 a_1139)
  (cond
    ((null a_1139) nil)
    ((consp a_1139)
      (let* ((s_1143 a_1138) (s_1144 (car a_1139)) (s_1145 (cdr a_1139)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-stacks-view-core--Item.id s_1144))
            (cons
              (scalpello-stacks-view-core--indent)
              (scalpello-stacks-view-core--fill
                s_1143
                (scalpello-stacks-view-core--Item.cells s_1144)))
            (scalpello-stacks-view-core--Item.actions s_1144))
          (scalpello-stacks-view-core--lay-details s_1143 s_1145))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-stacks-view-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
