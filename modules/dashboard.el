;;; modules/dashboard.el -*- lexical-binding: t; -*-

(defun my/open-org-index ()
  "Open index.org in `org-directory'."
  (interactive)
  (find-file (expand-file-name "index.org" org-directory)))

(map! :leader "n i" #'my/open-org-index)

;; Dashboard module loads after this file, so add the entry at render time.
(defadvice! my/dashboard-add-org-index-a (&rest _)
  :before #'+dashboard-widget-shortmenu
  (add-to-list '+dashboard-menu-sections
               '("Open org index"
                 :icon (nerd-icons-octicon "nf-oct-home" :face '+dashboard-menu-title)
                 :action my/open-org-index)))
