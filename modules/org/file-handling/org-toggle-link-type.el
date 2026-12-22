;;; modules/org/file-handling/org-toggle-link-type.el -*- lexical-binding: t; -*-

(require 'my-org-lib (expand-file-name "../org-lib" (dir!)))

(defun my/org--id-to-file-target (id)
  "Return a file: link target, relative to the current file, for ID."
  (require 'org-roam)
  (let* ((node (or (org-roam-node-from-id id)
                   (user-error "Unknown ID: %s" id)))
         (file (org-roam-node-file node))
         (search (my/org--call-in-file
                  file
                  (lambda ()
                    (goto-char (or (org-find-property "ID" id)
                                   (user-error "ID %s not found in %s" id file)))
                    (when (org-at-heading-p)
                      (org-link-heading-search-string))))))
    (concat "file:" (file-relative-name file (file-name-directory buffer-file-name))
            (when search (concat "::" search)))))

(defun my/org--file-to-id-target (path search)
  "Return an id: link target for PATH and its SEARCH option."
  (let ((file (expand-file-name path (file-name-directory buffer-file-name))))
    (unless (and (string-suffix-p ".org" file) (file-exists-p file))
      (user-error "Not an existing .org file: %s" path))
    (concat "id:"
            (or (my/org--call-in-file
                 file
                 (lambda ()
                   (goto-char (point-min))
                   (cond (search
                          ;; default `query-to-create' would offer to add a missing heading
                          (let ((org-link-search-must-match-exact-headline t))
                            (org-link-search search nil t))
                          (org-id-get))
                         ((not (org-at-heading-p))
                          (org-id-get)))))
                (user-error "No ID at %s%s" path (if search (concat "::" search) ""))))))

(defun my/org-toggle-link-type ()
  "Toggle the link at point between id: and a relative file: link.
Heading targets become file:PATH::*Heading and back."
  (interactive)
  (unless buffer-file-name
    (user-error "Buffer is not visiting a file"))
  (let* ((link (or (my/org--link-at)
                   (user-error "No link at point")))
         (path (org-element-property :path link))
         (target (pcase (org-element-property :type link)
                   ("id" (my/org--id-to-file-target path))
                   ("file" (my/org--file-to-id-target
                            path (org-element-property :search-option link)))
                   (_ (user-error "Not an id: or file: link")))))
    (my/org--replace-link link target)
    (message "Link → %s" target)))
