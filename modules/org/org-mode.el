;;; modules/org/org-mode.el -*- lexical-binding: t; -*-

(load! "org-lib.el")
(load! "org-timestamps.el")
(load! "org-transliteration.el")
(load! "org-templates.el")
(load! "org-autosave.el")
(load! "org-scripts.el")
(load! "file-handling/org-update-filename-slug.el")
(load! "file-handling/org-toggle-link-type.el")
(load! "file-handling/org-fix-backlinks.el")

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")
(setq org-agenda-files
      '("~/org/log/"
        "~/org/log/journals/"
        "~/org/log/tasks/"
        "~/org/log/projects/"))

(setq org-hide-emphasis-markers t)

(setq calendar-week-start-day 1)

;; 'org-roam' settings
(setq org-roam-directory "~/org/")
(setq org-roam-db-location "~/org/org-roam.db")
(setq org-roam-dailies-directory "log/")
(org-roam-db-autosync-mode)


;; 'org-attach' settings
(setq org-attach-use-inheritance t)
(setq org-startup-with-inline-images t)
(setq org-attach-auto-tag nil)
(setq org-image-max-width 300)

;; time settings
;; (setenv "TZ" "UTC0")
(setq system-time-locale "C")
(setq org-timestamp-formats '("%Y-%m-%d %a" . "%Y-%m-%d %a %H:%M %z"))
(setq org-property-format "%s %s")

;; org-log
(setq org-log-done 'time)
(setq org-log-into-drawer t)
(setq org-habit-show-habits-only-for-today nil)
(setq org-agenda-start-with-log-mode t)
(setq org-agenda-log-mode-items '(clock))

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
(setq org-tag-alist
      '(("draft" . ?w)
        ("revise" . ?r)
        ("outdated" . ?o)
        ("archived" . ?a)
        ("temp" . ?t)
        ))

;; 'org-attach' file renamer
(after! org-attach
  (defun my/org-attach-rename-on-attach (file)
    "Rename attachment on copying it to org-attach folder."
    (let* ((ext (file-name-extension file t))
           (new-name (concat (format-time-string "image-%Y%m%d%H%M%S" nil t) ext))
           (temp-path (expand-file-name new-name temporary-file-directory)))
      (copy-file file temp-path t)
      temp-path))
  (advice-add 'org-attach-attach :filter-args
              (lambda (args)
                (cons (my/org-attach-rename-on-attach (car args))
                      (cdr args)))))
