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

(defun scalpello-stacks-view-core-from-world (_a_74 a_75)
  (cond
    ((and (consp a_75) (eq (car a_75) 'text))
      (let* ((s_77 (nth 1 a_75))) (list 'failed-to-read s_77)))
    (t
      (let* ((s_79 a_75))
        (scalpello-stacks-view-core-from-stacks
          (scalpello-stacks-view-core-all-read
            (lambda (a_80) (scalpello-stacks-view-core-stack-from a_80))
            s_79))))))

(defun scalpello-stacks-view-core-read-again () (list 'call "stacks" "stacks/read" nil))

(defun scalpello-stacks-view-core-update (a_81 a_82)
  (cond
    ((and (consp a_82) (eq (car a_82) 'arrived))
      (let* ((s_83 a_81) (s_84 (nth 1 a_82)))
        (list
          'step
          (list 'model (list s_84) nil (scalpello-stacks-view-core-Model.opened s_83))
          nil)))
    ((and (consp a_82) (eq (car a_82) 'failed-to-read))
      (let* ((s_85 a_81) (s_86 (nth 1 a_82)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_85)
            (list s_86)
            (scalpello-stacks-view-core-Model.opened s_85))
          (cons
            (list 'say (scalpello-stacks-view-core--concat "the stacks cannot be read: " s_86))
            nil))))
    ((and (consp a_82) (eq (car a_82) 'open))
      (let* ((s_87 a_81) (s_88 (nth 1 a_82)))
        (list
          'step
          (list
            'model
            (scalpello-stacks-view-core-Model.stacks s_87)
            (scalpello-stacks-view-core-Model.trouble s_87)
            (scalpello-stacks-view-core--toggle
              s_88
              (scalpello-stacks-view-core-Model.opened s_87)))
          nil)))
    ((and (consp a_82) (eq (car a_82) 'reload))
      (let* ((s_89 a_81)) (list 'step s_89 (cons (scalpello-stacks-view-core-read-again) nil))))
    (t (error "bottega: update has no case for these arguments"))))

(defun scalpello-stacks-view-core-kind-word (a_90)
  (cond
    ((and (consp a_90) (eq (car a_90) 'service)) "service")
    ((and (consp a_90) (eq (car a_90) 'worker)) "worker")
    ((and (consp a_90) (eq (car a_90) 'job)) "job")
    (t (error "bottega: kind-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-environment-word (a_91)
  (cond
    ((and (consp a_91) (eq (car a_91) 'production)) "production")
    ((and (consp a_91) (eq (car a_91) 'staging)) "staging")
    (t (error "bottega: environment-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-presence-words (a_92)
  (cond
    ((and (consp a_92) (eq (car a_92) 'active))
      (let* ((s_93 (nth 1 a_92)))
        (scalpello-stacks-view-core--concat (scalpello-stacks-view-core--show s_93) " replicas")))
    ((and (consp a_92) (eq (car a_92) 'paused))
      (let* ((s_94 (nth 1 a_92))) (scalpello-stacks-view-core--concat "paused: " s_94)))
    (t (error "bottega: presence-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-steady-words (a_95)
  (let* ((s_96 a_95))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_96))
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-presence-words
          (scalpello-stacks-view-core--Steady.presence s_96))))))

(defun scalpello-stacks-view-core-pause-words (a_97)
  (cond
    ((null a_97) "")
    ((consp a_97)
      (let* ((s_98 (car a_97))) (scalpello-stacks-view-core--concat ", paused: " s_98)))
    (t (error "bottega: pause-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-one-shot-words (a_99)
  (let* ((s_100 a_99))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_100))
      (scalpello-stacks-view-core-pause-words (scalpello-stacks-view-core--OneShot.pause s_100)))))

(defun scalpello-stacks-view-core-declared-words (a_101 a_102)
  (cond
    ((and (consp a_101) (eq (car a_101) 'service))
      (let* ((s_103 a_102)) (scalpello-stacks-view-core-steady-words s_103)))
    ((and (consp a_101) (eq (car a_101) 'worker))
      (let* ((s_104 a_102)) (scalpello-stacks-view-core-steady-words s_104)))
    ((and (consp a_101) (eq (car a_101) 'job))
      (let* ((s_105 a_102)) (scalpello-stacks-view-core-one-shot-words s_105)))
    (t (error "bottega: declared-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-live-words (a_106)
  (let* ((s_107 a_106))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Live.image s_107)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core--concat
          (scalpello-stacks-view-core--show (scalpello-stacks-view-core--Live.ready s_107))
          " ready")))))

(defun scalpello-stacks-view-core-outcome-word (a_108)
  (cond
    ((and (consp a_108) (eq (car a_108) 'never-ran)) "never ran")
    ((and (consp a_108) (eq (car a_108) 'in-progress)) "in progress")
    ((and (consp a_108) (eq (car a_108) 'succeeded)) "succeeded")
    ((and (consp a_108) (eq (car a_108) 'failed)) "failed")
    (t (error "bottega: outcome-word has no case for these arguments"))))

(defun scalpello-stacks-view-core-last-run-words (a_109)
  (let* ((s_110 a_109))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--LastRun.image s_110)
      (scalpello-stacks-view-core--concat
        ", "
        (scalpello-stacks-view-core-outcome-word
          (scalpello-stacks-view-core--LastRun.outcome s_110))))))

(defun scalpello-stacks-view-core-observed-words (a_111 a_112)
  (cond
    ((and (consp a_111) (eq (car a_111) 'service))
      (let* ((s_113 a_112)) (scalpello-stacks-view-core-live-words s_113)))
    ((and (consp a_111) (eq (car a_111) 'worker))
      (let* ((s_114 a_112)) (scalpello-stacks-view-core-live-words s_114)))
    ((and (consp a_111) (eq (car a_111) 'job))
      (let* ((s_115 a_112)) (scalpello-stacks-view-core-last-run-words s_115)))
    (t (error "bottega: observed-words has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-tone (a_116)
  (cond
    ((and (consp a_116) (eq (car a_116) 'aligned)) (list 'good))
    ((and (consp a_116) (eq (car a_116) 'resting)) (list 'muted))
    ((and (consp a_116) (eq (car a_116) 'unsynced)) (list 'caution))
    ((and (consp a_116) (eq (car a_116) 'converging)) (list 'caution))
    ((and (consp a_116) (eq (car a_116) 'broken)) (list 'bad))
    (t (error "bottega: health-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-health-cell (a_117)
  (let* ((s_118 a_117))
    (scalpello-stacks-view-core--toned
      (scalpello-stacks-view-core-health-tone (scalpello-stacks-view-core--health s_118))
      (scalpello-stacks-view-core--health-in-words s_118))))

(defun scalpello-stacks-view-core-member? (a_119 a_120)
  (cond
    ((null a_120) nil)
    ((consp a_120)
      (let* ((s_122 a_119) (s_123 (car a_120)) (s_124 (cdr a_120)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--same? s_122 s_123)
          (scalpello-stacks-view-core-member? s_122 s_124))))
    (t (error "bottega: member? has no case for these arguments"))))

(defun scalpello-stacks-view-core-add-new (a_125 a_126)
  (let* ((s_127 a_125) (s_128 a_126))
    (if (scalpello-stacks-view-core-member? s_127 s_128)
      s_128
      (scalpello-stacks-view-core--++ s_128 (cons s_127 nil)))))

(defun scalpello-stacks-view-core-names-in (a_129 a_130)
  (cond
    ((null a_129) (let* ((s_131 a_130)) s_131))
    ((consp a_129)
      (let* ((s_132 (car a_129)) (s_133 (cdr a_129)) (s_134 a_130))
        (scalpello-stacks-view-core-names-in
          s_133
          (scalpello-stacks-view-core-add-new
            (scalpello-stacks-view-core--Component.name s_132)
            s_134))))
    (t (error "bottega: names-in has no case for these arguments"))))

(defun scalpello-stacks-view-core-names-across (a_135 a_136)
  (cond
    ((null a_135) (let* ((s_137 a_136)) s_137))
    ((consp a_135)
      (let* ((s_138 (car a_135)) (s_139 (cdr a_135)) (s_140 a_136))
        (scalpello-stacks-view-core-names-across
          s_139
          (scalpello-stacks-view-core-names-in
            (scalpello-stacks-view-core--Placement.components s_138)
            s_140))))
    (t (error "bottega: names-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-find-component (a_141 a_142)
  (cond
    ((null a_142) nil)
    ((consp a_142)
      (let* ((s_144 a_141) (s_145 (car a_142)) (s_146 (cdr a_142)))
        (if (scalpello-stacks-view-core--same? s_144 (scalpello-stacks-view-core--Component.name s_145))
          (list s_145)
          (scalpello-stacks-view-core-find-component s_144 s_146))))
    (t (error "bottega: find-component has no case for these arguments"))))

(defun scalpello-stacks-view-core-cell-of (a_147)
  (cond
    ((null a_147) (scalpello-stacks-view-core--toned (list 'muted) "-"))
    ((consp a_147) (let* ((s_148 (car a_147))) (scalpello-stacks-view-core-health-cell s_148)))
    (t (error "bottega: cell-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-cells-across (a_149 a_150)
  (cond
    ((null a_150) nil)
    ((consp a_150)
      (let* ((s_152 a_149) (s_153 (car a_150)) (s_154 (cdr a_150)))
        (cons
          (scalpello-stacks-view-core-cell-of
            (scalpello-stacks-view-core-find-component
              s_152
              (scalpello-stacks-view-core--Placement.components s_153)))
          (scalpello-stacks-view-core-cells-across s_152 s_154))))
    (t (error "bottega: cells-across has no case for these arguments"))))

(defun scalpello-stacks-view-core-cluster-names (a_155)
  (cond
    ((null a_155) nil)
    ((consp a_155)
      (let* ((s_156 (car a_155)) (s_157 (cdr a_155)))
        (cons
          (scalpello-stacks-view-core--toned
            (list 'muted)
            (scalpello-stacks-view-core--Placement.cluster s_156))
          (scalpello-stacks-view-core-cluster-names s_157))))
    (t (error "bottega: cluster-names has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-item (a_158 a_159 a_160)
  (cond
    ((null a_160) nil)
    ((consp a_160)
      (let* ((s_163 a_158) (s_164 a_159) (s_165 (car a_160)))
        (cons
          (list
            'item
            (scalpello-stacks-view-core--concat
              s_163
              (scalpello-stacks-view-core--concat
                "@"
                (scalpello-stacks-view-core--Placement.cluster s_164)))
            (cons
              (scalpello-stacks-view-core--plain
                (scalpello-stacks-view-core--Placement.cluster s_164))
              (cons
                (scalpello-stacks-view-core--toned
                  (list 'muted)
                  (scalpello-stacks-view-core-environment-word
                    (scalpello-stacks-view-core--Placement.environment s_164)))
                (cons
                  (scalpello-stacks-view-core--plain
                    (scalpello-stacks-view-core--concat
                      "declared "
                      (scalpello-stacks-view-core-declared-words
                        (scalpello-stacks-view-core--Component.kind s_165)
                        (scalpello-stacks-view-core--Component.declared s_165))))
                  (cons
                    (scalpello-stacks-view-core--plain
                      (scalpello-stacks-view-core--concat
                        "observed "
                        (scalpello-stacks-view-core-observed-words
                          (scalpello-stacks-view-core--Component.kind s_165)
                          (scalpello-stacks-view-core--Component.observed s_165))))
                    (cons (scalpello-stacks-view-core-health-cell s_165) nil)))))
            nil)
          nil)))
    (t (error "bottega: state-item has no case for these arguments"))))

(defun scalpello-stacks-view-core-state-items (a_166 a_167 a_168)
  (cond
    ((null a_168) nil)
    ((consp a_168)
      (let* ((s_171 a_166) (s_172 a_167) (s_173 (car a_168)) (s_174 (cdr a_168)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-state-item
            s_171
            s_173
            (scalpello-stacks-view-core-find-component
              s_172
              (scalpello-stacks-view-core--Placement.components s_173)))
          (scalpello-stacks-view-core-state-items s_171 s_172 s_174))))
    (t (error "bottega: state-items has no case for these arguments"))))

(defun scalpello-stacks-view-core-component-entry (a_175 a_176 a_177)
  (let* ((s_178 a_175) (s_179 a_176) (s_180 a_177))
    (list
      'entry
      (list
        'item
        (scalpello-stacks-view-core--concat
          s_178
          (scalpello-stacks-view-core--concat "/" s_180))
        (cons
          (scalpello-stacks-view-core--plain s_180)
          (scalpello-stacks-view-core-cells-across s_180 s_179))
        (cons
          (list
            'action
            "RET"
            "states"
            (list
              'open
              (scalpello-stacks-view-core--concat
                s_178
                (scalpello-stacks-view-core--concat "/" s_180))))
          nil))
      (scalpello-stacks-view-core-state-items
        (scalpello-stacks-view-core--concat
          s_178
          (scalpello-stacks-view-core--concat "/" s_180))
        s_180
        s_179))))

(defun scalpello-stacks-view-core-warning-notes (a_181)
  (cond
    ((null a_181) nil)
    ((consp a_181)
      (let* ((s_182 (car a_181)) (s_183 (cdr a_181)))
        (cons
          (list
            'note
            (scalpello-stacks-view-core--toned
              (list 'bad)
              (scalpello-stacks-view-core--concat "  " s_182)))
          (scalpello-stacks-view-core-warning-notes s_183))))
    (t (error "bottega: warning-notes has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-tone (a_184)
  (cond
    ((null a_184) (list 'neutral))
    ((consp a_184) (list 'bad))
    (t (error "bottega: stack-tone has no case for these arguments"))))

(defun scalpello-stacks-view-core-stack-blocks (a_187 a_188)
  (let* ((s_189 a_187) (s_190 a_188))
    (cons
      (list 'note (scalpello-stacks-view-core--plain ""))
      (cons
        (list
          'heading
          (scalpello-stacks-view-core--toned
            (scalpello-stacks-view-core-stack-tone (scalpello-stacks-view-core--warnings s_190))
            (scalpello-stacks-view-core--Stack.name s_190)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-warning-notes
            (scalpello-stacks-view-core--warnings s_190))
          (cons
            (list
              'table
              (cons
                (scalpello-stacks-view-core--plain "")
                (scalpello-stacks-view-core-cluster-names
                  (scalpello-stacks-view-core--Stack.placements s_190)))
              (scalpello-stacks-view-core--map
                (let ((p_191 (scalpello-stacks-view-core--Stack.name s_190)) (p_192 (scalpello-stacks-view-core--Stack.placements s_190)))
                  (lambda (a_193)
                    (scalpello-stacks-view-core-component-entry p_191 p_192 a_193)))
                (scalpello-stacks-view-core-names-across
                  (scalpello-stacks-view-core--Stack.placements s_190)
                  nil))
              s_189)
            nil))))))

(defun scalpello-stacks-view-core-all-blocks (a_194 a_195)
  (cond
    ((null a_195) nil)
    ((consp a_195)
      (let* ((s_197 a_194) (s_198 (car a_195)) (s_199 (cdr a_195)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core-stack-blocks s_197 s_198)
          (scalpello-stacks-view-core-all-blocks s_197 s_199))))
    (t (error "bottega: all-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core-all-warnings (a_200)
  (cond
    ((null a_200) nil)
    ((consp a_200)
      (let* ((s_201 (car a_200)) (s_202 (cdr a_200)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warnings s_201)
          (scalpello-stacks-view-core-all-warnings s_202))))
    (t (error "bottega: all-warnings has no case for these arguments"))))

(defun scalpello-stacks-view-core-counted (a_203 a_204)
  (let* ((s_205 a_203) (s_206 a_204))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--show s_205)
      (scalpello-stacks-view-core--concat
        " "
        (if (scalpello-stacks-view-core--nat=? s_205 1)
          s_206
          (scalpello-stacks-view-core--concat s_206 "s"))))))

(defun scalpello-stacks-view-core-headline-of (a_207 a_208)
  (cond
    ((null a_208)
      (let* ((s_209 a_207))
        (scalpello-stacks-view-core--toned
          (list 'good)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted s_209 "stack")
            ": every pledge holds"))))
    ((consp a_208)
      (let* ((s_210 a_207) (s_211 (car a_208)) (s_212 (cdr a_208)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core-counted
              (scalpello-stacks-view-core--length (cons s_211 s_212))
              "warning")
            (scalpello-stacks-view-core--concat
              ", on "
              (scalpello-stacks-view-core-counted s_210 "stack"))))))
    (t (error "bottega: headline-of has no case for these arguments"))))

(defun scalpello-stacks-view-core-headline (a_213)
  (let* ((s_214 a_213))
    (scalpello-stacks-view-core--headline/match7287
      s_214
      (scalpello-stacks-view-core-Model.stacks s_214)
      (scalpello-stacks-view-core-Model.trouble s_214))))

(defun scalpello-stacks-view-core-stacks-or-none (a_215)
  (cond
    ((null a_215) nil)
    ((consp a_215) (let* ((s_216 (car a_215))) s_216))
    (t (error "bottega: stacks-or-none has no case for these arguments"))))

(defun scalpello-stacks-view-core-view (a_217)
  (let* ((s_218 a_217))
    (list
      'layout
      (cons
        (list 'heading (scalpello-stacks-view-core-headline s_218))
        (scalpello-stacks-view-core-all-blocks
          (scalpello-stacks-view-core-Model.opened s_218)
          (scalpello-stacks-view-core-stacks-or-none
            (scalpello-stacks-view-core-Model.stacks s_218))))
      (cons (list 'action "g" "reload" (list 'reload)) nil))))

(defun scalpello-stacks-view-core-render (a_219)
  (let* ((s_220 a_219))
    (scalpello-stacks-view-core--lay-out (scalpello-stacks-view-core-view s_220))))

(defun scalpello-stacks-view-core-fleet ()
  (list
    'app
    (list 'step (list 'model nil nil nil) (cons (scalpello-stacks-view-core-read-again) nil))
    (lambda (a_221) (lambda (a_222) (scalpello-stacks-view-core-update a_221 a_222)))
    (lambda (a_223) (scalpello-stacks-view-core-render a_223))
    (lambda (a_224) (lambda (a_225) (scalpello-stacks-view-core-from-world a_224 a_225)))))

(defun scalpello-stacks-view-core-items-datum (a_226)
  (cond
    ((null a_226) (list 'none))
    ((consp a_226)
      (let* ((s_227 (car a_226)) (s_228 (cdr a_226)))
        (list 'cell s_227 (scalpello-stacks-view-core-items-datum s_228))))
    (t (error "bottega: items-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-texts-datum (a_229)
  (cond
    ((null a_229) (list 'none))
    ((consp a_229)
      (let* ((s_230 (car a_229)) (s_231 (cdr a_229)))
        (list 'cell (list 'text s_230) (scalpello-stacks-view-core-texts-datum s_231))))
    (t (error "bottega: texts-datum has no case for these arguments"))))

(defun scalpello-stacks-view-core-running (a_232 a_233 a_234 a_235 a_236)
  (let* ((s_237 a_232) (s_238 a_233) (s_239 a_234) (s_240 a_235) (s_241 a_236))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_237)
        (cons
          (list 'text s_238)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_239) (cons (list 'number s_240) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_239) (cons (list 'number s_240) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number s_241) (cons (list 'text s_239) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-pausing (a_242 a_243 a_244 a_245)
  (let* ((s_246 a_242) (s_247 a_243) (s_248 a_244) (s_249 a_245))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_246)
        (cons
          (list 'text s_247)
          (cons
            (scalpello-stacks-view-core-items-datum
              (cons (list 'text s_248) (cons (list 'text s_249) nil)))
            (cons
              (scalpello-stacks-view-core-items-datum
                (cons (list 'text s_248) (cons (list 'text s_249) nil)))
              (cons
                (scalpello-stacks-view-core-items-datum
                  (cons (list 'number 0) (cons (list 'text s_248) nil)))
                nil))))))))

(defun scalpello-stacks-view-core-on (a_250 a_251)
  (let* ((s_252 a_250) (s_253 a_251))
    (scalpello-stacks-view-core-items-datum
      (cons
        (list 'text s_252)
        (cons
          (list 'text "production")
          (cons (scalpello-stacks-view-core-items-datum s_253) nil))))))

(defun scalpello-stacks-view-core-shop-on (a_254 a_255)
  (let* ((s_256 a_254) (s_257 a_255))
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
              (cons (scalpello-stacks-view-core-items-datum (cons s_256 (cons s_257 nil))) nil))))
        nil))))

(defun scalpello-stacks-view-core-answering (a_258 a_259)
  (cond
    ((and (consp a_259) (eq (car a_259) 'call)) (let* ((s_260 a_258)) (list s_260)))
    (t nil)))

(defun scalpello-stacks-view-core-a-good-day (a_266)
  (let* ((s_267 a_266))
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
      s_267)))

(defun scalpello-stacks-view-core-maintenance (a_268)
  (let* ((s_269 a_268))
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
      s_269)))

(defun scalpello-stacks-view-core-a-latest (a_270)
  (let* ((s_271 a_270))
    (scalpello-stacks-view-core-answering
      (scalpello-stacks-view-core-shop-on
        (scalpello-stacks-view-core-on
          "eu"
          (cons (scalpello-stacks-view-core-running "api" "service" "api:latest" 3 3) nil))
        (scalpello-stacks-view-core-on "us" nil))
      s_271)))

(defun scalpello-stacks-view-core-Model.opened (a_272)
  (cond
    ((and (consp a_272) (eq (car a_272) 'model)) (let* ((s_275 (nth 3 a_272))) s_275))
    (t (error "bottega: Model.opened has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.stacks (a_276)
  (cond
    ((and (consp a_276) (eq (car a_276) 'model)) (let* ((s_277 (nth 1 a_276))) s_277))
    (t (error "bottega: Model.stacks has no case for these arguments"))))

(defun scalpello-stacks-view-core-Model.trouble (a_280)
  (cond
    ((and (consp a_280) (eq (car a_280) 'model)) (let* ((s_282 (nth 2 a_280))) s_282))
    (t (error "bottega: Model.trouble has no case for these arguments"))))

(defun scalpello-stacks-view-core--read-component (a_284 a_285 a_286 a_287 a_288)
  (let* ((s_289 a_284) (s_290 a_285) (s_291 a_286) (s_292 a_287) (s_293 a_288))
    (scalpello-stacks-view-core--of-kind
      s_289
      (scalpello-stacks-view-core--kind-from s_290)
      s_291
      s_292
      s_293)))

(defun scalpello-stacks-view-core--on-cluster (a_294 a_295 a_296)
  (let* ((s_297 a_294) (s_298 a_295) (s_299 a_296))
    (list 'placement s_297 (scalpello-stacks-view-core--environment-from s_298) s_299)))

(defun scalpello-stacks-view-core--concat (a b) (concat a b))

(defun scalpello-stacks-view-core--pledge-of (a_302 a_303)
  (let* ((s_304 a_302) (s_305 a_303)) (list 'pledge s_304 s_305)))

(defun scalpello-stacks-view-core--text-from (a_306)
  (cond
    ((and (consp a_306) (eq (car a_306) 'text)) (let* ((s_307 (nth 1 a_306))) (list s_307)))
    (t nil)))

(defun scalpello-stacks-view-core--all-of (a_309 a_310)
  (cond
    ((and (consp a_310) (eq (car a_310) 'none)) (list nil))
    ((and (consp a_310) (eq (car a_310) 'cell))
      (let* ((s_314 a_309) (s_315 (nth 1 a_310)) (s_316 (nth 2 a_310)))
        (scalpello-stacks-view-core--together
          (funcall s_314 s_315)
          (scalpello-stacks-view-core--all-of s_314 s_316))))
    (t nil)))

(defun scalpello-stacks-view-core--stack-of (a_320 a_321 a_322)
  (let* ((s_323 a_320) (s_324 a_321) (s_325 a_322)) (list 'stack s_323 s_324 s_325)))

(defun scalpello-stacks-view-core--toggle (a_326 a_327)
  (cond
    ((null a_327) (let* ((s_328 a_326)) (list s_328)))
    ((consp a_327)
      (let* ((s_329 a_326) (s_330 (car a_327)))
        (if (scalpello-stacks-view-core--same? s_330 s_329) nil (list s_329))))
    (t (error "bottega: toggle has no case for these arguments"))))

(defun scalpello-stacks-view-core--show (n) (number-to-string n))

(defun scalpello-stacks-view-core--Steady.image (a_332)
  (cond
    ((and (consp a_332) (eq (car a_332) 'steady)) (let* ((s_333 (nth 1 a_332))) s_333))
    (t (error "bottega: Steady.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-text (a_335)
  (let* ((s_336 a_335))
    (scalpello-stacks-view-core--concat
      (scalpello-stacks-view-core--Image.name s_336)
      (scalpello-stacks-view-core--concat ":" (scalpello-stacks-view-core--Image.version s_336)))))

(defun scalpello-stacks-view-core--Steady.presence (a_337)
  (cond
    ((and (consp a_337) (eq (car a_337) 'steady)) (let* ((s_339 (nth 2 a_337))) s_339))
    (t (error "bottega: Steady.presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.image (a_340)
  (cond
    ((and (consp a_340) (eq (car a_340) 'oneShot)) (let* ((s_341 (nth 1 a_340))) s_341))
    (t (error "bottega: OneShot.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--OneShot.pause (a_343)
  (cond
    ((and (consp a_343) (eq (car a_343) 'oneShot)) (let* ((s_345 (nth 2 a_343))) s_345))
    (t (error "bottega: OneShot.pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.image (a_346)
  (cond
    ((and (consp a_346) (eq (car a_346) 'live)) (let* ((s_348 (nth 2 a_346))) s_348))
    (t (error "bottega: Live.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--Live.ready (a_349)
  (cond
    ((and (consp a_349) (eq (car a_349) 'live)) (let* ((s_350 (nth 1 a_349))) s_350))
    (t (error "bottega: Live.ready has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.image (a_352)
  (cond
    ((and (consp a_352) (eq (car a_352) 'lastRun)) (let* ((s_354 (nth 2 a_352))) s_354))
    (t (error "bottega: LastRun.image has no case for these arguments"))))

(defun scalpello-stacks-view-core--LastRun.outcome (a_355)
  (cond
    ((and (consp a_355) (eq (car a_355) 'lastRun)) (let* ((s_356 (nth 1 a_355))) s_356))
    (t (error "bottega: LastRun.outcome has no case for these arguments"))))

(defun scalpello-stacks-view-core--health (a_358)
  (let* ((s_359 a_358))
    (if (scalpello-stacks-view-core--Component.synced s_359)
      (scalpello-stacks-view-core--health-by-kind
        (scalpello-stacks-view-core--Component.kind s_359)
        (scalpello-stacks-view-core--Component.declared s_359)
        (scalpello-stacks-view-core--Component.observed s_359))
      (list 'unsynced))))

(defun scalpello-stacks-view-core--health-in-words (a_360)
  (let* ((s_361 a_360))
    (scalpello-stacks-view-core--health-in-words/match5602
      s_361
      (scalpello-stacks-view-core--health s_361))))

(defun scalpello-stacks-view-core--toned (a_362 a_363)
  (let* ((s_364 a_362) (s_365 a_363)) (list 'span s_364 s_365)))

(defun scalpello-stacks-view-core--same? (a_366 a_367)
  (let* ((s_368 a_366) (s_369 a_367))
    (scalpello-stacks-view-core--not (scalpello-stacks-view-core--distinct? s_368 s_369))))

(defun scalpello-stacks-view-core--or (a_370 a_371)
  (cond
    (a_370 t)
    ((not a_370) (let* ((s_373 a_371)) s_373))
    (t (error "bottega: or has no case for these arguments"))))

(defun scalpello-stacks-view-core--++ (a_374 a_375)
  (cond
    ((null a_374) (let* ((s_377 a_375)) s_377))
    ((consp a_374)
      (let* ((s_379 (car a_374)) (s_380 (cdr a_374)) (s_381 a_375))
        (cons s_379 (scalpello-stacks-view-core--++ s_380 s_381))))
    (t (error "bottega: ++ has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.name (a_382)
  (cond
    ((and (consp a_382) (eq (car a_382) 'component)) (let* ((s_383 (nth 1 a_382))) s_383))
    (t (error "bottega: Component.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.components (a_388)
  (cond
    ((and (consp a_388) (eq (car a_388) 'placement)) (let* ((s_391 (nth 3 a_388))) s_391))
    (t (error "bottega: Placement.components has no case for these arguments"))))

(defun scalpello-stacks-view-core--Placement.cluster (a_392)
  (cond
    ((and (consp a_392) (eq (car a_392) 'placement)) (let* ((s_393 (nth 1 a_392))) s_393))
    (t (error "bottega: Placement.cluster has no case for these arguments"))))

(defun scalpello-stacks-view-core--plain (a_396)
  (let* ((s_397 a_396)) (list 'span (list 'neutral) s_397)))

(defun scalpello-stacks-view-core--Placement.environment (a_398)
  (cond
    ((and (consp a_398) (eq (car a_398) 'placement)) (let* ((s_400 (nth 2 a_398))) s_400))
    (t (error "bottega: Placement.environment has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.kind (a_402)
  (cond
    ((and (consp a_402) (eq (car a_402) 'component)) (let* ((s_404 (nth 2 a_402))) s_404))
    (t (error "bottega: Component.kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.declared (a_408)
  (cond
    ((and (consp a_408) (eq (car a_408) 'component)) (let* ((s_411 (nth 3 a_408))) s_411))
    (t (error "bottega: Component.declared has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.observed (a_414)
  (cond
    ((and (consp a_414) (eq (car a_414) 'component)) (let* ((s_419 (nth 5 a_414))) s_419))
    (t (error "bottega: Component.observed has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings (a_420)
  (let* ((s_421 a_420))
    (scalpello-stacks-view-core--warnings-of
      (scalpello-stacks-view-core--Stack.pledges s_421)
      (scalpello-stacks-view-core--Stack.placements s_421))))

(defun scalpello-stacks-view-core--Stack.name (a_422)
  (cond
    ((and (consp a_422) (eq (car a_422) 'stack)) (let* ((s_423 (nth 1 a_422))) s_423))
    (t (error "bottega: Stack.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.placements (a_426)
  (cond
    ((and (consp a_426) (eq (car a_426) 'stack)) (let* ((s_429 (nth 3 a_426))) s_429))
    (t (error "bottega: Stack.placements has no case for these arguments"))))

(defun scalpello-stacks-view-core--map (a_430 a_431)
  (cond
    ((null a_431) nil)
    ((consp a_431)
      (let* ((s_437 a_430) (s_438 (car a_431)) (s_439 (cdr a_431)))
        (cons (funcall s_437 s_438) (scalpello-stacks-view-core--map s_437 s_439))))
    (t (error "bottega: map has no case for these arguments"))))

(defun scalpello-stacks-view-core--nat=? (a_440 a_441) (= a_440 a_441))

(defun scalpello-stacks-view-core--length (a_442)
  (cond
    ((null a_442) 0)
    ((consp a_442)
      (let* ((s_446 (cdr a_442)))
        (scalpello-stacks-view-core--+ 1 (scalpello-stacks-view-core--length s_446))))
    (t (error "bottega: length has no case for these arguments"))))

(defun scalpello-stacks-view-core--headline/match7287 (_a_447 a_448 a_449)
  (cond
    ((and (null a_448) (null a_449))
      (scalpello-stacks-view-core--toned (list 'muted) "Stacks: reading..."))
    ((and (null a_448) (consp a_449))
      (let* ((s_452 (car a_449)))
        (scalpello-stacks-view-core--toned
          (list 'bad)
          (scalpello-stacks-view-core--concat "The stacks cannot be read: " s_452))))
    ((and (consp a_448) (null a_449))
      (let* ((s_454 (car a_448)))
        (scalpello-stacks-view-core-headline-of
          (scalpello-stacks-view-core--length s_454)
          (scalpello-stacks-view-core-all-warnings s_454))))
    ((and (consp a_448) (consp a_449))
      (let* ((s_456 (car a_448)) (s_457 (car a_449)))
        (scalpello-stacks-view-core--toned
          (list 'caution)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text
              (scalpello-stacks-view-core-headline-of
                (scalpello-stacks-view-core--length s_456)
                (scalpello-stacks-view-core-all-warnings s_456)))
            (scalpello-stacks-view-core--concat
              " (stale: "
              (scalpello-stacks-view-core--concat s_457 ")"))))))
    (t (error "bottega: headline/match7287 has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-out (a_458)
  (let* ((s_460 a_458))
    (list
      'page
      (scalpello-stacks-view-core--lay-blocks (scalpello-stacks-view-core--Layout.blocks s_460))
      (scalpello-stacks-view-core--Layout.anywhere s_460))))

(defun scalpello-stacks-view-core--kind-from (a_461)
  (let* ((s_462 a_461))
    (if (scalpello-stacks-view-core--same? s_462 "service")
      (list 'read (list 'service))
      (if (scalpello-stacks-view-core--same? s_462 "worker")
        (list 'read (list 'worker))
        (if (scalpello-stacks-view-core--same? s_462 "job")
          (list 'read (list 'job))
          (list
            'unreadable
            (scalpello-stacks-view-core--concat
              "«"
              (scalpello-stacks-view-core--concat
                s_462
                "» is not a kind: service, worker or job"))))))))

(defun scalpello-stacks-view-core--of-kind (a_463 a_464 a_465 a_466 a_467)
  (cond
    ((and (consp a_464) (eq (car a_464) 'unreadable))
      (let* ((s_468 a_463) (s_469 (nth 1 a_464)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_468
            (scalpello-stacks-view-core--concat ": " s_469)))))
    ((and (consp a_464) (eq (car a_464) 'read))
      (let* ((s_473 a_463) (s_474 (nth 1 a_464)) (s_475 a_465) (s_476 a_466) (s_477 a_467))
        (scalpello-stacks-view-core--component-read
          s_473
          s_474
          (scalpello-stacks-view-core--declared-from s_474 s_475)
          (scalpello-stacks-view-core--declared-from s_474 s_476)
          (scalpello-stacks-view-core--observed-from s_474 s_477))))
    (t (error "bottega: of-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--environment-from (a_478)
  (let* ((s_479 a_478))
    (if (scalpello-stacks-view-core--same? s_479 "production")
      (list 'production)
      (list 'staging))))

(defun scalpello-stacks-view-core--together (a_480 a_481)
  (cond
    ((and (consp a_480) (consp a_481))
      (let* ((s_483 (car a_480)) (s_484 (car a_481))) (list (cons s_483 s_484))))
    (t nil)))

(defun scalpello-stacks-view-core--Image.name (a_488)
  (cond
    ((and (consp a_488) (eq (car a_488) 'image)) (let* ((s_489 (nth 1 a_488))) s_489))
    (t (error "bottega: Image.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--Image.version (a_492)
  (cond
    ((and (consp a_492) (eq (car a_492) 'image)) (let* ((s_494 (nth 2 a_492))) s_494))
    (t (error "bottega: Image.version has no case for these arguments"))))

(defun scalpello-stacks-view-core--Component.synced (a_496)
  (cond
    ((and (consp a_496) (eq (car a_496) 'component)) (let* ((s_500 (nth 4 a_496))) s_500))
    (t (error "bottega: Component.synced has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-by-kind (a_502 a_503 a_504)
  (cond
    ((and (consp a_502) (eq (car a_502) 'service))
      (let* ((s_505 a_503) (s_506 a_504))
        (scalpello-stacks-view-core--health-steady s_505 s_506)))
    ((and (consp a_502) (eq (car a_502) 'worker))
      (let* ((s_507 a_503) (s_508 a_504))
        (scalpello-stacks-view-core--health-steady s_507 s_508)))
    ((and (consp a_502) (eq (car a_502) 'job))
      (let* ((s_509 a_503) (s_510 a_504))
        (scalpello-stacks-view-core--health-one-shot s_509 s_510)))
    (t (error "bottega: health-by-kind has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-in-words/match5602 (_a_511 a_512)
  (cond
    ((and (consp a_512) (eq (car a_512) 'aligned)) "aligned")
    ((and (consp a_512) (eq (car a_512) 'resting)) "resting")
    ((and (consp a_512) (eq (car a_512) 'unsynced)) "unsynced")
    ((and (consp a_512) (eq (car a_512) 'converging)) "converging")
    ((and (consp a_512) (eq (car a_512) 'broken)) "broken")
    (t (error "bottega: health-in-words/match5602 has no case for these arguments"))))

(defun scalpello-stacks-view-core--distinct? (a b) (not (string= a b)))

(defun scalpello-stacks-view-core--not (a_520)
  (cond (a_520 nil) ((not a_520) t) (t (error "bottega: not has no case for these arguments"))))

(defun scalpello-stacks-view-core--Stack.pledges (a_521)
  (cond
    ((and (consp a_521) (eq (car a_521) 'stack)) (let* ((s_523 (nth 2 a_521))) s_523))
    (t (error "bottega: Stack.pledges has no case for these arguments"))))

(defun scalpello-stacks-view-core--warnings-of (a_525 a_526)
  (cond
    ((null a_525) nil)
    ((consp a_525)
      (let* ((s_528 (car a_525)) (s_529 (cdr a_525)) (s_530 a_526))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--warning-from
            (scalpello-stacks-view-core--Pledge.name s_528)
            (scalpello-stacks-view-core--missing
              (lambda (a_531) (scalpello-stacks-view-core--pledged? a_531))
              (scalpello-stacks-view-core--Pledge.requires s_528)
              s_530)
            (scalpello-stacks-view-core--missing
              (lambda (a_532) (scalpello-stacks-view-core--kept? a_532))
              (scalpello-stacks-view-core--Pledge.requires s_528)
              s_530))
          (scalpello-stacks-view-core--warnings-of s_529 s_530))))
    (t (error "bottega: warnings-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--+ (a_533 a_534) (+ a_533 a_534))

(defun scalpello-stacks-view-core--Span.text (a_535)
  (cond
    ((and (consp a_535) (eq (car a_535) 'span)) (let* ((s_537 (nth 2 a_535))) s_537))
    (t (error "bottega: Span.text has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.blocks (a_538)
  (cond
    ((and (consp a_538) (eq (car a_538) 'layout)) (let* ((s_540 (nth 1 a_538))) s_540))
    (t (error "bottega: Layout.blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-blocks (a_542)
  (cond
    ((null a_542) nil)
    ((consp a_542)
      (let* ((s_545 (car a_542)) (s_546 (cdr a_542)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--lay-block s_545)
          (scalpello-stacks-view-core--lay-blocks s_546))))
    (t (error "bottega: lay-blocks has no case for these arguments"))))

(defun scalpello-stacks-view-core--Layout.anywhere (a_547)
  (cond
    ((and (consp a_547) (eq (car a_547) 'layout)) (let* ((s_550 (nth 2 a_547))) s_550))
    (t (error "bottega: Layout.anywhere has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-from (a_551 a_552)
  (cond
    ((and (consp a_551) (eq (car a_551) 'service))
      (let* ((s_553 a_552)) (scalpello-stacks-view-core--steady-from s_553)))
    ((and (consp a_551) (eq (car a_551) 'worker))
      (let* ((s_554 a_552)) (scalpello-stacks-view-core--steady-from s_554)))
    ((and (consp a_551) (eq (car a_551) 'job))
      (let* ((s_555 a_552)) (scalpello-stacks-view-core--one-shot-from s_555)))
    (t (error "bottega: declared-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-from (a_556 a_557)
  (cond
    ((and (consp a_556) (eq (car a_556) 'service))
      (let* ((s_558 a_557)) (scalpello-stacks-view-core--live-from s_558)))
    ((and (consp a_556) (eq (car a_556) 'worker))
      (let* ((s_559 a_557)) (scalpello-stacks-view-core--live-from s_559)))
    ((and (consp a_556) (eq (car a_556) 'job))
      (let* ((s_560 a_557)) (scalpello-stacks-view-core--last-run-from s_560)))
    (t (error "bottega: observed-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--component-read (a_561 a_562 a_563 a_564 a_565)
  (cond
    ((and (consp a_563) (eq (car a_563) 'read) (consp a_564) (eq (car a_564) 'read) (consp a_565) (eq (car a_565) 'read))
      (let* ((s_566 a_561) (s_567 a_562) (s_568 (nth 1 a_563)) (s_569 (nth 1 a_564)) (s_570 (nth 1 a_565)))
        (list
          'read
          (list
            'component
            s_566
            s_567
            s_568
            (scalpello-stacks-view-core--empty?
              (scalpello-stacks-view-core--touched s_567 s_568 s_569))
            s_570))))
    ((and (consp a_563) (eq (car a_563) 'unreadable))
      (let* ((s_571 a_561) (s_573 (nth 1 a_563)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_571
            (scalpello-stacks-view-core--concat ", in git: " s_573)))))
    ((and (consp a_564) (eq (car a_564) 'unreadable))
      (let* ((s_576 a_561) (s_579 (nth 1 a_564)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_576
            (scalpello-stacks-view-core--concat ", on the cluster: " s_579)))))
    ((and (consp a_565) (eq (car a_565) 'unreadable))
      (let* ((s_581 a_561) (s_585 (nth 1 a_565)))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            s_581
            (scalpello-stacks-view-core--concat ", observed: " s_585)))))
    (t (error "bottega: component-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-steady (a_586 a_587)
  (let* ((s_588 a_586) (s_589 a_587))
    (scalpello-stacks-view-core--health-steady/match4045
      s_588
      s_589
      (scalpello-stacks-view-core--Steady.presence s_588))))

(defun scalpello-stacks-view-core--health-one-shot (a_590 a_591)
  (let* ((s_592 a_590) (s_593 a_591))
    (scalpello-stacks-view-core--health-one-shot/match4076
      s_592
      s_593
      (scalpello-stacks-view-core--LastRun.outcome s_593))))

(defun scalpello-stacks-view-core--Pledge.name (a_594)
  (cond
    ((and (consp a_594) (eq (car a_594) 'pledge)) (let* ((s_595 (nth 1 a_594))) s_595))
    (t (error "bottega: Pledge.name has no case for these arguments"))))

(defun scalpello-stacks-view-core--pledged? (a_597)
  (let* ((s_598 a_597))
    (scalpello-stacks-view-core--declared-active?
      (scalpello-stacks-view-core--Component.kind s_598)
      (scalpello-stacks-view-core--Component.declared s_598))))

(defun scalpello-stacks-view-core--Pledge.requires (a_599)
  (cond
    ((and (consp a_599) (eq (car a_599) 'pledge)) (let* ((s_601 (nth 2 a_599))) s_601))
    (t (error "bottega: Pledge.requires has no case for these arguments"))))

(defun scalpello-stacks-view-core--missing (a_602 a_603 a_604)
  (cond
    ((null a_603) nil)
    ((consp a_603)
      (let* ((s_607 a_602) (s_608 (car a_603)) (s_609 (cdr a_603)) (s_610 a_604))
        (scalpello-stacks-view-core--keeping
          (scalpello-stacks-view-core--not
            (scalpello-stacks-view-core--somewhere? s_607 s_608 s_610))
          s_608
          (scalpello-stacks-view-core--missing s_607 s_609 s_610))))
    (t (error "bottega: missing has no case for these arguments"))))

(defun scalpello-stacks-view-core--kept? (a_611)
  (let* ((s_612 a_611))
    (scalpello-stacks-view-core--observed-alive?
      (scalpello-stacks-view-core--Component.kind s_612)
      (scalpello-stacks-view-core--Component.observed s_612))))

(defun scalpello-stacks-view-core--warning-from (a_613 a_614 a_615)
  (cond
    ((and (null a_614) (null a_615)) nil)
    ((consp a_614)
      (let* ((s_617 a_613) (s_618 (car a_614)) (s_619 (cdr a_614)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not undertake «"
            (scalpello-stacks-view-core--concat
              s_617
              (scalpello-stacks-view-core--concat
                "»: paused "
                (scalpello-stacks-view-core--enumerate (cons s_618 s_619)))))
          nil)))
    ((and (null a_614) (consp a_615))
      (let* ((s_621 a_613) (s_622 (car a_615)) (s_623 (cdr a_615)))
        (cons
          (scalpello-stacks-view-core--concat
            "does not deliver «"
            (scalpello-stacks-view-core--concat
              s_621
              (scalpello-stacks-view-core--concat
                "»: not answering "
                (scalpello-stacks-view-core--enumerate (cons s_622 s_623)))))
          nil)))
    (t (error "bottega: warning-from has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-block (a_624)
  (cond
    ((and (consp a_624) (eq (car a_624) 'heading))
      (let* ((s_626 (nth 1 a_624)))
        (cons (list 'laid (list 'heading-line) nil (cons s_626 nil) nil) nil)))
    ((and (consp a_624) (eq (car a_624) 'note))
      (let* ((s_628 (nth 1 a_624)))
        (cons (list 'laid (list 'note-line) nil (cons s_628 nil) nil) nil)))
    ((and (consp a_624) (eq (car a_624) 'table))
      (let* ((s_630 (nth 1 a_624)) (s_631 (nth 2 a_624)) (s_632 (nth 3 a_624)))
        (scalpello-stacks-view-core--++
          (scalpello-stacks-view-core--header-if
            (scalpello-stacks-view-core--none-left? s_630)
            (scalpello-stacks-view-core--fill
              (scalpello-stacks-view-core--widen
                (scalpello-stacks-view-core--widths
                  (scalpello-stacks-view-core--items-of s_631))
                (scalpello-stacks-view-core--lengths s_630))
              s_630))
          (scalpello-stacks-view-core--lay-entries
            (scalpello-stacks-view-core--widen
              (scalpello-stacks-view-core--widths (scalpello-stacks-view-core--items-of s_631))
              (scalpello-stacks-view-core--lengths s_630))
            s_632
            s_631))))
    (t (error "bottega: lay-block has no case for these arguments"))))

(defun scalpello-stacks-view-core--steady-from (a_633)
  (cond
    ((and (consp a_633) (eq (car a_633) 'cell) (consp (nth 1 a_633)) (eq (car (nth 1 a_633)) 'text) (consp (nth 2 a_633)) (eq (car (nth 2 a_633)) 'cell) (consp (nth 1 (nth 2 a_633))) (eq (car (nth 1 (nth 2 a_633))) 'number) (consp (nth 2 (nth 2 a_633))) (eq (car (nth 2 (nth 2 a_633))) 'none))
      (let* ((s_634 (nth 1 (nth 1 a_633))) (s_635 (nth 1 (nth 1 (nth 2 a_633)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_634
            (scalpello-stacks-view-core--image-from s_634))
          (list 'active s_635))))
    ((and (consp a_633) (eq (car a_633) 'cell) (consp (nth 1 a_633)) (eq (car (nth 1 a_633)) 'text) (consp (nth 2 a_633)) (eq (car (nth 2 a_633)) 'cell) (consp (nth 1 (nth 2 a_633))) (eq (car (nth 1 (nth 2 a_633))) 'text) (consp (nth 2 (nth 2 a_633))) (eq (car (nth 2 (nth 2 a_633))) 'none))
      (let* ((s_636 (nth 1 (nth 1 a_633))) (s_637 (nth 1 (nth 1 (nth 2 a_633)))))
        (scalpello-stacks-view-core--with-presence
          (scalpello-stacks-view-core--image-read
            s_636
            (scalpello-stacks-view-core--image-from s_636))
          (list 'paused s_637))))
    (t
      (list
        'unreadable
        "does not have the shape of a declared state: it needs the image and the replicas, or the reason of the pause"))))

(defun scalpello-stacks-view-core--one-shot-from (a_639)
  (cond
    ((and (consp a_639) (eq (car a_639) 'cell) (consp (nth 1 a_639)) (eq (car (nth 1 a_639)) 'text) (consp (nth 2 a_639)) (eq (car (nth 2 a_639)) 'none))
      (let* ((s_640 (nth 1 (nth 1 a_639))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_640
            (scalpello-stacks-view-core--image-from s_640))
          nil)))
    ((and (consp a_639) (eq (car a_639) 'cell) (consp (nth 1 a_639)) (eq (car (nth 1 a_639)) 'text) (consp (nth 2 a_639)) (eq (car (nth 2 a_639)) 'cell) (consp (nth 1 (nth 2 a_639))) (eq (car (nth 1 (nth 2 a_639))) 'text) (consp (nth 2 (nth 2 a_639))) (eq (car (nth 2 (nth 2 a_639))) 'none))
      (let* ((s_641 (nth 1 (nth 1 a_639))) (s_642 (nth 1 (nth 1 (nth 2 a_639)))))
        (scalpello-stacks-view-core--with-pause
          (scalpello-stacks-view-core--image-read
            s_641
            (scalpello-stacks-view-core--image-from s_641))
          (list s_642))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's declared state: it needs the image, and the reason if it is paused"))))

(defun scalpello-stacks-view-core--live-from (a_644)
  (cond
    ((and (consp a_644) (eq (car a_644) 'cell) (consp (nth 1 a_644)) (eq (car (nth 1 a_644)) 'number) (consp (nth 2 a_644)) (eq (car (nth 2 a_644)) 'cell) (consp (nth 1 (nth 2 a_644))) (eq (car (nth 1 (nth 2 a_644))) 'text) (consp (nth 2 (nth 2 a_644))) (eq (car (nth 2 (nth 2 a_644))) 'none))
      (let* ((s_645 (nth 1 (nth 1 a_644))) (s_646 (nth 1 (nth 1 (nth 2 a_644)))))
        (list 'read (list 'live s_645 s_646))))
    (t
      (list
        'unreadable
        "does not have the shape of an observed state: it needs the ready replicas and the image"))))

(defun scalpello-stacks-view-core--last-run-from (a_648)
  (cond
    ((and (consp a_648) (eq (car a_648) 'cell) (consp (nth 1 a_648)) (eq (car (nth 1 a_648)) 'text) (consp (nth 2 a_648)) (eq (car (nth 2 a_648)) 'cell) (consp (nth 1 (nth 2 a_648))) (eq (car (nth 1 (nth 2 a_648))) 'text) (consp (nth 2 (nth 2 a_648))) (eq (car (nth 2 (nth 2 a_648))) 'none))
      (let* ((s_649 (nth 1 (nth 1 a_648))) (s_650 (nth 1 (nth 1 (nth 2 a_648)))))
        (list 'read (list 'lastRun (scalpello-stacks-view-core--outcome-from s_649) s_650))))
    (t
      (list
        'unreadable
        "does not have the shape of a job's observed state: it needs the outcome and the image"))))

(defun scalpello-stacks-view-core--touched (a_652 a_653 a_654)
  (cond
    ((and (consp a_652) (eq (car a_652) 'service))
      (let* ((s_655 a_653) (s_656 a_654))
        (scalpello-stacks-view-core--touched-steady s_655 s_656)))
    ((and (consp a_652) (eq (car a_652) 'worker))
      (let* ((s_657 a_653) (s_658 a_654))
        (scalpello-stacks-view-core--touched-steady s_657 s_658)))
    ((and (consp a_652) (eq (car a_652) 'job))
      (let* ((s_659 a_653) (s_660 a_654))
        (scalpello-stacks-view-core--touched-one-shot s_659 s_660)))
    (t (error "bottega: touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--empty? (a_661)
  (cond
    ((null a_661) t)
    ((consp a_661) nil)
    (t (error "bottega: empty? has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-steady/match4045 (a_664 a_665 a_666)
  (cond
    ((and (consp a_666) (eq (car a_666) 'paused))
      (let* ((s_668 a_665))
        (if (scalpello-stacks-view-core--nat=? (scalpello-stacks-view-core--Live.ready s_668) 0)
          (list 'resting)
          (list 'converging))))
    ((and (consp a_666) (eq (car a_666) 'active))
      (let* ((s_670 a_664) (s_671 a_665) (s_672 (nth 1 a_666)))
        (if (scalpello-stacks-view-core--and (scalpello-stacks-view-core--nat=? s_672 (scalpello-stacks-view-core--Live.ready s_671)) (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--Steady.image s_670)) (scalpello-stacks-view-core--Live.image s_671)))
          (list 'aligned)
          (list 'converging))))
    (t (error "bottega: health-steady/match4045 has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4076 (a_673 a_674 a_675)
  (cond
    ((and (consp a_675) (eq (car a_675) 'failed)) (list 'broken))
    ((and (consp a_675) (eq (car a_675) 'in-progress)) (list 'converging))
    ((and (consp a_675) (eq (car a_675) 'succeeded))
      (let* ((s_680 a_673) (s_681 a_674))
        (if (scalpello-stacks-view-core--same? (scalpello-stacks-view-core--image-text (scalpello-stacks-view-core--OneShot.image s_680)) (scalpello-stacks-view-core--LastRun.image s_681))
          (list 'aligned)
          (list 'converging))))
    ((and (consp a_675) (eq (car a_675) 'never-ran))
      (let* ((s_682 a_673) (s_683 a_674))
        (scalpello-stacks-view-core--health-one-shot/match4076/match4087
          s_682
          s_683
          (scalpello-stacks-view-core--OneShot.pause s_682))))
    (t (error "bottega: health-one-shot/match4076 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active? (a_684 a_685)
  (cond
    ((and (consp a_684) (eq (car a_684) 'service))
      (let* ((s_686 a_685))
        (scalpello-stacks-view-core--declared-active?/match4362
          s_686
          (list 'service)
          (scalpello-stacks-view-core--Steady.presence s_686))))
    ((and (consp a_684) (eq (car a_684) 'worker))
      (let* ((s_687 a_685))
        (scalpello-stacks-view-core--declared-active?/match4375
          s_687
          (list 'worker)
          (scalpello-stacks-view-core--Steady.presence s_687))))
    ((and (consp a_684) (eq (car a_684) 'job))
      (let* ((s_688 a_685))
        (scalpello-stacks-view-core--declared-active?/match4388
          s_688
          (list 'job)
          (scalpello-stacks-view-core--OneShot.pause s_688))))
    (t (error "bottega: declared-active? has no case for these arguments"))))

(defun scalpello-stacks-view-core--somewhere? (a_689 a_690 a_691)
  (cond
    ((null a_691) nil)
    ((consp a_691)
      (let* ((s_694 a_689) (s_695 a_690) (s_696 (car a_691)) (s_697 (cdr a_691)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--production?
              (scalpello-stacks-view-core--Placement.environment s_696))
            (scalpello-stacks-view-core--among-these?
              s_694
              s_695
              (scalpello-stacks-view-core--Placement.components s_696)))
          (scalpello-stacks-view-core--somewhere? s_694 s_695 s_697))))
    (t (error "bottega: somewhere? has no case for these arguments"))))

(defun scalpello-stacks-view-core--keeping (a_698 a_699 a_700)
  (cond
    (a_698 (let* ((s_701 a_699) (s_702 a_700)) (cons s_701 s_702)))
    ((not a_698) (let* ((s_704 a_700)) s_704))
    (t (error "bottega: keeping has no case for these arguments"))))

(defun scalpello-stacks-view-core--observed-alive? (a_705 a_706)
  (cond
    ((and (consp a_705) (eq (car a_705) 'service))
      (let* ((s_707 a_706))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_707))))
    ((and (consp a_705) (eq (car a_705) 'worker))
      (let* ((s_708 a_706))
        (scalpello-stacks-view-core--≤? 1 (scalpello-stacks-view-core--Live.ready s_708))))
    ((and (consp a_705) (eq (car a_705) 'job))
      (let* ((s_709 a_706))
        (scalpello-stacks-view-core--observed-alive?/match4413
          s_709
          (list 'job)
          (scalpello-stacks-view-core--LastRun.outcome s_709))))
    (t (error "bottega: observed-alive? has no case for these arguments"))))

(defun scalpello-stacks-view-core--enumerate (a_710)
  (cond
    ((null a_710) "")
    ((and (consp a_710) (null (cdr a_710))) (let* ((s_711 (car a_710))) s_711))
    ((consp a_710)
      (let* ((s_712 (car a_710)) (s_713 (cdr a_710)))
        (scalpello-stacks-view-core--concat
          s_712
          (scalpello-stacks-view-core--concat
            ", "
            (scalpello-stacks-view-core--enumerate s_713)))))
    (t (error "bottega: enumerate has no case for these arguments"))))

(defun scalpello-stacks-view-core--none-left? (a_714)
  (cond
    ((null a_714) t)
    ((consp a_714) nil)
    (t (error "bottega: none-left? has no case for these arguments"))))

(defun scalpello-stacks-view-core--items-of (a_717)
  (cond
    ((null a_717) nil)
    ((consp a_717)
      (let* ((s_720 (car a_717)) (s_721 (cdr a_717)))
        (cons
          (scalpello-stacks-view-core--Entry.item s_720)
          (scalpello-stacks-view-core--items-of s_721))))
    (t (error "bottega: items-of has no case for these arguments"))))

(defun scalpello-stacks-view-core--widths (a_722)
  (cond
    ((null a_722) nil)
    ((consp a_722)
      (let* ((s_725 (car a_722)) (s_726 (cdr a_722)))
        (scalpello-stacks-view-core--widen
          (scalpello-stacks-view-core--widths s_726)
          (scalpello-stacks-view-core--lengths (scalpello-stacks-view-core--Item.cells s_725)))))
    (t (error "bottega: widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--lengths (a_727)
  (cond
    ((null a_727) nil)
    ((consp a_727)
      (let* ((s_728 (car a_727)) (s_729 (cdr a_727)))
        (cons
          (scalpello-stacks-view-core--string-length
            (scalpello-stacks-view-core--Span.text s_728))
          (scalpello-stacks-view-core--lengths s_729))))
    (t (error "bottega: lengths has no case for these arguments"))))

(defun scalpello-stacks-view-core--widen (a_730 a_731)
  (cond
    ((null a_730) (let* ((s_732 a_731)) s_732))
    ((and (consp a_730) (null a_731))
      (let* ((s_733 (car a_730)) (s_734 (cdr a_730))) (cons s_733 s_734)))
    ((and (consp a_730) (consp a_731))
      (let* ((s_735 (car a_730)) (s_736 (cdr a_730)) (s_737 (car a_731)) (s_738 (cdr a_731)))
        (cons
          (scalpello-stacks-view-core--larger s_735 s_737)
          (scalpello-stacks-view-core--widen s_736 s_738))))
    (t (error "bottega: widen has no case for these arguments"))))

(defun scalpello-stacks-view-core--fill (a_739 a_740)
  (cond
    ((null a_740) nil)
    ((consp a_740)
      (let* ((s_742 a_739) (s_743 (car a_740)) (s_744 (cdr a_740)))
        (cons
          (scalpello-stacks-view-core--filled
            (scalpello-stacks-view-core--none-left? s_744)
            (scalpello-stacks-view-core--first-width s_742)
            s_743)
          (scalpello-stacks-view-core--fill
            (scalpello-stacks-view-core--other-widths s_742)
            s_744))))
    (t (error "bottega: fill has no case for these arguments"))))

(defun scalpello-stacks-view-core--header-if (a_745 a_746)
  (cond
    (a_745 nil)
    ((not a_745)
      (let* ((s_750 a_746)) (cons (list 'laid (list 'header-line) nil s_750 nil) nil)))
    (t (error "bottega: header-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-entries (a_751 a_752 a_753)
  (cond
    ((null a_753) nil)
    ((consp a_753)
      (let* ((s_758 a_751) (s_759 a_752) (s_760 (car a_753)) (s_761 (cdr a_753)))
        (cons
          (list
            'laid
            (list 'row-line)
            (list
              (scalpello-stacks-view-core--Item.id
                (scalpello-stacks-view-core--Entry.item s_760)))
            (scalpello-stacks-view-core--fill
              s_758
              (scalpello-stacks-view-core--Item.cells
                (scalpello-stacks-view-core--Entry.item s_760)))
            (scalpello-stacks-view-core--Item.actions
              (scalpello-stacks-view-core--Entry.item s_760)))
          (scalpello-stacks-view-core--++
            (scalpello-stacks-view-core--details-if
              (scalpello-stacks-view-core--open?
                (scalpello-stacks-view-core--Item.id
                  (scalpello-stacks-view-core--Entry.item s_760))
                s_759)
              (scalpello-stacks-view-core--Entry.details s_760))
            (scalpello-stacks-view-core--lay-entries s_758 s_759 s_761)))))
    (t (error "bottega: lay-entries has no case for these arguments"))))

(defun scalpello-stacks-view-core--image-from (a_762)
  (let* ((s_763 a_762))
    (scalpello-stacks-view-core--image-from-parts (scalpello-stacks-view-core--split s_763 ":"))))

(defun scalpello-stacks-view-core--image-read (a_764 a_765)
  (cond
    ((consp a_765) (let* ((s_767 (car a_765))) (list 'read s_767)))
    ((null a_765)
      (let* ((s_768 a_764))
        (list
          'unreadable
          (scalpello-stacks-view-core--concat
            "«"
            (scalpello-stacks-view-core--concat
              s_768
              "» cannot be declared: an image needs a real version, not «latest»")))))
    (t (error "bottega: image-read has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-presence (a_769 a_770)
  (cond
    ((and (consp a_769) (eq (car a_769) 'read))
      (let* ((s_771 (nth 1 a_769)) (s_772 a_770)) (list 'read (list 'steady s_771 s_772))))
    ((and (consp a_769) (eq (car a_769) 'unreadable))
      (let* ((s_773 (nth 1 a_769))) (list 'unreadable s_773)))
    (t (error "bottega: with-presence has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-pause (a_775 a_776)
  (cond
    ((and (consp a_775) (eq (car a_775) 'read))
      (let* ((s_777 (nth 1 a_775)) (s_778 a_776)) (list 'read (list 'oneShot s_777 s_778))))
    ((and (consp a_775) (eq (car a_775) 'unreadable))
      (let* ((s_779 (nth 1 a_775))) (list 'unreadable s_779)))
    (t (error "bottega: with-pause has no case for these arguments"))))

(defun scalpello-stacks-view-core--outcome-from (a_781)
  (let* ((s_782 a_781))
    (if (scalpello-stacks-view-core--same? s_782 "succeeded")
      (list 'succeeded)
      (if (scalpello-stacks-view-core--same? s_782 "failed")
        (list 'failed)
        (if (scalpello-stacks-view-core--same? s_782 "in progress")
          (list 'in-progress)
          (list 'never-ran))))))

(defun scalpello-stacks-view-core--touched-steady (a_783 a_784)
  (let* ((s_785 a_783) (s_786 a_784))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--Steady.image s_785)
          (scalpello-stacks-view-core--Steady.image s_786)))
      (list 'the-image)
      (scalpello-stacks-view-core--presence-touched
        (scalpello-stacks-view-core--Steady.presence s_785)
        (scalpello-stacks-view-core--Steady.presence s_786)))))

(defun scalpello-stacks-view-core--touched-one-shot (a_787 a_788)
  (let* ((s_789 a_787) (s_790 a_788))
    (scalpello-stacks-view-core--add-if
      (scalpello-stacks-view-core--not
        (scalpello-stacks-view-core--same-image?
          (scalpello-stacks-view-core--OneShot.image s_789)
          (scalpello-stacks-view-core--OneShot.image s_790)))
      (list 'the-image)
      (scalpello-stacks-view-core--add-if
        (scalpello-stacks-view-core--not
          (scalpello-stacks-view-core--same-pause?
            (scalpello-stacks-view-core--OneShot.pause s_789)
            (scalpello-stacks-view-core--OneShot.pause s_790)))
        (list 'the-pause)
        nil))))

(defun scalpello-stacks-view-core--and (a_791 a_792)
  (cond
    (a_791 (let* ((s_793 a_792)) s_793))
    ((not a_791) nil)
    (t (error "bottega: and has no case for these arguments"))))

(defun scalpello-stacks-view-core--health-one-shot/match4076/match4087 (_a_795 _a_796 a_797)
  (cond
    ((null a_797) (list 'converging))
    ((consp a_797) (list 'resting))
    (t (error "bottega: health-one-shot/match4076/match4087 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4362 (_a_803 _a_804 a_805)
  (cond
    ((and (consp a_805) (eq (car a_805) 'active))
      (let* ((s_808 (nth 1 a_805))) (scalpello-stacks-view-core--≤? 1 s_808)))
    ((and (consp a_805) (eq (car a_805) 'paused)) nil)
    (t (error "bottega: declared-active?/match4362 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4375 (_a_812 _a_813 a_814)
  (cond
    ((and (consp a_814) (eq (car a_814) 'active))
      (let* ((s_817 (nth 1 a_814))) (scalpello-stacks-view-core--≤? 1 s_817)))
    ((and (consp a_814) (eq (car a_814) 'paused)) nil)
    (t (error "bottega: declared-active?/match4375 has no case for these arguments"))))

(defun scalpello-stacks-view-core--declared-active?/match4388 (_a_821 _a_822 a_823)
  (cond
    ((null a_823) t)
    ((consp a_823) nil)
    (t (error "bottega: declared-active?/match4388 has no case for these arguments"))))

(defun scalpello-stacks-view-core--production? (a_829)
  (cond
    ((and (consp a_829) (eq (car a_829) 'production)) t)
    ((and (consp a_829) (eq (car a_829) 'staging)) nil)
    (t (error "bottega: production? has no case for these arguments"))))

(defun scalpello-stacks-view-core--among-these? (a_830 a_831 a_832)
  (cond
    ((null a_832) nil)
    ((consp a_832)
      (let* ((s_835 a_830) (s_836 a_831) (s_837 (car a_832)) (s_838 (cdr a_832)))
        (scalpello-stacks-view-core--or
          (scalpello-stacks-view-core--and
            (scalpello-stacks-view-core--same?
              s_836
              (scalpello-stacks-view-core--Component.name s_837))
            (funcall s_835 s_837))
          (scalpello-stacks-view-core--among-these? s_835 s_836 s_838))))
    (t (error "bottega: among-these? has no case for these arguments"))))

(defun scalpello-stacks-view-core--≤? (a_839 a_840) (<= a_839 a_840))

(defun scalpello-stacks-view-core--observed-alive?/match4413 (_a_841 _a_842 a_843)
  (cond ((and (consp a_843) (eq (car a_843) 'failed)) nil) (t t)))

(defun scalpello-stacks-view-core--Entry.item (a_849)
  (cond
    ((and (consp a_849) (eq (car a_849) 'entry)) (let* ((s_851 (nth 1 a_849))) s_851))
    (t (error "bottega: Entry.item has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.cells (a_853)
  (cond
    ((and (consp a_853) (eq (car a_853) 'item)) (let* ((s_856 (nth 2 a_853))) s_856))
    (t (error "bottega: Item.cells has no case for these arguments"))))

(defun scalpello-stacks-view-core--string-length (s) (length s))

(defun scalpello-stacks-view-core--larger (a_859 a_860)
  (let* ((s_861 a_859) (s_862 a_860))
    (if (scalpello-stacks-view-core--≤? s_861 s_862) s_862 s_861)))

(defun scalpello-stacks-view-core--first-width (a_863)
  (cond
    ((null a_863) 0)
    ((consp a_863) (let* ((s_864 (car a_863))) s_864))
    (t (error "bottega: first-width has no case for these arguments"))))

(defun scalpello-stacks-view-core--filled (a_866 a_867 a_868)
  (cond
    (a_866 (let* ((s_870 a_868)) s_870))
    ((not a_866)
      (let* ((s_871 a_867) (s_872 a_868))
        (list
          'span
          (scalpello-stacks-view-core--Span.tone s_872)
          (scalpello-stacks-view-core--concat
            (scalpello-stacks-view-core--Span.text s_872)
            (scalpello-stacks-view-core--spaces
              (scalpello-stacks-view-core--+
                (scalpello-stacks-view-core--gap)
                (scalpello-stacks-view-core--∸
                  s_871
                  (scalpello-stacks-view-core--string-length
                    (scalpello-stacks-view-core--Span.text s_872)))))))))
    (t (error "bottega: filled has no case for these arguments"))))

(defun scalpello-stacks-view-core--other-widths (a_873)
  (cond
    ((null a_873) nil)
    ((consp a_873) (let* ((s_875 (cdr a_873))) s_875))
    (t (error "bottega: other-widths has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.id (a_876)
  (cond
    ((and (consp a_876) (eq (car a_876) 'item)) (let* ((s_878 (nth 1 a_876))) s_878))
    (t (error "bottega: Item.id has no case for these arguments"))))

(defun scalpello-stacks-view-core--Item.actions (a_881)
  (cond
    ((and (consp a_881) (eq (car a_881) 'item)) (let* ((s_885 (nth 3 a_881))) s_885))
    (t (error "bottega: Item.actions has no case for these arguments"))))

(defun scalpello-stacks-view-core--open? (a_886 a_887)
  (cond
    ((null a_887) nil)
    ((consp a_887)
      (let* ((s_889 a_886) (s_890 (car a_887))) (scalpello-stacks-view-core--same? s_890 s_889)))
    (t (error "bottega: open? has no case for these arguments"))))

(defun scalpello-stacks-view-core--Entry.details (a_891)
  (cond
    ((and (consp a_891) (eq (car a_891) 'entry)) (let* ((s_894 (nth 2 a_891))) s_894))
    (t (error "bottega: Entry.details has no case for these arguments"))))

(defun scalpello-stacks-view-core--details-if (a_895 a_896)
  (cond
    (a_895
      (let* ((s_898 a_896))
        (scalpello-stacks-view-core--lay-details
          (scalpello-stacks-view-core--widths s_898)
          s_898)))
    ((not a_895) nil)
    (t (error "bottega: details-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--split (s sep) (split-string s (regexp-quote sep)))

(defun scalpello-stacks-view-core--image-from-parts (a_903)
  (cond
    ((and (consp a_903) (consp (cdr a_903)) (null (cdr (cdr a_903))))
      (let* ((s_904 (car a_903)) (s_905 (car (cdr a_903))))
        (scalpello-stacks-view-core--with-version s_904 s_905)))
    (t nil)))

(defun scalpello-stacks-view-core--same-image? (a_907 a_908)
  (let* ((s_909 a_907) (s_910 a_908))
    (scalpello-stacks-view-core--same?
      (scalpello-stacks-view-core--image-text s_909)
      (scalpello-stacks-view-core--image-text s_910))))

(defun scalpello-stacks-view-core--presence-touched (a_911 a_912)
  (cond
    ((and (consp a_911) (eq (car a_911) 'active) (consp a_912) (eq (car a_912) 'active))
      (let* ((s_913 (nth 1 a_911)) (s_914 (nth 1 a_912)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--nat=? s_913 s_914))
          (list 'the-replicas)
          nil)))
    ((and (consp a_911) (eq (car a_911) 'paused) (consp a_912) (eq (car a_912) 'paused))
      (let* ((s_915 (nth 1 a_911)) (s_916 (nth 1 a_912)))
        (scalpello-stacks-view-core--add-if
          (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_915 s_916))
          (list 'the-pause)
          nil)))
    ((and (consp a_911) (eq (car a_911) 'active) (consp a_912) (eq (car a_912) 'paused))
      (cons (list 'the-pause) nil))
    ((and (consp a_911) (eq (car a_911) 'paused) (consp a_912) (eq (car a_912) 'active))
      (cons (list 'the-pause) (cons (list 'the-replicas) nil)))
    (t (error "bottega: presence-touched has no case for these arguments"))))

(defun scalpello-stacks-view-core--add-if (a_921 a_922 a_923)
  (cond
    (a_921 (let* ((s_924 a_922) (s_925 a_923)) (cons s_924 s_925)))
    ((not a_921) (let* ((s_927 a_923)) s_927))
    (t (error "bottega: add-if has no case for these arguments"))))

(defun scalpello-stacks-view-core--same-pause? (a_928 a_929)
  (cond
    ((and (null a_928) (null a_929)) t)
    ((and (consp a_928) (consp a_929))
      (let* ((s_930 (car a_928)) (s_931 (car a_929)))
        (scalpello-stacks-view-core--same? s_930 s_931)))
    (t nil)))

(defun scalpello-stacks-view-core--Span.tone (a_934)
  (cond
    ((and (consp a_934) (eq (car a_934) 'span)) (let* ((s_935 (nth 1 a_934))) s_935))
    (t (error "bottega: Span.tone has no case for these arguments"))))

(defun scalpello-stacks-view-core--gap () 2)

(defun scalpello-stacks-view-core--∸ (a_937 a_938) (max 0 (- a_937 a_938)))

(defun scalpello-stacks-view-core--spaces (a_939)
  (cond
    ((eql a_939 0) "")
    ((> a_939 0)
      (let* ((s_940 (1- a_939)))
        (scalpello-stacks-view-core--concat " " (scalpello-stacks-view-core--spaces s_940))))
    (t (error "bottega: spaces has no case for these arguments"))))

(defun scalpello-stacks-view-core--lay-details (a_941 a_942)
  (cond
    ((null a_942) nil)
    ((consp a_942)
      (let* ((s_946 a_941) (s_947 (car a_942)) (s_948 (cdr a_942)))
        (cons
          (list
            'laid
            (list 'detail-line)
            (list (scalpello-stacks-view-core--Item.id s_947))
            (cons
              (scalpello-stacks-view-core--indent)
              (scalpello-stacks-view-core--fill
                s_946
                (scalpello-stacks-view-core--Item.cells s_947)))
            (scalpello-stacks-view-core--Item.actions s_947))
          (scalpello-stacks-view-core--lay-details s_946 s_948))))
    (t (error "bottega: lay-details has no case for these arguments"))))

(defun scalpello-stacks-view-core--with-version (a_949 a_950)
  (let* ((s_951 a_949) (s_952 a_950))
    (scalpello-stacks-view-core--decide
      (scalpello-stacks-view-core--real-version? s_952)
      (lambda (yes_953) (list (list 'image s_951 s_952 yes_953)))
      (lambda (_x_954) nil))))

(defun scalpello-stacks-view-core--indent () (list 'span (list 'neutral) "    "))

(defun scalpello-stacks-view-core--real-version? (a_955)
  (let* ((s_956 a_955))
    (scalpello-stacks-view-core--and
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_956 ""))
      (scalpello-stacks-view-core--not (scalpello-stacks-view-core--same? s_956 "latest")))))

(defun scalpello-stacks-view-core--decide (a_957 a_958 a_959)
  (cond
    (a_957 (let* ((s_961 a_958)) (funcall s_961 (list 'tt))))
    ((not a_957) (let* ((s_965 a_959)) (funcall s_965 (list 'tt))))
    (t (error "bottega: decide has no case for these arguments"))))

(provide 'scalpello-stacks-view-core)
;;; scalpello-stacks-view-core.el ends here
