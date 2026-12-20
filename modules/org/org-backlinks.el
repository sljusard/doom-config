;;; modules/org/org-backlinks.el -*- lexical-binding: t; -*-

(defun my/org-roam--outside-notes-p (buffer)
  "Return non-nil if BUFFER visits a file or directory outside `org-roam-directory'."
  (with-current-buffer buffer
    (and (or buffer-file-name (derived-mode-p 'dired-mode))
         (not (file-in-directory-p (or buffer-file-name default-directory)
                                   org-roam-directory)))))

(defun my/org-roam-hide-backlinks-outside-notes (&optional _frame)
  "Close the backlinks sidebar when the selected window leaves the notes."
  (when (and (eq (org-roam-buffer--visibility) 'visible)
             (my/org-roam--outside-notes-p (window-buffer)))
    (org-roam-buffer-toggle)))

(defun my/org-roam-toggle-backlinks ()
  "Toggle the backlinks sidebar; it can only be opened from an org-roam note."
  (interactive)
  (unless (or (eq (org-roam-buffer--visibility) 'visible)
              (and buffer-file-name (org-roam-file-p)))
    (user-error "Not in an org-roam note"))
  (org-roam-buffer-toggle))

(set-popup-rule! "^\\*org-roam\\*$"
  :side 'right :width 0.3 :quit nil :ttl nil :select nil :modeline nil)

(after! org-roam
  ;; The unlinked references section needs ripgrep built with PCRE2.
  (setq org-roam-mode-sections
        '(org-roam-backlinks-section
          org-roam-reflinks-section
          org-roam-unlinked-references-section))
  (add-hook 'window-buffer-change-functions #'my/org-roam-hide-backlinks-outside-notes))

(map! :leader "n r r" #'my/org-roam-toggle-backlinks)
