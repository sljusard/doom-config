;;; modules/org/org-attach.el -*- lexical-binding: t; -*-

(setq org-attach-use-inheritance t)
(setq org-startup-with-inline-images t)
(setq org-attach-auto-tag nil)
(setq org-image-max-width 300)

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
