;;; modules/org/org-tags.el -*- lexical-binding: t; -*-

(setq org-tag-alist
      '(("draft" . ?w)
        ("revise" . ?r)
        ("outdated" . ?o)
        ("archived" . ?a)
        ("temp" . ?t)
        ))

(setq org-archive-tag "archived")
(setq org-tags-exclude-from-inheritance '("journal"))
