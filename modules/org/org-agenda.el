;;; modules/org/org-agenda.el -*- lexical-binding: t; -*-

(after! org-agenda
  (dolist (cmd '(("p" "Projects" todo "PROJ")
                 ("i" "Ideas" todo "IDEA")))
    (setf (alist-get (car cmd) org-agenda-custom-commands nil nil #'equal)
          (cdr cmd))))

(defun my/org-agenda-overview ()
  "Show the agenda on top, PROJ (left) and IDEA (right) lists below."
  (interactive)
  (require 'org-agenda)
  (let ((org-agenda-sticky t)
        (org-agenda-window-setup 'current-window))
    ;; An existing sticky buffer is reused without refreshing.
    (dolist (buf (buffer-list))
      (when (string-match-p "\\`\\*Org Agenda(\\(?:a\\|p\\|i\\)[:)]"
                            (buffer-name buf))
        (kill-buffer buf)))
    (delete-other-windows)
    (let* ((bottom-left (split-window nil nil 'below))
           (bottom-right (split-window bottom-left nil 'right)))
      (org-agenda nil "a")
      (with-selected-window bottom-left (org-agenda nil "p"))
      (with-selected-window bottom-right (org-agenda nil "i")))))

(map! :leader :desc "Overview" "o a o" #'my/org-agenda-overview)
