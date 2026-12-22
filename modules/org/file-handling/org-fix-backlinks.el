;;; modules/org/file-handling/org-fix-backlinks.el -*- lexical-binding: t; -*-

(require 'my-org-lib (expand-file-name "../org-lib" (dir!)))

(defun my/org-fix-backlinks--in-buffer (old new)
  "Repoint file: links to OLD in the current buffer to NEW.
Return the number of updated links."
  (let ((dir (file-name-directory buffer-file-name))
        (n 0))
    (goto-char (point-min))
    (while (search-forward (file-name-nondirectory old) nil t)
      ;; from match start: at the end of a plain link the context isn't the link
      (when-let* ((link (my/org--link-at (match-beginning 0)))
                  ((string= (org-element-property :type link) "file"))
                  (path (org-element-property :path link))
                  ((string= (expand-file-name path dir) old)))
        (let ((search (org-element-property :search-option link)))
          (goto-char (my/org--replace-link
                      link
                      (concat "file:"
                              (if (file-name-absolute-p path)
                                  (abbreviate-file-name new)
                                (file-relative-name new dir))
                              (when search (concat "::" search)))))
          (cl-incf n))))
    n))

(defun my/org-fix-backlinks--run (old new)
  "Repoint every file: link to OLD under `org-roam-directory' to NEW.
Return the number of updated links."
  (let ((old (expand-file-name old))
        (new (expand-file-name new))
        (links 0)
        (files 0))
    (dolist (file (my/org--files))
      ;; a save below can rename another note via the slug hook
      (when (and (file-exists-p file)
                 (my/org--file-contains-p file (file-name-nondirectory old)))
        (let ((n (my/org--call-in-file
                  file
                  (lambda ()
                    (let ((n (my/org-fix-backlinks--in-buffer old new)))
                      (when (> n 0)
                        (my/org--save-keeping-modified))
                      n)))))
          (when (> n 0)
            (cl-incf links n)
            (cl-incf files)))))
    (message "Updated %d link(s) in %d file(s)." links files)
    links))

(defun my/org-fix-backlinks (old)
  "Repoint file: links to OLD so they point to the current file.
OLD is taken from the :PREV_FILENAME: property, or asked for."
  (interactive
   (list (if-let* ((prev (my/org--file-property "PREV_FILENAME")))
             (expand-file-name prev)
           (read-file-name "Old file name: "))))
  (unless buffer-file-name
    (user-error "Buffer is not visiting a file"))
  (my/org-fix-backlinks--run old buffer-file-name))

(add-hook 'my/org-update-filename-slug-functions #'my/org-fix-backlinks--run)
