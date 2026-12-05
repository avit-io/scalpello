;;; scalpello-stacks-core.el --- compiled by bottega from stacks.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit stacks.rkt and compile it again with
;;   racket -l bottega/elisp -- stacks.rkt scalpello-stacks-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   no-latest : (≡ (image-from "api:latest") nothing)
;;   no-missing-version : (≡ (image-from "api") nothing)
;;   below-minimum : (≡ (allowed? production service (steady #:image api-142 #:presence (active 1))) false)
;;   with-a-pause : (≡ (allowed? production service (steady #:image api-142 #:presence (paused "database migration"))) true)
;;   not-without-reason : (≡ (allowed? production service (steady #:image api-142 #:presence (paused ""))) false)
;;   all-well : (≡ (warnings (shop (active 2) 2 (active 2) 2)) nil)
;;   the-other-holds : (≡ (warnings (shop (paused "maintenance") 0 (active 2) 2)) nil)
;;   downtime : (≡ (warnings (shop (paused "maintenance") 0 (paused "maintenance") 0)) (:: "does not undertake «sell»: paused checkout" nil))
;;   not-answering : (≡ (warnings (shop (active 2) 0 (active 2) 0)) (:: "does not deliver «sell»: not answering checkout" nil))
;;   scaling-is-fine : (≡ (judge plain-helm production service (steady #:image api-142 #:presence (active 3)) (steady #:image api-142 #:presence (active 4))) permitted)
;;   pause-with-helm : (≡ (judge plain-helm production service (steady #:image api-142 #:presence (active 3)) (steady #:image api-142 #:presence (paused "maintenance"))) (inexpressible "this repository cannot declare: the pause"))
;;   pause-in-house : (≡ (judge in-house production service (steady #:image api-142 #:presence (active 3)) (steady #:image api-142 #:presence (paused "maintenance"))) permitted)
;;   only-one-replica : (≡ (judge in-house production service (steady #:image api-142 #:presence (active 3)) (steady #:image api-142 #:presence (active 1))) (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason"))
;;   latest-from-world : (≡ (judge-data in-house "production" "service" three-replicas with-latest) (forbidden "«api:latest» cannot be declared: an image needs a real version, not «latest»"))
;;   one-replica-from-world : (≡ (judge-data in-house "production" "service" three-replicas one-replica) (forbidden "at least 2 replicas are needed here; to go below, declare a pause, with its reason"))
;;   staging-allows-one : (≡ (judge-data in-house "staging" "service" three-replicas one-replica) permitted)
;;   Change.allowed : (∀ ((a Environment)) (∀ ((g Kind)) (Π ((%r (Change a g))) (So (allowed? a g (Change.new %r))))))
;;   Image.real : (Π ((%r Image)) (So (real-version? (Image.version %r))))
;;   Write.expressible : (∀ ((f Capabilities)) (∀ ((a Environment)) (∀ ((g Kind)) (∀ ((old (Declared g))) (Π ((%r (Write f a g old))) (So (expressible? f g old (Change.new (Write.change %r)))))))))

;;; Code:

(defun scalpello-stacks-core-real-version? (a_1)
  (let* ((s_2 a_1))
    (scalpello-stacks-core--and
      (scalpello-stacks-core--not (scalpello-stacks-core--same? s_2 ""))
      (scalpello-stacks-core--not (scalpello-stacks-core--same? s_2 "latest")))))

(defun scalpello-stacks-core-image-text (a_3)
  (let* ((s_4 a_3))
    (scalpello-stacks-core--concat
      (scalpello-stacks-core-Image.name s_4)
      (scalpello-stacks-core--concat ":" (scalpello-stacks-core-Image.version s_4)))))

(defun scalpello-stacks-core-with-version (a_5 a_6)
  (let* ((s_7 a_5) (s_8 a_6))
    (scalpello-stacks-core--decide
      (scalpello-stacks-core-real-version? s_8)
      (lambda (yes_9) (list (list 'image s_7 s_8 yes_9)))
      (lambda (_x_10) nil))))

(defun scalpello-stacks-core-image-from-parts (a_11)
  (cond
    ((and (consp a_11) (consp (cdr a_11)) (null (cdr (cdr a_11))))
      (let* ((s_12 (car a_11)) (s_13 (car (cdr a_11))))
        (scalpello-stacks-core-with-version s_12 s_13)))
    (t nil)))

(defun scalpello-stacks-core-image-from (a_15)
  (let* ((s_16 a_15))
    (scalpello-stacks-core-image-from-parts (scalpello-stacks-core--split s_16 ":"))))

(defun scalpello-stacks-core-health-steady (a_17 a_18)
  (let* ((s_19 a_17) (s_20 a_18))
    (scalpello-stacks-core--health-steady/match2122
      s_19
      s_20
      (scalpello-stacks-core-Steady.presence s_19))))

(defun scalpello-stacks-core-health-one-shot (a_21 a_22)
  (let* ((s_23 a_21) (s_24 a_22))
    (scalpello-stacks-core--health-one-shot/match2153
      s_23
      s_24
      (scalpello-stacks-core-LastRun.outcome s_24))))

(defun scalpello-stacks-core-health-by-kind (a_25 a_26 a_27)
  (cond
    ((and (consp a_25) (eq (car a_25) 'service))
      (let* ((s_28 a_26) (s_29 a_27)) (scalpello-stacks-core-health-steady s_28 s_29)))
    ((and (consp a_25) (eq (car a_25) 'worker))
      (let* ((s_30 a_26) (s_31 a_27)) (scalpello-stacks-core-health-steady s_30 s_31)))
    ((and (consp a_25) (eq (car a_25) 'job))
      (let* ((s_32 a_26) (s_33 a_27)) (scalpello-stacks-core-health-one-shot s_32 s_33)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-core-health (a_34)
  (let* ((s_35 a_34))
    (if (scalpello-stacks-core-Component.synced s_35)
      (scalpello-stacks-core-health-by-kind
        (scalpello-stacks-core-Component.kind s_35)
        (scalpello-stacks-core-Component.declared s_35)
        (scalpello-stacks-core-Component.observed s_35))
      (list 'unsynced))))

(defun scalpello-stacks-core-minimum (a_36 a_37)
  (cond
    ((and (consp a_36) (eq (car a_36) 'production) (consp a_37) (eq (car a_37) 'service)) 2)
    ((and (consp a_36) (eq (car a_36) 'production) (consp a_37) (eq (car a_37) 'worker)) 1)
    (t 0)))

(defun scalpello-stacks-core-presence-allowed? (a_40 a_41)
  (cond
    ((and (consp a_41) (eq (car a_41) 'active))
      (let* ((s_42 a_40) (s_43 (nth 1 a_41))) (scalpello-stacks-core--≤? s_42 s_43)))
    ((and (consp a_41) (eq (car a_41) 'paused))
      (let* ((s_45 (nth 1 a_41)))
        (scalpello-stacks-core--not (scalpello-stacks-core--same? s_45 ""))))
    (t (error "bottega: presence-allowed? has no case for these arguments"))))

(defun scalpello-stacks-core-allowed? (a_46 a_47 a_48)
  (cond
    ((and (consp a_47) (eq (car a_47) 'service))
      (let* ((s_49 a_46) (s_50 a_48))
        (scalpello-stacks-core-presence-allowed?
          (scalpello-stacks-core-minimum s_49 (list 'service))
          (scalpello-stacks-core-Steady.presence s_50))))
    ((and (consp a_47) (eq (car a_47) 'worker))
      (let* ((s_51 a_46) (s_52 a_48))
        (scalpello-stacks-core-presence-allowed?
          (scalpello-stacks-core-minimum s_51 (list 'worker))
          (scalpello-stacks-core-Steady.presence s_52))))
    ((and (consp a_47) (eq (car a_47) 'job)) t)
    (t (error "bottega: allowed? has no case for these arguments"))))

(defun scalpello-stacks-core-change? (a_55 a_56 a_57)
  (let* ((s_58 a_55) (s_59 a_56) (s_60 a_57))
    (scalpello-stacks-core--decide
      (scalpello-stacks-core-allowed? s_58 s_59 s_60)
      (lambda (yes_61) (list (list 'change s_58 s_59 s_60 yes_61)))
      (lambda (_x_62) nil))))

(defun scalpello-stacks-core-rule (a_63 a_64)
  (let* ((s_65 a_63) (s_66 a_64))
    (scalpello-stacks-core--concat
      "at least "
      (scalpello-stacks-core--concat
        (scalpello-stacks-core--show (scalpello-stacks-core-minimum s_65 s_66))
        " replicas are needed here; to go below, declare a pause, with its reason"))))

(defun scalpello-stacks-core-declared-active? (a_67 a_68)
  (cond
    ((and (consp a_67) (eq (car a_67) 'service))
      (let* ((s_69 a_68))
        (scalpello-stacks-core--declared-active?/match2439
          s_69
          (list 'service)
          (scalpello-stacks-core-Steady.presence s_69))))
    ((and (consp a_67) (eq (car a_67) 'worker))
      (let* ((s_70 a_68))
        (scalpello-stacks-core--declared-active?/match2452
          s_70
          (list 'worker)
          (scalpello-stacks-core-Steady.presence s_70))))
    ((and (consp a_67) (eq (car a_67) 'job))
      (let* ((s_71 a_68))
        (scalpello-stacks-core--declared-active?/match2465
          s_71
          (list 'job)
          (scalpello-stacks-core-OneShot.pause s_71))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-core-observed-alive? (a_72 a_73)
  (cond
    ((and (consp a_72) (eq (car a_72) 'service))
      (let* ((s_74 a_73)) (scalpello-stacks-core--≤? 1 (scalpello-stacks-core-Live.ready s_74))))
    ((and (consp a_72) (eq (car a_72) 'worker))
      (let* ((s_75 a_73)) (scalpello-stacks-core--≤? 1 (scalpello-stacks-core-Live.ready s_75))))
    ((and (consp a_72) (eq (car a_72) 'job))
      (let* ((s_76 a_73))
        (scalpello-stacks-core--observed-alive?/match2490
          s_76
          (list 'job)
          (scalpello-stacks-core-LastRun.outcome s_76))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-core-pledged? (a_77)
  (let* ((s_78 a_77))
    (scalpello-stacks-core-declared-active?
      (scalpello-stacks-core-Component.kind s_78)
      (scalpello-stacks-core-Component.declared s_78))))

(defun scalpello-stacks-core-kept? (a_79)
  (let* ((s_80 a_79))
    (scalpello-stacks-core-observed-alive?
      (scalpello-stacks-core-Component.kind s_80)
      (scalpello-stacks-core-Component.observed s_80))))

(defun scalpello-stacks-core-among-these? (a_81 a_82 a_83)
  (cond
    ((null a_83) nil)
    ((consp a_83)
      (let* ((s_86 a_81) (s_87 a_82) (s_88 (car a_83)) (s_89 (cdr a_83)))
        (scalpello-stacks-core--or
          (scalpello-stacks-core--and
            (scalpello-stacks-core--same? s_87 (scalpello-stacks-core-Component.name s_88))
            (funcall s_86 s_88))
          (scalpello-stacks-core-among-these? s_86 s_87 s_89))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-core-production? (a_90)
  (cond
    ((and (consp a_90) (eq (car a_90) 'production)) t)
    ((and (consp a_90) (eq (car a_90) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-core-somewhere? (a_91 a_92 a_93)
  (cond
    ((null a_93) nil)
    ((consp a_93)
      (let* ((s_96 a_91) (s_97 a_92) (s_98 (car a_93)) (s_99 (cdr a_93)))
        (scalpello-stacks-core--or
          (scalpello-stacks-core--and
            (scalpello-stacks-core-production?
              (scalpello-stacks-core-Placement.environment s_98))
            (scalpello-stacks-core-among-these?
              s_96
              s_97
              (scalpello-stacks-core-Placement.components s_98)))
          (scalpello-stacks-core-somewhere? s_96 s_97 s_99))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-core-keeping (a_100 a_101 a_102)
  (cond
    (a_100 (let* ((s_103 a_101) (s_104 a_102)) (cons s_103 s_104)))
    ((not a_100) (let* ((s_106 a_102)) s_106))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-core-missing (a_107 a_108 a_109)
  (cond
    ((null a_108) nil)
    ((consp a_108)
      (let* ((s_112 a_107) (s_113 (car a_108)) (s_114 (cdr a_108)) (s_115 a_109))
        (scalpello-stacks-core-keeping
          (scalpello-stacks-core--not (scalpello-stacks-core-somewhere? s_112 s_113 s_115))
          s_113
          (scalpello-stacks-core-missing s_112 s_114 s_115))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-core-enumerate (a_116)
  (cond
    ((null a_116) "")
    ((and (consp a_116) (null (cdr a_116))) (let* ((s_117 (car a_116))) s_117))
    ((consp a_116)
      (let* ((s_118 (car a_116)) (s_119 (cdr a_116)))
        (scalpello-stacks-core--concat
          s_118
          (scalpello-stacks-core--concat ", " (scalpello-stacks-core-enumerate s_119)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-core-warning-from (a_120 a_121 a_122)
  (cond
    ((and (null a_121) (null a_122)) nil)
    ((consp a_121)
      (let* ((s_124 a_120) (s_125 (car a_121)) (s_126 (cdr a_121)))
        (cons
          (scalpello-stacks-core--concat
            "does not undertake «"
            (scalpello-stacks-core--concat
              s_124
              (scalpello-stacks-core--concat
                "»: paused "
                (scalpello-stacks-core-enumerate (cons s_125 s_126)))))
          nil)))
    ((and (null a_121) (consp a_122))
      (let* ((s_128 a_120) (s_129 (car a_122)) (s_130 (cdr a_122)))
        (cons
          (scalpello-stacks-core--concat
            "does not deliver «"
            (scalpello-stacks-core--concat
              s_128
              (scalpello-stacks-core--concat
                "»: not answering "
                (scalpello-stacks-core-enumerate (cons s_129 s_130)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-core-warnings-of (a_131 a_132)
  (cond
    ((null a_131) nil)
    ((consp a_131)
      (let* ((s_134 (car a_131)) (s_135 (cdr a_131)) (s_136 a_132))
        (scalpello-stacks-core--++
          (scalpello-stacks-core-warning-from
            (scalpello-stacks-core--Pledge.name s_134)
            (scalpello-stacks-core-missing
              (lambda (a_137) (scalpello-stacks-core-pledged? a_137))
              (scalpello-stacks-core--Pledge.requires s_134)
              s_136)
            (scalpello-stacks-core-missing
              (lambda (a_138) (scalpello-stacks-core-kept? a_138))
              (scalpello-stacks-core--Pledge.requires s_134)
              s_136))
          (scalpello-stacks-core-warnings-of s_135 s_136))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-core-warnings (a_139)
  (let* ((s_140 a_139))
    (scalpello-stacks-core-warnings-of
      (scalpello-stacks-core-Stack.pledges s_140)
      (scalpello-stacks-core-Stack.placements s_140))))

(defun scalpello-stacks-core-aspect-name (a_141)
  (cond
    ((and (consp a_141) (eq (car a_141) 'the-image)) "the image")
    ((and (consp a_141) (eq (car a_141) 'the-replicas)) "the replicas")
    ((and (consp a_141) (eq (car a_141) 'the-pause)) "the pause")
    (t (error "bottega: aspect-name has no case for these arguments"))))

(defun scalpello-stacks-core-same-aspect? (a_142 a_143)
  (cond
    ((and (consp a_142) (eq (car a_142) 'the-image) (consp a_143) (eq (car a_143) 'the-image))
      t)
    ((and (consp a_142) (eq (car a_142) 'the-replicas) (consp a_143) (eq (car a_143) 'the-replicas))
      t)
    ((and (consp a_142) (eq (car a_142) 'the-pause) (consp a_143) (eq (car a_143) 'the-pause))
      t)
    (t nil)))

(defun scalpello-stacks-core-writable (a_146 a_147)
  (cond
    ((and (consp a_147) (eq (car a_147) 'service))
      (let* ((s_148 a_146)) (scalpello-stacks-core-Capabilities.of-service s_148)))
    ((and (consp a_147) (eq (car a_147) 'worker))
      (let* ((s_149 a_146)) (scalpello-stacks-core-Capabilities.of-worker s_149)))
    ((and (consp a_147) (eq (car a_147) 'job))
      (let* ((s_150 a_146)) (scalpello-stacks-core-Capabilities.of-job s_150)))
    (t (error "bottega: writable has no case for these arguments"))))

(defun scalpello-stacks-core-add-if (a_151 a_152 a_153)
  (cond
    (a_151 (let* ((s_154 a_152) (s_155 a_153)) (cons s_154 s_155)))
    ((not a_151) (let* ((s_157 a_153)) s_157))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-core-presence-touched (a_158 a_159)
  (cond
    ((and (consp a_158) (eq (car a_158) 'active) (consp a_159) (eq (car a_159) 'active))
      (let* ((s_160 (nth 1 a_158)) (s_161 (nth 1 a_159)))
        (scalpello-stacks-core-add-if
          (scalpello-stacks-core--not (scalpello-stacks-core--nat=? s_160 s_161))
          (list 'the-replicas)
          nil)))
    ((and (consp a_158) (eq (car a_158) 'paused) (consp a_159) (eq (car a_159) 'paused))
      (let* ((s_162 (nth 1 a_158)) (s_163 (nth 1 a_159)))
        (scalpello-stacks-core-add-if
          (scalpello-stacks-core--not (scalpello-stacks-core--same? s_162 s_163))
          (list 'the-pause)
          nil)))
    ((and (consp a_158) (eq (car a_158) 'active) (consp a_159) (eq (car a_159) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_158) (eq (car a_158) 'paused) (consp a_159) (eq (car a_159) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-core-same-image? (a_168 a_169)
  (let* ((s_170 a_168) (s_171 a_169))
    (scalpello-stacks-core--same?
      (scalpello-stacks-core-image-text s_170)
      (scalpello-stacks-core-image-text s_171))))

(defun scalpello-stacks-core-touched-steady (a_172 a_173)
  (let* ((s_174 a_172) (s_175 a_173))
    (scalpello-stacks-core-add-if
      (scalpello-stacks-core--not
        (scalpello-stacks-core-same-image?
          (scalpello-stacks-core-Steady.image s_174)
          (scalpello-stacks-core-Steady.image s_175)))
      (list 'the-image)
      (scalpello-stacks-core-presence-touched
        (scalpello-stacks-core-Steady.presence s_174)
        (scalpello-stacks-core-Steady.presence s_175)))))

(defun scalpello-stacks-core-same-pause? (a_176 a_177)
  (cond
    ((and (null a_176) (null a_177)) t)
    ((and (consp a_176) (consp a_177))
      (let* ((s_178 (car a_176)) (s_179 (car a_177)))
        (scalpello-stacks-core--same? s_178 s_179)))
    (t nil)))

(defun scalpello-stacks-core-touched-one-shot (a_182 a_183)
  (let* ((s_184 a_182) (s_185 a_183))
    (scalpello-stacks-core-add-if
      (scalpello-stacks-core--not
        (scalpello-stacks-core-same-image?
          (scalpello-stacks-core-OneShot.image s_184)
          (scalpello-stacks-core-OneShot.image s_185)))
      (list 'the-image)
      (scalpello-stacks-core-add-if
        (scalpello-stacks-core--not
          (scalpello-stacks-core-same-pause?
            (scalpello-stacks-core-OneShot.pause s_184)
            (scalpello-stacks-core-OneShot.pause s_185)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-core-touched (a_186 a_187 a_188)
  (cond
    ((and (consp a_186) (eq (car a_186) 'service))
      (let* ((s_189 a_187) (s_190 a_188)) (scalpello-stacks-core-touched-steady s_189 s_190)))
    ((and (consp a_186) (eq (car a_186) 'worker))
      (let* ((s_191 a_187) (s_192 a_188)) (scalpello-stacks-core-touched-steady s_191 s_192)))
    ((and (consp a_186) (eq (car a_186) 'job))
      (let* ((s_193 a_187) (s_194 a_188)) (scalpello-stacks-core-touched-one-shot s_193 s_194)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-core-among-aspects? (a_195 a_196)
  (cond
    ((null a_196) nil)
    ((consp a_196)
      (let* ((s_198 a_195) (s_199 (car a_196)) (s_200 (cdr a_196)))
        (scalpello-stacks-core--or
          (scalpello-stacks-core-same-aspect? s_198 s_199)
          (scalpello-stacks-core-among-aspects? s_198 s_200))))
    (t (error "bottega: among-aspects? has no case for these arguments"))))

(defun scalpello-stacks-core-beyond-capabilities (a_201 a_202 a_203 a_204)
  (let* ((s_205 a_201) (s_206 a_202) (s_207 a_203) (s_208 a_204))
    (scalpello-stacks-core--filter
      (lambda (x_209)
        (scalpello-stacks-core--not
          (scalpello-stacks-core-among-aspects?
            x_209
            (scalpello-stacks-core-writable s_205 s_206))))
      (scalpello-stacks-core-touched s_206 s_207 s_208))))

(defun scalpello-stacks-core-empty? (a_210)
  (cond
    ((null a_210) t)
    ((consp a_210) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-core-expressible? (a_213 a_214 a_215 a_216)
  (let* ((s_217 a_213) (s_218 a_214) (s_219 a_215) (s_220 a_216))
    (scalpello-stacks-core-empty?
      (scalpello-stacks-core-beyond-capabilities s_217 s_218 s_219 s_220))))

(defun scalpello-stacks-core-aspect-names (a_221)
  (cond
    ((null a_221) "")
    ((and (consp a_221) (null (cdr a_221)))
      (let* ((s_222 (car a_221))) (scalpello-stacks-core-aspect-name s_222)))
    ((consp a_221)
      (let* ((s_223 (car a_221)) (s_224 (cdr a_221)))
        (scalpello-stacks-core--concat
          (scalpello-stacks-core-aspect-name s_223)
          (scalpello-stacks-core--concat ", " (scalpello-stacks-core-aspect-names s_224)))))
    (t (error "bottega: aspect-names has no case for these arguments"))))

(defun scalpello-stacks-core-verdict-on (a_225 a_226 a_227)
  (cond
    ((not a_225) (let* ((s_228 a_226)) (list 'forbidden s_228)))
    ((and a_225 (null a_227)) (list 'permitted))
    ((and a_225 (consp a_227))
      (let* ((s_232 (car a_227)) (s_233 (cdr a_227)))
        (list
          'inexpressible
          (scalpello-stacks-core--concat
            "this repository cannot declare: "
            (scalpello-stacks-core-aspect-names (cons s_232 s_233))))))
    (t (error "bottega: verdict-on has no case for these arguments"))))

(defun scalpello-stacks-core-judge (a_234 a_235 a_236 a_237 a_238)
  (let* ((s_239 a_234) (s_240 a_235) (s_241 a_236) (s_242 a_237) (s_243 a_238))
    (scalpello-stacks-core-verdict-on
      (scalpello-stacks-core-allowed? s_240 s_241 s_243)
      (scalpello-stacks-core-rule s_240 s_241)
      (scalpello-stacks-core-beyond-capabilities s_239 s_241 s_242 s_243))))

(defun scalpello-stacks-core-image-read (a_244 a_245)
  (cond
    ((consp a_245) (let* ((s_247 (car a_245))) (list 'read s_247)))
    ((null a_245)
      (let* ((s_248 a_244))
        (list
          'unreadable
          (scalpello-stacks-core--concat
            "«"
            (scalpello-stacks-core--concat
              s_248
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-core-with-presence (a_249 a_250)
  (cond
    ((and (consp a_249) (eq (car a_249) 'read))
      (let* ((s_251 (nth 1 a_249)) (s_252 a_250)) (list 'read (list 'steady s_251 s_252))))
    ((and (consp a_249) (eq (car a_249) 'unreadable))
      (let* ((s_253 (nth 1 a_249))) (list 'unreadable s_253)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-core-steady-from (a_255)
  (cond
    ((and (consp a_255) (eq (car a_255) 'cell) (consp (nth 1 a_255)) (eq (car (nth 1 a_255)) 'text) (consp (nth 2 a_255)) (eq (car (nth 2 a_255)) 'cell) (consp (nth 1 (nth 2 a_255))) (eq (car (nth 1 (nth 2 a_255))) 'number) (consp (nth 2 (nth 2 a_255))) (eq (car (nth 2 (nth 2 a_255))) 'none))
      (let* ((s_256 (nth 1 (nth 1 a_255))) (s_257 (nth 1 (nth 1 (nth 2 a_255)))))
        (scalpello-stacks-core-with-presence
          (scalpello-stacks-core-image-read s_256 (scalpello-stacks-core-image-from s_256))
          (list 'active s_257))))
    ((and (consp a_255) (eq (car a_255) 'cell) (consp (nth 1 a_255)) (eq (car (nth 1 a_255)) 'text) (consp (nth 2 a_255)) (eq (car (nth 2 a_255)) 'cell) (consp (nth 1 (nth 2 a_255))) (eq (car (nth 1 (nth 2 a_255))) 'text) (consp (nth 2 (nth 2 a_255))) (eq (car (nth 2 (nth 2 a_255))) 'none))
      (let* ((s_258 (nth 1 (nth 1 a_255))) (s_259 (nth 1 (nth 1 (nth 2 a_255)))))
        (scalpello-stacks-core-with-presence
          (scalpello-stacks-core-image-read s_258 (scalpello-stacks-core-image-from s_258))
          (list 'paused s_259))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-core-with-pause (a_261 a_262)
  (cond
    ((and (consp a_261) (eq (car a_261) 'read))
      (let* ((s_263 (nth 1 a_261)) (s_264 a_262)) (list 'read (list 'oneShot s_263 s_264))))
    ((and (consp a_261) (eq (car a_261) 'unreadable))
      (let* ((s_265 (nth 1 a_261))) (list 'unreadable s_265)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-core-one-shot-from (a_267)
  (cond
    ((and (consp a_267) (eq (car a_267) 'cell) (consp (nth 1 a_267)) (eq (car (nth 1 a_267)) 'text) (consp (nth 2 a_267)) (eq (car (nth 2 a_267)) 'none))
      (let* ((s_268 (nth 1 (nth 1 a_267))))
        (scalpello-stacks-core-with-pause
          (scalpello-stacks-core-image-read s_268 (scalpello-stacks-core-image-from s_268))
          nil)))
    ((and (consp a_267) (eq (car a_267) 'cell) (consp (nth 1 a_267)) (eq (car (nth 1 a_267)) 'text) (consp (nth 2 a_267)) (eq (car (nth 2 a_267)) 'cell) (consp (nth 1 (nth 2 a_267))) (eq (car (nth 1 (nth 2 a_267))) 'text) (consp (nth 2 (nth 2 a_267))) (eq (car (nth 2 (nth 2 a_267))) 'none))
      (let* ((s_269 (nth 1 (nth 1 a_267))) (s_270 (nth 1 (nth 1 (nth 2 a_267)))))
        (scalpello-stacks-core-with-pause
          (scalpello-stacks-core-image-read s_269 (scalpello-stacks-core-image-from s_269))
          (list s_270))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-core-declared-from (a_272 a_273)
  (cond
    ((and (consp a_272) (eq (car a_272) 'service))
      (let* ((s_274 a_273)) (scalpello-stacks-core-steady-from s_274)))
    ((and (consp a_272) (eq (car a_272) 'worker))
      (let* ((s_275 a_273)) (scalpello-stacks-core-steady-from s_275)))
    ((and (consp a_272) (eq (car a_272) 'job))
      (let* ((s_276 a_273)) (scalpello-stacks-core-one-shot-from s_276)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-core-live-from (a_277)
  (cond
    ((and (consp a_277) (eq (car a_277) 'cell) (consp (nth 1 a_277)) (eq (car (nth 1 a_277)) 'number) (consp (nth 2 a_277)) (eq (car (nth 2 a_277)) 'cell) (consp (nth 1 (nth 2 a_277))) (eq (car (nth 1 (nth 2 a_277))) 'text) (consp (nth 2 (nth 2 a_277))) (eq (car (nth 2 (nth 2 a_277))) 'none))
      (let* ((s_278 (nth 1 (nth 1 a_277))) (s_279 (nth 1 (nth 1 (nth 2 a_277)))))
        (list 'read (list 'live s_278 s_279))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-core-outcome-from (a_281)
  (let* ((s_282 a_281))
    (if (scalpello-stacks-core--same? s_282 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-core--same? s_282 "failed")
        (list 'failed)
        (if (scalpello-stacks-core--same? s_282 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-core-last-run-from (a_283)
  (cond
    ((and (consp a_283) (eq (car a_283) 'cell) (consp (nth 1 a_283)) (eq (car (nth 1 a_283)) 'text) (consp (nth 2 a_283)) (eq (car (nth 2 a_283)) 'cell) (consp (nth 1 (nth 2 a_283))) (eq (car (nth 1 (nth 2 a_283))) 'text) (consp (nth 2 (nth 2 a_283))) (eq (car (nth 2 (nth 2 a_283))) 'none))
      (let* ((s_284 (nth 1 (nth 1 a_283))) (s_285 (nth 1 (nth 1 (nth 2 a_283)))))
        (list 'read (list 'lastRun (scalpello-stacks-core-outcome-from s_284) s_285))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-core-observed-from (a_287 a_288)
  (cond
    ((and (consp a_287) (eq (car a_287) 'service))
      (let* ((s_289 a_288)) (scalpello-stacks-core-live-from s_289)))
    ((and (consp a_287) (eq (car a_287) 'worker))
      (let* ((s_290 a_288)) (scalpello-stacks-core-live-from s_290)))
    ((and (consp a_287) (eq (car a_287) 'job))
      (let* ((s_291 a_288)) (scalpello-stacks-core-last-run-from s_291)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-core-kind-from (a_292)
  (let* ((s_293 a_292))
    (if (scalpello-stacks-core--same? s_293 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-core--same? s_293 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-core--same? s_293 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-core--concat
              "«"
              (scalpello-stacks-core--concat s_293 "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-core-component-read (a_294 a_295 a_296 a_297 a_298)
  (cond
    ((and (consp a_296) (eq (car a_296) 'read) (consp a_297) (eq (car a_297) 'read) (consp a_298) (eq (car a_298) 'read))
      (let* ((s_299 a_294) (s_300 a_295) (s_301 (nth 1 a_296)) (s_302 (nth 1 a_297)) (s_303 (nth 1 a_298)))
        (list
          'read
          (list
            'component
            s_299
            s_300
            s_301
            (scalpello-stacks-core-empty? (scalpello-stacks-core-touched s_300 s_301 s_302))
            s_303))))
    ((and (consp a_296) (eq (car a_296) 'unreadable))
      (let* ((s_304 a_294) (s_306 (nth 1 a_296)))
        (list
          'unreadable
          (scalpello-stacks-core--concat
            s_304
            (scalpello-stacks-core--concat ", in git: " s_306)))))
    ((and (consp a_297) (eq (car a_297) 'unreadable))
      (let* ((s_309 a_294) (s_312 (nth 1 a_297)))
        (list
          'unreadable
          (scalpello-stacks-core--concat
            s_309
            (scalpello-stacks-core--concat ", on the cluster: " s_312)))))
    ((and (consp a_298) (eq (car a_298) 'unreadable))
      (let* ((s_314 a_294) (s_318 (nth 1 a_298)))
        (list
          'unreadable
          (scalpello-stacks-core--concat
            s_314
            (scalpello-stacks-core--concat ", observed: " s_318)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-core-of-kind (a_319 a_320 a_321 a_322 a_323)
  (cond
    ((and (consp a_320) (eq (car a_320) 'unreadable))
      (let* ((s_324 a_319) (s_325 (nth 1 a_320)))
        (list
          'unreadable
          (scalpello-stacks-core--concat s_324 (scalpello-stacks-core--concat ": " s_325)))))
    ((and (consp a_320) (eq (car a_320) 'read))
      (let* ((s_329 a_319) (s_330 (nth 1 a_320)) (s_331 a_321) (s_332 a_322) (s_333 a_323))
        (scalpello-stacks-core-component-read
          s_329
          s_330
          (scalpello-stacks-core-declared-from s_330 s_331)
          (scalpello-stacks-core-declared-from s_330 s_332)
          (scalpello-stacks-core-observed-from s_330 s_333))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-core-read-component (a_334 a_335 a_336 a_337 a_338)
  (let* ((s_339 a_334) (s_340 a_335) (s_341 a_336) (s_342 a_337) (s_343 a_338))
    (scalpello-stacks-core-of-kind
      s_339
      (scalpello-stacks-core-kind-from s_340)
      s_341
      s_342
      s_343)))

(defun scalpello-stacks-core-health-in-words (a_344)
  (let* ((s_345 a_344))
    (scalpello-stacks-core--health-in-words/match3679
      s_345
      (scalpello-stacks-core-health s_345))))

(defun scalpello-stacks-core-environment-from (a_346)
  (let* ((s_347 a_346))
    (if (scalpello-stacks-core--same? s_347 "production") (list 'production) (list 'staging))))

(defun scalpello-stacks-core-on-cluster (a_348 a_349 a_350)
  (let* ((s_351 a_348) (s_352 a_349) (s_353 a_350))
    (list 'placement s_351 (scalpello-stacks-core-environment-from s_352) s_353)))

(defun scalpello-stacks-core-pledge-of (a_354 a_355)
  (let* ((s_356 a_354) (s_357 a_355)) (list 'pledge s_356 s_357)))

(defun scalpello-stacks-core-stack-of (a_358 a_359 a_360)
  (let* ((s_361 a_358) (s_362 a_359) (s_363 a_360)) (list 'stack s_361 s_362 s_363)))

(defun scalpello-stacks-core-aspect-from (a_364)
  (let* ((s_365 a_364))
    (if (scalpello-stacks-core--same? s_365 "image")
      (cons (list 'the-image) nil)
      (if (scalpello-stacks-core--same? s_365 "replicas")
        (cons (list 'the-replicas) nil)
        (if (scalpello-stacks-core--same? s_365 "pause") (cons (list 'the-pause) nil) nil)))))

(defun scalpello-stacks-core-aspects-from (a_366)
  (cond
    ((null a_366) nil)
    ((consp a_366)
      (let* ((s_367 (car a_366)) (s_368 (cdr a_366)))
        (scalpello-stacks-core--++
          (scalpello-stacks-core-aspect-from s_367)
          (scalpello-stacks-core-aspects-from s_368))))
    (t (error "bottega: aspects-from has no case for these arguments"))))

(defun scalpello-stacks-core-capabilities-of (a_369 a_370 a_371)
  (let* ((s_372 a_369) (s_373 a_370) (s_374 a_371))
    (list
      'capabilities
      (scalpello-stacks-core-aspects-from s_372)
      (scalpello-stacks-core-aspects-from s_373)
      (scalpello-stacks-core-aspects-from s_374))))

(defun scalpello-stacks-core-verdict-read (a_375 a_376 a_377 a_378 a_379)
  (cond
    ((and (consp a_378) (eq (car a_378) 'read) (consp a_379) (eq (car a_379) 'read))
      (let* ((s_380 a_375) (s_381 a_376) (s_382 a_377) (s_383 (nth 1 a_378)) (s_384 (nth 1 a_379)))
        (scalpello-stacks-core-judge s_380 s_381 s_382 s_383 s_384)))
    ((and (consp a_379) (eq (car a_379) 'unreadable))
      (let* ((s_389 (nth 1 a_379))) (list 'forbidden s_389)))
    ((and (consp a_378) (eq (car a_378) 'unreadable))
      (let* ((s_393 (nth 1 a_378)))
        (list
          'forbidden
          (scalpello-stacks-core--concat "what is there now cannot be read: " s_393))))
    (t (error "bottega: verdict-read has no case for these arguments"))))

(defun scalpello-stacks-core-verdict-of-kind (a_395 a_396 a_397 a_398 a_399)
  (cond
    ((and (consp a_397) (eq (car a_397) 'unreadable))
      (let* ((s_402 (nth 1 a_397))) (list 'forbidden s_402)))
    ((and (consp a_397) (eq (car a_397) 'read))
      (let* ((s_405 a_395) (s_406 a_396) (s_407 (nth 1 a_397)) (s_408 a_398) (s_409 a_399))
        (scalpello-stacks-core-verdict-read
          s_405
          s_406
          s_407
          (scalpello-stacks-core-declared-from s_407 s_408)
          (scalpello-stacks-core-declared-from s_407 s_409))))
    (t (error "bottega: verdict-of-kind has no case for these arguments"))))

(defun scalpello-stacks-core-judge-data (a_410 a_411 a_412 a_413 a_414)
  (let* ((s_415 a_410) (s_416 a_411) (s_417 a_412) (s_418 a_413) (s_419 a_414))
    (scalpello-stacks-core-verdict-of-kind
      s_415
      (scalpello-stacks-core-environment-from s_416)
      (scalpello-stacks-core-kind-from s_417)
      s_418
      s_419)))

(defun scalpello-stacks-core-api-142 () (list 'image "api" "1.4.2" (list 'tt)))

(defun scalpello-stacks-core-checkout-20 () (list 'image "checkout" "2.0" (list 'tt)))

(defun scalpello-stacks-core-api-on (a_420 a_421)
  (let* ((s_422 a_420) (s_423 a_421))
    (list
      'component
      "api"
      (list 'service)
      (list 'steady (scalpello-stacks-core-api-142) s_422)
      t
      (list 'live s_423 "api:1.4.2"))))

(defun scalpello-stacks-core-checkout-on (a_424 a_425)
  (let* ((s_426 a_424) (s_427 a_425))
    (list
      'component
      "checkout"
      (list 'service)
      (list 'steady (scalpello-stacks-core-checkout-20) s_426)
      t
      (list 'live s_427 "checkout:2.0"))))

(defun scalpello-stacks-core-shop (a_428 a_429 a_430 a_431)
  (let* ((s_432 a_428) (s_433 a_429) (s_434 a_430) (s_435 a_431))
    (list
      'stack
      "shop"
      (cons (list 'pledge "sell" (cons "api" (cons "checkout" nil))) nil)
      (cons
        (list
          'placement
          "prod-eu"
          (list 'production)
          (cons
            (scalpello-stacks-core-api-on (list 'active 3) 3)
            (cons (scalpello-stacks-core-checkout-on s_432 s_433) nil)))
        (cons
          (list
            'placement
            "prod-us"
            (list 'production)
            (cons
              (scalpello-stacks-core-api-on (list 'active 3) 3)
              (cons (scalpello-stacks-core-checkout-on s_434 s_435) nil)))
          nil)))))

(defun scalpello-stacks-core-plain-helm ()
  (list
    'capabilities
    (cons (list 'the-image) (cons (list 'the-replicas) nil))
    (cons (list 'the-image) (cons (list 'the-replicas) nil))
    (cons (list 'the-image) nil)))

(defun scalpello-stacks-core-in-house ()
  (list
    'capabilities
    (cons (list 'the-image) (cons (list 'the-replicas) (cons (list 'the-pause) nil)))
    (cons (list 'the-image) (cons (list 'the-replicas) (cons (list 'the-pause) nil)))
    (cons (list 'the-image) (cons (list 'the-pause) nil))))

(defun scalpello-stacks-core-three-replicas ()
  (list 'cell (list 'text "api:1.4.2") (list 'cell (list 'number 3) (list 'none))))

(defun scalpello-stacks-core-one-replica ()
  (list 'cell (list 'text "api:1.4.2") (list 'cell (list 'number 1) (list 'none))))

(defun scalpello-stacks-core-with-latest ()
  (list 'cell (list 'text "api:latest") (list 'cell (list 'number 3) (list 'none))))

(defun scalpello-stacks-core-Aspect.name (a_436)
  (cond
    ((and (consp a_436) (eq (car a_436) 'the-image)) "the-image")
    ((and (consp a_436) (eq (car a_436) 'the-replicas)) "the-replicas")
    ((and (consp a_436) (eq (car a_436) 'the-pause)) "the-pause")
    (t (error "bottega: Aspect.name has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-job (a_437)
  (cond
    ((and (consp a_437) (eq (car a_437) 'capabilities)) (let* ((s_440 (nth 3 a_437))) s_440))
    (t (error "bottega: Capabilities.of-job has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-service (a_441)
  (cond
    ((and (consp a_441) (eq (car a_441) 'capabilities)) (let* ((s_442 (nth 1 a_441))) s_442))
    (t (error "bottega: Capabilities.of-service has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-worker (a_445)
  (cond
    ((and (consp a_445) (eq (car a_445) 'capabilities)) (let* ((s_447 (nth 2 a_445))) s_447))
    (t (error "bottega: Capabilities.of-worker has no case for these arguments"))))

(defun scalpello-stacks-core-Change.new (_a_449 _a_450 a_451)
  (cond
    ((and (consp a_451) (eq (car a_451) 'change)) (let* ((s_454 (nth 3 a_451))) s_454))
    (t (error "bottega: Change.new has no case for these arguments"))))

(defun scalpello-stacks-core-Component.declared (a_456)
  (cond
    ((and (consp a_456) (eq (car a_456) 'component)) (let* ((s_459 (nth 3 a_456))) s_459))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-core-Component.kind (a_462)
  (cond
    ((and (consp a_462) (eq (car a_462) 'component)) (let* ((s_464 (nth 2 a_462))) s_464))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-core-Component.name (a_468)
  (cond
    ((and (consp a_468) (eq (car a_468) 'component)) (let* ((s_469 (nth 1 a_468))) s_469))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-core-Component.observed (a_474)
  (cond
    ((and (consp a_474) (eq (car a_474) 'component)) (let* ((s_479 (nth 5 a_474))) s_479))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-core-Component.synced (a_480)
  (cond
    ((and (consp a_480) (eq (car a_480) 'component)) (let* ((s_484 (nth 4 a_480))) s_484))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-core-Environment.name (a_486)
  (cond
    ((and (consp a_486) (eq (car a_486) 'production)) "production")
    ((and (consp a_486) (eq (car a_486) 'staging)) "staging")
    (t (error "bottega: Environment.name has no case for these arguments"))))

(defun scalpello-stacks-core-Health.name (a_487)
  (cond
    ((and (consp a_487) (eq (car a_487) 'aligned)) "aligned")
    ((and (consp a_487) (eq (car a_487) 'resting)) "resting")
    ((and (consp a_487) (eq (car a_487) 'unsynced)) "unsynced")
    ((and (consp a_487) (eq (car a_487) 'converging)) "converging")
    ((and (consp a_487) (eq (car a_487) 'broken)) "broken")
    (t (error "bottega: Health.name has no case for these arguments"))))

(defun scalpello-stacks-core-Image.name (a_488)
  (cond
    ((and (consp a_488) (eq (car a_488) 'image)) (let* ((s_489 (nth 1 a_488))) s_489))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-core-Image.version (a_492)
  (cond
    ((and (consp a_492) (eq (car a_492) 'image)) (let* ((s_494 (nth 2 a_492))) s_494))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-core-Kind.name (a_496)
  (cond
    ((and (consp a_496) (eq (car a_496) 'service)) "service")
    ((and (consp a_496) (eq (car a_496) 'worker)) "worker")
    ((and (consp a_496) (eq (car a_496) 'job)) "job")
    (t (error "bottega: Kind.name has no case for these arguments"))))

(defun scalpello-stacks-core-LastRun.image (a_497)
  (cond
    ((and (consp a_497) (eq (car a_497) 'lastRun)) (let* ((s_499 (nth 2 a_497))) s_499))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-core-LastRun.outcome (a_500)
  (cond
    ((and (consp a_500) (eq (car a_500) 'lastRun)) (let* ((s_501 (nth 1 a_500))) s_501))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-core-Live.image (a_503)
  (cond
    ((and (consp a_503) (eq (car a_503) 'live)) (let* ((s_505 (nth 2 a_503))) s_505))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-core-Live.ready (a_506)
  (cond
    ((and (consp a_506) (eq (car a_506) 'live)) (let* ((s_507 (nth 1 a_506))) s_507))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-core-OneShot.image (a_509)
  (cond
    ((and (consp a_509) (eq (car a_509) 'oneShot)) (let* ((s_510 (nth 1 a_509))) s_510))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-core-OneShot.pause (a_512)
  (cond
    ((and (consp a_512) (eq (car a_512) 'oneShot)) (let* ((s_514 (nth 2 a_512))) s_514))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-core-Outcome.name (a_515)
  (cond
    ((and (consp a_515) (eq (car a_515) 'never-ran)) "never-ran")
    ((and (consp a_515) (eq (car a_515) 'in-progress)) "in-progress")
    ((and (consp a_515) (eq (car a_515) 'succeeded)) "succeeded")
    ((and (consp a_515) (eq (car a_515) 'failed)) "failed")
    (t (error "bottega: Outcome.name has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.cluster (a_516)
  (cond
    ((and (consp a_516) (eq (car a_516) 'placement)) (let* ((s_517 (nth 1 a_516))) s_517))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.components (a_520)
  (cond
    ((and (consp a_520) (eq (car a_520) 'placement)) (let* ((s_523 (nth 3 a_520))) s_523))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.environment (a_524)
  (cond
    ((and (consp a_524) (eq (car a_524) 'placement)) (let* ((s_526 (nth 2 a_524))) s_526))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.name (a_528)
  (cond
    ((and (consp a_528) (eq (car a_528) 'stack)) (let* ((s_529 (nth 1 a_528))) s_529))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.placements (a_532)
  (cond
    ((and (consp a_532) (eq (car a_532) 'stack)) (let* ((s_535 (nth 3 a_532))) s_535))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.pledges (a_536)
  (cond
    ((and (consp a_536) (eq (car a_536) 'stack)) (let* ((s_538 (nth 2 a_536))) s_538))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-core-Steady.image (a_540)
  (cond
    ((and (consp a_540) (eq (car a_540) 'steady)) (let* ((s_541 (nth 1 a_540))) s_541))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-core-Steady.presence (a_543)
  (cond
    ((and (consp a_543) (eq (car a_543) 'steady)) (let* ((s_545 (nth 2 a_543))) s_545))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-core-Write.change (_a_546 _a_547 _a_548 _a_549 a_550)
  (cond
    ((and (consp a_550) (eq (car a_550) 'write)) (let* ((s_555 (nth 5 a_550))) s_555))
    (t (error "bottega: Write.change has no case for these arguments"))))

(defun scalpello-stacks-core--same? (a_557 a_558)
  (let* ((s_559 a_557) (s_560 a_558))
    (scalpello-stacks-core--not (scalpello-stacks-core--distinct? s_559 s_560))))

(defun scalpello-stacks-core--not (a_561)
  (cond (a_561 nil) ((not a_561) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-core--and (a_562 a_563)
  (cond
    (a_562 (let* ((s_564 a_563)) s_564))
    ((not a_562) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-core--concat (a b) (concat a b))

(defun scalpello-stacks-core--decide (a_568 a_569 a_570)
  (cond
    (a_568 (let* ((s_572 a_569)) (funcall s_572 (list 'tt))))
    ((not a_568) (let* ((s_576 a_570)) (funcall s_576 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-core--health-steady/match2122 (a_579 a_580 a_581)
  (cond
    ((and (consp a_581) (eq (car a_581) 'paused))
      (let* ((s_583 a_580))
        (if (scalpello-stacks-core--nat=? (scalpello-stacks-core-Live.ready s_583) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_581) (eq (car a_581) 'active))
      (let* ((s_585 a_579) (s_586 a_580) (s_587 (nth 1 a_581)))
        (if (scalpello-stacks-core--and (scalpello-stacks-core--nat=? s_587 (scalpello-stacks-core-Live.ready s_586)) (scalpello-stacks-core--same? (scalpello-stacks-core-image-text (scalpello-stacks-core-Steady.image s_585)) (scalpello-stacks-core-Live.image s_586)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match2122 has no case for these arguments"))))

(defun scalpello-stacks-core--health-one-shot/match2153 (a_588 a_589 a_590)
  (cond
    ((and (consp a_590) (eq (car a_590) 'failed)) (list 'broken))
    ((and (consp a_590) (eq (car a_590) 'in-progress)) (list 'converging))
    ((and (consp a_590) (eq (car a_590) 'succeeded))
      (let* ((s_595 a_588) (s_596 a_589))
        (if (scalpello-stacks-core--same? (scalpello-stacks-core-image-text (scalpello-stacks-core-OneShot.image s_595)) (scalpello-stacks-core-LastRun.image s_596))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_590) (eq (car a_590) 'never-ran))
      (let* ((s_597 a_588) (s_598 a_589))
        (scalpello-stacks-core--health-one-shot/match2153/match2164
          s_597
          s_598
          (scalpello-stacks-core-OneShot.pause s_597))))
    (t (error "bottega: health-one-shot/match2153 has no case for these arguments"))))

(defun scalpello-stacks-core--≤? (a_599 a_600) (<= a_599 a_600))

(defun scalpello-stacks-core--show (n) (number-to-string n))

(defun scalpello-stacks-core--declared-active?/match2439 (_a_602 _a_603 a_604)
  (cond
    ((and (consp a_604) (eq (car a_604) 'active))
      (let* ((s_607 (nth 1 a_604))) (scalpello-stacks-core--≤? 1 s_607)))
    ((and (consp a_604) (eq (car a_604) 'paused)) nil)
    (t (error "bottega: declared-active?/match2439 has no case for these arguments"))))

(defun scalpello-stacks-core--declared-active?/match2452 (_a_611 _a_612 a_613)
  (cond
    ((and (consp a_613) (eq (car a_613) 'active))
      (let* ((s_616 (nth 1 a_613))) (scalpello-stacks-core--≤? 1 s_616)))
    ((and (consp a_613) (eq (car a_613) 'paused)) nil)
    (t (error "bottega: declared-active?/match2452 has no case for these arguments"))))

(defun scalpello-stacks-core--declared-active?/match2465 (_a_620 _a_621 a_622)
  (cond
    ((null a_622) t)
    ((consp a_622) nil)
    (t (error "bottega: declared-active?/match2465 has no case for these arguments"))))

(defun scalpello-stacks-core--observed-alive?/match2490 (_a_628 _a_629 a_630)
  (cond ((and (consp a_630) (eq (car a_630) 'failed)) nil) (t t)))

(defun scalpello-stacks-core--or (a_636 a_637)
  (cond
    (a_636 t)
    ((not a_636) (let* ((s_639 a_637)) s_639))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-core--Pledge.name (a_640)
  (cond
    ((and (consp a_640) (eq (car a_640) 'pledge)) (let* ((s_641 (nth 1 a_640))) s_641))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-core--Pledge.requires (a_643)
  (cond
    ((and (consp a_643) (eq (car a_643) 'pledge)) (let* ((s_645 (nth 2 a_643))) s_645))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-core--++ (a_646 a_647)
  (cond
    ((null a_646) (let* ((s_649 a_647)) s_649))
    ((consp a_646)
      (let* ((s_651 (car a_646)) (s_652 (cdr a_646)) (s_653 a_647))
        (cons s_651 (scalpello-stacks-core--++ s_652 s_653))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-core--nat=? (a_654 a_655) (= a_654 a_655))

(defun scalpello-stacks-core--filter (a_656 a_657)
  (cond
    ((null a_657) nil)
    ((consp a_657)
      (let* ((s_661 a_656) (s_662 (car a_657)) (s_663 (cdr a_657)))
        (if (funcall s_661 s_662)
          (cons s_662 (scalpello-stacks-core--filter s_661 s_663))
          (scalpello-stacks-core--filter s_661 s_663))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-stacks-core--health-in-words/match3679 (_a_664 a_665)
  (cond
    ((and (consp a_665) (eq (car a_665) 'aligned)) "aligned")
    ((and (consp a_665) (eq (car a_665) 'resting)) "resting")
    ((and (consp a_665) (eq (car a_665) 'unsynced)) "unsynced")
    ((and (consp a_665) (eq (car a_665) 'converging)) "converging")
    ((and (consp a_665) (eq (car a_665) 'broken)) "broken")
    (t (error "bottega: health-in-words/match3679 has no case for these arguments"))))

(defun scalpello-stacks-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-core--health-one-shot/match2153/match2164 (_a_673 _a_674 a_675)
  (cond
    ((null a_675) (list 'converging))
    ((consp a_675) (list 'resting))
    (t (error "bottega: health-one-shot/match2153/match2164 has no case for these arguments"))))

(provide 'scalpello-stacks-core)
;;; scalpello-stacks-core.el ends here
