;;; modules/treemacs.el -*- lexical-binding: t; -*-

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
