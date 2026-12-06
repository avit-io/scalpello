;;; scalpello-stacks-core.el --- compiled by bottega from stacks.rkt  -*- lexical-binding: t; coding: utf-8 -*-

;;; Commentary:
;; Generated: do not edit. Edit stacks.rkt and compile it again with
;;   racket -l bottega/elisp -- stacks.rkt scalpello-stacks-core
;; Every definition was checked by bottega's kernel before being compiled; types are erased.
;;
;; Theorems proved in the module, left out of the code:
;;   not-believed : (Π ((at (List Datum))) (Π ((new Datum)) (Π ((message String)) (Π ((w Datum)) (Π ((d Datum)) (Π ((u Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? new d) false) (≡ (run (write-checked at new message) (:: (gives w) (:: (gives d) (:: (gives u) rest)))) (trace #:outcome (stopped "what was written does not read back as what was wanted") #:asked (:: (writing at new) (:: (reading-back at) (:: (call "stacks/undo" at) nil))) #:left rest))))))))))
;;   believed : (Π ((at (List Datum))) (Π ((new Datum)) (Π ((message String)) (Π ((w Datum)) (Π ((d Datum)) (Π ((c Datum)) (Π ((rest (List Reply))) (→ (≡ (same-datum? new d) true) (≡ (run (write-checked at new message) (:: (gives w) (:: (gives d) (:: (gives c) rest)))) (trace #:outcome (done message) #:asked (:: (writing at new) (:: (reading-back at) (:: (call "stacks/commit" (:: (text message) at)) nil))) #:left rest))))))))))
;;   a-refused-write : (Π ((at (List Datum))) (Π ((new Datum)) (Π ((message String)) (Π ((because String)) (Π ((u Datum)) (Π ((rest (List Reply))) (≡ (run (write-checked at new message) (:: (refuses because) (:: (gives u) rest))) (trace #:outcome (stopped because) #:asked (:: (writing at new) (:: (call "stacks/undo" at) nil)) #:left rest))))))))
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
    (scalpello-stacks-core--health-steady/match2850
      s_19
      s_20
      (scalpello-stacks-core-Steady.presence s_19))))

(defun scalpello-stacks-core-health-one-shot (a_21 a_22)
  (let* ((s_23 a_21) (s_24 a_22))
    (scalpello-stacks-core--health-one-shot/match2881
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
        (scalpello-stacks-core--declared-active?/match3167
          s_69
          (list 'service)
          (scalpello-stacks-core-Steady.presence s_69))))
    ((and (consp a_67) (eq (car a_67) 'worker))
      (let* ((s_70 a_68))
        (scalpello-stacks-core--declared-active?/match3180
          s_70
          (list 'worker)
          (scalpello-stacks-core-Steady.presence s_70))))
    ((and (consp a_67) (eq (car a_67) 'job))
      (let* ((s_71 a_68))
        (scalpello-stacks-core--declared-active?/match3193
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
        (scalpello-stacks-core--observed-alive?/match3218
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
    (scalpello-stacks-core--health-in-words/match4407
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

(defun scalpello-stacks-core-where-it-is (a_420 a_421)
  (let* ((s_422 a_420) (s_423 a_421)) (cons (list 'text s_422) (cons (list 'text s_423) nil))))

(defun scalpello-stacks-core-declared-in-words (a_424)
  (cond
    ((and (consp a_424) (eq (car a_424) 'cell) (consp (nth 1 a_424)) (eq (car (nth 1 a_424)) 'text) (consp (nth 2 a_424)) (eq (car (nth 2 a_424)) 'cell) (consp (nth 1 (nth 2 a_424))) (eq (car (nth 1 (nth 2 a_424))) 'number) (consp (nth 2 (nth 2 a_424))) (eq (car (nth 2 (nth 2 a_424))) 'none))
      (let* ((s_425 (nth 1 (nth 1 a_424))) (s_426 (nth 1 (nth 1 (nth 2 a_424)))))
        (scalpello-stacks-core--concat
          (scalpello-stacks-core--show s_426)
          (scalpello-stacks-core--concat
            (if (scalpello-stacks-core--nat=? s_426 1) " replica of " " replicas of ")
            s_425))))
    ((and (consp a_424) (eq (car a_424) 'cell) (consp (nth 1 a_424)) (eq (car (nth 1 a_424)) 'text) (consp (nth 2 a_424)) (eq (car (nth 2 a_424)) 'cell) (consp (nth 1 (nth 2 a_424))) (eq (car (nth 1 (nth 2 a_424))) 'text) (consp (nth 2 (nth 2 a_424))) (eq (car (nth 2 (nth 2 a_424))) 'none))
      (let* ((s_428 (nth 1 (nth 1 (nth 2 a_424)))))
        (scalpello-stacks-core--concat "paused (" (scalpello-stacks-core--concat s_428 ")"))))
    (t "a state that cannot be said")))

(defun scalpello-stacks-core-write-checked-by (a_430 a_431 a_432 a_433)
  (let* ((s_434 a_430) (s_435 a_431) (s_436 a_432) (s_437 a_433))
    (list
      'recover
      (scalpello-stacks-core--then
        (list 'ask (list 'call "stacks/write" (cons s_436 s_435)))
        (scalpello-stacks-core--guard
          (list 'ask (list 'call "stacks/read-back" s_435))
          s_434
          "what was written does not read back as what was wanted"
          (lambda (_x_438)
            (scalpello-stacks-core--as
              (lambda (_x_439) s_437)
              (list 'ask (list 'call "stacks/commit" (cons (list 'text s_437) s_435)))))))
      (lambda (why_440)
        (scalpello-stacks-core--then
          (list 'ask (list 'call "stacks/undo" s_435))
          (list 'fail why_440))))))

(defun scalpello-stacks-core-write-checked (a_441 a_442 a_443)
  (let* ((s_444 a_441) (s_445 a_442) (s_446 a_443))
    (scalpello-stacks-core-write-checked-by
      (lambda (a_447) (scalpello-stacks-core--same-datum? s_445 a_447))
      s_444
      s_445
      s_446)))

(defun scalpello-stacks-core-by-the-verdict (a_448 a_449 a_450 a_451 a_452 a_453)
  (cond
    ((and (consp a_453) (eq (car a_453) 'permitted))
      (let* ((s_454 a_448) (s_455 a_449) (s_456 a_450) (s_457 a_451) (s_458 a_452))
        (if (scalpello-stacks-core--same-datum? s_458 s_456)
          (list
            'fail
            (scalpello-stacks-core--concat
              s_455
              (scalpello-stacks-core--concat
                " on "
                (scalpello-stacks-core--concat s_454 " is already so"))))
          (scalpello-stacks-core-write-checked
            (scalpello-stacks-core-where-it-is s_454 s_455)
            s_456
            s_457))))
    ((and (consp a_453) (eq (car a_453) 'forbidden))
      (let* ((s_464 (nth 1 a_453)))
        (list 'fail (scalpello-stacks-core--concat "forbidden: " s_464))))
    ((and (consp a_453) (eq (car a_453) 'inexpressible))
      (let* ((s_470 (nth 1 a_453)))
        (list 'fail (scalpello-stacks-core--concat "cannot be written: " s_470))))
    (t (error "bottega: by-the-verdict has no case for these arguments"))))

(defun scalpello-stacks-core-judged (a_471 a_472 a_473 a_474 a_475 a_476)
  (cond
    ((and (consp a_476) (eq (car a_476) 'cell) (consp (nth 1 a_476)) (eq (car (nth 1 a_476)) 'text) (consp (nth 2 a_476)) (eq (car (nth 2 a_476)) 'cell) (consp (nth 1 (nth 2 a_476))) (eq (car (nth 1 (nth 2 a_476))) 'text) (consp (nth 2 (nth 2 a_476))) (eq (car (nth 2 (nth 2 a_476))) 'cell) (consp (nth 2 (nth 2 (nth 2 a_476)))) (eq (car (nth 2 (nth 2 (nth 2 a_476)))) 'none))
      (let* ((s_477 a_471) (s_478 a_472) (s_479 a_473) (s_480 a_474) (s_481 a_475) (s_482 (nth 1 (nth 1 a_476))) (s_483 (nth 1 (nth 1 (nth 2 a_476)))) (s_484 (nth 1 (nth 2 (nth 2 a_476)))))
        (scalpello-stacks-core-by-the-verdict
          s_478
          s_479
          s_480
          s_481
          s_484
          (scalpello-stacks-core-judge-data s_477 s_482 s_483 s_484 s_480))))
    (t (list 'fail "what is declared now cannot be understood"))))

(defun scalpello-stacks-core-changing (a_491 a_492 a_493 a_494 a_495)
  (let* ((s_496 a_491) (s_497 a_492) (s_498 a_493) (s_499 a_494) (s_500 a_495))
    (list
      'bind
      (list
        'ask
        (list 'call "stacks/declared-now" (scalpello-stacks-core-where-it-is s_497 s_498)))
      (lambda (a_501) (scalpello-stacks-core-judged s_496 s_497 s_498 s_499 s_500 a_501)))))

(defun scalpello-stacks-core-writing (a_502 a_503)
  (let* ((s_504 a_502) (s_505 a_503)) (list 'call "stacks/write" (cons s_505 s_504))))

(defun scalpello-stacks-core-reading-back (a_506)
  (let* ((s_507 a_506)) (list 'call "stacks/read-back" s_507)))

(defun scalpello-stacks-core-api-142 () (list 'image "api" "1.4.2" (list 'tt)))

(defun scalpello-stacks-core-checkout-20 () (list 'image "checkout" "2.0" (list 'tt)))

(defun scalpello-stacks-core-api-on (a_508 a_509)
  (let* ((s_510 a_508) (s_511 a_509))
    (list
      'component
      "api"
      (list 'service)
      (list 'steady (scalpello-stacks-core-api-142) s_510)
      t
      (list 'live s_511 "api:1.4.2"))))

(defun scalpello-stacks-core-checkout-on (a_512 a_513)
  (let* ((s_514 a_512) (s_515 a_513))
    (list
      'component
      "checkout"
      (list 'service)
      (list 'steady (scalpello-stacks-core-checkout-20) s_514)
      t
      (list 'live s_515 "checkout:2.0"))))

(defun scalpello-stacks-core-shop (a_516 a_517 a_518 a_519)
  (let* ((s_520 a_516) (s_521 a_517) (s_522 a_518) (s_523 a_519))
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
            (cons (scalpello-stacks-core-checkout-on s_520 s_521) nil)))
        (cons
          (list
            'placement
            "prod-us"
            (list 'production)
            (cons
              (scalpello-stacks-core-api-on (list 'active 3) 3)
              (cons (scalpello-stacks-core-checkout-on s_522 s_523) nil)))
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

(defun scalpello-stacks-core-Aspect.name (a_524)
  (cond
    ((and (consp a_524) (eq (car a_524) 'the-image)) "the-image")
    ((and (consp a_524) (eq (car a_524) 'the-replicas)) "the-replicas")
    ((and (consp a_524) (eq (car a_524) 'the-pause)) "the-pause")
    (t (error "bottega: Aspect.name has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-job (a_525)
  (cond
    ((and (consp a_525) (eq (car a_525) 'capabilities)) (let* ((s_528 (nth 3 a_525))) s_528))
    (t (error "bottega: Capabilities.of-job has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-service (a_529)
  (cond
    ((and (consp a_529) (eq (car a_529) 'capabilities)) (let* ((s_530 (nth 1 a_529))) s_530))
    (t (error "bottega: Capabilities.of-service has no case for these arguments"))))

(defun scalpello-stacks-core-Capabilities.of-worker (a_533)
  (cond
    ((and (consp a_533) (eq (car a_533) 'capabilities)) (let* ((s_535 (nth 2 a_533))) s_535))
    (t (error "bottega: Capabilities.of-worker has no case for these arguments"))))

(defun scalpello-stacks-core-Change.new (_a_537 _a_538 a_539)
  (cond
    ((and (consp a_539) (eq (car a_539) 'change)) (let* ((s_542 (nth 3 a_539))) s_542))
    (t (error "bottega: Change.new has no case for these arguments"))))

(defun scalpello-stacks-core-Component.declared (a_544)
  (cond
    ((and (consp a_544) (eq (car a_544) 'component)) (let* ((s_547 (nth 3 a_544))) s_547))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-core-Component.kind (a_550)
  (cond
    ((and (consp a_550) (eq (car a_550) 'component)) (let* ((s_552 (nth 2 a_550))) s_552))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-core-Component.name (a_556)
  (cond
    ((and (consp a_556) (eq (car a_556) 'component)) (let* ((s_557 (nth 1 a_556))) s_557))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-core-Component.observed (a_562)
  (cond
    ((and (consp a_562) (eq (car a_562) 'component)) (let* ((s_567 (nth 5 a_562))) s_567))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-core-Component.synced (a_568)
  (cond
    ((and (consp a_568) (eq (car a_568) 'component)) (let* ((s_572 (nth 4 a_568))) s_572))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-core-Environment.name (a_574)
  (cond
    ((and (consp a_574) (eq (car a_574) 'production)) "production")
    ((and (consp a_574) (eq (car a_574) 'staging)) "staging")
    (t (error "bottega: Environment.name has no case for these arguments"))))

(defun scalpello-stacks-core-Health.name (a_575)
  (cond
    ((and (consp a_575) (eq (car a_575) 'aligned)) "aligned")
    ((and (consp a_575) (eq (car a_575) 'resting)) "resting")
    ((and (consp a_575) (eq (car a_575) 'unsynced)) "unsynced")
    ((and (consp a_575) (eq (car a_575) 'converging)) "converging")
    ((and (consp a_575) (eq (car a_575) 'broken)) "broken")
    (t (error "bottega: Health.name has no case for these arguments"))))

(defun scalpello-stacks-core-Image.name (a_576)
  (cond
    ((and (consp a_576) (eq (car a_576) 'image)) (let* ((s_577 (nth 1 a_576))) s_577))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-core-Image.version (a_580)
  (cond
    ((and (consp a_580) (eq (car a_580) 'image)) (let* ((s_582 (nth 2 a_580))) s_582))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-core-Kind.name (a_584)
  (cond
    ((and (consp a_584) (eq (car a_584) 'service)) "service")
    ((and (consp a_584) (eq (car a_584) 'worker)) "worker")
    ((and (consp a_584) (eq (car a_584) 'job)) "job")
    (t (error "bottega: Kind.name has no case for these arguments"))))

(defun scalpello-stacks-core-LastRun.image (a_585)
  (cond
    ((and (consp a_585) (eq (car a_585) 'lastRun)) (let* ((s_587 (nth 2 a_585))) s_587))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-core-LastRun.outcome (a_588)
  (cond
    ((and (consp a_588) (eq (car a_588) 'lastRun)) (let* ((s_589 (nth 1 a_588))) s_589))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-core-Live.image (a_591)
  (cond
    ((and (consp a_591) (eq (car a_591) 'live)) (let* ((s_593 (nth 2 a_591))) s_593))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-core-Live.ready (a_594)
  (cond
    ((and (consp a_594) (eq (car a_594) 'live)) (let* ((s_595 (nth 1 a_594))) s_595))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-core-OneShot.image (a_597)
  (cond
    ((and (consp a_597) (eq (car a_597) 'oneShot)) (let* ((s_598 (nth 1 a_597))) s_598))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-core-OneShot.pause (a_600)
  (cond
    ((and (consp a_600) (eq (car a_600) 'oneShot)) (let* ((s_602 (nth 2 a_600))) s_602))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-core-Outcome.name (a_603)
  (cond
    ((and (consp a_603) (eq (car a_603) 'never-ran)) "never-ran")
    ((and (consp a_603) (eq (car a_603) 'in-progress)) "in-progress")
    ((and (consp a_603) (eq (car a_603) 'succeeded)) "succeeded")
    ((and (consp a_603) (eq (car a_603) 'failed)) "failed")
    (t (error "bottega: Outcome.name has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.cluster (a_604)
  (cond
    ((and (consp a_604) (eq (car a_604) 'placement)) (let* ((s_605 (nth 1 a_604))) s_605))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.components (a_608)
  (cond
    ((and (consp a_608) (eq (car a_608) 'placement)) (let* ((s_611 (nth 3 a_608))) s_611))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-core-Placement.environment (a_612)
  (cond
    ((and (consp a_612) (eq (car a_612) 'placement)) (let* ((s_614 (nth 2 a_612))) s_614))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.name (a_616)
  (cond
    ((and (consp a_616) (eq (car a_616) 'stack)) (let* ((s_617 (nth 1 a_616))) s_617))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.placements (a_620)
  (cond
    ((and (consp a_620) (eq (car a_620) 'stack)) (let* ((s_623 (nth 3 a_620))) s_623))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-core-Stack.pledges (a_624)
  (cond
    ((and (consp a_624) (eq (car a_624) 'stack)) (let* ((s_626 (nth 2 a_624))) s_626))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-core-Steady.image (a_628)
  (cond
    ((and (consp a_628) (eq (car a_628) 'steady)) (let* ((s_629 (nth 1 a_628))) s_629))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-core-Steady.presence (a_631)
  (cond
    ((and (consp a_631) (eq (car a_631) 'steady)) (let* ((s_633 (nth 2 a_631))) s_633))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-core-Write.change (_a_634 _a_635 _a_636 _a_637 a_638)
  (cond
    ((and (consp a_638) (eq (car a_638) 'write)) (let* ((s_643 (nth 5 a_638))) s_643))
    (t (error "bottega: Write.change has no case for these arguments"))))

(defun scalpello-stacks-core--same? (a_645 a_646)
  (let* ((s_647 a_645) (s_648 a_646))
    (scalpello-stacks-core--not (scalpello-stacks-core--distinct? s_647 s_648))))

(defun scalpello-stacks-core--not (a_649)
  (cond (a_649 nil) ((not a_649) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-core--and (a_650 a_651)
  (cond
    (a_650 (let* ((s_652 a_651)) s_652))
    ((not a_650) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-core--concat (a b) (concat a b))

(defun scalpello-stacks-core--decide (a_656 a_657 a_658)
  (cond
    (a_656 (let* ((s_660 a_657)) (funcall s_660 (list 'tt))))
    ((not a_656) (let* ((s_664 a_658)) (funcall s_664 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(defun scalpello-stacks-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-core--health-steady/match2850 (a_667 a_668 a_669)
  (cond
    ((and (consp a_669) (eq (car a_669) 'paused))
      (let* ((s_671 a_668))
        (if (scalpello-stacks-core--nat=? (scalpello-stacks-core-Live.ready s_671) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_669) (eq (car a_669) 'active))
      (let* ((s_673 a_667) (s_674 a_668) (s_675 (nth 1 a_669)))
        (if (scalpello-stacks-core--and (scalpello-stacks-core--nat=? s_675 (scalpello-stacks-core-Live.ready s_674)) (scalpello-stacks-core--same? (scalpello-stacks-core-image-text (scalpello-stacks-core-Steady.image s_673)) (scalpello-stacks-core-Live.image s_674)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match2850 has no case for these arguments"))))

(defun scalpello-stacks-core--health-one-shot/match2881 (a_676 a_677 a_678)
  (cond
    ((and (consp a_678) (eq (car a_678) 'failed)) (list 'broken))
    ((and (consp a_678) (eq (car a_678) 'in-progress)) (list 'converging))
    ((and (consp a_678) (eq (car a_678) 'succeeded))
      (let* ((s_683 a_676) (s_684 a_677))
        (if (scalpello-stacks-core--same? (scalpello-stacks-core-image-text (scalpello-stacks-core-OneShot.image s_683)) (scalpello-stacks-core-LastRun.image s_684))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_678) (eq (car a_678) 'never-ran))
      (let* ((s_685 a_676) (s_686 a_677))
        (scalpello-stacks-core--health-one-shot/match2881/match2892
          s_685
          s_686
          (scalpello-stacks-core-OneShot.pause s_685))))
    (t (error "bottega: health-one-shot/match2881 has no case for these arguments"))))

(defun scalpello-stacks-core--≤? (a_687 a_688) (<= a_687 a_688))

(defun scalpello-stacks-core--show (n) (number-to-string n))

(defun scalpello-stacks-core--declared-active?/match3167 (_a_690 _a_691 a_692)
  (cond
    ((and (consp a_692) (eq (car a_692) 'active))
      (let* ((s_695 (nth 1 a_692))) (scalpello-stacks-core--≤? 1 s_695)))
    ((and (consp a_692) (eq (car a_692) 'paused)) nil)
    (t (error "bottega: declared-active?/match3167 has no case for these arguments"))))

(defun scalpello-stacks-core--declared-active?/match3180 (_a_699 _a_700 a_701)
  (cond
    ((and (consp a_701) (eq (car a_701) 'active))
      (let* ((s_704 (nth 1 a_701))) (scalpello-stacks-core--≤? 1 s_704)))
    ((and (consp a_701) (eq (car a_701) 'paused)) nil)
    (t (error "bottega: declared-active?/match3180 has no case for these arguments"))))

(defun scalpello-stacks-core--declared-active?/match3193 (_a_708 _a_709 a_710)
  (cond
    ((null a_710) t)
    ((consp a_710) nil)
    (t (error "bottega: declared-active?/match3193 has no case for these arguments"))))

(defun scalpello-stacks-core--observed-alive?/match3218 (_a_716 _a_717 a_718)
  (cond ((and (consp a_718) (eq (car a_718) 'failed)) nil) (t t)))

(defun scalpello-stacks-core--or (a_724 a_725)
  (cond
    (a_724 t)
    ((not a_724) (let* ((s_727 a_725)) s_727))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-core--Pledge.name (a_728)
  (cond
    ((and (consp a_728) (eq (car a_728) 'pledge)) (let* ((s_729 (nth 1 a_728))) s_729))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-core--Pledge.requires (a_731)
  (cond
    ((and (consp a_731) (eq (car a_731) 'pledge)) (let* ((s_733 (nth 2 a_731))) s_733))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-core--++ (a_734 a_735)
  (cond
    ((null a_734) (let* ((s_737 a_735)) s_737))
    ((consp a_734)
      (let* ((s_739 (car a_734)) (s_740 (cdr a_734)) (s_741 a_735))
        (cons s_739 (scalpello-stacks-core--++ s_740 s_741))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-core--nat=? (a_742 a_743) (= a_742 a_743))

(defun scalpello-stacks-core--filter (a_744 a_745)
  (cond
    ((null a_745) nil)
    ((consp a_745)
      (let* ((s_749 a_744) (s_750 (car a_745)) (s_751 (cdr a_745)))
        (if (funcall s_749 s_750)
          (cons s_750 (scalpello-stacks-core--filter s_749 s_751))
          (scalpello-stacks-core--filter s_749 s_751))))
    (t (error "bottega: filter has no case for these arguments"))))

(defun scalpello-stacks-core--health-in-words/match4407 (_a_752 a_753)
  (cond
    ((and (consp a_753) (eq (car a_753) 'aligned)) "aligned")
    ((and (consp a_753) (eq (car a_753) 'resting)) "resting")
    ((and (consp a_753) (eq (car a_753) 'unsynced)) "unsynced")
    ((and (consp a_753) (eq (car a_753) 'converging)) "converging")
    ((and (consp a_753) (eq (car a_753) 'broken)) "broken")
    (t (error "bottega: health-in-words/match4407 has no case for these arguments"))))

(defun scalpello-stacks-core--as (a_759 a_760)
  (let* ((s_763 a_759) (s_764 a_760))
    (list 'bind s_764 (lambda (a_765) (list 'ret (funcall s_763 a_765))))))

(defun scalpello-stacks-core--guard (a_766 a_767 a_768 a_769)
  (let* ((s_772 a_766) (s_773 a_767) (s_774 a_768) (s_775 a_769))
    (list
      'bind
      s_772
      (lambda (a_776) (if (funcall s_773 a_776) (funcall s_775 a_776) (list 'fail s_774))))))

(defun scalpello-stacks-core--then (a_777 a_778)
  (let* ((s_781 a_777) (s_782 a_778)) (list 'bind s_781 (lambda (_x_783) s_782))))

(defun scalpello-stacks-core--same-datum? (a_784 a_785)
  (cond
    ((and (consp a_784) (eq (car a_784) 'none) (consp a_785) (eq (car a_785) 'none)) t)
    ((and (consp a_784) (eq (car a_784) 'text) (consp a_785) (eq (car a_785) 'text))
      (let* ((s_786 (nth 1 a_784)) (s_787 (nth 1 a_785)))
        (scalpello-stacks-core--same? s_786 s_787)))
    ((and (consp a_784) (eq (car a_784) 'number) (consp a_785) (eq (car a_785) 'number))
      (let* ((s_788 (nth 1 a_784)) (s_789 (nth 1 a_785)))
        (scalpello-stacks-core--nat=? s_788 s_789)))
    ((and (consp a_784) (eq (car a_784) 'cell) (consp a_785) (eq (car a_785) 'cell))
      (let* ((s_790 (nth 1 a_784)) (s_791 (nth 2 a_784)) (s_792 (nth 1 a_785)) (s_793 (nth 2 a_785)))
        (if (scalpello-stacks-core--same-datum? s_790 s_792)
          (scalpello-stacks-core--same-datum? s_791 s_793)
          nil)))
    (t nil)))

(defun scalpello-stacks-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-core--health-one-shot/match2881/match2892 (_a_798 _a_799 a_800)
  (cond
    ((null a_800) (list 'converging))
    ((consp a_800) (list 'resting))
    (t (error "bottega: health-one-shot/match2881/match2892 has no case for these arguments"))))

(provide 'scalpello-stacks-core)
;;; scalpello-stacks-core.el ends here
