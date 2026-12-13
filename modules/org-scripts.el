;;; modules/org-scripts.el -*- lexical-binding: t; -*-

;; #+AUTHOR replacer
(defun my/org-replace-author (old new)
  "Replace `#+AUTHOR: OLD' with `#+AUTHOR: NEW' in every .org file under `org-directory'."
  (interactive (list (read-string "Old author: ")
                     (read-string "New author: ")))
  (let ((files (directory-files-recursively org-directory "\\.org\\'"))
        (n 0))
    (dolist (file files)
      (let* ((visiting (find-buffer-visiting file))
             (buf (or visiting (find-file-noselect file t)))
             (changed nil))
        (with-current-buffer buf
          (save-excursion
            (goto-char (point-min))
            (let ((case-fold-search t))
              (while (re-search-forward
                      (format "^[ \t]*#\\+AUTHOR:[ \t]*%s[ \t]*$" (regexp-quote old))
                      nil t)
                (replace-match (concat "#+AUTHOR: " new) t t)
                (setq changed t))))
          (when changed
            (let ((my/inhibit-org-update-modified t))
              (save-buffer))
            (cl-incf n)))
        (when (and (not visiting) (buffer-live-p buf))
          (kill-buffer buf))))
    (message "Updated #+AUTHOR in %d file(s)." n)))

(defun my/org-roam-rename-file-to-title ()
  "Rename org-roam file slug according to the #+TITLE."
  (interactive)
  (when-let* ((node (org-roam-node-at-point))
              (title (org-roam-node-title node))
              (new-slug (org-roam-node-slug node))
              (old-file (buffer-file-name))
              (dir (file-name-directory old-file)))
    ;; keeping timestamp prefix if present (e.g. 20240101120000-*.org)
    (let* ((old-name (file-name-nondirectory old-file))
           (timestamp (if (string-match "^\\([0-9]\\{14\\}\\)-" old-name)
                          (concat (match-string 1 old-name) "-")
                        ""))
           (new-file (expand-file-name
                      (concat timestamp new-slug ".org") dir)))
      (unless (string-equal old-file new-file)
        (rename-file old-file new-file)
        (set-visited-file-name new-file t t)
        (org-roam-db-sync)
        (message "Renamed to %s" (file-name-nondirectory new-file))))))
