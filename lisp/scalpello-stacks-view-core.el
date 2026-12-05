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
;;   not-asked-twice : (≡ (Step.orders (update in-house (model #:stacks waiting #:asking asked #:watching false #:opened nothing) declared-changed)) nil)
;;   once-more-after : (≡ (Step.orders (update in-house (model #:stacks waiting #:asking asked-again #:watching false #:opened nothing) (arrived nil))) (:: read-again nil))
;;   four-replicas : (≡ (session fleet (changing-to "4" (items-datum (:: (text "api:1.4.2") (:: (number 4) nil)))) (:: (change "api" (:: "eu" (:: "us" nil))) nil)) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» declared in git: eu/api: 4 replicas of api:1.4.2")
;;   one-replica-is-refused : (≡ (session fleet (changing-to "1" none) (:: (change "api" (:: "eu" (:: "us" nil))) nil)) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» forbidden: at least 2 replicas are needed here; to go below, declare a pause, with its reason")
;;   not-read-back : (≡ (session fleet (changing-to "4" (items-datum (:: (text "api:1.4.2") (:: (number 3) nil)))) (:: (change "api" (:: "eu" (:: "us" nil))) nil)) "1 stack: every pledge holds\n\nshop\n          eu       us\napi       aligned  aligned\ncheckout  aligned  aligned\nqueue     aligned  converging\n» what was written does not read back as what was wanted")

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
    (scalpello-stacks-view-core--renewed/match8742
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
    (scalpello-stacks-view-core--ask-to-read/match8889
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

(defun scalpello-stacks-view-core-one-to (a_151)
  (cond
    ((eql a_151 0) nil)
    ((> a_151 0)
      (let* ((s_152 (1- a_151)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-one-to s_152)
          (cons (scalpello-stacks-view-core--show (1+ s_152)) nil))))
    (t (error "bottega: one-to has no case for these arguments"))))

(defun scalpello-stacks-view-core-number-named (a_153 a_154)
  (cond
    ((eql a_154 0) nil)
    ((> a_154 0)
      (let* ((s_156 a_153) (s_157 (1- a_154)))
        (if (scalpello-stacks-view-core--same? s_156 (scalpello-stacks-view-core--show (1+ s_157)))
          (list (1+ s_157))
          (scalpello-stacks-view-core-number-named s_156 s_157))))
    (t (error "bottega: number-named has no case for these arguments"))))

(defun scalpello-stacks-view-core-image-of (a_158)
  (cond
    ((and (consp a_158) (eq (car a_158) 'cell) (consp (nth 1 a_158)) (eq (car (nth 1 a_158)) 'text))
      (let* ((s_159 (nth 1 (nth 1 a_158)))) s_159))
    (t "")))

(defun scalpello-stacks-view-core-presence-of (a_162)
  (cond
    ((and (consp a_162) (eq (car a_162) 'cell) (consp (nth 2 a_162)) (eq (car (nth 2 a_162)) 'cell) (consp (nth 2 (nth 2 a_162))) (eq (car (nth 2 (nth 2 a_162))) 'none))
      (let* ((s_164 (nth 1 (nth 2 a_162)))) s_164))
    (t (list 'none))))

(defun scalpello-stacks-view-core-state (a_166 a_167)
  (let* ((s_168 a_166) (s_169 a_167))
    (list 'cell (list 'text s_168) (list 'cell s_169 (list 'none)))))

(defun scalpello-stacks-view-core-old-of (a_170)
  (cond
    ((and (consp a_170) (eq (car a_170) 'cell) (consp (nth 2 a_170)) (eq (car (nth 2 a_170)) 'cell) (consp (nth 2 (nth 2 a_170))) (eq (car (nth 2 (nth 2 a_170))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_170)))) (eq (car (nth 2 (nth 2 (nth 2 a_170)))) 'none))
      (let* ((s_173 (nth 1 (nth 2 (nth 2 a_170))))) s_173))
    (t (list 'none))))

(defun scalpello-stacks-view-core-the-new (a_175 a_176 a_177)
  (let* ((s_178 a_175) (s_179 a_176) (s_180 a_177))
    (if (scalpello-stacks-view-core--same? s_178 "image")
      (scalpello-stacks-view-core--as
        (lambda (i_181)
          (scalpello-stacks-view-core-state
            i_181
            (scalpello-stacks-view-core-presence-of s_179)))
        (scalpello-stacks-view-core--worded
          (list 'ask (list 'enter (scalpello-stacks-view-core--concat "New image of " s_180)))))
      (if (scalpello-stacks-view-core--same? s_178 "pause")
        (scalpello-stacks-view-core--as
          (lambda (why_182)
            (scalpello-stacks-view-core-state
              (scalpello-stacks-view-core-image-of s_179)
              (list 'text why_182)))
          (scalpello-stacks-view-core--worded
            (list 'ask (list 'enter (scalpello-stacks-view-core--concat "Why pause " s_180)))))
        (list
          'bind
          (scalpello-stacks-view-core--worded
            (list
              'ask
              (list
                'choose
                (scalpello-stacks-view-core--concat "Replicas of " s_180)
                (scalpello-stacks-view-core-one-to 9))))
          (lambda (s_183)
            (scalpello-stacks-view-core--the-new/match9114
              s_178
              s_179
              s_180
              s_183
              (scalpello-stacks-view-core-number-named s_183 9))))))))

(defun scalpello-stacks-view-core-change-message (a_184 a_185 a_186)
  (let* ((s_187 a_184) (s_188 a_185) (s_189 a_186))
    (scalpello-stacks-view-core--concat
      s_187
      (scalpello-stacks-view-core--concat
        "/"
        (scalpello-stacks-view-core--concat
          s_188
          (scalpello-stacks-view-core--concat
            ": "
            (scalpello-stacks-view-core--declared-in-words s_189)))))))

(defun scalpello-stacks-view-core-confirmed-change (a_190 a_191 a_192 a_193 a_194)
  (let* ((s_195 a_190) (s_196 a_191) (s_197 a_192) (s_198 a_193) (s_199 a_194))
    (list
      'bind
      (scalpello-stacks-view-core--worded
        (list
          'ask
          (list
            'choose
            (scalpello-stacks-view-core--concat
              "Declare "
              (scalpello-stacks-view-core--concat
                (scalpello-stacks-view-core-change-message s_196 s_197 s_199)
                "?"))
            (cons "yes" (cons "no" nil)))))
      (lambda (yes_200)
        (if (scalpello-stacks-view-core--same? yes_200 "yes")
          (scalpello-stacks-view-core--judged
            s_195
            s_196
            s_197
            s_199
            (scalpello-stacks-view-core-change-message s_196 s_197 s_199)
            s_198)
          (list 'fail "nothing was changed"))))))

(defun scalpello-stacks-view-core-change-here (a_201 a_202 a_203)
  (let* ((s_204 a_201) (s_205 a_202) (s_206 a_203))
    (list
      'bind
      (scalpello-stacks-view-core--worded
        (list
          'ask
          (list
            'choose
            (scalpello-stacks-view-core--concat
              "Change "
              (scalpello-stacks-view-core--concat s_205 " on"))
            s_206)))
      (lambda (cluster_207)
        (list
          'bind
          (scalpello-stacks-view-core--worded
            (list
              'ask
              (list
                'choose
                (scalpello-stacks-view-core--concat
                  "What of "
                  (scalpello-stacks-view-core--concat
                    s_205
                    (scalpello-stacks-view-core--concat " on " cluster_207)))
                (cons "replicas" (cons "image" (cons "pause" nil))))))
          (lambda (aspect_208)
            (list
              'bind
              (list
                'ask
                (list
                  'call
                  "stacks/declared-now"
                  (scalpello-stacks-view-core--where-it-is cluster_207 s_205)))
              (lambda (now_209)
                (list
                  'bind
                  (scalpello-stacks-view-core-the-new
                    aspect_208
                    (scalpello-stacks-view-core-old-of now_209)
                    (scalpello-stacks-view-core--concat
                      s_205
                      (scalpello-stacks-view-core--concat
                        " on "
                        (scalpello-stacks-view-core--concat
                          cluster_207
                          (scalpello-stacks-view-core--concat
                            ", now "
                            (scalpello-stacks-view-core--declared-in-words
                              (scalpello-stacks-view-core-old-of now_209)))))))
                  (lambda (a_210)
                    (scalpello-stacks-view-core-confirmed-change
                      s_204
                      cluster_207
                      s_205
                      now_209
                      a_210)))))))))))

(defun scalpello-stacks-view-core-update (a_211 a_212 a_213)
  (cond
    ((and (consp a_213) (eq (car a_213) 'arrived))
      (let* ((s_215 a_212) (s_216 (nth 1 a_213)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_215)
          (scalpello-stacks-view-core--now
            s_216
            (scalpello-stacks-view-core-Model.stacks s_215))
          t
          (scalpello-stacks-view-core-Model.opened s_215)
          nil)))
    ((and (consp a_213) (eq (car a_213) 'failed-to-read))
      (let* ((s_218 a_212) (s_219 (nth 1 a_213)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_218)
          (scalpello-stacks-view-core--lost
            s_219
            (scalpello-stacks-view-core-Model.stacks s_218))
          (scalpello-stacks-view-core-Model.watching s_218)
          (scalpello-stacks-view-core-Model.opened s_218)
          (cons
            (list 'say (scalpello-stacks-view-core--concat "the stacks cannot be read: " s_219))
            nil))))
    ((and (consp a_213) (eq (car a_213) 'changed))
      (let* ((s_221 a_212) (s_222 (nth 1 a_213)) (s_223 (nth 2 a_213)) (s_224 (nth 3 a_213)) (s_225 (nth 4 a_213)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--amend
              (lambda (a_226)
                (scalpello-stacks-view-core-renew-all s_222 s_223 s_224 s_225 a_226))
              (scalpello-stacks-view-core-Model.stacks s_221))
            (scalpello-stacks-view-core-Model.asking s_221)
            (scalpello-stacks-view-core-Model.watching s_221)
            (scalpello-stacks-view-core-Model.opened s_221))
          nil)))
    ((and (consp a_213) (eq (car a_213) 'watch-ended))
      (let* ((s_228 a_212) (s_229 (nth 1 a_213)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--lost
              s_229
              (scalpello-stacks-view-core-Model.stacks s_228))
            (scalpello-stacks-view-core-Model.asking s_228)
            nil
            (scalpello-stacks-view-core-Model.opened s_228))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "no longer listening: " s_229))
            nil))))
    ((and (consp a_213) (eq (car a_213) 'open))
      (let* ((s_231 a_212) (s_232 (nth 1 a_213)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_231)
            (scalpello-stacks-view-core-Model.asking s_231)
            (scalpello-stacks-view-core-Model.watching s_231)
            (scalpello-stacks-view-core--toggle
              s_232
              (scalpello-stacks-view-core-Model.opened s_231)))
          nil)))
    ((and (consp a_213) (eq (car a_213) 'change))
      (let* ((s_233 a_211) (s_234 a_212) (s_235 (nth 1 a_213)) (s_236 (nth 2 a_213)))
        (list
          'step
          s_234
          (cons
            (scalpello-stacks-view-core--asking
              (scalpello-stacks-view-core-change-here s_233 s_235 s_236)
              (lambda (a_237) (list 'declared-in-git a_237))
              (lambda (a_238) (list 'not-changed a_238)))
            nil))))
    ((and (consp a_213) (eq (car a_213) 'declared-in-git))
      (let* ((s_240 a_212) (s_241 (nth 1 a_213)))
        (list
          'step
          s_240
          (cons (list 'say (scalpello-stacks-view-core--concat "declared in git: " s_241)) nil))))
    ((and (consp a_213) (eq (car a_213) 'not-changed))
      (let* ((s_243 a_212) (s_244 (nth 1 a_213)))
        (list 'step s_243 (cons (list 'say s_244) nil))))
    ((and (consp a_213) (eq (car a_213) 'declared-changed))
      (let* ((s_246 a_212)) (scalpello-stacks-view-core-ask-to-read s_246)))
    ((and (consp a_213) (eq (car a_213) 'reload))
      (let* ((s_248 a_212)) (scalpello-stacks-view-core-ask-to-read s_248)))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-stacks-view-core-kind-word (a_249)
  (cond
    ((and (consp a_249) (eq (car a_249) 'service)) "service")
    ((and (consp a_249) (eq (car a_249) 'worker)) "worker")
    ((and (consp a_249) (eq (car a_249) 'job)) "job")
    (t (error "bottega: kind-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-environment-word (a_250)
  (cond
    ((and (consp a_250) (eq (car a_250) 'production)) "production")
    ((and (consp a_250) (eq (car a_250) 'staging)) "staging")
    (t (error "bottega: environment-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-presence-words (a_251)
  (cond
    ((and (consp a_251) (eq (car a_251) 'active))
      (let* ((s_252 (nth 1 a_251)))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show s_252)
          " replicas")))
    ((and (consp a_251) (eq (car a_251) 'paused))
      (let* ((s_253 (nth 1 a_251))) (scalpello-stacks-view-core--concat "paused: " s_253)))
    (t (error "bottega: presence-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-steady-words (a_254)
  (let* ((s_255 a_254))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_255))
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-presence-words
          (scalpello-stacks-view-core--Steady.presence s_255))))))

(defun scalpello-stacks-view-core-pause-words (a_256)
  (cond
    ((null a_256) "")
    ((consp a_256)
      (let* ((s_257 (car a_256))) (scalpello-stacks-view-core--concat ", paused: " s_257)))
    (t (error "bottega: pause-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-one-shot-words (a_258)
  (let* ((s_259 a_258))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_259))
      (scalpello-stacks-view-core-pause-words (scalpello-stacks-view-core--OneShot.pause s_259)))))

(defun scalpello-stacks-view-core-declared-words (a_260 a_261)
  (cond
    ((and (consp a_260) (eq (car a_260) 'service))
      (let* ((s_262 a_261)) (scalpello-stacks-view-core-steady-words s_262)))
    ((and (consp a_260) (eq (car a_260) 'worker))
      (let* ((s_263 a_261)) (scalpello-stacks-view-core-steady-words s_263)))
    ((and (consp a_260) (eq (car a_260) 'job))
      (let* ((s_264 a_261)) (scalpello-stacks-view-core-one-shot-words s_264)))
    (t (error "bottega: declared-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-live-words (a_265)
  (let* ((s_266 a_265))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Live.image s_266)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show (scalpello-stacks-view-core--Live.ready s_266))
          " ready")))))

(defun scalpello-stacks-view-core-outcome-word (a_267)
  (cond
    ((and (consp a_267) (eq (car a_267) 'never-ran)) "never ran")
    ((and (consp a_267) (eq (car a_267) 'in-progress)) "in progress")
    ((and (consp a_267) (eq (car a_267) 'succeeded)) "succeeded")
    ((and (consp a_267) (eq (car a_267) 'failed)) "failed")
    (t (error "bottega: outcome-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-last-run-words (a_268)
  (let* ((s_269 a_268))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--LastRun.image s_269)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-outcome-word
          (scalpello-stacks-view-core--LastRun.outcome s_269))))))

(defun scalpello-stacks-view-core-observed-words (a_270 a_271)
  (cond
    ((and (consp a_270) (eq (car a_270) 'service))
      (let* ((s_272 a_271)) (scalpello-stacks-view-core-live-words s_272)))
    ((and (consp a_270) (eq (car a_270) 'worker))
      (let* ((s_273 a_271)) (scalpello-stacks-view-core-live-words s_273)))
    ((and (consp a_270) (eq (car a_270) 'job))
      (let* ((s_274 a_271)) (scalpello-stacks-view-core-last-run-words s_274)))
    (t (error "bottega: observed-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-tone (a_275)
  (cond
    ((and (consp a_275) (eq (car a_275) 'aligned)) (list 'good))
    ((and (consp a_275) (eq (car a_275) 'resting)) (list 'muted))
    ((and (consp a_275) (eq (car a_275) 'unsynced)) (list 'caution))
    ((and (consp a_275) (eq (car a_275) 'converging)) (list 'caution))
    ((and (consp a_275) (eq (car a_275) 'broken)) (list 'bad))
    (t (error "bottega: health-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-cell (a_276)
  (let* ((s_277 a_276))
    (scalpello-stacks-view-core--toned
      (scalpello-stacks-view-core-health-tone (scalpello-stacks-view-core--health s_277))
      (scalpello-stacks-view-core--health-in-words s_277))))

(defun scalpello-stacks-view-core-member? (a_278 a_279)
  (cond
    ((null a_279) nil)
    ((consp a_279)
      (let* ((s_281 a_278) (s_282 (car a_279)) (s_283 (cdr a_279)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same? s_281 s_282)
          (scalpello-stacks-view-core-member? s_281 s_283))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-stacks-view-core-add-new (a_284 a_285)
  (let* ((s_286 a_284) (s_287 a_285))
    (if (scalpello-stacks-view-core-member? s_286 s_287)
      s_287
      (scalpello-stacks-view-core--++ s_287 (cons s_286 nil)))))

(defun scalpello-stacks-view-core-names-in (a_288 a_289)
  (cond
    ((null a_288) (let* ((s_290 a_289)) s_290))
    ((consp a_288)
      (let* ((s_291 (car a_288)) (s_292 (cdr a_288)) (s_293 a_289))
        (scalpello-stacks-view-core-names-in
          s_292
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Component.name s_291)
            s_293))))
    (t (error "bottega: names-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-names-across (a_294 a_295)
  (cond
    ((null a_294) (let* ((s_296 a_295)) s_296))
    ((consp a_294)
      (let* ((s_297 (car a_294)) (s_298 (cdr a_294)) (s_299 a_295))
        (scalpello-stacks-view-core-names-across
          s_298
          (scalpello-stacks-view-core-names-in
            (scalpello-stacks-view-core--Placement.components s_297)
            s_299))))
    (t (error "bottega: names-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-find-component (a_300 a_301)
  (cond
    ((null a_301) nil)
    ((consp a_301)
      (let* ((s_303 a_300) (s_304 (car a_301)) (s_305 (cdr a_301)))
        (if (scalpello-stacks-view-core--same? s_303 (scalpello-stacks-view-core--Component.name s_304))
          (list s_304)
          (scalpello-stacks-view-core-find-component s_303 s_305))))
    (t (error "bottega: find-component has no case for these arguments"))))

(defun scalpello-stacks-view-core-cell-of (a_306)
  (cond
    ((null a_306) (scalpello-stacks-view-core--toned (list 'muted) "-"))
    ((consp a_306) (let* ((s_307 (car a_306))) (scalpello-stacks-view-core-health-cell s_307)))
    (t (error "bottega: cell-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-cells-across (a_308 a_309)
  (cond
    ((null a_309) nil)
    ((consp a_309)
      (let* ((s_311 a_308) (s_312 (car a_309)) (s_313 (cdr a_309)))
        (cons
          (scalpello-stacks-view-core-cell-of
            (scalpello-stacks-view-core-find-component
              s_311
              (scalpello-stacks-view-core--Placement.components s_312)))
          (scalpello-stacks-view-core-cells-across s_311 s_313))))
    (t (error "bottega: cells-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-cluster-names (a_314)
  (cond
    ((null a_314) nil)
    ((consp a_314)
      (let* ((s_315 (car a_314)) (s_316 (cdr a_314)))
        (cons
          (scalpello-stacks-view-core--toned
            (list 'muted)
            (scalpello-stacks-view-core--Placement.cluster s_315))
          (scalpello-stacks-view-core-cluster-names s_316))))
    (t (error "bottega: cluster-names has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-item (a_317 a_318 a_319)
  (cond
    ((null a_319) nil)
    ((consp a_319)
      (let* ((s_322 a_317) (s_323 a_318) (s_324 (car a_319)))
        (cons
          (list
            'item
            (scalpello-stacks-view-core--concat
              s_322
              (scalpello-stacks-view-core--concat
                "@"
                (scalpello-stacks-view-core--Placement.cluster s_323)))
            (cons
              (scalpello-stacks-view-core--plain
                (scalpello-stacks-view-core--Placement.cluster s_323))
              (cons
                (scalpello-stacks-view-core--toned
                  (list 'muted)
                  (scalpello-stacks-view-core-environment-word
                    (scalpello-stacks-view-core--Placement.environment s_323)))
                (cons
                  (scalpello-stacks-view-core--plain
                    (scalpello-stacks-view-core--concat
                      "declared "
                      (scalpello-stacks-view-core-declared-words
                        (scalpello-stacks-view-core--Component.kind s_324)
                        (scalpello-stacks-view-core--Component.declared s_324))))
                  (cons
                    (scalpello-stacks-view-core--plain
                      (scalpello-stacks-view-core--concat
                        "observed "
                        (scalpello-stacks-view-core-observed-words
                          (scalpello-stacks-view-core--Component.kind s_324)
                          (scalpello-stacks-view-core--Component.observed s_324))))
                    (cons (scalpello-stacks-view-core-health-cell s_324) nil)))))
            nil)
          nil)))
    (t (error "bottega: state-item has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-items (a_325 a_326 a_327)
  (cond
    ((null a_327) nil)
    ((consp a_327)
      (let* ((s_330 a_325) (s_331 a_326) (s_332 (car a_327)) (s_333 (cdr a_327)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-state-item
            s_330
            s_332
            (scalpello-stacks-view-core-find-component
              s_331
              (scalpello-stacks-view-core--Placement.components s_332)))
          (scalpello-stacks-view-core-state-items s_330 s_331 s_333))))
    (t (error "bottega: state-items has no case for these arguments"))))

(defun scalpello-stacks-view-core-if-placed (a_334 a_335 a_336)
  (cond
    ((null a_334) (let* ((s_338 a_336)) s_338))
    ((consp a_334) (let* ((s_340 a_335) (s_341 a_336)) (cons s_340 s_341)))
    (t (error "bottega: if-placed has no case for these arguments"))))

(defun scalpello-stacks-view-core-placed-on (a_342 a_343)
  (cond
    ((null a_343) nil)
    ((consp a_343)
      (let* ((s_345 a_342) (s_346 (car a_343)) (s_347 (cdr a_343)))
        (scalpello-stacks-view-core-if-placed
          (scalpello-stacks-view-core-find-component
            s_345
            (scalpello-stacks-view-core--Placement.components s_346))
          (scalpello-stacks-view-core--Placement.cluster s_346)
          (scalpello-stacks-view-core-placed-on s_345 s_347))))
    (t (error "bottega: placed-on has no case for these arguments"))))

(defun scalpello-stacks-view-core-component-entry (a_348 a_349 a_350)
  (let* ((s_351 a_348) (s_352 a_349) (s_353 a_350))
    (list
      'entry
      (list
        'item
        (scalpello-stacks-view-core--concat
          s_351
          (scalpello-stacks-view-core--concat "/" s_353))
        (cons
          (scalpello-stacks-view-core--plain s_353)
          (scalpello-stacks-view-core-cells-across s_353 s_352))
        (cons
          (list
            'action
            "RET"
            "states"
            (list
              'open
              (scalpello-stacks-view-core--concat
                s_351
                (scalpello-stacks-view-core--concat "/" s_353))))
          (cons
            (list
              'action
              "c"
              "change"
              (list 'change s_353 (scalpello-stacks-view-core-placed-on s_353 s_352)))
            nil)))
      (scalpello-stacks-view-core-state-items
        (scalpello-stacks-view-core--concat
          s_351
          (scalpello-stacks-view-core--concat "/" s_353))
        s_353
        s_352))))

(defun scalpello-stacks-view-core-warning-notes (a_354)
  (cond
    ((null a_354) nil)
    ((consp a_354)
      (let* ((s_355 (car a_354)) (s_356 (cdr a_354)))
        (cons
          (list
            'note
            (scalpello-stacks-view-core--toned
              (list 'bad)
              (scalpello-stacks-view-core--concat "  " s_355)))
          (scalpello-stacks-view-core-warning-notes s_356))))
    (t (error "bottega: warning-notes has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-tone (a_357)
  (cond
    ((null a_357) (list 'neutral))
    ((consp a_357) (list 'bad))
    (t (error "bottega: stack-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-blocks (a_360 a_361)
  (let* ((s_362 a_360) (s_363 a_361))
    (cons
      (list 'note (scalpello-stacks-view-core--plain ""))
      (cons
        (list
          'heading
          (scalpello-stacks-view-core--toned
            (scalpello-stacks-view-core-stack-tone (scalpello-stacks-view-core--warnings s_363))
            (scalpello-stacks-view-core--Stack.name s_363)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-warning-notes
            (scalpello-stacks-view-core--warnings s_363))
          (cons
            (list
              'table
              (cons
                (scalpello-stacks-view-core--plain "")
                (scalpello-stacks-view-core-cluster-names
                  (scalpello-stacks-view-core--Stack.placements s_363)))
              (scalpello-stacks-view-core--map
                (let ((p_364 (scalpello-stacks-view-core--Stack.name s_363)) (p_365 (scalpello-stacks-view-core--Stack.placements s_363)))
                  (lambda (a_366)
                    (scalpello-stacks-view-core-component-entry p_364 p_365 a_366)))
                (scalpello-stacks-view-core-names-across
                  (scalpello-stacks-view-core--Stack.placements s_363)
                  nil))
              s_362)
            nil))))))

(defun scalpello-stacks-view-core-all-blocks (a_367 a_368)
  (cond
    ((null a_368) nil)
    ((consp a_368)
      (let* ((s_370 a_367) (s_371 (car a_368)) (s_372 (cdr a_368)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-stack-blocks s_370 s_371)
          (scalpello-stacks-view-core-all-blocks s_370 s_372))))
    (t (error "bottega: all-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-warnings (a_373)
  (cond
    ((null a_373) nil)
    ((consp a_373)
      (let* ((s_374 (car a_373)) (s_375 (cdr a_373)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warnings s_374)
          (scalpello-stacks-view-core-all-warnings s_375))))
    (t (error "bottega: all-warnings has no case for these arguments"))))

(defun scalpello-stacks-view-core-counted (a_376 a_377)
  (let* ((s_378 a_376) (s_379 a_377))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--show s_378)
      (scalpello-stacks-view-core--concat
        " "
        (if (scalpello-stacks-view-core--nat=? s_378 1)
          s_379
          (scalpello-stacks-view-core--concat s_379 "s"))))))

(defun scalpello-stacks-view-core-headline-of (a_380 a_381)
  (cond
    ((null a_381)
      (let* ((s_382 a_380))
        (scalpello-stacks-view-core--toned
          (list 'good)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted s_382 "stack")
            ": every pledge holds"))))
    ((consp a_381)
      (let* ((s_383 a_380) (s_384 (car a_381)) (s_385 (cdr a_381)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted
              (scalpello-stacks-view-core--length (cons s_384 s_385))
              "warning")
            (scalpello-stacks-view-core--concat
              ", on "
              (scalpello-stacks-view-core-counted s_383 "stack"))))))
    (t (error "bottega: headline-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-headline (a_386)
  (let* ((s_387 a_386))
    (scalpello-stacks-view-core--headline/match10043
      s_387
      (scalpello-stacks-view-core-Model.stacks s_387))))

(defun scalpello-stacks-view-core-stacks-or-none (a_388)
  (cond
    ((null a_388) nil)
    ((consp a_388) (let* ((s_389 (car a_388))) s_389))
    (t (error "bottega: stacks-or-none has no case for these arguments"))))

(defun scalpello-stacks-view-core-view (a_390)
  (let* ((s_391 a_390))
    (list
      'layout
      (cons
        (list 'heading (scalpello-stacks-view-core-headline s_391))
        (scalpello-stacks-view-core-all-blocks
          (scalpello-stacks-view-core-Model.opened s_391)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_391)))))
      nil)))

(defun scalpello-stacks-view-core-render (a_392)
  (let* ((s_393 a_392))
    (scalpello-stacks-view-core--lay-out (scalpello-stacks-view-core-view s_393))))

(defun scalpello-stacks-view-core-clusters-in (a_394 a_395)
  (cond
    ((null a_394) (let* ((s_396 a_395)) s_396))
    ((consp a_394)
      (let* ((s_397 (car a_394)) (s_398 (cdr a_394)) (s_399 a_395))
        (scalpello-stacks-view-core-clusters-in
          s_398
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Placement.cluster s_397)
            s_399))))
    (t (error "bottega: clusters-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-clusters-of (a_400 a_401)
  (cond
    ((null a_400) (let* ((s_402 a_401)) s_402))
    ((consp a_400)
      (let* ((s_403 (car a_400)) (s_404 (cdr a_400)) (s_405 a_401))
        (scalpello-stacks-view-core-clusters-of
          s_404
          (scalpello-stacks-view-core-clusters-in
            (scalpello-stacks-view-core--Stack.placements s_403)
            s_405))))
    (t (error "bottega: clusters-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-watch-of (a_406)
  (let* ((s_407 a_406)) (list 'listen "changes" "stacks/watch" (cons s_407 nil))))

(defun scalpello-stacks-view-core-watches (a_408 a_409)
  (cond
    (a_408
      (let* ((s_410 a_409))
        (scalpello-stacks-view-core--map
          (lambda (a_411) (scalpello-stacks-view-core-watch-of a_411))
          (scalpello-stacks-view-core-clusters-of s_410 nil))))
    ((not a_408) nil)
    (t (error "bottega: watches has no case for these arguments"))))

(defun scalpello-stacks-view-core-listening (a_413)
  (let* ((s_414 a_413))
    (cons
      (scalpello-stacks-view-core--on-revert "reload")
      (cons
        (list 'listen "declared" "stacks/declared" nil)
        (scalpello-stacks-view-core-watches
          (scalpello-stacks-view-core-Model.watching s_414)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_414))))))))

(defun scalpello-stacks-view-core-fleet-for (a_415)
  (let* ((s_416 a_415))
    (list
      'app
      (list
        'step
        (list 'model (list 'waiting) (list 'asked) nil nil)
        (cons (scalpello-stacks-view-core-read-again) nil))
      (lambda (a_417) (lambda (a_418) (scalpello-stacks-view-core-update s_416 a_417 a_418)))
      (lambda (a_419) (scalpello-stacks-view-core-render a_419))
      (lambda (a_420) (lambda (a_421) (scalpello-stacks-view-core-heard a_420 a_421)))
      (lambda (a_422) (scalpello-stacks-view-core-listening a_422)))))

(defun scalpello-stacks-view-core-fleet ()
  (scalpello-stacks-view-core-fleet-for (scalpello-stacks-view-core--in-house)))

(defun scalpello-stacks-view-core-items-datum (a_423)
  (cond
    ((null a_423) (list 'none))
    ((consp a_423)
      (let* ((s_424 (car a_423)) (s_425 (cdr a_423)))
        (list 'cell s_424 (scalpello-stacks-view-core-items-datum s_425))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-texts-datum (a_426)
  (cond
    ((null a_426) (list 'none))
    ((consp a_426)
      (let* ((s_427 (car a_426)) (s_428 (cdr a_426)))
        (list 'cell (list 'text s_427) (scalpello-stacks-view-core-texts-datum s_428))))
    (t (error "bottega: texts-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-running (a_429 a_430 a_431 a_432 a_433)
  (let* ((s_434 a_429) (s_435 a_430) (s_436 a_431) (s_437 a_432) (s_438 a_433))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_434)
        (cons
          (list 'text s_435)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_436) (cons (list 'number s_437) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_436) (cons (list 'number s_437) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number s_438) (cons (list 'text s_436) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-pausing (a_439 a_440 a_441 a_442)
  (let* ((s_443 a_439) (s_444 a_440) (s_445 a_441) (s_446 a_442))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_443)
        (cons
          (list 'text s_444)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_445) (cons (list 'text s_446) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_445) (cons (list 'text s_446) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number 0) (cons (list 'text s_445) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-on (a_447 a_448)
  (let* ((s_449 a_447) (s_450 a_448))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_449)
        (cons
          (list 'text "production")
          (cons (scalpello-stacks-view-core-items-datum s_450) nil))))))

(defun scalpello-stacks-view-core-shop-on (a_451 a_452)
  (let* ((s_453 a_451) (s_454 a_452))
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
              (cons (scalpello-stacks-view-core-items-datum (cons s_453 (cons s_454 nil))) nil))))
        nil))))

(defun scalpello-stacks-view-core-answering (a_455 a_456)
  (cond
    ((and (consp a_456) (eq (car a_456) 'call))
      (let* ((s_457 a_455)) (list (list 'gives s_457))))
    (t nil)))

(defun scalpello-stacks-view-core-a-good-day (a_462)
  (let* ((s_463 a_462))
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
      s_463)))

(defun scalpello-stacks-view-core-maintenance (a_464)
  (let* ((s_465 a_464))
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
      s_465)))

(defun scalpello-stacks-view-core-changing-to (a_466 a_467 a_468)
  (cond
    ((and (consp a_468) (eq (car a_468) 'call))
      (let* ((s_470 a_467) (s_471 (nth 1 a_468)) (s_472 (nth 2 a_468)))
        (if (scalpello-stacks-view-core--same? s_471 "stacks/declared-now")
          (list
            (list
              'gives
              (scalpello-stacks-view-core-items-datum
                (cons
                  (list 'text "production")
                  (cons
                    (list 'text "service")
                    (cons
                      (scalpello-stacks-view-core-items-datum
                        (cons (list 'text "api:1.4.2") (cons (list 'number 3) nil)))
                      nil))))))
          (if (scalpello-stacks-view-core--same? s_471 "stacks/read-back")
            (list (list 'gives s_470))
            (if (scalpello-stacks-view-core--same? s_471 "stacks/read")
              (scalpello-stacks-view-core-a-good-day (list 'call s_471 s_472))
              (list (list 'gives (list 'none))))))))
    ((and (consp a_468) (eq (car a_468) 'choose))
      (let* ((s_473 a_466) (s_474 a_467) (s_475 (nth 1 a_468)) (s_476 (nth 2 a_468)))
        (if (scalpello-stacks-view-core--same? s_475 "Replicas of api on eu, now 3 replicas of api:1.4.2")
          (list (list 'gives (list 'text s_473)))
          (scalpello-stacks-view-core--changing-to/match10580
            s_473
            s_474
            s_475
            s_476
            (list 'choose s_475 s_476)
            s_476))))
    ((and (consp a_468) (eq (car a_468) 'enter)) nil)
    (t (error "bottega: changing-to has no case for these arguments"))))

(defun scalpello-stacks-view-core-a-latest (a_480)
  (let* ((s_481 a_480))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons (scalpello-stacks-view-core-running "api" "service" "api:latest" 3 3) nil))
        (scalpello-stacks-view-core-on "us" nil))
      s_481)))

(defun scalpello-stacks-view-core-Asking.name (a_482)
  (cond
    ((and (consp a_482) (eq (car a_482) 'at-rest)) "at-rest")
    ((and (consp a_482) (eq (car a_482) 'asked)) "asked")
    ((and (consp a_482) (eq (car a_482) 'asked-again)) "asked-again")
    (t (error "bottega: Asking.name has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.asking (a_483)
  (cond
    ((and (consp a_483) (eq (car a_483) 'model)) (let* ((s_485 (nth 2 a_483))) s_485))
    (t (error "bottega: Model.asking has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.opened (a_488)
  (cond
    ((and (consp a_488) (eq (car a_488) 'model)) (let* ((s_492 (nth 4 a_488))) s_492))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.stacks (a_493)
  (cond
    ((and (consp a_493) (eq (car a_493) 'model)) (let* ((s_494 (nth 1 a_493))) s_494))
    (t (error "bottega: Model.stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.watching (a_498)
  (cond
    ((and (consp a_498) (eq (car a_498) 'model)) (let* ((s_501 (nth 3 a_498))) s_501))
    (t (error "bottega: Model.watching has no case for these arguments"))))

(defun scalpello-stacks-view-core--read-component (a_503 a_504 a_505 a_506 a_507)
  (let* ((s_508 a_503) (s_509 a_504) (s_510 a_505) (s_511 a_506) (s_512 a_507))
    (scalpello-stacks-view-core--of-kind
      s_508
      (scalpello-stacks-view-core--kind-from s_509)
      s_510
      s_511
      s_512)))

(defun scalpello-stacks-view-core--on-cluster (a_513 a_514 a_515)
  (let* ((s_516 a_513) (s_517 a_514) (s_518 a_515))
    (list 'placement s_516 (scalpello-stacks-view-core--environment-from s_517) s_518)))

(defun scalpello-stacks-view-core--concat (a b) (concat a b))

(defun scalpello-stacks-view-core--pledge-of (a_521 a_522)
  (let* ((s_523 a_521) (s_524 a_522)) (list 'pledge s_523 s_524)))

(defun scalpello-stacks-view-core--text-from (a_525)
  (cond
    ((and (consp a_525) (eq (car a_525) 'text)) (let* ((s_526 (nth 1 a_525))) (list s_526)))
    (t nil)))

(defun scalpello-stacks-view-core--all-of (a_528 a_529)
  (cond
    ((and (consp a_529) (eq (car a_529) 'none)) (list nil))
    ((and (consp a_529) (eq (car a_529) 'cell))
      (let* ((s_533 a_528) (s_534 (nth 1 a_529)) (s_535 (nth 2 a_529)))
        (scalpello-stacks-view-core--together
          (funcall s_533 s_534)
          (scalpello-stacks-view-core--all-of s_533 s_535))))
    (t nil)))

(defun scalpello-stacks-view-core--stack-of (a_539 a_540 a_541)
  (let* ((s_542 a_539) (s_543 a_540) (s_544 a_541)) (list 'stack s_542 s_543 s_544)))

(defun scalpello-stacks-view-core--same? (a_545 a_546)
  (let* ((s_547 a_545) (s_548 a_546))
    (scalpello-stacks-view-core--not (scalpello-stacks-view-core--distinct? s_547 s_548))))

(defun scalpello-stacks-view-core--asking (a_549 a_550 a_551)
  (let* ((s_554 a_549) (s_555 a_550) (s_556 a_551))
    (list
      'perform
      (list
        'recover
        (scalpello-stacks-view-core--as s_555 s_554)
        (lambda (why_557) (list 'ret (funcall s_556 why_557)))))))

(defun scalpello-stacks-view-core--Component.name (a_558)
  (cond
    ((and (consp a_558) (eq (car a_558) 'component)) (let* ((s_559 (nth 1 a_558))) s_559))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.kind (a_564)
  (cond
    ((and (consp a_564) (eq (car a_564) 'component)) (let* ((s_566 (nth 2 a_564))) s_566))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.declared (a_570)
  (cond
    ((and (consp a_570) (eq (car a_570) 'component)) (let* ((s_573 (nth 3 a_570))) s_573))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-from (a_576 a_577)
  (cond
    ((and (consp a_576) (eq (car a_576) 'service))
      (let* ((s_578 a_577)) (scalpello-stacks-view-core--steady-from s_578)))
    ((and (consp a_576) (eq (car a_576) 'worker))
      (let* ((s_579 a_577)) (scalpello-stacks-view-core--steady-from s_579)))
    ((and (consp a_576) (eq (car a_576) 'job))
      (let* ((s_580 a_577)) (scalpello-stacks-view-core--one-shot-from s_580)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-from (a_581 a_582)
  (cond
    ((and (consp a_581) (eq (car a_581) 'service))
      (let* ((s_583 a_582)) (scalpello-stacks-view-core--live-from s_583)))
    ((and (consp a_581) (eq (car a_581) 'worker))
      (let* ((s_584 a_582)) (scalpello-stacks-view-core--live-from s_584)))
    ((and (consp a_581) (eq (car a_581) 'job))
      (let* ((s_585 a_582)) (scalpello-stacks-view-core--last-run-from s_585)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--component-read (a_586 a_587 a_588 a_589 a_590)
  (cond
    ((and (consp a_588) (eq (car a_588) 'read) (consp a_589) (eq (car a_589) 'read) (consp a_590) (eq (car a_590) 'read))
      (let* ((s_591 a_586) (s_592 a_587) (s_593 (nth 1 a_588)) (s_594 (nth 1 a_589)) (s_595 (nth 1 a_590)))
        (list
          'read
          (list
            'component
            s_591
            s_592
            s_593
            (scalpello-stacks-view-core--empty?
              (scalpello-stacks-view-core--touched s_592 s_593 s_594))
            s_595))))
    ((and (consp a_588) (eq (car a_588) 'unreadable))
      (let* ((s_596 a_586) (s_598 (nth 1 a_588)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_596
            (scalpello-stacks-view-core--concat ", in git: " s_598)))))
    ((and (consp a_589) (eq (car a_589) 'unreadable))
      (let* ((s_601 a_586) (s_604 (nth 1 a_589)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_601
            (scalpello-stacks-view-core--concat ", on the cluster: " s_604)))))
    ((and (consp a_590) (eq (car a_590) 'unreadable))
      (let* ((s_606 a_586) (s_610 (nth 1 a_590)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_606
            (scalpello-stacks-view-core--concat ", observed: " s_610)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--renewed/match8742 (_a_611 _a_612 a_613 a_614)
  (cond
    ((and (consp a_614) (eq (car a_614) 'read)) (let* ((s_618 (nth 1 a_614))) s_618))
    ((and (consp a_614) (eq (car a_614) 'unreadable)) (let* ((s_621 a_613)) s_621))
    (t (error "bottega: renewed/match8742 has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.cluster (a_623)
  (cond
    ((and (consp a_623) (eq (car a_623) 'placement)) (let* ((s_624 (nth 1 a_623))) s_624))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.environment (a_627)
  (cond
    ((and (consp a_627) (eq (car a_627) 'placement)) (let* ((s_629 (nth 2 a_627))) s_629))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.components (a_631)
  (cond
    ((and (consp a_631) (eq (car a_631) 'placement)) (let* ((s_634 (nth 3 a_631))) s_634))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-view-core--map (a_635 a_636)
  (cond
    ((null a_636) nil)
    ((consp a_636)
      (let* ((s_642 a_635) (s_643 (car a_636)) (s_644 (cdr a_636)))
        (cons (funcall s_642 s_643) (scalpello-stacks-view-core--map s_642 s_644))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.name (a_645)
  (cond
    ((and (consp a_645) (eq (car a_645) 'stack)) (let* ((s_646 (nth 1 a_645))) s_646))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.pledges (a_649)
  (cond
    ((and (consp a_649) (eq (car a_649) 'stack)) (let* ((s_651 (nth 2 a_649))) s_651))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.placements (a_653)
  (cond
    ((and (consp a_653) (eq (car a_653) 'stack)) (let* ((s_656 (nth 3 a_653))) s_656))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-view-core--ask-to-read/match8889 (a_657 a_658)
  (cond
    ((and (consp a_658) (eq (car a_658) 'at-rest))
      (let* ((s_659 a_657))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_659)
            (list 'asked)
            (scalpello-stacks-view-core-Model.watching s_659)
            (scalpello-stacks-view-core-Model.opened s_659))
          (cons (scalpello-stacks-view-core-read-again) nil))))
    (t
      (let* ((s_660 a_657))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_660)
            (list 'asked-again)
            (scalpello-stacks-view-core-Model.watching s_660)
            (scalpello-stacks-view-core-Model.opened s_660))
          nil)))))

(defun scalpello-stacks-view-core--++ (a_662 a_663)
  (cond
    ((null a_662) (let* ((s_665 a_663)) s_665))
    ((consp a_662)
      (let* ((s_667 (car a_662)) (s_668 (cdr a_662)) (s_669 a_663))
        (cons s_667 (scalpello-stacks-view-core--++ s_668 s_669))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-view-core--show (n) (number-to-string n))

(defun scalpello-stacks-view-core--worded (a_671)
  (let* ((s_672 a_671))
    (list
      'bind
      s_672
      (lambda (d_673) (scalpello-stacks-view-core--worded/match1231 s_672 d_673 d_673)))))

(defun scalpello-stacks-view-core--as (a_674 a_675)
  (let* ((s_678 a_674) (s_679 a_675))
    (list 'bind s_679 (lambda (a_680) (list 'ret (funcall s_678 a_680))))))

(defun scalpello-stacks-view-core--the-new/match9114 (_a_681 a_682 _a_683 a_684 a_685)
  (cond
    ((null a_685)
      (let* ((s_689 a_684))
        (list 'fail (scalpello-stacks-view-core--concat s_689 " is not a number of replicas"))))
    ((consp a_685)
      (let* ((s_691 a_682) (s_694 (car a_685)))
        (list
          'ret
          (scalpello-stacks-view-core-state
            (scalpello-stacks-view-core-image-of s_691)
            (list 'number s_694)))))
    (t (error "bottega: the-new/match9114 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-in-words (a_695)
  (cond
    ((and (consp a_695) (eq (car a_695) 'cell) (consp (nth 1 a_695)) (eq (car (nth 1 a_695)) 'text) (consp (nth 2 a_695)) (eq (car (nth 2 a_695)) 'cell) (consp (nth 1 (nth 2 a_695))) (eq (car (nth 1 (nth 2 a_695))) 'number) (consp (nth 2 (nth 2 a_695))) (eq (car (nth 2 (nth 2 a_695))) 'none))
      (let* ((s_696 (nth 1 (nth 1 a_695))) (s_697 (nth 1 (nth 1 (nth 2 a_695)))))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show s_697)
          (scalpello-stacks-view-core--concat
            (if (scalpello-stacks-view-core--nat=? s_697 1) " replica of " " replicas of ")
            s_696))))
    ((and (consp a_695) (eq (car a_695) 'cell) (consp (nth 1 a_695)) (eq (car (nth 1 a_695)) 'text) (consp (nth 2 a_695)) (eq (car (nth 2 a_695)) 'cell) (consp (nth 1 (nth 2 a_695))) (eq (car (nth 1 (nth 2 a_695))) 'text) (consp (nth 2 (nth 2 a_695))) (eq (car (nth 2 (nth 2 a_695))) 'none))
      (let* ((s_699 (nth 1 (nth 1 (nth 2 a_695)))))
        (scalpello-stacks-view-core--concat
          "paused ("
          (scalpello-stacks-view-core--concat s_699 ")"))))
    (t "a state that cannot be said")))

(defun scalpello-stacks-view-core--judged (a_701 a_702 a_703 a_704 a_705 a_706)
  (cond
    ((and (consp a_706) (eq (car a_706) 'cell) (consp (nth 1 a_706)) (eq (car (nth 1 a_706)) 'text) (consp (nth 2 a_706)) (eq (car (nth 2 a_706)) 'cell) (consp (nth 1 (nth 2 a_706))) (eq (car (nth 1 (nth 2 a_706))) 'text) (consp (nth 2 (nth 2 a_706))) (eq (car (nth 2 (nth 2 a_706))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_706)))) (eq (car (nth 2 (nth 2 (nth 2 a_706)))) 'none))
      (let* ((s_707 a_701) (s_708 a_702) (s_709 a_703) (s_710 a_704) (s_711 a_705) (s_712 (nth 1 (nth 1 a_706))) (s_713 (nth 1 (nth 1 (nth 2 a_706)))) (s_714 (nth 1 (nth 2 (nth 2 a_706)))))
        (scalpello-stacks-view-core--by-the-verdict
          s_708
          s_709
          s_710
          s_711
          s_714
          (scalpello-stacks-view-core--judge-data s_707 s_712 s_713 s_714 s_710))))
    (t (list 'fail "what is declared now cannot be understood"))))

(defun scalpello-stacks-view-core--where-it-is (a_721 a_722)
  (let* ((s_723 a_721) (s_724 a_722)) (cons (list 'text s_723) (cons (list 'text s_724) nil))))

(defun scalpello-stacks-view-core--now (a_725 _a_726)
  (let* ((s_728 a_725)) (list 'fresh s_728)))

(defun scalpello-stacks-view-core--lost (a_730 a_731)
  (cond
    ((and (consp a_731) (eq (car a_731) 'fresh))
      (let* ((s_733 a_730) (s_734 (nth 1 a_731))) (list 'stale s_734 s_733)))
    ((and (consp a_731) (eq (car a_731) 'stale))
      (let* ((s_736 a_730) (s_737 (nth 1 a_731))) (list 'stale s_737 s_736)))
    (t (let* ((s_740 a_730)) (list 'unread s_740)))))

(defun scalpello-stacks-view-core--amend (a_742 a_743)
  (cond
    ((and (consp a_743) (eq (car a_743) 'fresh))
      (let* ((s_745 a_742) (s_746 (nth 1 a_743))) (list 'fresh (funcall s_745 s_746))))
    ((and (consp a_743) (eq (car a_743) 'stale))
      (let* ((s_748 a_742) (s_749 (nth 1 a_743)) (s_750 (nth 2 a_743)))
        (list 'stale (funcall s_748 s_749) s_750)))
    (t (let* ((s_753 a_743)) s_753))))

(defun scalpello-stacks-view-core--toggle (a_754 a_755)
  (cond
    ((null a_755) (let* ((s_756 a_754)) (list s_756)))
    ((consp a_755)
      (let* ((s_757 a_754) (s_758 (car a_755)))
        (if (scalpello-stacks-view-core--same? s_758 s_757) nil (list s_757))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-stacks-view-core--Steady.image (a_759)
  (cond
    ((and (consp a_759) (eq (car a_759) 'steady)) (let* ((s_760 (nth 1 a_759))) s_760))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-text (a_762)
  (let* ((s_763 a_762))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Image.name s_763)
      (scalpello-stacks-view-core--concat ":" (scalpello-stacks-view-core--Image.version s_763)))))

(defun scalpello-stacks-view-core--Steady.presence (a_764)
  (cond
    ((and (consp a_764) (eq (car a_764) 'steady)) (let* ((s_766 (nth 2 a_764))) s_766))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.image (a_767)
  (cond
    ((and (consp a_767) (eq (car a_767) 'oneShot)) (let* ((s_768 (nth 1 a_767))) s_768))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.pause (a_770)
  (cond
    ((and (consp a_770) (eq (car a_770) 'oneShot)) (let* ((s_772 (nth 2 a_770))) s_772))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.image (a_773)
  (cond
    ((and (consp a_773) (eq (car a_773) 'live)) (let* ((s_775 (nth 2 a_773))) s_775))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.ready (a_776)
  (cond
    ((and (consp a_776) (eq (car a_776) 'live)) (let* ((s_777 (nth 1 a_776))) s_777))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.image (a_779)
  (cond
    ((and (consp a_779) (eq (car a_779) 'lastRun)) (let* ((s_781 (nth 2 a_779))) s_781))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.outcome (a_782)
  (cond
    ((and (consp a_782) (eq (car a_782) 'lastRun)) (let* ((s_783 (nth 1 a_782))) s_783))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-view-core--health (a_785)
  (let* ((s_786 a_785))
    (if (scalpello-stacks-view-core--Component.synced s_786)
      (scalpello-stacks-view-core--health-by-kind
        (scalpello-stacks-view-core--Component.kind s_786)
        (scalpello-stacks-view-core--Component.declared s_786)
        (scalpello-stacks-view-core--Component.observed s_786))
      (list 'unsynced))))

(defun scalpello-stacks-view-core--health-in-words (a_787)
  (let* ((s_788 a_787))
    (scalpello-stacks-view-core--health-in-words/match6948
      s_788
      (scalpello-stacks-view-core--health s_788))))

(defun scalpello-stacks-view-core--toned (a_789 a_790)
  (let* ((s_791 a_789) (s_792 a_790)) (list 'span s_791 s_792)))

(defun scalpello-stacks-view-core--or (a_793 a_794)
  (cond
    (a_793 t)
    ((not a_793) (let* ((s_796 a_794)) s_796))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-view-core--plain (a_797)
  (let* ((s_798 a_797)) (list 'span (list 'neutral) s_798)))

(defun scalpello-stacks-view-core--Component.observed (a_799)
  (cond
    ((and (consp a_799) (eq (car a_799) 'component)) (let* ((s_804 (nth 5 a_799))) s_804))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings (a_805)
  (let* ((s_806 a_805))
    (scalpello-stacks-view-core--warnings-of
      (scalpello-stacks-view-core--Stack.pledges s_806)
      (scalpello-stacks-view-core--Stack.placements s_806))))

(defun scalpello-stacks-view-core--nat=? (a_807 a_808) (= a_807 a_808))

(defun scalpello-stacks-view-core--length (a_809)
  (cond
    ((null a_809) 0)
    ((consp a_809)
      (let* ((s_813 (cdr a_809)))
        (scalpello-stacks-view-core--+ 1 (scalpello-stacks-view-core--length s_813))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-stacks-view-core--headline/match10043 (_a_814 a_815)
  (cond
    ((and (consp a_815) (eq (car a_815) 'waiting))
      (scalpello-stacks-view-core--toned (list 'muted) "Stacks: reading..."))
    ((and (consp a_815) (eq (car a_815) 'unread))
      (let* ((s_818 (nth 1 a_815)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat "The stacks cannot be read: " s_818))))
    ((and (consp a_815) (eq (car a_815) 'fresh))
      (let* ((s_820 (nth 1 a_815)))
        (scalpello-stacks-view-core-headline-of
          (scalpello-stacks-view-core--length s_820)
          (scalpello-stacks-view-core-all-warnings s_820))))
    ((and (consp a_815) (eq (car a_815) 'stale))
      (let* ((s_822 (nth 1 a_815)) (s_823 (nth 2 a_815)))
        (scalpello-stacks-view-core--toned
          (list 'caution)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text
              (scalpello-stacks-view-core-headline-of
                (scalpello-stacks-view-core--length s_822)
                (scalpello-stacks-view-core-all-warnings s_822)))
            (scalpello-stacks-view-core--concat
              " (stale: "
              (scalpello-stacks-view-core--concat s_823 ")"))))))
    (t (error "bottega: headline/match10043 has no case for these arguments"))))

(defun scalpello-stacks-view-core--known (a_824)
  (cond
    ((and (consp a_824) (eq (car a_824) 'fresh)) (let* ((s_826 (nth 1 a_824))) (list s_826)))
    ((and (consp a_824) (eq (car a_824) 'stale)) (let* ((s_828 (nth 1 a_824))) (list s_828)))
    (t nil)))

(defun scalpello-stacks-view-core--lay-out (a_832)
  (let* ((s_834 a_832))
    (list
      'page
      (scalpello-stacks-view-core--lay-blocks (scalpello-stacks-view-core--Layout.blocks s_834))
      (scalpello-stacks-view-core--Layout.anywhere s_834))))

(defun scalpello-stacks-view-core--on-revert (a_835)
  (let* ((s_836 a_835)) (list 'listen s_836 "emacs/revert" nil)))

(defun scalpello-stacks-view-core--in-house ()
  (list
    'capabilities
    (cons (list 'the-image) (cons (list 'the-replicas) (cons (list 'the-pause) nil)))
    (cons (list 'the-image) (cons (list 'the-replicas) (cons (list 'the-pause) nil)))
    (cons (list 'the-image) (cons (list 'the-pause) nil))))

(defun scalpello-stacks-view-core--changing-to/match10580 (_a_837 _a_838 _a_839 _a_840 _a_841 a_842)
  (cond
    ((null a_842) nil)
    ((consp a_842) (let* ((s_853 (car a_842))) (list (list 'gives (list 'text s_853)))))
    (t (error "bottega: changing-to/match10580 has no case for these arguments"))))

(defun scalpello-stacks-view-core--kind-from (a_855)
  (let* ((s_856 a_855))
    (if (scalpello-stacks-view-core--same? s_856 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-view-core--same? s_856 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-view-core--same? s_856 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-view-core--concat
              "«"
              (scalpello-stacks-view-core--concat
                s_856
                "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-view-core--of-kind (a_857 a_858 a_859 a_860 a_861)
  (cond
    ((and (consp a_858) (eq (car a_858) 'unreadable))
      (let* ((s_862 a_857) (s_863 (nth 1 a_858)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_862
            (scalpello-stacks-view-core--concat ": " s_863)))))
    ((and (consp a_858) (eq (car a_858) 'read))
      (let* ((s_867 a_857) (s_868 (nth 1 a_858)) (s_869 a_859) (s_870 a_860) (s_871 a_861))
        (scalpello-stacks-view-core--component-read
          s_867
          s_868
          (scalpello-stacks-view-core--declared-from s_868 s_869)
          (scalpello-stacks-view-core--declared-from s_868 s_870)
          (scalpello-stacks-view-core--observed-from s_868 s_871))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--environment-from (a_872)
  (let* ((s_873 a_872))
    (if (scalpello-stacks-view-core--same? s_873 "production")
      (list 'production)
      (list 'staging))))

(defun scalpello-stacks-view-core--together (a_874 a_875)
  (cond
    ((and (consp a_874) (consp a_875))
      (let* ((s_877 (car a_874)) (s_878 (car a_875))) (list (cons s_877 s_878))))
    (t nil)))

(defun scalpello-stacks-view-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-view-core--not (a_884)
  (cond (a_884 nil) ((not a_884) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-view-core--steady-from (a_885)
  (cond
    ((and (consp a_885) (eq (car a_885) 'cell) (consp (nth 1 a_885)) (eq (car (nth 1 a_885)) 'text) (consp (nth 2 a_885)) (eq (car (nth 2 a_885)) 'cell) (consp (nth 1 (nth 2 a_885))) (eq (car (nth 1 (nth 2 a_885))) 'number) (consp (nth 2 (nth 2 a_885))) (eq (car (nth 2 (nth 2 a_885))) 'none))
      (let* ((s_886 (nth 1 (nth 1 a_885))) (s_887 (nth 1 (nth 1 (nth 2 a_885)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_886
            (scalpello-stacks-view-core--image-from s_886))
          (list 'active s_887))))
    ((and (consp a_885) (eq (car a_885) 'cell) (consp (nth 1 a_885)) (eq (car (nth 1 a_885)) 'text) (consp (nth 2 a_885)) (eq (car (nth 2 a_885)) 'cell) (consp (nth 1 (nth 2 a_885))) (eq (car (nth 1 (nth 2 a_885))) 'text) (consp (nth 2 (nth 2 a_885))) (eq (car (nth 2 (nth 2 a_885))) 'none))
      (let* ((s_888 (nth 1 (nth 1 a_885))) (s_889 (nth 1 (nth 1 (nth 2 a_885)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_888
            (scalpello-stacks-view-core--image-from s_888))
          (list 'paused s_889))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-view-core--one-shot-from (a_891)
  (cond
    ((and (consp a_891) (eq (car a_891) 'cell) (consp (nth 1 a_891)) (eq (car (nth 1 a_891)) 'text) (consp (nth 2 a_891)) (eq (car (nth 2 a_891)) 'none))
      (let* ((s_892 (nth 1 (nth 1 a_891))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_892
            (scalpello-stacks-view-core--image-from s_892))
          nil)))
    ((and (consp a_891) (eq (car a_891) 'cell) (consp (nth 1 a_891)) (eq (car (nth 1 a_891)) 'text) (consp (nth 2 a_891)) (eq (car (nth 2 a_891)) 'cell) (consp (nth 1 (nth 2 a_891))) (eq (car (nth 1 (nth 2 a_891))) 'text) (consp (nth 2 (nth 2 a_891))) (eq (car (nth 2 (nth 2 a_891))) 'none))
      (let* ((s_893 (nth 1 (nth 1 a_891))) (s_894 (nth 1 (nth 1 (nth 2 a_891)))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_893
            (scalpello-stacks-view-core--image-from s_893))
          (list s_894))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-view-core--live-from (a_896)
  (cond
    ((and (consp a_896) (eq (car a_896) 'cell) (consp (nth 1 a_896)) (eq (car (nth 1 a_896)) 'number) (consp (nth 2 a_896)) (eq (car (nth 2 a_896)) 'cell) (consp (nth 1 (nth 2 a_896))) (eq (car (nth 1 (nth 2 a_896))) 'text) (consp (nth 2 (nth 2 a_896))) (eq (car (nth 2 (nth 2 a_896))) 'none))
      (let* ((s_897 (nth 1 (nth 1 a_896))) (s_898 (nth 1 (nth 1 (nth 2 a_896)))))
        (list 'read (list 'live s_897 s_898))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-view-core--last-run-from (a_900)
  (cond
    ((and (consp a_900) (eq (car a_900) 'cell) (consp (nth 1 a_900)) (eq (car (nth 1 a_900)) 'text) (consp (nth 2 a_900)) (eq (car (nth 2 a_900)) 'cell) (consp (nth 1 (nth 2 a_900))) (eq (car (nth 1 (nth 2 a_900))) 'text) (consp (nth 2 (nth 2 a_900))) (eq (car (nth 2 (nth 2 a_900))) 'none))
      (let* ((s_901 (nth 1 (nth 1 a_900))) (s_902 (nth 1 (nth 1 (nth 2 a_900)))))
        (list 'read (list 'lastRun (scalpello-stacks-view-core--outcome-from s_901) s_902))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-view-core--touched (a_904 a_905 a_906)
  (cond
    ((and (consp a_904) (eq (car a_904) 'service))
      (let* ((s_907 a_905) (s_908 a_906))
        (scalpello-stacks-view-core--touched-steady s_907 s_908)))
    ((and (consp a_904) (eq (car a_904) 'worker))
      (let* ((s_909 a_905) (s_910 a_906))
        (scalpello-stacks-view-core--touched-steady s_909 s_910)))
    ((and (consp a_904) (eq (car a_904) 'job))
      (let* ((s_911 a_905) (s_912 a_906))
        (scalpello-stacks-view-core--touched-one-shot s_911 s_912)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--empty? (a_913)
  (cond
    ((null a_913) t)
    ((consp a_913) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-view-core--worded/match1231 (_a_916 _a_917 a_918)
  (cond
    ((and (consp a_918) (eq (car a_918) 'text))
      (let* ((s_921 (nth 1 a_918))) (list 'ret s_921)))
    (t (list 'fail "an answer in words was expected"))))

(defun scalpello-stacks-view-core--judge-data (a_925 a_926 a_927 a_928 a_929)
  (let* ((s_930 a_925) (s_931 a_926) (s_932 a_927) (s_933 a_928) (s_934 a_929))
    (scalpello-stacks-view-core--verdict-of-kind
      s_930
      (scalpello-stacks-view-core--environment-from s_931)
      (scalpello-stacks-view-core--kind-from s_932)
      s_933
      s_934)))

(defun scalpello-stacks-view-core--by-the-verdict (a_935 a_936 a_937 a_938 a_939 a_940)
  (cond
    ((and (consp a_940) (eq (car a_940) 'permitted))
      (let* ((s_941 a_935) (s_942 a_936) (s_943 a_937) (s_944 a_938) (s_945 a_939))
        (if (scalpello-stacks-view-core--same-datum? s_945 s_943)
          (list
            'fail
            (scalpello-stacks-view-core--concat
              s_942
              (scalpello-stacks-view-core--concat
                " on "
                (scalpello-stacks-view-core--concat s_941 " is already so"))))
          (scalpello-stacks-view-core--write-checked
            (scalpello-stacks-view-core--where-it-is s_941 s_942)
            s_943
            s_944))))
    ((and (consp a_940) (eq (car a_940) 'forbidden))
      (let* ((s_951 (nth 1 a_940)))
        (list 'fail (scalpello-stacks-view-core--concat "forbidden: " s_951))))
    ((and (consp a_940) (eq (car a_940) 'inexpressible))
      (let* ((s_957 (nth 1 a_940)))
        (list 'fail (scalpello-stacks-view-core--concat "cannot be written: " s_957))))
    (t (error "bottega: by-the-verdict has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.name (a_958)
  (cond
    ((and (consp a_958) (eq (car a_958) 'image)) (let* ((s_959 (nth 1 a_958))) s_959))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.version (a_962)
  (cond
    ((and (consp a_962) (eq (car a_962) 'image)) (let* ((s_964 (nth 2 a_962))) s_964))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.synced (a_966)
  (cond
    ((and (consp a_966) (eq (car a_966) 'component)) (let* ((s_970 (nth 4 a_966))) s_970))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-by-kind (a_972 a_973 a_974)
  (cond
    ((and (consp a_972) (eq (car a_972) 'service))
      (let* ((s_975 a_973) (s_976 a_974))
        (scalpello-stacks-view-core--health-steady s_975 s_976)))
    ((and (consp a_972) (eq (car a_972) 'worker))
      (let* ((s_977 a_973) (s_978 a_974))
        (scalpello-stacks-view-core--health-steady s_977 s_978)))
    ((and (consp a_972) (eq (car a_972) 'job))
      (let* ((s_979 a_973) (s_980 a_974))
        (scalpello-stacks-view-core--health-one-shot s_979 s_980)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-in-words/match6948 (_a_981 a_982)
  (cond
    ((and (consp a_982) (eq (car a_982) 'aligned)) "aligned")
    ((and (consp a_982) (eq (car a_982) 'resting)) "resting")
    ((and (consp a_982) (eq (car a_982) 'unsynced)) "unsynced")
    ((and (consp a_982) (eq (car a_982) 'converging)) "converging")
    ((and (consp a_982) (eq (car a_982) 'broken)) "broken")
    (t (error "bottega: health-in-words/match6948 has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings-of (a_988 a_989)
  (cond
    ((null a_988) nil)
    ((consp a_988)
      (let* ((s_991 (car a_988)) (s_992 (cdr a_988)) (s_993 a_989))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warning-from
            (scalpello-stacks-view-core--Pledge.name s_991)
            (scalpello-stacks-view-core--missing
              (lambda (a_994) (scalpello-stacks-view-core--pledged? a_994))
              (scalpello-stacks-view-core--Pledge.requires s_991)
              s_993)
            (scalpello-stacks-view-core--missing
              (lambda (a_995) (scalpello-stacks-view-core--kept? a_995))
              (scalpello-stacks-view-core--Pledge.requires s_991)
              s_993))
          (scalpello-stacks-view-core--warnings-of s_992 s_993))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--+ (a_996 a_997) (+ a_996 a_997))

(defun scalpello-stacks-view-core--Span.text (a_998)
  (cond
    ((and (consp a_998) (eq (car a_998) 'span)) (let* ((s_1000 (nth 2 a_998))) s_1000))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.blocks (a_1001)
  (cond
    ((and (consp a_1001) (eq (car a_1001) 'layout)) (let* ((s_1003 (nth 1 a_1001))) s_1003))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-blocks (a_1005)
  (cond
    ((null a_1005) nil)
    ((consp a_1005)
      (let* ((s_1008 (car a_1005)) (s_1009 (cdr a_1005)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--lay-block s_1008)
          (scalpello-stacks-view-core--lay-blocks s_1009))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.anywhere (a_1010)
  (cond
    ((and (consp a_1010) (eq (car a_1010) 'layout)) (let* ((s_1013 (nth 2 a_1010))) s_1013))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-from (a_1014)
  (let* ((s_1015 a_1014))
    (scalpello-stacks-view-core--image-from-parts
      (scalpello-stacks-view-core--split s_1015 ":"))))

(defun scalpello-stacks-view-core--image-read (a_1016 a_1017)
  (cond
    ((consp a_1017) (let* ((s_1019 (car a_1017))) (list 'read s_1019)))
    ((null a_1017)
      (let* ((s_1020 a_1016))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            "«"
            (scalpello-stacks-view-core--concat
              s_1020
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-presence (a_1021 a_1022)
  (cond
    ((and (consp a_1021) (eq (car a_1021) 'read))
      (let* ((s_1023 (nth 1 a_1021)) (s_1024 a_1022)) (list 'read (list 'steady s_1023 s_1024))))
    ((and (consp a_1021) (eq (car a_1021) 'unreadable))
      (let* ((s_1025 (nth 1 a_1021))) (list 'unreadable s_1025)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-pause (a_1027 a_1028)
  (cond
    ((and (consp a_1027) (eq (car a_1027) 'read))
      (let* ((s_1029 (nth 1 a_1027)) (s_1030 a_1028))
        (list 'read (list 'oneShot s_1029 s_1030))))
    ((and (consp a_1027) (eq (car a_1027) 'unreadable))
      (let* ((s_1031 (nth 1 a_1027))) (list 'unreadable s_1031)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--outcome-from (a_1033)
  (let* ((s_1034 a_1033))
    (if (scalpello-stacks-view-core--same? s_1034 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-view-core--same? s_1034 "failed")
        (list 'failed)
        (if (scalpello-stacks-view-core--same? s_1034 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-view-core--touched-steady (a_1035 a_1036)
  (let* ((s_1037 a_1035) (s_1038 a_1036))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--Steady.image s_1037)
          (scalpello-stacks-view-core--Steady.image s_1038)))
      (list 'the-image)
      (scalpello-stacks-view-core--presence-touched
        (scalpello-stacks-view-core--Steady.presence s_1037)
        (scalpello-stacks-view-core--Steady.presence s_1038)))))

(defun scalpello-stacks-view-core--touched-one-shot (a_1039 a_1040)
  (let* ((s_1041 a_1039) (s_1042 a_1040))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--OneShot.image s_1041)
          (scalpello-stacks-view-core--OneShot.image s_1042)))
      (list 'the-image)
      (scalpello-stacks-view-core--add-if
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--same-pause?
            (scalpello-stacks-view-core--OneShot.pause s_1041)
            (scalpello-stacks-view-core--OneShot.pause s_1042)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-view-core--verdict-of-kind (a_1043 a_1044 a_1045 a_1046 a_1047)
  (cond
    ((and (consp a_1045) (eq (car a_1045) 'unreadable))
      (let* ((s_1050 (nth 1 a_1045))) (list 'forbidden s_1050)))
    ((and (consp a_1045) (eq (car a_1045) 'read))
      (let* ((s_1053 a_1043) (s_1054 a_1044) (s_1055 (nth 1 a_1045)) (s_1056 a_1046) (s_1057 a_1047))
        (scalpello-stacks-view-core--verdict-read
          s_1053
          s_1054
          s_1055
          (scalpello-stacks-view-core--declared-from s_1055 s_1056)
          (scalpello-stacks-view-core--declared-from s_1055 s_1057))))
    (t (error "bottega: verdict-of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-datum? (a_1058 a_1059)
  (cond
    ((and (consp a_1058) (eq (car a_1058) 'none) (consp a_1059) (eq (car a_1059) 'none)) t)
    ((and (consp a_1058) (eq (car a_1058) 'text) (consp a_1059) (eq (car a_1059) 'text))
      (let* ((s_1060 (nth 1 a_1058)) (s_1061 (nth 1 a_1059)))
        (scalpello-stacks-view-core--same? s_1060 s_1061)))
    ((and (consp a_1058) (eq (car a_1058) 'number) (consp a_1059) (eq (car a_1059) 'number))
      (let* ((s_1062 (nth 1 a_1058)) (s_1063 (nth 1 a_1059)))
        (scalpello-stacks-view-core--nat=? s_1062 s_1063)))
    ((and (consp a_1058) (eq (car a_1058) 'cell) (consp a_1059) (eq (car a_1059) 'cell))
      (let* ((s_1064 (nth 1 a_1058)) (s_1065 (nth 2 a_1058)) (s_1066 (nth 1 a_1059)) (s_1067 (nth 2 a_1059)))
        (if (scalpello-stacks-view-core--same-datum? s_1064 s_1066)
          (scalpello-stacks-view-core--same-datum? s_1065 s_1067)
          nil)))
    (t nil)))

(defun scalpello-stacks-view-core--write-checked (a_1070 a_1071 a_1072)
  (let* ((s_1073 a_1070) (s_1074 a_1071) (s_1075 a_1072))
    (scalpello-stacks-view-core--write-checked-by
      (lambda (a_1076) (scalpello-stacks-view-core--same-datum? s_1074 a_1076))
      s_1073
      s_1074
      s_1075)))

(defun scalpello-stacks-view-core--health-steady (a_1077 a_1078)
  (let* ((s_1079 a_1077) (s_1080 a_1078))
    (scalpello-stacks-view-core--health-steady/match5391
      s_1079
      s_1080
      (scalpello-stacks-view-core--Steady.presence s_1079))))

(defun scalpello-stacks-view-core--health-one-shot (a_1081 a_1082)
  (let* ((s_1083 a_1081) (s_1084 a_1082))
    (scalpello-stacks-view-core--health-one-shot/match5422
      s_1083
      s_1084
      (scalpello-stacks-view-core--LastRun.outcome s_1084))))

(defun scalpello-stacks-view-core--Pledge.name (a_1085)
  (cond
    ((and (consp a_1085) (eq (car a_1085) 'pledge)) (let* ((s_1086 (nth 1 a_1085))) s_1086))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--pledged? (a_1088)
  (let* ((s_1089 a_1088))
    (scalpello-stacks-view-core--declared-active?
      (scalpello-stacks-view-core--Component.kind s_1089)
      (scalpello-stacks-view-core--Component.declared s_1089))))

(defun scalpello-stacks-view-core--Pledge.requires (a_1090)
  (cond
    ((and (consp a_1090) (eq (car a_1090) 'pledge)) (let* ((s_1092 (nth 2 a_1090))) s_1092))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-view-core--missing (a_1093 a_1094 a_1095)
  (cond
    ((null a_1094) nil)
    ((consp a_1094)
      (let* ((s_1098 a_1093) (s_1099 (car a_1094)) (s_1100 (cdr a_1094)) (s_1101 a_1095))
        (scalpello-stacks-view-core--keeping
          (scalpello-stacks-view-core--not
            (scalpello-stacks-view-core--somewhere? s_1098 s_1099 s_1101))
          s_1099
          (scalpello-stacks-view-core--missing s_1098 s_1100 s_1101))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-view-core--kept? (a_1102)
  (let* ((s_1103 a_1102))
    (scalpello-stacks-view-core--observed-alive?
      (scalpello-stacks-view-core--Component.kind s_1103)
      (scalpello-stacks-view-core--Component.observed s_1103))))

(defun scalpello-stacks-view-core--warning-from (a_1104 a_1105 a_1106)
  (cond
    ((and (null a_1105) (null a_1106)) nil)
    ((consp a_1105)
      (let* ((s_1108 a_1104) (s_1109 (car a_1105)) (s_1110 (cdr a_1105)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not undertake «"
            (scalpello-stacks-view-core--concat
              s_1108
              (scalpello-stacks-view-core--concat
                "»: paused "
                (scalpello-stacks-view-core--enumerate (cons s_1109 s_1110)))))
          nil)))
    ((and (null a_1105) (consp a_1106))
      (let* ((s_1112 a_1104) (s_1113 (car a_1106)) (s_1114 (cdr a_1106)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not deliver «"
            (scalpello-stacks-view-core--concat
              s_1112
              (scalpello-stacks-view-core--concat
                "»: not answering "
                (scalpello-stacks-view-core--enumerate (cons s_1113 s_1114)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-block (a_1115)
  (cond
    ((and (consp a_1115) (eq (car a_1115) 'heading))
      (let* ((s_1117 (nth 1 a_1115)))
        (cons (list 'laid (list 'heading-line) nil (cons s_1117 nil) nil) nil)))
    ((and (consp a_1115) (eq (car a_1115) 'note))
      (let* ((s_1119 (nth 1 a_1115)))
        (cons (list 'laid (list 'note-line) nil (cons s_1119 nil) nil) nil)))
    ((and (consp a_1115) (eq (car a_1115) 'table))
      (let* ((s_1121 (nth 1 a_1115)) (s_1122 (nth 2 a_1115)) (s_1123 (nth 3 a_1115)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--header-if
            (scalpello-stacks-view-core--none-left? s_1121)
            (scalpello-stacks-view-core--fill
              (scalpello-stacks-view-core--widen
                (scalpello-stacks-view-core--widths
                  (scalpello-stacks-view-core--items-of s_1122))
                (scalpello-stacks-view-core--lengths s_1121))
              s_1121))
          (scalpello-stacks-view-core--lay-entries
            (scalpello-stacks-view-core--widen
              (scalpello-stacks-view-core--widths (scalpello-stacks-view-core--items-of s_1122))
              (scalpello-stacks-view-core--lengths s_1121))
            s_1123
            s_1122))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-stacks-view-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-view-core--image-from-parts (a_1126)
  (cond
    ((and (consp a_1126) (consp (cdr a_1126)) (null (cdr (cdr a_1126))))
      (let* ((s_1127 (car a_1126)) (s_1128 (car (cdr a_1126))))
        (scalpello-stacks-view-core--with-version s_1127 s_1128)))
    (t nil)))

(defun scalpello-stacks-view-core--same-image? (a_1130 a_1131)
  (let* ((s_1132 a_1130) (s_1133 a_1131))
    (scalpello-stacks-view-core--same?
      (scalpello-stacks-view-core--image-text s_1132)
      (scalpello-stacks-view-core--image-text s_1133))))

(defun scalpello-stacks-view-core--presence-touched (a_1134 a_1135)
  (cond
    ((and (consp a_1134) (eq (car a_1134) 'active) (consp a_1135) (eq (car a_1135) 'active))
      (let* ((s_1136 (nth 1 a_1134)) (s_1137 (nth 1 a_1135)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--nat=? s_1136 s_1137))
          (list 'the-replicas)
          nil)))
    ((and (consp a_1134) (eq (car a_1134) 'paused) (consp a_1135) (eq (car a_1135) 'paused))
      (let* ((s_1138 (nth 1 a_1134)) (s_1139 (nth 1 a_1135)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1138 s_1139))
          (list 'the-pause)
          nil)))
    ((and (consp a_1134) (eq (car a_1134) 'active) (consp a_1135) (eq (car a_1135) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_1134) (eq (car a_1134) 'paused) (consp a_1135) (eq (car a_1135) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--add-if (a_1144 a_1145 a_1146)
  (cond
    (a_1144 (let* ((s_1147 a_1145) (s_1148 a_1146)) (cons s_1147 s_1148)))
    ((not a_1144) (let* ((s_1150 a_1146)) s_1150))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-pause? (a_1151 a_1152)
  (cond
    ((and (null a_1151) (null a_1152)) t)
    ((and (consp a_1151) (consp a_1152))
      (let* ((s_1153 (car a_1151)) (s_1154 (car a_1152)))
        (scalpello-stacks-view-core--same? s_1153 s_1154)))
    (t nil)))

(defun scalpello-stacks-view-core--verdict-read (a_1157 a_1158 a_1159 a_1160 a_1161)
  (cond
    ((and (consp a_1160) (eq (car a_1160) 'read) (consp a_1161) (eq (car a_1161) 'read))
      (let* ((s_1162 a_1157) (s_1163 a_1158) (s_1164 a_1159) (s_1165 (nth 1 a_1160)) (s_1166 (nth 1 a_1161)))
        (scalpello-stacks-view-core--judge s_1162 s_1163 s_1164 s_1165 s_1166)))
    ((and (consp a_1161) (eq (car a_1161) 'unreadable))
      (let* ((s_1171 (nth 1 a_1161))) (list 'forbidden s_1171)))
    ((and (consp a_1160) (eq (car a_1160) 'unreadable))
      (let* ((s_1175 (nth 1 a_1160)))
        (list
          'forbidden
          (scalpello-stacks-view-core--concat "what is there now cannot be read: " s_1175))))
    (t (error "bottega: verdict-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--write-checked-by (a_1177 a_1178 a_1179 a_1180)
  (let* ((s_1181 a_1177) (s_1182 a_1178) (s_1183 a_1179) (s_1184 a_1180))
    (list
      'recover
      (scalpello-stacks-view-core--then
        (list 'ask (list 'call "stacks/write" (cons s_1183 s_1182)))
        (scalpello-stacks-view-core--guard
          (list 'ask (list 'call "stacks/read-back" s_1182))
          s_1181
          "what was written does not read back as what was wanted"
          (lambda (_x_1185)
            (scalpello-stacks-view-core--as
              (lambda (_x_1186) s_1184)
              (list 'ask (list 'call "stacks/commit" (cons (list 'text s_1184) s_1182)))))))
      (lambda (why_1187)
        (scalpello-stacks-view-core--then
          (list 'ask (list 'call "stacks/undo" s_1182))
          (list 'fail why_1187))))))

(defun scalpello-stacks-view-core--health-steady/match5391 (a_1188 a_1189 a_1190)
  (cond
    ((and (consp a_1190) (eq (car a_1190) 'paused))
      (let* ((s_1192 a_1189))
        (if (scalpello-stacks-view-core--nat=? (scalpello-stacks-view-core--Live.ready s_1192) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_1190) (eq (car a_1190) 'active))
      (let* ((s_1194 a_1188) (s_1195 a_1189) (s_1196 (nth 1 a_1190)))
        (if (scalpello-stacks-view-core--and (scalpello-stacks-view-core--nat=? s_1196 (scalpello-stacks-view-core--Live.ready s_1195)) (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_1194)) (scalpello-stacks-view-core--Live.image s_1195)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match5391 has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match5422 (a_1197 a_1198 a_1199)
  (cond
    ((and (consp a_1199) (eq (car a_1199) 'failed)) (list 'broken))
    ((and (consp a_1199) (eq (car a_1199) 'in-progress)) (list 'converging))
    ((and (consp a_1199) (eq (car a_1199) 'succeeded))
      (let* ((s_1204 a_1197) (s_1205 a_1198))
        (if (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_1204)) (scalpello-stacks-view-core--LastRun.image s_1205))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_1199) (eq (car a_1199) 'never-ran))
      (let* ((s_1206 a_1197) (s_1207 a_1198))
        (scalpello-stacks-view-core--health-one-shot/match5422/match5433
          s_1206
          s_1207
          (scalpello-stacks-view-core--OneShot.pause s_1206))))
    (t (error "bottega: health-one-shot/match5422 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active? (a_1208 a_1209)
  (cond
    ((and (consp a_1208) (eq (car a_1208) 'service))
      (let* ((s_1210 a_1209))
        (scalpello-stacks-view-core--declared-active?/match5708
          s_1210
          (list 'service)
          (scalpello-stacks-view-core--Steady.presence s_1210))))
    ((and (consp a_1208) (eq (car a_1208) 'worker))
      (let* ((s_1211 a_1209))
        (scalpello-stacks-view-core--declared-active?/match5721
          s_1211
          (list 'worker)
          (scalpello-stacks-view-core--Steady.presence s_1211))))
    ((and (consp a_1208) (eq (car a_1208) 'job))
      (let* ((s_1212 a_1209))
        (scalpello-stacks-view-core--declared-active?/match5734
          s_1212
          (list 'job)
          (scalpello-stacks-view-core--OneShot.pause s_1212))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-view-core--somewhere? (a_1213 a_1214 a_1215)
  (cond
    ((null a_1215) nil)
    ((consp a_1215)
      (let* ((s_1218 a_1213) (s_1219 a_1214) (s_1220 (car a_1215)) (s_1221 (cdr a_1215)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--production?
              (scalpello-stacks-view-core--Placement.environment s_1220))
            (scalpello-stacks-view-core--among-these?
              s_1218
              s_1219
              (scalpello-stacks-view-core--Placement.components s_1220)))
          (scalpello-stacks-view-core--somewhere? s_1218 s_1219 s_1221))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-view-core--keeping (a_1222 a_1223 a_1224)
  (cond
    (a_1222 (let* ((s_1225 a_1223) (s_1226 a_1224)) (cons s_1225 s_1226)))
    ((not a_1222) (let* ((s_1228 a_1224)) s_1228))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-alive? (a_1229 a_1230)
  (cond
    ((and (consp a_1229) (eq (car a_1229) 'service))
      (let* ((s_1231 a_1230))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_1231))))
    ((and (consp a_1229) (eq (car a_1229) 'worker))
      (let* ((s_1232 a_1230))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_1232))))
    ((and (consp a_1229) (eq (car a_1229) 'job))
      (let* ((s_1233 a_1230))
        (scalpello-stacks-view-core--observed-alive?/match5759
          s_1233
          (list 'job)
          (scalpello-stacks-view-core--LastRun.outcome s_1233))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-view-core--enumerate (a_1234)
  (cond
    ((null a_1234) "")
    ((and (consp a_1234) (null (cdr a_1234))) (let* ((s_1235 (car a_1234))) s_1235))
    ((consp a_1234)
      (let* ((s_1236 (car a_1234)) (s_1237 (cdr a_1234)))
        (scalpello-stacks-view-core--concat
          s_1236
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--enumerate s_1237)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-view-core--none-left? (a_1238)
  (cond
    ((null a_1238) t)
    ((consp a_1238) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-stacks-view-core--items-of (a_1241)
  (cond
    ((null a_1241) nil)
    ((consp a_1241)
      (let* ((s_1244 (car a_1241)) (s_1245 (cdr a_1241)))
        (cons
          (scalpello-stacks-view-core--Entry.item s_1244)
          (scalpello-stacks-view-core--items-of s_1245))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--widths (a_1246)
  (cond
    ((null a_1246) nil)
    ((consp a_1246)
      (let* ((s_1249 (car a_1246)) (s_1250 (cdr a_1246)))
        (scalpello-stacks-view-core--widen
          (scalpello-stacks-view-core--widths s_1250)
          (scalpello-stacks-view-core--lengths (scalpello-stacks-view-core--Item.cells s_1249)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--lengths (a_1251)
  (cond
    ((null a_1251) nil)
    ((consp a_1251)
      (let* ((s_1252 (car a_1251)) (s_1253 (cdr a_1251)))
        (cons
          (scalpello-stacks-view-core--string-length
            (scalpello-stacks-view-core--Span.text s_1252))
          (scalpello-stacks-view-core--lengths s_1253))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-stacks-view-core--widen (a_1254 a_1255)
  (cond
    ((null a_1254) (let* ((s_1256 a_1255)) s_1256))
    ((and (consp a_1254) (null a_1255))
      (let* ((s_1257 (car a_1254)) (s_1258 (cdr a_1254))) (cons s_1257 s_1258)))
    ((and (consp a_1254) (consp a_1255))
      (let* ((s_1259 (car a_1254)) (s_1260 (cdr a_1254)) (s_1261 (car a_1255)) (s_1262 (cdr a_1255)))
        (cons
          (scalpello-stacks-view-core--larger s_1259 s_1261)
          (scalpello-stacks-view-core--widen s_1260 s_1262))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-stacks-view-core--fill (a_1263 a_1264)
  (cond
    ((null a_1264) nil)
    ((consp a_1264)
      (let* ((s_1266 a_1263) (s_1267 (car a_1264)) (s_1268 (cdr a_1264)))
        (cons
          (scalpello-stacks-view-core--filled
            (scalpello-stacks-view-core--none-left? s_1268)
            (scalpello-stacks-view-core--first-width s_1266)
            s_1267)
          (scalpello-stacks-view-core--fill
            (scalpello-stacks-view-core--other-widths s_1266)
            s_1268))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-stacks-view-core--header-if (a_1269 a_1270)
  (cond
    (a_1269 nil)
    ((not a_1269)
      (let* ((s_1274 a_1270)) (cons (list 'laid (list 'header-line) nil s_1274 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-entries (a_1275 a_1276 a_1277)
  (cond
    ((null a_1277) nil)
    ((consp a_1277)
      (let* ((s_1282 a_1275) (s_1283 a_1276) (s_1284 (car a_1277)) (s_1285 (cdr a_1277)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list
              (scalpello-stacks-view-core--Item.id
                (scalpello-stacks-view-core--Entry.item s_1284)))
            (scalpello-stacks-view-core--fill
              s_1282
              (scalpello-stacks-view-core--Item.cells
                (scalpello-stacks-view-core--Entry.item s_1284)))
            (scalpello-stacks-view-core--Item.actions
              (scalpello-stacks-view-core--Entry.item s_1284)))
          (scalpello-stacks-view-core--++
            (scalpello-stacks-view-core--details-if
              (scalpello-stacks-view-core--open?
                (scalpello-stacks-view-core--Item.id
                  (scalpello-stacks-view-core--Entry.item s_1284))
                s_1283)
              (scalpello-stacks-view-core--Entry.details s_1284))
            (scalpello-stacks-view-core--lay-entries s_1282 s_1283 s_1285)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-version (a_1286 a_1287)
  (let* ((s_1288 a_1286) (s_1289 a_1287))
    (scalpello-stacks-view-core--decide
      (scalpello-stacks-view-core--real-version? s_1289)
      (lambda (yes_1290) (list (list 'image s_1288 s_1289 yes_1290)))
      (lambda (_x_1291) nil))))

(defun scalpello-stacks-view-core--judge (a_1292 a_1293 a_1294 a_1295 a_1296)
  (let* ((s_1297 a_1292) (s_1298 a_1293) (s_1299 a_1294) (s_1300 a_1295) (s_1301 a_1296))
    (scalpello-stacks-view-core--verdict-on
      (scalpello-stacks-view-core--allowed? s_1298 s_1299 s_1301)
      (scalpello-stacks-view-core--rule s_1298 s_1299)
      (scalpello-stacks-view-core--beyond-capabilities s_1297 s_1299 s_1300 s_1301))))

(defun scalpello-stacks-view-core--guard (a_1302 a_1303 a_1304 a_1305)
  (let* ((s_1308 a_1302) (s_1309 a_1303) (s_1310 a_1304) (s_1311 a_1305))
    (list
      'bind
      s_1308
      (lambda (a_1312) (if (funcall s_1309 a_1312) (funcall s_1311 a_1312) (list 'fail s_1310))))))

(defun scalpello-stacks-view-core--then (a_1313 a_1314)
  (let* ((s_1317 a_1313) (s_1318 a_1314)) (list 'bind s_1317 (lambda (_x_1319) s_1318))))

(defun scalpello-stacks-view-core--and (a_1320 a_1321)
  (cond
    (a_1320 (let* ((s_1322 a_1321)) s_1322))
    ((not a_1320) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match5422/match5433 (_a_1324 _a_1325 a_1326)
  (cond
    ((null a_1326) (list 'converging))
    ((consp a_1326) (list 'resting))
    (t (error "bottega: health-one-shot/match5422/match5433 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5708 (_a_1332 _a_1333 a_1334)
  (cond
    ((and (consp a_1334) (eq (car a_1334) 'active))
      (let* ((s_1337 (nth 1 a_1334))) (scalpello-stacks-view-core--≤? 1 s_1337)))
    ((and (consp a_1334) (eq (car a_1334) 'paused)) nil)
    (t (error "bottega: declared-active?/match5708 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5721 (_a_1341 _a_1342 a_1343)
  (cond
    ((and (consp a_1343) (eq (car a_1343) 'active))
      (let* ((s_1346 (nth 1 a_1343))) (scalpello-stacks-view-core--≤? 1 s_1346)))
    ((and (consp a_1343) (eq (car a_1343) 'paused)) nil)
    (t (error "bottega: declared-active?/match5721 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match5734 (_a_1350 _a_1351 a_1352)
  (cond
    ((null a_1352) t)
    ((consp a_1352) nil)
    (t (error "bottega: declared-active?/match5734 has no case for these arguments"))))

(defun scalpello-stacks-view-core--production? (a_1358)
  (cond
    ((and (consp a_1358) (eq (car a_1358) 'production)) t)
    ((and (consp a_1358) (eq (car a_1358) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-these? (a_1359 a_1360 a_1361)
  (cond
    ((null a_1361) nil)
    ((consp a_1361)
      (let* ((s_1364 a_1359) (s_1365 a_1360) (s_1366 (car a_1361)) (s_1367 (cdr a_1361)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--same?
              s_1365
              (scalpello-stacks-view-core--Component.name s_1366))
            (funcall s_1364 s_1366))
          (scalpello-stacks-view-core--among-these? s_1364 s_1365 s_1367))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-view-core--≤? (a_1368 a_1369) (<= a_1368 a_1369))

(defun scalpello-stacks-view-core--observed-alive?/match5759 (_a_1370 _a_1371 a_1372)
  (cond ((and (consp a_1372) (eq (car a_1372) 'failed)) nil) (t t)))

(defun scalpello-stacks-view-core--Entry.item (a_1378)
  (cond
    ((and (consp a_1378) (eq (car a_1378) 'entry)) (let* ((s_1380 (nth 1 a_1378))) s_1380))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.cells (a_1382)
  (cond
    ((and (consp a_1382) (eq (car a_1382) 'item)) (let* ((s_1385 (nth 2 a_1382))) s_1385))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-stacks-view-core--string-length (s) (length s))

(defun scalpello-stacks-view-core--larger (a_1388 a_1389)
  (let* ((s_1390 a_1388) (s_1391 a_1389))
    (if (scalpello-stacks-view-core--≤? s_1390 s_1391) s_1391 s_1390)))

(defun scalpello-stacks-view-core--first-width (a_1392)
  (cond
    ((null a_1392) 0)
    ((consp a_1392) (let* ((s_1393 (car a_1392))) s_1393))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-stacks-view-core--filled (a_1395 a_1396 a_1397)
  (cond
    (a_1395 (let* ((s_1399 a_1397)) s_1399))
    ((not a_1395)
      (let* ((s_1400 a_1396) (s_1401 a_1397))
        (list
          'span
          (scalpello-stacks-view-core--Span.tone s_1401)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text s_1401)
            (scalpello-stacks-view-core--spaces
              (scalpello-stacks-view-core--+
                (scalpello-stacks-view-core--gap)
                (scalpello-stacks-view-core--∸
                  s_1400
                  (scalpello-stacks-view-core--string-length
                    (scalpello-stacks-view-core--Span.text s_1401)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-stacks-view-core--other-widths (a_1402)
  (cond
    ((null a_1402) nil)
    ((consp a_1402) (let* ((s_1404 (cdr a_1402))) s_1404))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.id (a_1405)
  (cond
    ((and (consp a_1405) (eq (car a_1405) 'item)) (let* ((s_1407 (nth 1 a_1405))) s_1407))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.actions (a_1410)
  (cond
    ((and (consp a_1410) (eq (car a_1410) 'item)) (let* ((s_1414 (nth 3 a_1410))) s_1414))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-stacks-view-core--open? (a_1415 a_1416)
  (cond
    ((null a_1416) nil)
    ((consp a_1416)
      (let* ((s_1418 a_1415) (s_1419 (car a_1416)))
        (scalpello-stacks-view-core--same? s_1419 s_1418)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Entry.details (a_1420)
  (cond
    ((and (consp a_1420) (eq (car a_1420) 'entry)) (let* ((s_1423 (nth 2 a_1420))) s_1423))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-stacks-view-core--details-if (a_1424 a_1425)
  (cond
    (a_1424
      (let* ((s_1427 a_1425))
        (scalpello-stacks-view-core--lay-details
          (scalpello-stacks-view-core--widths s_1427)
          s_1427)))
    ((not a_1424) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--real-version? (a_1430)
  (let* ((s_1431 a_1430))
    (scalpello-stacks-view-core--and
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1431 ""))
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1431 "latest")))))

(defun scalpello-stacks-view-core--decide (a_1432 a_1433 a_1434)
  (cond
    (a_1432 (let* ((s_1436 a_1433)) (funcall s_1436 (list 'tt))))
    ((not a_1432) (let* ((s_1440 a_1434)) (funcall s_1440 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-view-core--allowed? (a_1441 a_1442 a_1443)
  (cond
    ((and (consp a_1442) (eq (car a_1442) 'service))
      (let* ((s_1444 a_1441) (s_1445 a_1443))
        (scalpello-stacks-view-core--presence-allowed?
          (scalpello-stacks-view-core--minimum s_1444 (list 'service))
          (scalpello-stacks-view-core--Steady.presence s_1445))))
    ((and (consp a_1442) (eq (car a_1442) 'worker))
      (let* ((s_1446 a_1441) (s_1447 a_1443))
        (scalpello-stacks-view-core--presence-allowed?
          (scalpello-stacks-view-core--minimum s_1446 (list 'worker))
          (scalpello-stacks-view-core--Steady.presence s_1447))))
    ((and (consp a_1442) (eq (car a_1442) 'job)) t)
    (t (error "bottega: allowed? has no case for these arguments"))))

(defun scalpello-stacks-view-core--rule (a_1450 a_1451)
  (let* ((s_1452 a_1450) (s_1453 a_1451))
    (scalpello-stacks-view-core--concat
      "at least "
      (scalpello-stacks-view-core--concat
        (scalpello-stacks-view-core--show (scalpello-stacks-view-core--minimum s_1452 s_1453))
        " replicas are needed here; to go below, declare a pause, with its reason"))))

(defun scalpello-stacks-view-core--beyond-capabilities (a_1454 a_1455 a_1456 a_1457)
  (let* ((s_1458 a_1454) (s_1459 a_1455) (s_1460 a_1456) (s_1461 a_1457))
    (scalpello-stacks-view-core--filter
      (lambda (x_1462)
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--among-aspects?
            x_1462
            (scalpello-stacks-view-core--writable s_1458 s_1459))))
      (scalpello-stacks-view-core--touched s_1459 s_1460 s_1461))))

(defun scalpello-stacks-view-core--verdict-on (a_1463 a_1464 a_1465)
  (cond
    ((not a_1463) (let* ((s_1466 a_1464)) (list 'forbidden s_1466)))
    ((and a_1463 (null a_1465)) (list 'permitted))
    ((and a_1463 (consp a_1465))
      (let* ((s_1470 (car a_1465)) (s_1471 (cdr a_1465)))
        (list
          'inexpressible
          (scalpello-stacks-view-core--concat
            "this repository cannot declare: "
            (scalpello-stacks-view-core--aspect-names (cons s_1470 s_1471))))))
    (t (error "bottega: verdict-on has no case for these arguments"))))

(defun scalpello-stacks-view-core--Span.tone (a_1472)
  (cond
    ((and (consp a_1472) (eq (car a_1472) 'span)) (let* ((s_1473 (nth 1 a_1472))) s_1473))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-stacks-view-core--gap () 2)

(defun scalpello-stacks-view-core--∸ (a_1475 a_1476) (max 0 (- a_1475 a_1476)))

(defun scalpello-stacks-view-core--spaces (a_1477)
  (cond
    ((eql a_1477 0) "")
    ((> a_1477 0)
      (let* ((s_1478 (1- a_1477)))
        (scalpello-stacks-view-core--concat " " (scalpello-stacks-view-core--spaces s_1478))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-details (a_1479 a_1480)
  (cond
    ((null a_1480) nil)
    ((consp a_1480)
      (let* ((s_1484 a_1479) (s_1485 (car a_1480)) (s_1486 (cdr a_1480)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-stacks-view-core--Item.id s_1485))
            (cons
              (scalpello-stacks-view-core--indent)
              (scalpello-stacks-view-core--fill
                s_1484
                (scalpello-stacks-view-core--Item.cells s_1485)))
            (scalpello-stacks-view-core--Item.actions s_1485))
          (scalpello-stacks-view-core--lay-details s_1484 s_1486))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-stacks-view-core--minimum (a_1487 a_1488)
  (cond
    ((and (consp a_1487) (eq (car a_1487) 'production) (consp a_1488) (eq (car a_1488) 'service))
      2)
    ((and (consp a_1487) (eq (car a_1487) 'production) (consp a_1488) (eq (car a_1488) 'worker))
      1)
    (t 0)))

(defun scalpello-stacks-view-core--presence-allowed? (a_1491 a_1492)
  (cond
    ((and (consp a_1492) (eq (car a_1492) 'active))
      (let* ((s_1493 a_1491) (s_1494 (nth 1 a_1492)))
        (scalpello-stacks-view-core--≤? s_1493 s_1494)))
    ((and (consp a_1492) (eq (car a_1492) 'paused))
      (let* ((s_1496 (nth 1 a_1492)))
        (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1496 ""))))
    (t (error "bottega: presence-allowed? has no case for these arguments"))))

(defun scalpello-stacks-view-core--writable (a_1497 a_1498)
  (cond
    ((and (consp a_1498) (eq (car a_1498) 'service))
      (let* ((s_1499 a_1497)) (scalpello-stacks-view-core--Capabilities.of-service s_1499)))
    ((and (consp a_1498) (eq (car a_1498) 'worker))
      (let* ((s_1500 a_1497)) (scalpello-stacks-view-core--Capabilities.of-worker s_1500)))
    ((and (consp a_1498) (eq (car a_1498) 'job))
      (let* ((s_1501 a_1497)) (scalpello-stacks-view-core--Capabilities.of-job s_1501)))
    (t (error "bottega: writable has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-aspects? (a_1502 a_1503)
  (cond
    ((null a_1503) nil)
    ((consp a_1503)
      (let* ((s_1505 a_1502) (s_1506 (car a_1503)) (s_1507 (cdr a_1503)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same-aspect? s_1505 s_1506)
          (scalpello-stacks-view-core--among-aspects? s_1505 s_1507))))
    (t (error "bottega: among-aspects? has no case for these arguments"))))

(defun scalpello-stacks-view-core--filter (a_1508 a_1509)
  (cond
    ((null a_1509) nil)
    ((consp a_1509)
      (let* ((s_1513 a_1508) (s_1514 (car a_1509)) (s_1515 (cdr a_1509)))
        (if (funcall s_1513 s_1514)
          (cons s_1514 (scalpello-stacks-view-core--filter s_1513 s_1515))
          (scalpello-stacks-view-core--filter s_1513 s_1515))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-stacks-view-core--aspect-names (a_1516)
  (cond
    ((null a_1516) "")
    ((and (consp a_1516) (null (cdr a_1516)))
      (let* ((s_1517 (car a_1516))) (scalpello-stacks-view-core--aspect-name s_1517)))
    ((consp a_1516)
      (let* ((s_1518 (car a_1516)) (s_1519 (cdr a_1516)))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--aspect-name s_1518)
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--aspect-names s_1519)))))
    (t (error "bottega: aspect-names has no case for these arguments"))))

(defun scalpello-stacks-view-core--indent () (list 'span (list 'neutral) "    "))

(defun scalpello-stacks-view-core--Capabilities.of-service (a_1520)
  (cond
    ((and (consp a_1520) (eq (car a_1520) 'capabilities))
      (let* ((s_1521 (nth 1 a_1520))) s_1521))
    (t (error "bottega: Capabilities.of-service has no case for these arguments"))))

(defun scalpello-stacks-view-core--Capabilities.of-worker (a_1524)
  (cond
    ((and (consp a_1524) (eq (car a_1524) 'capabilities))
      (let* ((s_1526 (nth 2 a_1524))) s_1526))
    (t (error "bottega: Capabilities.of-worker has no case for these arguments"))))

(defun scalpello-stacks-view-core--Capabilities.of-job (a_1528)
  (cond
    ((and (consp a_1528) (eq (car a_1528) 'capabilities))
      (let* ((s_1531 (nth 3 a_1528))) s_1531))
    (t (error "bottega: Capabilities.of-job has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-aspect? (a_1532 a_1533)
  (cond
    ((and (consp a_1532) (eq (car a_1532) 'the-image) (consp a_1533) (eq (car a_1533) 'the-image))
      t)
    ((and (consp a_1532) (eq (car a_1532) 'the-replicas) (consp a_1533) (eq (car a_1533) 'the-replicas))
      t)
    ((and (consp a_1532) (eq (car a_1532) 'the-pause) (consp a_1533) (eq (car a_1533) 'the-pause))
      t)
    (t nil)))

(defun scalpello-stacks-view-core--aspect-name (a_1536)
  (cond
    ((and (consp a_1536) (eq (car a_1536) 'the-image)) "the image")
    ((and (consp a_1536) (eq (car a_1536) 'the-replicas)) "the replicas")
    ((and (consp a_1536) (eq (car a_1536) 'the-pause)) "the pause")
    (t (error "bottega: aspect-name has no case for these arguments"))))

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
