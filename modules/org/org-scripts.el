;;; modules/org/org-scripts.el -*- lexical-binding: t; -*-

(require 'my-org-lib (expand-file-name "org-lib" (dir!)))

;; #+AUTHOR replacer
(defun my/org-replace-author (old new)
  "Replace `#+AUTHOR: OLD' with `#+AUTHOR: NEW' in every .org file under `org-directory'."
  (interactive (list (read-string "Old author: ")
                     (read-string "New author: ")))
  (let ((re (format "^[ \t]*#\\+AUTHOR:[ \t]*%s[ \t]*$" (regexp-quote old)))
        (n 0))
    (dolist (file (my/org--files org-directory))
      (my/org--call-in-file
       file
       (lambda ()
         (let ((case-fold-search t)
               (changed nil))
           (goto-char (point-min))
           (while (re-search-forward re nil t)
             (replace-match (concat "#+AUTHOR: " new) t t)
             (setq changed t))
           (when changed
             (my/org--save-keeping-modified)
             (cl-incf n))))))
    (message "Updated #+AUTHOR in %d file(s)." n)))
