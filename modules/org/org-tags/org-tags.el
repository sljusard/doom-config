;;; modules/org/org-tags/org-tags.el -*- lexical-binding: t; -*-

(setq org-archive-tag "ARCHIVE")
(setq org-tags-exclude-from-inheritance '("journal" "log" "index" "WIP"))

(after! org
  (setq org-tag-alist
        `(("draft" . ?w)
          ("revise" . ?r)
          ("outdated" . ?o)
          ("WIP" . ?W)
          (,org-archive-tag . ?a)
          ("temp" . ?t)))

  (load! "org-wip.el"))

(load! "org-rename-tag.el")
