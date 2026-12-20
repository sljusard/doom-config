;;; modules/org/file-handling/org-file-handling.el -*- lexical-binding: t; -*-

(load! "org-update-filename-slug.el")
(load! "org-toggle-link-type.el")
(load! "org-fix-backlinks.el")

(defun my/org--files (&optional dir)
  "Return all .org files under DIR, `org-roam-directory' by default."
  (directory-files-recursively (or dir org-roam-directory) "\\.org\\'"))

(defun my/org--file-contains-p (file string)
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

(defun my/org--call-in-file (file fn)
  "Call FN in FILE's widened buffer, killing the buffer if it wasn't open."
  (let* ((visiting (find-buffer-visiting file))
         (buf (or visiting (find-file-noselect file t))))
    (unwind-protect
        (with-current-buffer buf
          (org-with-wide-buffer (funcall fn)))
      (when (and (not visiting) (buffer-live-p buf))
        (kill-buffer buf)))))

(defun my/org--save-keeping-modified ()
  "Save the current buffer without updating its :MODIFIED: property."
  (let ((my/inhibit-org-update-modified t))
    (save-buffer)))

(defun my/org--file-property (name)
  "Return the file-level property NAME of the current buffer."
  (org-entry-get (point-min) name))

(defun my/org--set-file-property (name value)
  "Set the file-level property NAME of the current buffer to VALUE."
  (org-entry-put (point-min) name value))

(defun my/org--link-at (&optional pos)
  "Return the link element at POS (point by default), or nil."
  (save-excursion
    (when pos (goto-char pos))
    (org-element-lineage (org-element-context) '(link) t)))

(defun my/org--replace-link (link target)
  "Replace the LINK element with a link to TARGET, keeping its description.
Return the end position of the new link."
  (let* ((desc-beg (org-element-property :contents-begin link))
         (desc (and desc-beg
                    (buffer-substring-no-properties
                     desc-beg (org-element-property :contents-end link))))
         (beg (org-element-property :begin link))
         (end (- (org-element-property :end link)
                 (org-element-property :post-blank link))))
    (save-excursion
      (delete-region beg end)
      (goto-char beg)
      (insert (org-link-make-string target desc))
      (point))))
