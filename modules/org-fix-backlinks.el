;;; modules/org-fix-backlinks.el -*- lexical-binding: t; -*-

(defun my/org-fix-backlinks--contains-p (file string)
  "Return non-nil if FILE (or its buffer, when visited) contains STRING."
  (if-let* ((buf (find-buffer-visiting file)))
      (with-current-buffer buf
        (save-excursion
          (save-restriction
            (widen)
            (goto-char (point-min))
            (search-forward string nil t))))
    (with-temp-buffer
      (insert-file-contents file)
      (search-forward string nil t))))

(defun my/org-fix-backlinks--in-buffer (old new)
  "Repoint file: links to OLD in the current buffer to NEW.
Return the number of updated links."
  (let ((dir (file-name-directory buffer-file-name))
        (n 0))
    (goto-char (point-min))
    (while (search-forward (file-name-nondirectory old) nil t)
      ;; from match start: at the end of a plain link the context isn't the link
      (when-let* ((link (save-excursion
                          (goto-char (match-beginning 0))
                          (org-element-lineage (org-element-context) '(link) t)))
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
    (dolist (file (directory-files-recursively org-roam-directory "\\.org\\'"))
      ;; a save below can rename another note via the slug hook
      (when (and (file-exists-p file)
                 (my/org-fix-backlinks--contains-p file (file-name-nondirectory old)))
        (let ((n (my/org--call-in-file
                  file
                  (lambda ()
                    (let ((n (my/org-fix-backlinks--in-buffer old new)))
                      (when (> n 0)
                        (let ((my/inhibit-org-update-modified t))
                          (save-buffer)))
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
   (list (if-let* ((prev (org-entry-get (point-min) "PREV_FILENAME")))
             (expand-file-name prev)
           (read-file-name "Old file name: "))))
  (unless buffer-file-name
    (user-error "Buffer is not visiting a file"))
  (my/org-fix-backlinks--run old buffer-file-name))
