;;; modules/org/org-timestamps.el -*- lexical-binding: t; -*-

(defvar my/inhibit-org-update-modified nil
  "When non-nil, `my/org-update-modified' does nothing.")

;; Automatic ':MODIFIED:' property in 'org-mode'
(defun my/org-update-modified ()
  "Updates or creates :MODIFIED: property. Will work
only if :CREATED: is present"
  (when (and (derived-mode-p 'org-mode)
             (not my/inhibit-org-update-modified))
    (let ((stamp (format-time-string (org-time-stamp-format t 'inactive))))
      (save-excursion
        (goto-char (point-min))
        (while (re-search-forward "^\\([ \t]*\\):CREATED:.*$" nil t)
          (let ((indent (match-string 1))
                (created-end (line-end-position))
                (drawer-end (save-excursion
                              (re-search-forward "^[ \t]*:END:[ \t]*$" nil t)
                              (line-beginning-position))))
            ;; rorks only if :CREATED: is in the property drawer
            (when drawer-end
              (goto-char created-end)
              (if (re-search-forward "^[ \t]*:MODIFIED:[ \t]*\\(.*?\\)[ \t]*$" drawer-end t)
                  ;; rewriting an unchanged value would still add undo entries
                  (unless (string= (match-string 1) stamp)
                    (replace-match stamp t t nil 1))
                (insert (format "\n%s:MODIFIED: %s" indent stamp))))))))))

(add-hook 'before-save-hook #'my/org-update-modified)
