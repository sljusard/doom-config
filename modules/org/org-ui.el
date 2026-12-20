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
  :hook (org-mode . org-appear-mode)
  :config
  (setq org-appear-autolinks t
        org-appear-autoemphasis t
        org-appear-autosubmarkers t))

(use-package! visual-fill-column
  :hook (org-mode . visual-fill-column-mode)
  :config
  (setq-default visual-fill-column-width 100
                visual-fill-column-center-text t))

(add-hook 'org-mode-hook #'visual-line-mode)

;; ================= ;;
;; === File tree === ;;
;; ================= ;;

(defun my/org-file-tree ()
  "Show `org-directory' alone in the treemacs sidebar."
  (interactive)
  (let ((default-directory org-directory))
    (treemacs-add-and-display-current-project-exclusively)))

(defun my/treemacs-hide-org-roam-db-p (file _path)
  "Hide the org-roam database from the treemacs tree."
  (equal file "org-roam.db"))

(after! treemacs
  (treemacs-follow-mode 1)
  (add-to-list 'treemacs-ignored-file-predicates #'my/treemacs-hide-org-roam-db-p))

(map! :leader "n T" #'my/org-file-tree)
