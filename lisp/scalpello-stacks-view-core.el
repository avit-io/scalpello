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
;;   not-asked-twice : (≡ (Step.requests (update (model #:stacks waiting #:asking asked #:watching false #:opened nothing) declared-changed)) nil)
;;   once-more-after : (≡ (Step.requests (update (model #:stacks waiting #:asking asked-again #:watching false #:opened nothing) (arrived nil))) (:: read-again nil))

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
      (if (scalpello-stacks-view-core--same? s_83 "declared")
        (list 'declared-changed)
        (if (scalpello-stacks-view-core--same? s_83 "changes")
          (scalpello-stacks-view-core-from-change s_84)
          (scalpello-stacks-view-core--from-world/match6947 s_83 s_84 s_84))))))

(defun scalpello-stacks-view-core-read-again () (list 'call "stacks" "stacks/read" nil))

(defun scalpello-stacks-view-core-renewed (a_85 a_86 a_87)
  (let* ((s_88 a_85) (s_89 a_86) (s_90 a_87))
    (scalpello-stacks-view-core--renewed/match6990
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

(defun scalpello-stacks-view-core-ask-to-read (a_132)
  (let* ((s_133 a_132))
    (scalpello-stacks-view-core--ask-to-read/match7133
      s_133
      (scalpello-stacks-view-core-Model.asking s_133))))

(defun scalpello-stacks-view-core-answered (a_134 a_135 a_136 a_137 a_138)
  (cond
    ((and (consp a_134) (eq (car a_134) 'asked-again))
      (let* ((s_139 a_135) (s_140 a_136) (s_141 a_137) (s_142 a_138))
        (list
          'step
          (list 'model s_139 (list 'asked) s_140 s_141)
          (scalpello-stacks-view-core--++
            s_142
            (cons (scalpello-stacks-view-core-read-again) nil)))))
    (t
      (let* ((s_144 a_135) (s_145 a_136) (s_146 a_137) (s_147 a_138))
        (list 'step (list 'model s_144 (list 'at-rest) s_145 s_146) s_147)))))

(defun scalpello-stacks-view-core-update (a_148 a_149)
  (cond
    ((and (consp a_149) (eq (car a_149) 'arrived))
      (let* ((s_150 a_148) (s_151 (nth 1 a_149)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_150)
          (scalpello-stacks-view-core--now
            s_151
            (scalpello-stacks-view-core-Model.stacks s_150))
          t
          (scalpello-stacks-view-core-Model.opened s_150)
          nil)))
    ((and (consp a_149) (eq (car a_149) 'failed-to-read))
      (let* ((s_152 a_148) (s_153 (nth 1 a_149)))
        (scalpello-stacks-view-core-answered
          (scalpello-stacks-view-core-Model.asking s_152)
          (scalpello-stacks-view-core--lost
            s_153
            (scalpello-stacks-view-core-Model.stacks s_152))
          (scalpello-stacks-view-core-Model.watching s_152)
          (scalpello-stacks-view-core-Model.opened s_152)
          (cons
            (list 'say (scalpello-stacks-view-core--concat "the stacks cannot be read: " s_153))
            nil))))
    ((and (consp a_149) (eq (car a_149) 'changed))
      (let* ((s_154 a_148) (s_155 (nth 1 a_149)) (s_156 (nth 2 a_149)) (s_157 (nth 3 a_149)) (s_158 (nth 4 a_149)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--amend
              (lambda (a_159)
                (scalpello-stacks-view-core-renew-all s_155 s_156 s_157 s_158 a_159))
              (scalpello-stacks-view-core-Model.stacks s_154))
            (scalpello-stacks-view-core-Model.asking s_154)
            (scalpello-stacks-view-core-Model.watching s_154)
            (scalpello-stacks-view-core-Model.opened s_154))
          nil)))
    ((and (consp a_149) (eq (car a_149) 'watch-ended))
      (let* ((s_160 a_148) (s_161 (nth 1 a_149)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core--lost
              s_161
              (scalpello-stacks-view-core-Model.stacks s_160))
            (scalpello-stacks-view-core-Model.asking s_160)
            nil
            (scalpello-stacks-view-core-Model.opened s_160))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "no longer listening: " s_161))
            nil))))
    ((and (consp a_149) (eq (car a_149) 'open))
      (let* ((s_162 a_148) (s_163 (nth 1 a_149)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_162)
            (scalpello-stacks-view-core-Model.asking s_162)
            (scalpello-stacks-view-core-Model.watching s_162)
            (scalpello-stacks-view-core--toggle
              s_163
              (scalpello-stacks-view-core-Model.opened s_162)))
          nil)))
    ((and (consp a_149) (eq (car a_149) 'declared-changed))
      (let* ((s_164 a_148)) (scalpello-stacks-view-core-ask-to-read s_164)))
    ((and (consp a_149) (eq (car a_149) 'reload))
      (let* ((s_165 a_148)) (scalpello-stacks-view-core-ask-to-read s_165)))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-stacks-view-core-kind-word (a_166)
  (cond
    ((and (consp a_166) (eq (car a_166) 'service)) "service")
    ((and (consp a_166) (eq (car a_166) 'worker)) "worker")
    ((and (consp a_166) (eq (car a_166) 'job)) "job")
    (t (error "bottega: kind-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-environment-word (a_167)
  (cond
    ((and (consp a_167) (eq (car a_167) 'production)) "production")
    ((and (consp a_167) (eq (car a_167) 'staging)) "staging")
    (t (error "bottega: environment-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-presence-words (a_168)
  (cond
    ((and (consp a_168) (eq (car a_168) 'active))
      (let* ((s_169 (nth 1 a_168)))
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show s_169)
          " replicas")))
    ((and (consp a_168) (eq (car a_168) 'paused))
      (let* ((s_170 (nth 1 a_168))) (scalpello-stacks-view-core--concat "paused: " s_170)))
    (t (error "bottega: presence-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-steady-words (a_171)
  (let* ((s_172 a_171))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_172))
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-presence-words
          (scalpello-stacks-view-core--Steady.presence s_172))))))

(defun scalpello-stacks-view-core-pause-words (a_173)
  (cond
    ((null a_173) "")
    ((consp a_173)
      (let* ((s_174 (car a_173))) (scalpello-stacks-view-core--concat ", paused: " s_174)))
    (t (error "bottega: pause-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-one-shot-words (a_175)
  (let* ((s_176 a_175))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_176))
      (scalpello-stacks-view-core-pause-words (scalpello-stacks-view-core--OneShot.pause s_176)))))

(defun scalpello-stacks-view-core-declared-words (a_177 a_178)
  (cond
    ((and (consp a_177) (eq (car a_177) 'service))
      (let* ((s_179 a_178)) (scalpello-stacks-view-core-steady-words s_179)))
    ((and (consp a_177) (eq (car a_177) 'worker))
      (let* ((s_180 a_178)) (scalpello-stacks-view-core-steady-words s_180)))
    ((and (consp a_177) (eq (car a_177) 'job))
      (let* ((s_181 a_178)) (scalpello-stacks-view-core-one-shot-words s_181)))
    (t (error "bottega: declared-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-live-words (a_182)
  (let* ((s_183 a_182))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Live.image s_183)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show (scalpello-stacks-view-core--Live.ready s_183))
          " ready")))))

(defun scalpello-stacks-view-core-outcome-word (a_184)
  (cond
    ((and (consp a_184) (eq (car a_184) 'never-ran)) "never ran")
    ((and (consp a_184) (eq (car a_184) 'in-progress)) "in progress")
    ((and (consp a_184) (eq (car a_184) 'succeeded)) "succeeded")
    ((and (consp a_184) (eq (car a_184) 'failed)) "failed")
    (t (error "bottega: outcome-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-last-run-words (a_185)
  (let* ((s_186 a_185))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--LastRun.image s_186)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-outcome-word
          (scalpello-stacks-view-core--LastRun.outcome s_186))))))

(defun scalpello-stacks-view-core-observed-words (a_187 a_188)
  (cond
    ((and (consp a_187) (eq (car a_187) 'service))
      (let* ((s_189 a_188)) (scalpello-stacks-view-core-live-words s_189)))
    ((and (consp a_187) (eq (car a_187) 'worker))
      (let* ((s_190 a_188)) (scalpello-stacks-view-core-live-words s_190)))
    ((and (consp a_187) (eq (car a_187) 'job))
      (let* ((s_191 a_188)) (scalpello-stacks-view-core-last-run-words s_191)))
    (t (error "bottega: observed-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-tone (a_192)
  (cond
    ((and (consp a_192) (eq (car a_192) 'aligned)) (list 'good))
    ((and (consp a_192) (eq (car a_192) 'resting)) (list 'muted))
    ((and (consp a_192) (eq (car a_192) 'unsynced)) (list 'caution))
    ((and (consp a_192) (eq (car a_192) 'converging)) (list 'caution))
    ((and (consp a_192) (eq (car a_192) 'broken)) (list 'bad))
    (t (error "bottega: health-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-cell (a_193)
  (let* ((s_194 a_193))
    (scalpello-stacks-view-core--toned
      (scalpello-stacks-view-core-health-tone (scalpello-stacks-view-core--health s_194))
      (scalpello-stacks-view-core--health-in-words s_194))))

(defun scalpello-stacks-view-core-member? (a_195 a_196)
  (cond
    ((null a_196) nil)
    ((consp a_196)
      (let* ((s_198 a_195) (s_199 (car a_196)) (s_200 (cdr a_196)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same? s_198 s_199)
          (scalpello-stacks-view-core-member? s_198 s_200))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-stacks-view-core-add-new (a_201 a_202)
  (let* ((s_203 a_201) (s_204 a_202))
    (if (scalpello-stacks-view-core-member? s_203 s_204)
      s_204
      (scalpello-stacks-view-core--++ s_204 (cons s_203 nil)))))

(defun scalpello-stacks-view-core-names-in (a_205 a_206)
  (cond
    ((null a_205) (let* ((s_207 a_206)) s_207))
    ((consp a_205)
      (let* ((s_208 (car a_205)) (s_209 (cdr a_205)) (s_210 a_206))
        (scalpello-stacks-view-core-names-in
          s_209
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Component.name s_208)
            s_210))))
    (t (error "bottega: names-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-names-across (a_211 a_212)
  (cond
    ((null a_211) (let* ((s_213 a_212)) s_213))
    ((consp a_211)
      (let* ((s_214 (car a_211)) (s_215 (cdr a_211)) (s_216 a_212))
        (scalpello-stacks-view-core-names-across
          s_215
          (scalpello-stacks-view-core-names-in
            (scalpello-stacks-view-core--Placement.components s_214)
            s_216))))
    (t (error "bottega: names-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-find-component (a_217 a_218)
  (cond
    ((null a_218) nil)
    ((consp a_218)
      (let* ((s_220 a_217) (s_221 (car a_218)) (s_222 (cdr a_218)))
        (if (scalpello-stacks-view-core--same? s_220 (scalpello-stacks-view-core--Component.name s_221))
          (list s_221)
          (scalpello-stacks-view-core-find-component s_220 s_222))))
    (t (error "bottega: find-component has no case for these arguments"))))

(defun scalpello-stacks-view-core-cell-of (a_223)
  (cond
    ((null a_223) (scalpello-stacks-view-core--toned (list 'muted) "-"))
    ((consp a_223) (let* ((s_224 (car a_223))) (scalpello-stacks-view-core-health-cell s_224)))
    (t (error "bottega: cell-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-cells-across (a_225 a_226)
  (cond
    ((null a_226) nil)
    ((consp a_226)
      (let* ((s_228 a_225) (s_229 (car a_226)) (s_230 (cdr a_226)))
        (cons
          (scalpello-stacks-view-core-cell-of
            (scalpello-stacks-view-core-find-component
              s_228
              (scalpello-stacks-view-core--Placement.components s_229)))
          (scalpello-stacks-view-core-cells-across s_228 s_230))))
    (t (error "bottega: cells-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-cluster-names (a_231)
  (cond
    ((null a_231) nil)
    ((consp a_231)
      (let* ((s_232 (car a_231)) (s_233 (cdr a_231)))
        (cons
          (scalpello-stacks-view-core--toned
            (list 'muted)
            (scalpello-stacks-view-core--Placement.cluster s_232))
          (scalpello-stacks-view-core-cluster-names s_233))))
    (t (error "bottega: cluster-names has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-item (a_234 a_235 a_236)
  (cond
    ((null a_236) nil)
    ((consp a_236)
      (let* ((s_239 a_234) (s_240 a_235) (s_241 (car a_236)))
        (cons
          (list
            'item
            (scalpello-stacks-view-core--concat
              s_239
              (scalpello-stacks-view-core--concat
                "@"
                (scalpello-stacks-view-core--Placement.cluster s_240)))
            (cons
              (scalpello-stacks-view-core--plain
                (scalpello-stacks-view-core--Placement.cluster s_240))
              (cons
                (scalpello-stacks-view-core--toned
                  (list 'muted)
                  (scalpello-stacks-view-core-environment-word
                    (scalpello-stacks-view-core--Placement.environment s_240)))
                (cons
                  (scalpello-stacks-view-core--plain
                    (scalpello-stacks-view-core--concat
                      "declared "
                      (scalpello-stacks-view-core-declared-words
                        (scalpello-stacks-view-core--Component.kind s_241)
                        (scalpello-stacks-view-core--Component.declared s_241))))
                  (cons
                    (scalpello-stacks-view-core--plain
                      (scalpello-stacks-view-core--concat
                        "observed "
                        (scalpello-stacks-view-core-observed-words
                          (scalpello-stacks-view-core--Component.kind s_241)
                          (scalpello-stacks-view-core--Component.observed s_241))))
                    (cons (scalpello-stacks-view-core-health-cell s_241) nil)))))
            nil)
          nil)))
    (t (error "bottega: state-item has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-items (a_242 a_243 a_244)
  (cond
    ((null a_244) nil)
    ((consp a_244)
      (let* ((s_247 a_242) (s_248 a_243) (s_249 (car a_244)) (s_250 (cdr a_244)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-state-item
            s_247
            s_249
            (scalpello-stacks-view-core-find-component
              s_248
              (scalpello-stacks-view-core--Placement.components s_249)))
          (scalpello-stacks-view-core-state-items s_247 s_248 s_250))))
    (t (error "bottega: state-items has no case for these arguments"))))

(defun scalpello-stacks-view-core-component-entry (a_251 a_252 a_253)
  (let* ((s_254 a_251) (s_255 a_252) (s_256 a_253))
    (list
      'entry
      (list
        'item
        (scalpello-stacks-view-core--concat
          s_254
          (scalpello-stacks-view-core--concat "/" s_256))
        (cons
          (scalpello-stacks-view-core--plain s_256)
          (scalpello-stacks-view-core-cells-across s_256 s_255))
        (cons
          (list
            'action
            "RET"
            "states"
            (list
              'open
              (scalpello-stacks-view-core--concat
                s_254
                (scalpello-stacks-view-core--concat "/" s_256))))
          nil))
      (scalpello-stacks-view-core-state-items
        (scalpello-stacks-view-core--concat
          s_254
          (scalpello-stacks-view-core--concat "/" s_256))
        s_256
        s_255))))

(defun scalpello-stacks-view-core-warning-notes (a_257)
  (cond
    ((null a_257) nil)
    ((consp a_257)
      (let* ((s_258 (car a_257)) (s_259 (cdr a_257)))
        (cons
          (list
            'note
            (scalpello-stacks-view-core--toned
              (list 'bad)
              (scalpello-stacks-view-core--concat "  " s_258)))
          (scalpello-stacks-view-core-warning-notes s_259))))
    (t (error "bottega: warning-notes has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-tone (a_260)
  (cond
    ((null a_260) (list 'neutral))
    ((consp a_260) (list 'bad))
    (t (error "bottega: stack-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-blocks (a_263 a_264)
  (let* ((s_265 a_263) (s_266 a_264))
    (cons
      (list 'note (scalpello-stacks-view-core--plain ""))
      (cons
        (list
          'heading
          (scalpello-stacks-view-core--toned
            (scalpello-stacks-view-core-stack-tone (scalpello-stacks-view-core--warnings s_266))
            (scalpello-stacks-view-core--Stack.name s_266)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-warning-notes
            (scalpello-stacks-view-core--warnings s_266))
          (cons
            (list
              'table
              (cons
                (scalpello-stacks-view-core--plain "")
                (scalpello-stacks-view-core-cluster-names
                  (scalpello-stacks-view-core--Stack.placements s_266)))
              (scalpello-stacks-view-core--map
                (let ((p_267 (scalpello-stacks-view-core--Stack.name s_266)) (p_268 (scalpello-stacks-view-core--Stack.placements s_266)))
                  (lambda (a_269)
                    (scalpello-stacks-view-core-component-entry p_267 p_268 a_269)))
                (scalpello-stacks-view-core-names-across
                  (scalpello-stacks-view-core--Stack.placements s_266)
                  nil))
              s_265)
            nil))))))

(defun scalpello-stacks-view-core-all-blocks (a_270 a_271)
  (cond
    ((null a_271) nil)
    ((consp a_271)
      (let* ((s_273 a_270) (s_274 (car a_271)) (s_275 (cdr a_271)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-stack-blocks s_273 s_274)
          (scalpello-stacks-view-core-all-blocks s_273 s_275))))
    (t (error "bottega: all-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-warnings (a_276)
  (cond
    ((null a_276) nil)
    ((consp a_276)
      (let* ((s_277 (car a_276)) (s_278 (cdr a_276)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warnings s_277)
          (scalpello-stacks-view-core-all-warnings s_278))))
    (t (error "bottega: all-warnings has no case for these arguments"))))

(defun scalpello-stacks-view-core-counted (a_279 a_280)
  (let* ((s_281 a_279) (s_282 a_280))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--show s_281)
      (scalpello-stacks-view-core--concat
        " "
        (if (scalpello-stacks-view-core--nat=? s_281 1)
          s_282
          (scalpello-stacks-view-core--concat s_282 "s"))))))

(defun scalpello-stacks-view-core-headline-of (a_283 a_284)
  (cond
    ((null a_284)
      (let* ((s_285 a_283))
        (scalpello-stacks-view-core--toned
          (list 'good)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted s_285 "stack")
            ": every pledge holds"))))
    ((consp a_284)
      (let* ((s_286 a_283) (s_287 (car a_284)) (s_288 (cdr a_284)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted
              (scalpello-stacks-view-core--length (cons s_287 s_288))
              "warning")
            (scalpello-stacks-view-core--concat
              ", on "
              (scalpello-stacks-view-core-counted s_286 "stack"))))))
    (t (error "bottega: headline-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-headline (a_289)
  (let* ((s_290 a_289))
    (scalpello-stacks-view-core--headline/match7889
      s_290
      (scalpello-stacks-view-core-Model.stacks s_290))))

(defun scalpello-stacks-view-core-stacks-or-none (a_291)
  (cond
    ((null a_291) nil)
    ((consp a_291) (let* ((s_292 (car a_291))) s_292))
    (t (error "bottega: stacks-or-none has no case for these arguments"))))

(defun scalpello-stacks-view-core-view (a_293)
  (let* ((s_294 a_293))
    (list
      'layout
      (cons
        (list 'heading (scalpello-stacks-view-core-headline s_294))
        (scalpello-stacks-view-core-all-blocks
          (scalpello-stacks-view-core-Model.opened s_294)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_294)))))
      nil)))

(defun scalpello-stacks-view-core-render (a_295)
  (let* ((s_296 a_295))
    (scalpello-stacks-view-core--lay-out (scalpello-stacks-view-core-view s_296))))

(defun scalpello-stacks-view-core-clusters-in (a_297 a_298)
  (cond
    ((null a_297) (let* ((s_299 a_298)) s_299))
    ((consp a_297)
      (let* ((s_300 (car a_297)) (s_301 (cdr a_297)) (s_302 a_298))
        (scalpello-stacks-view-core-clusters-in
          s_301
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Placement.cluster s_300)
            s_302))))
    (t (error "bottega: clusters-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-clusters-of (a_303 a_304)
  (cond
    ((null a_303) (let* ((s_305 a_304)) s_305))
    ((consp a_303)
      (let* ((s_306 (car a_303)) (s_307 (cdr a_303)) (s_308 a_304))
        (scalpello-stacks-view-core-clusters-of
          s_307
          (scalpello-stacks-view-core-clusters-in
            (scalpello-stacks-view-core--Stack.placements s_306)
            s_308))))
    (t (error "bottega: clusters-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-watch-of (a_309)
  (let* ((s_310 a_309)) (list 'listen "changes" "stacks/watch" (cons s_310 nil))))

(defun scalpello-stacks-view-core-watches (a_311 a_312)
  (cond
    (a_311
      (let* ((s_313 a_312))
        (scalpello-stacks-view-core--map
          (lambda (a_314) (scalpello-stacks-view-core-watch-of a_314))
          (scalpello-stacks-view-core-clusters-of s_313 nil))))
    ((not a_311) nil)
    (t (error "bottega: watches has no case for these arguments"))))

(defun scalpello-stacks-view-core-listening (a_316)
  (let* ((s_317 a_316))
    (cons
      (scalpello-stacks-view-core--on-revert "reload")
      (cons
        (list 'listen "declared" "stacks/declared" nil)
        (scalpello-stacks-view-core-watches
          (scalpello-stacks-view-core-Model.watching s_317)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core--known (scalpello-stacks-view-core-Model.stacks s_317))))))))

(defun scalpello-stacks-view-core-fleet ()
  (list
    'app
    (list
      'step
      (list 'model (list 'waiting) (list 'asked) nil nil)
      (cons (scalpello-stacks-view-core-read-again) nil))
    (lambda (a_318) (lambda (a_319) (scalpello-stacks-view-core-update a_318 a_319)))
    (lambda (a_320) (scalpello-stacks-view-core-render a_320))
    (lambda (a_321) (lambda (a_322) (scalpello-stacks-view-core-from-world a_321 a_322)))
    (lambda (a_323) (scalpello-stacks-view-core-listening a_323))))

(defun scalpello-stacks-view-core-items-datum (a_324)
  (cond
    ((null a_324) (list 'none))
    ((consp a_324)
      (let* ((s_325 (car a_324)) (s_326 (cdr a_324)))
        (list 'cell s_325 (scalpello-stacks-view-core-items-datum s_326))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-texts-datum (a_327)
  (cond
    ((null a_327) (list 'none))
    ((consp a_327)
      (let* ((s_328 (car a_327)) (s_329 (cdr a_327)))
        (list 'cell (list 'text s_328) (scalpello-stacks-view-core-texts-datum s_329))))
    (t (error "bottega: texts-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-running (a_330 a_331 a_332 a_333 a_334)
  (let* ((s_335 a_330) (s_336 a_331) (s_337 a_332) (s_338 a_333) (s_339 a_334))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_335)
        (cons
          (list 'text s_336)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_337) (cons (list 'number s_338) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_337) (cons (list 'number s_338) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number s_339) (cons (list 'text s_337) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-pausing (a_340 a_341 a_342 a_343)
  (let* ((s_344 a_340) (s_345 a_341) (s_346 a_342) (s_347 a_343))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_344)
        (cons
          (list 'text s_345)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_346) (cons (list 'text s_347) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_346) (cons (list 'text s_347) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number 0) (cons (list 'text s_346) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-on (a_348 a_349)
  (let* ((s_350 a_348) (s_351 a_349))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_350)
        (cons
          (list 'text "production")
          (cons (scalpello-stacks-view-core-items-datum s_351) nil))))))

(defun scalpello-stacks-view-core-shop-on (a_352 a_353)
  (let* ((s_354 a_352) (s_355 a_353))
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
              (cons (scalpello-stacks-view-core-items-datum (cons s_354 (cons s_355 nil))) nil))))
        nil))))

(defun scalpello-stacks-view-core-answering (a_356 a_357)
  (cond
    ((and (consp a_357) (eq (car a_357) 'call)) (let* ((s_358 a_356)) (list s_358)))
    (t nil)))

(defun scalpello-stacks-view-core-a-good-day (a_364)
  (let* ((s_365 a_364))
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
      s_365)))

(defun scalpello-stacks-view-core-maintenance (a_366)
  (let* ((s_367 a_366))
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
      s_367)))

(defun scalpello-stacks-view-core-a-latest (a_368)
  (let* ((s_369 a_368))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons (scalpello-stacks-view-core-running "api" "service" "api:latest" 3 3) nil))
        (scalpello-stacks-view-core-on "us" nil))
      s_369)))

(defun scalpello-stacks-view-core-Asking.name (a_370)
  (cond
    ((and (consp a_370) (eq (car a_370) 'at-rest)) "at-rest")
    ((and (consp a_370) (eq (car a_370) 'asked)) "asked")
    ((and (consp a_370) (eq (car a_370) 'asked-again)) "asked-again")
    (t (error "bottega: Asking.name has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.asking (a_371)
  (cond
    ((and (consp a_371) (eq (car a_371) 'model)) (let* ((s_373 (nth 2 a_371))) s_373))
    (t (error "bottega: Model.asking has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.opened (a_376)
  (cond
    ((and (consp a_376) (eq (car a_376) 'model)) (let* ((s_380 (nth 4 a_376))) s_380))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.stacks (a_381)
  (cond
    ((and (consp a_381) (eq (car a_381) 'model)) (let* ((s_382 (nth 1 a_381))) s_382))
    (t (error "bottega: Model.stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.watching (a_386)
  (cond
    ((and (consp a_386) (eq (car a_386) 'model)) (let* ((s_389 (nth 3 a_386))) s_389))
    (t (error "bottega: Model.watching has no case for these arguments"))))

(defun scalpello-stacks-view-core--read-component (a_391 a_392 a_393 a_394 a_395)
  (let* ((s_396 a_391) (s_397 a_392) (s_398 a_393) (s_399 a_394) (s_400 a_395))
    (scalpello-stacks-view-core--of-kind
      s_396
      (scalpello-stacks-view-core--kind-from s_397)
      s_398
      s_399
      s_400)))

(defun scalpello-stacks-view-core--on-cluster (a_401 a_402 a_403)
  (let* ((s_404 a_401) (s_405 a_402) (s_406 a_403))
    (list 'placement s_404 (scalpello-stacks-view-core--environment-from s_405) s_406)))

(defun scalpello-stacks-view-core--concat (a b) (concat a b))

(defun scalpello-stacks-view-core--pledge-of (a_409 a_410)
  (let* ((s_411 a_409) (s_412 a_410)) (list 'pledge s_411 s_412)))

(defun scalpello-stacks-view-core--text-from (a_413)
  (cond
    ((and (consp a_413) (eq (car a_413) 'text)) (let* ((s_414 (nth 1 a_413))) (list s_414)))
    (t nil)))

(defun scalpello-stacks-view-core--all-of (a_416 a_417)
  (cond
    ((and (consp a_417) (eq (car a_417) 'none)) (list nil))
    ((and (consp a_417) (eq (car a_417) 'cell))
      (let* ((s_421 a_416) (s_422 (nth 1 a_417)) (s_423 (nth 2 a_417)))
        (scalpello-stacks-view-core--together
          (funcall s_421 s_422)
          (scalpello-stacks-view-core--all-of s_421 s_423))))
    (t nil)))

(defun scalpello-stacks-view-core--stack-of (a_427 a_428 a_429)
  (let* ((s_430 a_427) (s_431 a_428) (s_432 a_429)) (list 'stack s_430 s_431 s_432)))

(defun scalpello-stacks-view-core--same? (a_433 a_434)
  (let* ((s_435 a_433) (s_436 a_434))
    (scalpello-stacks-view-core--not (scalpello-stacks-view-core--distinct? s_435 s_436))))

(defun scalpello-stacks-view-core--from-world/match6947 (_a_437 a_438 a_439)
  (cond
    ((and (consp a_439) (eq (car a_439) 'text))
      (let* ((s_442 (nth 1 a_439))) (list 'failed-to-read s_442)))
    (t
      (let* ((s_444 a_438))
        (scalpello-stacks-view-core-from-stacks
          (scalpello-stacks-view-core-all-read
            (lambda (a_446) (scalpello-stacks-view-core-stack-from a_446))
            s_444))))))

(defun scalpello-stacks-view-core--Component.name (a_447)
  (cond
    ((and (consp a_447) (eq (car a_447) 'component)) (let* ((s_448 (nth 1 a_447))) s_448))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.kind (a_453)
  (cond
    ((and (consp a_453) (eq (car a_453) 'component)) (let* ((s_455 (nth 2 a_453))) s_455))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.declared (a_459)
  (cond
    ((and (consp a_459) (eq (car a_459) 'component)) (let* ((s_462 (nth 3 a_459))) s_462))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-from (a_465 a_466)
  (cond
    ((and (consp a_465) (eq (car a_465) 'service))
      (let* ((s_467 a_466)) (scalpello-stacks-view-core--steady-from s_467)))
    ((and (consp a_465) (eq (car a_465) 'worker))
      (let* ((s_468 a_466)) (scalpello-stacks-view-core--steady-from s_468)))
    ((and (consp a_465) (eq (car a_465) 'job))
      (let* ((s_469 a_466)) (scalpello-stacks-view-core--one-shot-from s_469)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-from (a_470 a_471)
  (cond
    ((and (consp a_470) (eq (car a_470) 'service))
      (let* ((s_472 a_471)) (scalpello-stacks-view-core--live-from s_472)))
    ((and (consp a_470) (eq (car a_470) 'worker))
      (let* ((s_473 a_471)) (scalpello-stacks-view-core--live-from s_473)))
    ((and (consp a_470) (eq (car a_470) 'job))
      (let* ((s_474 a_471)) (scalpello-stacks-view-core--last-run-from s_474)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--component-read (a_475 a_476 a_477 a_478 a_479)
  (cond
    ((and (consp a_477) (eq (car a_477) 'read) (consp a_478) (eq (car a_478) 'read) (consp a_479) (eq (car a_479) 'read))
      (let* ((s_480 a_475) (s_481 a_476) (s_482 (nth 1 a_477)) (s_483 (nth 1 a_478)) (s_484 (nth 1 a_479)))
        (list
          'read
          (list
            'component
            s_480
            s_481
            s_482
            (scalpello-stacks-view-core--empty?
              (scalpello-stacks-view-core--touched s_481 s_482 s_483))
            s_484))))
    ((and (consp a_477) (eq (car a_477) 'unreadable))
      (let* ((s_485 a_475) (s_487 (nth 1 a_477)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_485
            (scalpello-stacks-view-core--concat ", in git: " s_487)))))
    ((and (consp a_478) (eq (car a_478) 'unreadable))
      (let* ((s_490 a_475) (s_493 (nth 1 a_478)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_490
            (scalpello-stacks-view-core--concat ", on the cluster: " s_493)))))
    ((and (consp a_479) (eq (car a_479) 'unreadable))
      (let* ((s_495 a_475) (s_499 (nth 1 a_479)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_495
            (scalpello-stacks-view-core--concat ", observed: " s_499)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--renewed/match6990 (_a_500 _a_501 a_502 a_503)
  (cond
    ((and (consp a_503) (eq (car a_503) 'read)) (let* ((s_507 (nth 1 a_503))) s_507))
    ((and (consp a_503) (eq (car a_503) 'unreadable)) (let* ((s_510 a_502)) s_510))
    (t (error "bottega: renewed/match6990 has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.cluster (a_512)
  (cond
    ((and (consp a_512) (eq (car a_512) 'placement)) (let* ((s_513 (nth 1 a_512))) s_513))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.environment (a_516)
  (cond
    ((and (consp a_516) (eq (car a_516) 'placement)) (let* ((s_518 (nth 2 a_516))) s_518))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.components (a_520)
  (cond
    ((and (consp a_520) (eq (car a_520) 'placement)) (let* ((s_523 (nth 3 a_520))) s_523))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-view-core--map (a_524 a_525)
  (cond
    ((null a_525) nil)
    ((consp a_525)
      (let* ((s_531 a_524) (s_532 (car a_525)) (s_533 (cdr a_525)))
        (cons (funcall s_531 s_532) (scalpello-stacks-view-core--map s_531 s_533))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.name (a_534)
  (cond
    ((and (consp a_534) (eq (car a_534) 'stack)) (let* ((s_535 (nth 1 a_534))) s_535))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.pledges (a_538)
  (cond
    ((and (consp a_538) (eq (car a_538) 'stack)) (let* ((s_540 (nth 2 a_538))) s_540))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.placements (a_542)
  (cond
    ((and (consp a_542) (eq (car a_542) 'stack)) (let* ((s_545 (nth 3 a_542))) s_545))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-view-core--ask-to-read/match7133 (a_546 a_547)
  (cond
    ((and (consp a_547) (eq (car a_547) 'at-rest))
      (let* ((s_548 a_546))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_548)
            (list 'asked)
            (scalpello-stacks-view-core-Model.watching s_548)
            (scalpello-stacks-view-core-Model.opened s_548))
          (cons (scalpello-stacks-view-core-read-again) nil))))
    (t
      (let* ((s_549 a_546))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_549)
            (list 'asked-again)
            (scalpello-stacks-view-core-Model.watching s_549)
            (scalpello-stacks-view-core-Model.opened s_549))
          nil)))))

(defun scalpello-stacks-view-core--++ (a_551 a_552)
  (cond
    ((null a_551) (let* ((s_554 a_552)) s_554))
    ((consp a_551)
      (let* ((s_556 (car a_551)) (s_557 (cdr a_551)) (s_558 a_552))
        (cons s_556 (scalpello-stacks-view-core--++ s_557 s_558))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-view-core--now (a_559 _a_560)
  (let* ((s_562 a_559)) (list 'fresh s_562)))

(defun scalpello-stacks-view-core--lost (a_564 a_565)
  (cond
    ((and (consp a_565) (eq (car a_565) 'fresh))
      (let* ((s_567 a_564) (s_568 (nth 1 a_565))) (list 'stale s_568 s_567)))
    ((and (consp a_565) (eq (car a_565) 'stale))
      (let* ((s_570 a_564) (s_571 (nth 1 a_565))) (list 'stale s_571 s_570)))
    (t (let* ((s_574 a_564)) (list 'unread s_574)))))

(defun scalpello-stacks-view-core--amend (a_576 a_577)
  (cond
    ((and (consp a_577) (eq (car a_577) 'fresh))
      (let* ((s_579 a_576) (s_580 (nth 1 a_577))) (list 'fresh (funcall s_579 s_580))))
    ((and (consp a_577) (eq (car a_577) 'stale))
      (let* ((s_582 a_576) (s_583 (nth 1 a_577)) (s_584 (nth 2 a_577)))
        (list 'stale (funcall s_582 s_583) s_584)))
    (t (let* ((s_587 a_577)) s_587))))

(defun scalpello-stacks-view-core--toggle (a_588 a_589)
  (cond
    ((null a_589) (let* ((s_590 a_588)) (list s_590)))
    ((consp a_589)
      (let* ((s_591 a_588) (s_592 (car a_589)))
        (if (scalpello-stacks-view-core--same? s_592 s_591) nil (list s_591))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-stacks-view-core--show (n) (number-to-string n))

(defun scalpello-stacks-view-core--Steady.image (a_594)
  (cond
    ((and (consp a_594) (eq (car a_594) 'steady)) (let* ((s_595 (nth 1 a_594))) s_595))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-text (a_597)
  (let* ((s_598 a_597))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Image.name s_598)
      (scalpello-stacks-view-core--concat ":" (scalpello-stacks-view-core--Image.version s_598)))))

(defun scalpello-stacks-view-core--Steady.presence (a_599)
  (cond
    ((and (consp a_599) (eq (car a_599) 'steady)) (let* ((s_601 (nth 2 a_599))) s_601))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.image (a_602)
  (cond
    ((and (consp a_602) (eq (car a_602) 'oneShot)) (let* ((s_603 (nth 1 a_602))) s_603))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.pause (a_605)
  (cond
    ((and (consp a_605) (eq (car a_605) 'oneShot)) (let* ((s_607 (nth 2 a_605))) s_607))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.image (a_608)
  (cond
    ((and (consp a_608) (eq (car a_608) 'live)) (let* ((s_610 (nth 2 a_608))) s_610))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.ready (a_611)
  (cond
    ((and (consp a_611) (eq (car a_611) 'live)) (let* ((s_612 (nth 1 a_611))) s_612))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.image (a_614)
  (cond
    ((and (consp a_614) (eq (car a_614) 'lastRun)) (let* ((s_616 (nth 2 a_614))) s_616))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.outcome (a_617)
  (cond
    ((and (consp a_617) (eq (car a_617) 'lastRun)) (let* ((s_618 (nth 1 a_617))) s_618))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-view-core--health (a_620)
  (let* ((s_621 a_620))
    (if (scalpello-stacks-view-core--Component.synced s_621)
      (scalpello-stacks-view-core--health-by-kind
        (scalpello-stacks-view-core--Component.kind s_621)
        (scalpello-stacks-view-core--Component.declared s_621)
        (scalpello-stacks-view-core--Component.observed s_621))
      (list 'unsynced))))

(defun scalpello-stacks-view-core--health-in-words (a_622)
  (let* ((s_623 a_622))
    (scalpello-stacks-view-core--health-in-words/match5867
      s_623
      (scalpello-stacks-view-core--health s_623))))

(defun scalpello-stacks-view-core--toned (a_624 a_625)
  (let* ((s_626 a_624) (s_627 a_625)) (list 'span s_626 s_627)))

(defun scalpello-stacks-view-core--or (a_628 a_629)
  (cond
    (a_628 t)
    ((not a_628) (let* ((s_631 a_629)) s_631))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-view-core--plain (a_632)
  (let* ((s_633 a_632)) (list 'span (list 'neutral) s_633)))

(defun scalpello-stacks-view-core--Component.observed (a_634)
  (cond
    ((and (consp a_634) (eq (car a_634) 'component)) (let* ((s_639 (nth 5 a_634))) s_639))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings (a_640)
  (let* ((s_641 a_640))
    (scalpello-stacks-view-core--warnings-of
      (scalpello-stacks-view-core--Stack.pledges s_641)
      (scalpello-stacks-view-core--Stack.placements s_641))))

(defun scalpello-stacks-view-core--nat=? (a_642 a_643) (= a_642 a_643))

(defun scalpello-stacks-view-core--length (a_644)
  (cond
    ((null a_644) 0)
    ((consp a_644)
      (let* ((s_648 (cdr a_644)))
        (scalpello-stacks-view-core--+ 1 (scalpello-stacks-view-core--length s_648))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-stacks-view-core--headline/match7889 (_a_649 a_650)
  (cond
    ((and (consp a_650) (eq (car a_650) 'waiting))
      (scalpello-stacks-view-core--toned (list 'muted) "Stacks: reading..."))
    ((and (consp a_650) (eq (car a_650) 'unread))
      (let* ((s_653 (nth 1 a_650)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat "The stacks cannot be read: " s_653))))
    ((and (consp a_650) (eq (car a_650) 'fresh))
      (let* ((s_655 (nth 1 a_650)))
        (scalpello-stacks-view-core-headline-of
          (scalpello-stacks-view-core--length s_655)
          (scalpello-stacks-view-core-all-warnings s_655))))
    ((and (consp a_650) (eq (car a_650) 'stale))
      (let* ((s_657 (nth 1 a_650)) (s_658 (nth 2 a_650)))
        (scalpello-stacks-view-core--toned
          (list 'caution)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text
              (scalpello-stacks-view-core-headline-of
                (scalpello-stacks-view-core--length s_657)
                (scalpello-stacks-view-core-all-warnings s_657)))
            (scalpello-stacks-view-core--concat
              " (stale: "
              (scalpello-stacks-view-core--concat s_658 ")"))))))
    (t (error "bottega: headline/match7889 has no case for these arguments"))))

(defun scalpello-stacks-view-core--known (a_659)
  (cond
    ((and (consp a_659) (eq (car a_659) 'fresh)) (let* ((s_661 (nth 1 a_659))) (list s_661)))
    ((and (consp a_659) (eq (car a_659) 'stale)) (let* ((s_663 (nth 1 a_659))) (list s_663)))
    (t nil)))

(defun scalpello-stacks-view-core--lay-out (a_667)
  (let* ((s_669 a_667))
    (list
      'page
      (scalpello-stacks-view-core--lay-blocks (scalpello-stacks-view-core--Layout.blocks s_669))
      (scalpello-stacks-view-core--Layout.anywhere s_669))))

(defun scalpello-stacks-view-core--on-revert (a_670)
  (let* ((s_671 a_670)) (list 'listen s_671 "emacs/revert" nil)))

(defun scalpello-stacks-view-core--kind-from (a_672)
  (let* ((s_673 a_672))
    (if (scalpello-stacks-view-core--same? s_673 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-view-core--same? s_673 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-view-core--same? s_673 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-view-core--concat
              "«"
              (scalpello-stacks-view-core--concat
                s_673
                "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-view-core--of-kind (a_674 a_675 a_676 a_677 a_678)
  (cond
    ((and (consp a_675) (eq (car a_675) 'unreadable))
      (let* ((s_679 a_674) (s_680 (nth 1 a_675)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_679
            (scalpello-stacks-view-core--concat ": " s_680)))))
    ((and (consp a_675) (eq (car a_675) 'read))
      (let* ((s_684 a_674) (s_685 (nth 1 a_675)) (s_686 a_676) (s_687 a_677) (s_688 a_678))
        (scalpello-stacks-view-core--component-read
          s_684
          s_685
          (scalpello-stacks-view-core--declared-from s_685 s_686)
          (scalpello-stacks-view-core--declared-from s_685 s_687)
          (scalpello-stacks-view-core--observed-from s_685 s_688))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--environment-from (a_689)
  (let* ((s_690 a_689))
    (if (scalpello-stacks-view-core--same? s_690 "production")
      (list 'production)
      (list 'staging))))

(defun scalpello-stacks-view-core--together (a_691 a_692)
  (cond
    ((and (consp a_691) (consp a_692))
      (let* ((s_694 (car a_691)) (s_695 (car a_692))) (list (cons s_694 s_695))))
    (t nil)))

(defun scalpello-stacks-view-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-view-core--not (a_701)
  (cond (a_701 nil) ((not a_701) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-view-core--steady-from (a_702)
  (cond
    ((and (consp a_702) (eq (car a_702) 'cell) (consp (nth 1 a_702)) (eq (car (nth 1 a_702)) 'text) (consp (nth 2 a_702)) (eq (car (nth 2 a_702)) 'cell) (consp (nth 1 (nth 2 a_702))) (eq (car (nth 1 (nth 2 a_702))) 'number) (consp (nth 2 (nth 2 a_702))) (eq (car (nth 2 (nth 2 a_702))) 'none))
      (let* ((s_703 (nth 1 (nth 1 a_702))) (s_704 (nth 1 (nth 1 (nth 2 a_702)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_703
            (scalpello-stacks-view-core--image-from s_703))
          (list 'active s_704))))
    ((and (consp a_702) (eq (car a_702) 'cell) (consp (nth 1 a_702)) (eq (car (nth 1 a_702)) 'text) (consp (nth 2 a_702)) (eq (car (nth 2 a_702)) 'cell) (consp (nth 1 (nth 2 a_702))) (eq (car (nth 1 (nth 2 a_702))) 'text) (consp (nth 2 (nth 2 a_702))) (eq (car (nth 2 (nth 2 a_702))) 'none))
      (let* ((s_705 (nth 1 (nth 1 a_702))) (s_706 (nth 1 (nth 1 (nth 2 a_702)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_705
            (scalpello-stacks-view-core--image-from s_705))
          (list 'paused s_706))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-view-core--one-shot-from (a_708)
  (cond
    ((and (consp a_708) (eq (car a_708) 'cell) (consp (nth 1 a_708)) (eq (car (nth 1 a_708)) 'text) (consp (nth 2 a_708)) (eq (car (nth 2 a_708)) 'none))
      (let* ((s_709 (nth 1 (nth 1 a_708))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_709
            (scalpello-stacks-view-core--image-from s_709))
          nil)))
    ((and (consp a_708) (eq (car a_708) 'cell) (consp (nth 1 a_708)) (eq (car (nth 1 a_708)) 'text) (consp (nth 2 a_708)) (eq (car (nth 2 a_708)) 'cell) (consp (nth 1 (nth 2 a_708))) (eq (car (nth 1 (nth 2 a_708))) 'text) (consp (nth 2 (nth 2 a_708))) (eq (car (nth 2 (nth 2 a_708))) 'none))
      (let* ((s_710 (nth 1 (nth 1 a_708))) (s_711 (nth 1 (nth 1 (nth 2 a_708)))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_710
            (scalpello-stacks-view-core--image-from s_710))
          (list s_711))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-view-core--live-from (a_713)
  (cond
    ((and (consp a_713) (eq (car a_713) 'cell) (consp (nth 1 a_713)) (eq (car (nth 1 a_713)) 'number) (consp (nth 2 a_713)) (eq (car (nth 2 a_713)) 'cell) (consp (nth 1 (nth 2 a_713))) (eq (car (nth 1 (nth 2 a_713))) 'text) (consp (nth 2 (nth 2 a_713))) (eq (car (nth 2 (nth 2 a_713))) 'none))
      (let* ((s_714 (nth 1 (nth 1 a_713))) (s_715 (nth 1 (nth 1 (nth 2 a_713)))))
        (list 'read (list 'live s_714 s_715))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-view-core--last-run-from (a_717)
  (cond
    ((and (consp a_717) (eq (car a_717) 'cell) (consp (nth 1 a_717)) (eq (car (nth 1 a_717)) 'text) (consp (nth 2 a_717)) (eq (car (nth 2 a_717)) 'cell) (consp (nth 1 (nth 2 a_717))) (eq (car (nth 1 (nth 2 a_717))) 'text) (consp (nth 2 (nth 2 a_717))) (eq (car (nth 2 (nth 2 a_717))) 'none))
      (let* ((s_718 (nth 1 (nth 1 a_717))) (s_719 (nth 1 (nth 1 (nth 2 a_717)))))
        (list 'read (list 'lastRun (scalpello-stacks-view-core--outcome-from s_718) s_719))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-view-core--touched (a_721 a_722 a_723)
  (cond
    ((and (consp a_721) (eq (car a_721) 'service))
      (let* ((s_724 a_722) (s_725 a_723))
        (scalpello-stacks-view-core--touched-steady s_724 s_725)))
    ((and (consp a_721) (eq (car a_721) 'worker))
      (let* ((s_726 a_722) (s_727 a_723))
        (scalpello-stacks-view-core--touched-steady s_726 s_727)))
    ((and (consp a_721) (eq (car a_721) 'job))
      (let* ((s_728 a_722) (s_729 a_723))
        (scalpello-stacks-view-core--touched-one-shot s_728 s_729)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--empty? (a_730)
  (cond
    ((null a_730) t)
    ((consp a_730) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.name (a_733)
  (cond
    ((and (consp a_733) (eq (car a_733) 'image)) (let* ((s_734 (nth 1 a_733))) s_734))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.version (a_737)
  (cond
    ((and (consp a_737) (eq (car a_737) 'image)) (let* ((s_739 (nth 2 a_737))) s_739))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.synced (a_741)
  (cond
    ((and (consp a_741) (eq (car a_741) 'component)) (let* ((s_745 (nth 4 a_741))) s_745))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-by-kind (a_747 a_748 a_749)
  (cond
    ((and (consp a_747) (eq (car a_747) 'service))
      (let* ((s_750 a_748) (s_751 a_749))
        (scalpello-stacks-view-core--health-steady s_750 s_751)))
    ((and (consp a_747) (eq (car a_747) 'worker))
      (let* ((s_752 a_748) (s_753 a_749))
        (scalpello-stacks-view-core--health-steady s_752 s_753)))
    ((and (consp a_747) (eq (car a_747) 'job))
      (let* ((s_754 a_748) (s_755 a_749))
        (scalpello-stacks-view-core--health-one-shot s_754 s_755)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-in-words/match5867 (_a_756 a_757)
  (cond
    ((and (consp a_757) (eq (car a_757) 'aligned)) "aligned")
    ((and (consp a_757) (eq (car a_757) 'resting)) "resting")
    ((and (consp a_757) (eq (car a_757) 'unsynced)) "unsynced")
    ((and (consp a_757) (eq (car a_757) 'converging)) "converging")
    ((and (consp a_757) (eq (car a_757) 'broken)) "broken")
    (t (error "bottega: health-in-words/match5867 has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings-of (a_763 a_764)
  (cond
    ((null a_763) nil)
    ((consp a_763)
      (let* ((s_766 (car a_763)) (s_767 (cdr a_763)) (s_768 a_764))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warning-from
            (scalpello-stacks-view-core--Pledge.name s_766)
            (scalpello-stacks-view-core--missing
              (lambda (a_769) (scalpello-stacks-view-core--pledged? a_769))
              (scalpello-stacks-view-core--Pledge.requires s_766)
              s_768)
            (scalpello-stacks-view-core--missing
              (lambda (a_770) (scalpello-stacks-view-core--kept? a_770))
              (scalpello-stacks-view-core--Pledge.requires s_766)
              s_768))
          (scalpello-stacks-view-core--warnings-of s_767 s_768))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--+ (a_771 a_772) (+ a_771 a_772))

(defun scalpello-stacks-view-core--Span.text (a_773)
  (cond
    ((and (consp a_773) (eq (car a_773) 'span)) (let* ((s_775 (nth 2 a_773))) s_775))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.blocks (a_776)
  (cond
    ((and (consp a_776) (eq (car a_776) 'layout)) (let* ((s_778 (nth 1 a_776))) s_778))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-blocks (a_780)
  (cond
    ((null a_780) nil)
    ((consp a_780)
      (let* ((s_783 (car a_780)) (s_784 (cdr a_780)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--lay-block s_783)
          (scalpello-stacks-view-core--lay-blocks s_784))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.anywhere (a_785)
  (cond
    ((and (consp a_785) (eq (car a_785) 'layout)) (let* ((s_788 (nth 2 a_785))) s_788))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-from (a_789)
  (let* ((s_790 a_789))
    (scalpello-stacks-view-core--image-from-parts (scalpello-stacks-view-core--split s_790 ":"))))

(defun scalpello-stacks-view-core--image-read (a_791 a_792)
  (cond
    ((consp a_792) (let* ((s_794 (car a_792))) (list 'read s_794)))
    ((null a_792)
      (let* ((s_795 a_791))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            "«"
            (scalpello-stacks-view-core--concat
              s_795
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-presence (a_796 a_797)
  (cond
    ((and (consp a_796) (eq (car a_796) 'read))
      (let* ((s_798 (nth 1 a_796)) (s_799 a_797)) (list 'read (list 'steady s_798 s_799))))
    ((and (consp a_796) (eq (car a_796) 'unreadable))
      (let* ((s_800 (nth 1 a_796))) (list 'unreadable s_800)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-pause (a_802 a_803)
  (cond
    ((and (consp a_802) (eq (car a_802) 'read))
      (let* ((s_804 (nth 1 a_802)) (s_805 a_803)) (list 'read (list 'oneShot s_804 s_805))))
    ((and (consp a_802) (eq (car a_802) 'unreadable))
      (let* ((s_806 (nth 1 a_802))) (list 'unreadable s_806)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--outcome-from (a_808)
  (let* ((s_809 a_808))
    (if (scalpello-stacks-view-core--same? s_809 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-view-core--same? s_809 "failed")
        (list 'failed)
        (if (scalpello-stacks-view-core--same? s_809 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-view-core--touched-steady (a_810 a_811)
  (let* ((s_812 a_810) (s_813 a_811))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--Steady.image s_812)
          (scalpello-stacks-view-core--Steady.image s_813)))
      (list 'the-image)
      (scalpello-stacks-view-core--presence-touched
        (scalpello-stacks-view-core--Steady.presence s_812)
        (scalpello-stacks-view-core--Steady.presence s_813)))))

(defun scalpello-stacks-view-core--touched-one-shot (a_814 a_815)
  (let* ((s_816 a_814) (s_817 a_815))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--OneShot.image s_816)
          (scalpello-stacks-view-core--OneShot.image s_817)))
      (list 'the-image)
      (scalpello-stacks-view-core--add-if
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--same-pause?
            (scalpello-stacks-view-core--OneShot.pause s_816)
            (scalpello-stacks-view-core--OneShot.pause s_817)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-view-core--health-steady (a_818 a_819)
  (let* ((s_820 a_818) (s_821 a_819))
    (scalpello-stacks-view-core--health-steady/match4310
      s_820
      s_821
      (scalpello-stacks-view-core--Steady.presence s_820))))

(defun scalpello-stacks-view-core--health-one-shot (a_822 a_823)
  (let* ((s_824 a_822) (s_825 a_823))
    (scalpello-stacks-view-core--health-one-shot/match4341
      s_824
      s_825
      (scalpello-stacks-view-core--LastRun.outcome s_825))))

(defun scalpello-stacks-view-core--Pledge.name (a_826)
  (cond
    ((and (consp a_826) (eq (car a_826) 'pledge)) (let* ((s_827 (nth 1 a_826))) s_827))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--pledged? (a_829)
  (let* ((s_830 a_829))
    (scalpello-stacks-view-core--declared-active?
      (scalpello-stacks-view-core--Component.kind s_830)
      (scalpello-stacks-view-core--Component.declared s_830))))

(defun scalpello-stacks-view-core--Pledge.requires (a_831)
  (cond
    ((and (consp a_831) (eq (car a_831) 'pledge)) (let* ((s_833 (nth 2 a_831))) s_833))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-view-core--missing (a_834 a_835 a_836)
  (cond
    ((null a_835) nil)
    ((consp a_835)
      (let* ((s_839 a_834) (s_840 (car a_835)) (s_841 (cdr a_835)) (s_842 a_836))
        (scalpello-stacks-view-core--keeping
          (scalpello-stacks-view-core--not
            (scalpello-stacks-view-core--somewhere? s_839 s_840 s_842))
          s_840
          (scalpello-stacks-view-core--missing s_839 s_841 s_842))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-view-core--kept? (a_843)
  (let* ((s_844 a_843))
    (scalpello-stacks-view-core--observed-alive?
      (scalpello-stacks-view-core--Component.kind s_844)
      (scalpello-stacks-view-core--Component.observed s_844))))

(defun scalpello-stacks-view-core--warning-from (a_845 a_846 a_847)
  (cond
    ((and (null a_846) (null a_847)) nil)
    ((consp a_846)
      (let* ((s_849 a_845) (s_850 (car a_846)) (s_851 (cdr a_846)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not undertake «"
            (scalpello-stacks-view-core--concat
              s_849
              (scalpello-stacks-view-core--concat
                "»: paused "
                (scalpello-stacks-view-core--enumerate (cons s_850 s_851)))))
          nil)))
    ((and (null a_846) (consp a_847))
      (let* ((s_853 a_845) (s_854 (car a_847)) (s_855 (cdr a_847)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not deliver «"
            (scalpello-stacks-view-core--concat
              s_853
              (scalpello-stacks-view-core--concat
                "»: not answering "
                (scalpello-stacks-view-core--enumerate (cons s_854 s_855)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-block (a_856)
  (cond
    ((and (consp a_856) (eq (car a_856) 'heading))
      (let* ((s_858 (nth 1 a_856)))
        (cons (list 'laid (list 'heading-line) nil (cons s_858 nil) nil) nil)))
    ((and (consp a_856) (eq (car a_856) 'note))
      (let* ((s_860 (nth 1 a_856)))
        (cons (list 'laid (list 'note-line) nil (cons s_860 nil) nil) nil)))
    ((and (consp a_856) (eq (car a_856) 'table))
      (let* ((s_862 (nth 1 a_856)) (s_863 (nth 2 a_856)) (s_864 (nth 3 a_856)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--header-if
            (scalpello-stacks-view-core--none-left? s_862)
            (scalpello-stacks-view-core--fill
              (scalpello-stacks-view-core--widen
                (scalpello-stacks-view-core--widths
                  (scalpello-stacks-view-core--items-of s_863))
                (scalpello-stacks-view-core--lengths s_862))
              s_862))
          (scalpello-stacks-view-core--lay-entries
            (scalpello-stacks-view-core--widen
              (scalpello-stacks-view-core--widths (scalpello-stacks-view-core--items-of s_863))
              (scalpello-stacks-view-core--lengths s_862))
            s_864
            s_863))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-stacks-view-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-view-core--image-from-parts (a_867)
  (cond
    ((and (consp a_867) (consp (cdr a_867)) (null (cdr (cdr a_867))))
      (let* ((s_868 (car a_867)) (s_869 (car (cdr a_867))))
        (scalpello-stacks-view-core--with-version s_868 s_869)))
    (t nil)))

(defun scalpello-stacks-view-core--same-image? (a_871 a_872)
  (let* ((s_873 a_871) (s_874 a_872))
    (scalpello-stacks-view-core--same?
      (scalpello-stacks-view-core--image-text s_873)
      (scalpello-stacks-view-core--image-text s_874))))

(defun scalpello-stacks-view-core--presence-touched (a_875 a_876)
  (cond
    ((and (consp a_875) (eq (car a_875) 'active) (consp a_876) (eq (car a_876) 'active))
      (let* ((s_877 (nth 1 a_875)) (s_878 (nth 1 a_876)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--nat=? s_877 s_878))
          (list 'the-replicas)
          nil)))
    ((and (consp a_875) (eq (car a_875) 'paused) (consp a_876) (eq (car a_876) 'paused))
      (let* ((s_879 (nth 1 a_875)) (s_880 (nth 1 a_876)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_879 s_880))
          (list 'the-pause)
          nil)))
    ((and (consp a_875) (eq (car a_875) 'active) (consp a_876) (eq (car a_876) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_875) (eq (car a_875) 'paused) (consp a_876) (eq (car a_876) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--add-if (a_885 a_886 a_887)
  (cond
    (a_885 (let* ((s_888 a_886) (s_889 a_887)) (cons s_888 s_889)))
    ((not a_885) (let* ((s_891 a_887)) s_891))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-pause? (a_892 a_893)
  (cond
    ((and (null a_892) (null a_893)) t)
    ((and (consp a_892) (consp a_893))
      (let* ((s_894 (car a_892)) (s_895 (car a_893)))
        (scalpello-stacks-view-core--same? s_894 s_895)))
    (t nil)))

(defun scalpello-stacks-view-core--health-steady/match4310 (a_898 a_899 a_900)
  (cond
    ((and (consp a_900) (eq (car a_900) 'paused))
      (let* ((s_902 a_899))
        (if (scalpello-stacks-view-core--nat=? (scalpello-stacks-view-core--Live.ready s_902) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_900) (eq (car a_900) 'active))
      (let* ((s_904 a_898) (s_905 a_899) (s_906 (nth 1 a_900)))
        (if (scalpello-stacks-view-core--and (scalpello-stacks-view-core--nat=? s_906 (scalpello-stacks-view-core--Live.ready s_905)) (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_904)) (scalpello-stacks-view-core--Live.image s_905)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match4310 has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4341 (a_907 a_908 a_909)
  (cond
    ((and (consp a_909) (eq (car a_909) 'failed)) (list 'broken))
    ((and (consp a_909) (eq (car a_909) 'in-progress)) (list 'converging))
    ((and (consp a_909) (eq (car a_909) 'succeeded))
      (let* ((s_914 a_907) (s_915 a_908))
        (if (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_914)) (scalpello-stacks-view-core--LastRun.image s_915))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_909) (eq (car a_909) 'never-ran))
      (let* ((s_916 a_907) (s_917 a_908))
        (scalpello-stacks-view-core--health-one-shot/match4341/match4352
          s_916
          s_917
          (scalpello-stacks-view-core--OneShot.pause s_916))))
    (t (error "bottega: health-one-shot/match4341 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active? (a_918 a_919)
  (cond
    ((and (consp a_918) (eq (car a_918) 'service))
      (let* ((s_920 a_919))
        (scalpello-stacks-view-core--declared-active?/match4627
          s_920
          (list 'service)
          (scalpello-stacks-view-core--Steady.presence s_920))))
    ((and (consp a_918) (eq (car a_918) 'worker))
      (let* ((s_921 a_919))
        (scalpello-stacks-view-core--declared-active?/match4640
          s_921
          (list 'worker)
          (scalpello-stacks-view-core--Steady.presence s_921))))
    ((and (consp a_918) (eq (car a_918) 'job))
      (let* ((s_922 a_919))
        (scalpello-stacks-view-core--declared-active?/match4653
          s_922
          (list 'job)
          (scalpello-stacks-view-core--OneShot.pause s_922))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-view-core--somewhere? (a_923 a_924 a_925)
  (cond
    ((null a_925) nil)
    ((consp a_925)
      (let* ((s_928 a_923) (s_929 a_924) (s_930 (car a_925)) (s_931 (cdr a_925)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--production?
              (scalpello-stacks-view-core--Placement.environment s_930))
            (scalpello-stacks-view-core--among-these?
              s_928
              s_929
              (scalpello-stacks-view-core--Placement.components s_930)))
          (scalpello-stacks-view-core--somewhere? s_928 s_929 s_931))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-view-core--keeping (a_932 a_933 a_934)
  (cond
    (a_932 (let* ((s_935 a_933) (s_936 a_934)) (cons s_935 s_936)))
    ((not a_932) (let* ((s_938 a_934)) s_938))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-alive? (a_939 a_940)
  (cond
    ((and (consp a_939) (eq (car a_939) 'service))
      (let* ((s_941 a_940))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_941))))
    ((and (consp a_939) (eq (car a_939) 'worker))
      (let* ((s_942 a_940))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_942))))
    ((and (consp a_939) (eq (car a_939) 'job))
      (let* ((s_943 a_940))
        (scalpello-stacks-view-core--observed-alive?/match4678
          s_943
          (list 'job)
          (scalpello-stacks-view-core--LastRun.outcome s_943))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-view-core--enumerate (a_944)
  (cond
    ((null a_944) "")
    ((and (consp a_944) (null (cdr a_944))) (let* ((s_945 (car a_944))) s_945))
    ((consp a_944)
      (let* ((s_946 (car a_944)) (s_947 (cdr a_944)))
        (scalpello-stacks-view-core--concat
          s_946
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--enumerate s_947)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-view-core--none-left? (a_948)
  (cond
    ((null a_948) t)
    ((consp a_948) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-stacks-view-core--items-of (a_951)
  (cond
    ((null a_951) nil)
    ((consp a_951)
      (let* ((s_954 (car a_951)) (s_955 (cdr a_951)))
        (cons
          (scalpello-stacks-view-core--Entry.item s_954)
          (scalpello-stacks-view-core--items-of s_955))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--widths (a_956)
  (cond
    ((null a_956) nil)
    ((consp a_956)
      (let* ((s_959 (car a_956)) (s_960 (cdr a_956)))
        (scalpello-stacks-view-core--widen
          (scalpello-stacks-view-core--widths s_960)
          (scalpello-stacks-view-core--lengths (scalpello-stacks-view-core--Item.cells s_959)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--lengths (a_961)
  (cond
    ((null a_961) nil)
    ((consp a_961)
      (let* ((s_962 (car a_961)) (s_963 (cdr a_961)))
        (cons
          (scalpello-stacks-view-core--string-length
            (scalpello-stacks-view-core--Span.text s_962))
          (scalpello-stacks-view-core--lengths s_963))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-stacks-view-core--widen (a_964 a_965)
  (cond
    ((null a_964) (let* ((s_966 a_965)) s_966))
    ((and (consp a_964) (null a_965))
      (let* ((s_967 (car a_964)) (s_968 (cdr a_964))) (cons s_967 s_968)))
    ((and (consp a_964) (consp a_965))
      (let* ((s_969 (car a_964)) (s_970 (cdr a_964)) (s_971 (car a_965)) (s_972 (cdr a_965)))
        (cons
          (scalpello-stacks-view-core--larger s_969 s_971)
          (scalpello-stacks-view-core--widen s_970 s_972))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-stacks-view-core--fill (a_973 a_974)
  (cond
    ((null a_974) nil)
    ((consp a_974)
      (let* ((s_976 a_973) (s_977 (car a_974)) (s_978 (cdr a_974)))
        (cons
          (scalpello-stacks-view-core--filled
            (scalpello-stacks-view-core--none-left? s_978)
            (scalpello-stacks-view-core--first-width s_976)
            s_977)
          (scalpello-stacks-view-core--fill
            (scalpello-stacks-view-core--other-widths s_976)
            s_978))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-stacks-view-core--header-if (a_979 a_980)
  (cond
    (a_979 nil)
    ((not a_979)
      (let* ((s_984 a_980)) (cons (list 'laid (list 'header-line) nil s_984 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-entries (a_985 a_986 a_987)
  (cond
    ((null a_987) nil)
    ((consp a_987)
      (let* ((s_992 a_985) (s_993 a_986) (s_994 (car a_987)) (s_995 (cdr a_987)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list
              (scalpello-stacks-view-core--Item.id
                (scalpello-stacks-view-core--Entry.item s_994)))
            (scalpello-stacks-view-core--fill
              s_992
              (scalpello-stacks-view-core--Item.cells
                (scalpello-stacks-view-core--Entry.item s_994)))
            (scalpello-stacks-view-core--Item.actions
              (scalpello-stacks-view-core--Entry.item s_994)))
          (scalpello-stacks-view-core--++
            (scalpello-stacks-view-core--details-if
              (scalpello-stacks-view-core--open?
                (scalpello-stacks-view-core--Item.id
                  (scalpello-stacks-view-core--Entry.item s_994))
                s_993)
              (scalpello-stacks-view-core--Entry.details s_994))
            (scalpello-stacks-view-core--lay-entries s_992 s_993 s_995)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-version (a_996 a_997)
  (let* ((s_998 a_996) (s_999 a_997))
    (scalpello-stacks-view-core--decide
      (scalpello-stacks-view-core--real-version? s_999)
      (lambda (yes_1000) (list (list 'image s_998 s_999 yes_1000)))
      (lambda (_x_1001) nil))))

(defun scalpello-stacks-view-core--and (a_1002 a_1003)
  (cond
    (a_1002 (let* ((s_1004 a_1003)) s_1004))
    ((not a_1002) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4341/match4352 (_a_1006 _a_1007 a_1008)
  (cond
    ((null a_1008) (list 'converging))
    ((consp a_1008) (list 'resting))
    (t (error "bottega: health-one-shot/match4341/match4352 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4627 (_a_1014 _a_1015 a_1016)
  (cond
    ((and (consp a_1016) (eq (car a_1016) 'active))
      (let* ((s_1019 (nth 1 a_1016))) (scalpello-stacks-view-core--≤? 1 s_1019)))
    ((and (consp a_1016) (eq (car a_1016) 'paused)) nil)
    (t (error "bottega: declared-active?/match4627 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4640 (_a_1023 _a_1024 a_1025)
  (cond
    ((and (consp a_1025) (eq (car a_1025) 'active))
      (let* ((s_1028 (nth 1 a_1025))) (scalpello-stacks-view-core--≤? 1 s_1028)))
    ((and (consp a_1025) (eq (car a_1025) 'paused)) nil)
    (t (error "bottega: declared-active?/match4640 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4653 (_a_1032 _a_1033 a_1034)
  (cond
    ((null a_1034) t)
    ((consp a_1034) nil)
    (t (error "bottega: declared-active?/match4653 has no case for these arguments"))))

(defun scalpello-stacks-view-core--production? (a_1040)
  (cond
    ((and (consp a_1040) (eq (car a_1040) 'production)) t)
    ((and (consp a_1040) (eq (car a_1040) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-these? (a_1041 a_1042 a_1043)
  (cond
    ((null a_1043) nil)
    ((consp a_1043)
      (let* ((s_1046 a_1041) (s_1047 a_1042) (s_1048 (car a_1043)) (s_1049 (cdr a_1043)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--same?
              s_1047
              (scalpello-stacks-view-core--Component.name s_1048))
            (funcall s_1046 s_1048))
          (scalpello-stacks-view-core--among-these? s_1046 s_1047 s_1049))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-view-core--≤? (a_1050 a_1051) (<= a_1050 a_1051))

(defun scalpello-stacks-view-core--observed-alive?/match4678 (_a_1052 _a_1053 a_1054)
  (cond ((and (consp a_1054) (eq (car a_1054) 'failed)) nil) (t t)))

(defun scalpello-stacks-view-core--Entry.item (a_1060)
  (cond
    ((and (consp a_1060) (eq (car a_1060) 'entry)) (let* ((s_1062 (nth 1 a_1060))) s_1062))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.cells (a_1064)
  (cond
    ((and (consp a_1064) (eq (car a_1064) 'item)) (let* ((s_1067 (nth 2 a_1064))) s_1067))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-stacks-view-core--string-length (s) (length s))

(defun scalpello-stacks-view-core--larger (a_1070 a_1071)
  (let* ((s_1072 a_1070) (s_1073 a_1071))
    (if (scalpello-stacks-view-core--≤? s_1072 s_1073) s_1073 s_1072)))

(defun scalpello-stacks-view-core--first-width (a_1074)
  (cond
    ((null a_1074) 0)
    ((consp a_1074) (let* ((s_1075 (car a_1074))) s_1075))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-stacks-view-core--filled (a_1077 a_1078 a_1079)
  (cond
    (a_1077 (let* ((s_1081 a_1079)) s_1081))
    ((not a_1077)
      (let* ((s_1082 a_1078) (s_1083 a_1079))
        (list
          'span
          (scalpello-stacks-view-core--Span.tone s_1083)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text s_1083)
            (scalpello-stacks-view-core--spaces
              (scalpello-stacks-view-core--+
                (scalpello-stacks-view-core--gap)
                (scalpello-stacks-view-core--∸
                  s_1082
                  (scalpello-stacks-view-core--string-length
                    (scalpello-stacks-view-core--Span.text s_1083)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-stacks-view-core--other-widths (a_1084)
  (cond
    ((null a_1084) nil)
    ((consp a_1084) (let* ((s_1086 (cdr a_1084))) s_1086))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.id (a_1087)
  (cond
    ((and (consp a_1087) (eq (car a_1087) 'item)) (let* ((s_1089 (nth 1 a_1087))) s_1089))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.actions (a_1092)
  (cond
    ((and (consp a_1092) (eq (car a_1092) 'item)) (let* ((s_1096 (nth 3 a_1092))) s_1096))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-stacks-view-core--open? (a_1097 a_1098)
  (cond
    ((null a_1098) nil)
    ((consp a_1098)
      (let* ((s_1100 a_1097) (s_1101 (car a_1098)))
        (scalpello-stacks-view-core--same? s_1101 s_1100)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Entry.details (a_1102)
  (cond
    ((and (consp a_1102) (eq (car a_1102) 'entry)) (let* ((s_1105 (nth 2 a_1102))) s_1105))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-stacks-view-core--details-if (a_1106 a_1107)
  (cond
    (a_1106
      (let* ((s_1109 a_1107))
        (scalpello-stacks-view-core--lay-details
          (scalpello-stacks-view-core--widths s_1109)
          s_1109)))
    ((not a_1106) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--real-version? (a_1112)
  (let* ((s_1113 a_1112))
    (scalpello-stacks-view-core--and
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1113 ""))
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_1113 "latest")))))

(defun scalpello-stacks-view-core--decide (a_1114 a_1115 a_1116)
  (cond
    (a_1114 (let* ((s_1118 a_1115)) (funcall s_1118 (list 'tt))))
    ((not a_1114) (let* ((s_1122 a_1116)) (funcall s_1122 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-view-core--Span.tone (a_1123)
  (cond
    ((and (consp a_1123) (eq (car a_1123) 'span)) (let* ((s_1124 (nth 1 a_1123))) s_1124))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-stacks-view-core--gap () 2)

(defun scalpello-stacks-view-core--∸ (a_1126 a_1127) (max 0 (- a_1126 a_1127)))

(defun scalpello-stacks-view-core--spaces (a_1128)
  (cond
    ((eql a_1128 0) "")
    ((> a_1128 0)
      (let* ((s_1129 (1- a_1128)))
        (scalpello-stacks-view-core--concat " " (scalpello-stacks-view-core--spaces s_1129))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-details (a_1130 a_1131)
  (cond
    ((null a_1131) nil)
    ((consp a_1131)
      (let* ((s_1135 a_1130) (s_1136 (car a_1131)) (s_1137 (cdr a_1131)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-stacks-view-core--Item.id s_1136))
            (cons
              (scalpello-stacks-view-core--indent)
              (scalpello-stacks-view-core--fill
                s_1135
                (scalpello-stacks-view-core--Item.cells s_1136)))
            (scalpello-stacks-view-core--Item.actions s_1136))
          (scalpello-stacks-view-core--lay-details s_1135 s_1137))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-stacks-view-core--indent () (list 'span (list 'neutral) "    "))

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
