;;; modules/org-timestamps.el -*- lexical-binding: t; -*-

(defvar my/inhibit-org-update-modified nil
  "When non-nil, `my/org-update-modified' does nothing.")

;; Automatic ':MODIFIED:' property in 'org-mode'
(defun my/org-update-modified ()
  "Updates or creates :MODIFIED: property. Will work
only if :CREATED: is present"
  (when (and (derived-mode-p 'org-mode)
             (not my/inhibit-org-update-modified))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward "^\\([ \t]*\\):CREATED:.*$" nil t)
        (let ((indent (match-string 1))
              (created-end (line-end-position))
              (drawer-end (save-excursion
                            (re-search-forward "^[ \t]*:END:[ \t]*$" nil t)
                            (line-beginning-position))))
          ;; works only if :CREATED: is in the property drawer
          (when drawer-end
            (save-excursion
              (goto-char created-end)
              (when (re-search-forward "^[ \t]*:MODIFIED:.*\n" drawer-end t)
                (replace-match "")))
            (goto-char created-end)
            (insert (format "\n%s:MODIFIED: %s"
                            indent
                            (format-time-string (org-time-stamp-format t 'inactive))))))))))

(add-hook 'before-save-hook #'my/org-update-modified)
