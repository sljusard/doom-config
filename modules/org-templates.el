;;; modules/org-templates.el -*- lexical-binding: t; -*-

(after! org-roam
    (setq org-roam-capture-templates
        '(
            ("d" "Default" plain "%?"
            :target (file+head "roam/%<%Y%m%d%H%M%S>-${slug}.org"
                                ":PROPERTIES:\n:CREATED: %U\n:END:\n#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n")
            :unnarrowed t)
            ("p" "Project" plain "%?"
            :target (file+head "log/projects/project-%<%Y>-%(my/org-roam-project-next-index)-${slug}.org"
                                "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+CATEGORY: Project\n#+STARTUP: show2levels\n* PROJ ${title} [%]\n:PROPERTIES:\n:COOKIE_DATA: todo recursive\n:END:")
            :unnarrowed t)
            ("j" "Journal" entry "* %<%d> %? %<%Y>"
            :target (file+head "log/journals/journal-%<%Y>-%<%m>.org"
                            "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+STARTUP: fold\n#+FILETAGS: :journal:")
            :unnarrowed t)
            ))

    (setq org-roam-dailies-capture-templates
        '(("j" "Journal" entry "* %<%d> %(my/month-russian-genitive) %<%Y>\n%?"
            :target (file+head "journals/journal-%<%Y>-%<%m>.org"
                            "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+STARTUP: fold\n#+FILETAGS: :journal:")
            :unnarrowed t
            :prepare-finalize org-id-get-create)))
)

(setq org-capture-templates
    '(("e" "Entry [TS+ID] (sibling)" entry
       (function my/org-capture-goto-parent)
       "* %?\n:PROPERTIES:\n:CREATED: %U\n:END:"
       :prepare-finalize org-id-get-create)
      ("E" "Entry [TS+ID] (child)" entry
       (function my/org-capture-goto-current)
       "* %?\n:PROPERTIES:\n:CREATED: %U\n:END:"
       :prepare-finalize org-id-get-create)
      ("g" "Videogame" entry
       (file+headline "videogames.org" "Библиотека")
       "** %?\n:PROPERTIES:\n:RELEASE_DATE:\n:DEVELOPER:\n:PUBLISHER:\n:FIRST_LAUNCH:\n:LAST_LAUNCH:\n:PLAYTIME:\n:END:\n"
       :prepare-finalize org-id-get-create)
      ("i" "Idea" entry
       (file+headline "log/ideas.org" "Обдумать")
       "** IDEA %?")
      ))

;; Capture targets relative to the cursor
(defun my/org-capture-goto-current ()
  "Capture target: the heading at point, so the entry becomes its child."
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an org-mode buffer"))
  (org-back-to-heading t))

(defun my/org-capture-goto-parent ()
  "Capture target: the parent of the heading at point, so the entry becomes
its sibling.  At top level, target the end of the file instead."
  (unless (derived-mode-p 'org-mode)
    (user-error "Not in an org-mode buffer"))
  (unless (org-up-heading-safe)
    (goto-char (point-max))))


;; =================
;; === FOOTNOTES ===
;; =================
;; - It's not viable to move 'Entry [TS+ID]' templates to 'org-roam-capture-templates' for auto ID acquisition
;; due to the lack of 'function' support. Just leave it in 'org-capture-templates' with ':prepare-finalize'
