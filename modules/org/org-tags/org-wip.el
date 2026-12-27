;;; modules/org/org-tags/org-wip.el -*- lexical-binding: t; -*-

(defun my/org-unfold-wip ()
  "Reveal the path to each explicitly tagged WIP heading and expand its subtree."
  (when (derived-mode-p 'org-mode)
    (let ((org-use-tag-inheritance nil))
      (org-map-entries
       (lambda ()
         (org-fold-show-context 'link)
         (org-fold-show-subtree))
       "WIP" nil 'archive))))

(add-hook 'find-file-hook #'my/org-unfold-wip t)

(defface my/org-wip-heading
  '((t :inherit warning :weight bold))
  "Face for the title of a WIP heading."
  :group 'org-faces)

(defun my/org-match-wip-heading (limit)
  "Find the next heading explicitly tagged WIP before LIMIT."
  (let ((case-fold-search nil))
    (catch 'found
      (while (re-search-forward org-complex-heading-regexp limit t)
        (when (and (match-beginning 5)
                   (string-match-p ":WIP:" (match-string-no-properties 5)))
          (throw 'found t))))))

(defun my/org-highlight-wip ()
  (font-lock-add-keywords
   nil '((my/org-match-wip-heading (4 'my/org-wip-heading prepend lax))) 'append))

(add-hook 'org-mode-hook #'my/org-highlight-wip)
