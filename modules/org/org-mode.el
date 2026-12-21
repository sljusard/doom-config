;;; modules/org/org-mode.el -*- lexical-binding: t; -*-

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

(load! "org-lib.el")
(load! "org-timestamps.el")
(load! "org-roam.el")
(load! "org-backlinks.el")
(load! "org-graph-view.el")
(load! "org-attach.el")
(load! "org-templates.el")
(load! "org-autosave.el")
(load! "org-scripts.el")
(load! "org-ui.el")
(load! "file-handling/org-update-filename-slug.el")
(load! "file-handling/org-toggle-link-type.el")
(load! "file-handling/org-fix-backlinks.el")

(setq org-agenda-files
      (mapcar (lambda (dir) (expand-file-name dir org-directory))
              '("log/" "log/journals/" "log/tasks/" "log/projects/")))

(setq org-hide-emphasis-markers t)

(setq calendar-week-start-day 1)

(setq org-property-format "%s %s")

;; time settings
;; (setenv "TZ" "UTC0")
(setq system-time-locale "C")
(setq org-timestamp-formats '("%Y-%m-%d %a" . "%Y-%m-%d %a %H:%M %z"))

;; org-log
(setq org-log-done 'time)
(setq org-log-into-drawer t)
(setq org-habit-show-habits-only-for-today nil)
(setq org-agenda-start-with-log-mode t)
(setq org-agenda-log-mode-items '(clock))

(after! org
  (setf (alist-get 'state org-log-note-headings)
        "State %s from %S %t"))

;; close task "as of yesterday": repeaters (.+1d, ++1d) reschedule to today
(map! :after org
      :map org-mode-map
      :localleader
      "y" #'org-todo-yesterday)
(map! :after org-agenda
      :map org-agenda-mode-map
      :localleader
      "y" #'org-agenda-todo-yesterday)

;; tags
(setq org-archive-tag "archived")
(setq org-tag-alist
      '(("draft" . ?w)
        ("revise" . ?r)
        ("outdated" . ?o)
        ("archived" . ?a)
        ("temp" . ?t)
        ))


(defun my/open-org-index ()
  "Open index.org in `org-directory'."
  (interactive)
  (find-file (expand-file-name "index.org" org-directory)))

(map! :leader "n i" #'my/open-org-index)
