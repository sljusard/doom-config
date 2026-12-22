;;; modules/org/org-ui.el -*- lexical-binding: t; -*-

;; ============================= ;;
;; === Obsidian-like preview === ;;
;; ============================= ;;

(use-package! org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :config
  ;; Boxed timestamps may clash with the %z in `org-timestamp-formats'.
  (setq org-modern-timestamp nil)
  (setq org-modern-todo nil)
  (setq org-modern-checkbox nil)
  (setq org-modern-priority nil))

(use-package! org-appear
  :defer t
  :config
  (setq org-appear-autolinks t
        org-appear-autoemphasis t
        org-appear-autosubmarkers t))


;; 'org-appear' toggle
(define-globalized-minor-mode my/global-org-appear-mode org-appear-mode
  (lambda () (when (derived-mode-p 'org-mode) (org-appear-mode 1)))
  :group 'org-appear)

(defun my/toggle-org-appear ()
  "Toggle `org-appear-mode' in all org buffers."
  (interactive)
  (my/global-org-appear-mode 'toggle)
  (message "org-appear %s" (if my/global-org-appear-mode "enabled" "disabled")))

(map! :leader :desc "org-appear" "t a" #'my/toggle-org-appear)

;; (use-package! visual-fill-column
;;   :hook (org-mode . visual-fill-column-mode)
;;   :config
;;   (setq-default visual-fill-column-width 100
;;                 visual-fill-column-center-text t))

;; (add-hook 'org-mode-hook #'visual-line-mode)
