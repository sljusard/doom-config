;;; modules/org/file-handling/org-update-filename-slug.el -*- lexical-binding: t; -*-

(require 'my-org-lib (expand-file-name "../org-lib" (dir!)))

(defvar my/org-update-filename-slug-functions nil
  "Functions called with OLD-FILE and NEW-FILE after a slug rename.")

(defvar my/org-update-filename-slug-rules
  '(("roam/"         . "\\(?:[0-9]\\{14\\}-\\)?")
    ("log/projects/" . "project-[0-9]\\{4\\}-[0-9]\\{3\\}-"))
  "Alist of (DIR . PREFIX-REGEXP), DIR relative to `org-roam-directory'.
The filename part matching PREFIX-REGEXP is kept and the rest is replaced
by the #+TITLE slug.  Files whose name doesn't match are left alone.")

(defun my/org-update-filename-slug--rule (file)
  (seq-find (lambda (rule)
              (file-in-directory-p file (expand-file-name (car rule) org-roam-directory)))
            my/org-update-filename-slug-rules))

(defun my/org-update-filename-slug--rename ()
  "Rename the current file so its slug matches #+TITLE.
Only files covered by `my/org-update-filename-slug-rules' are renamed.
Return the new path, or nil."
  (when-let* ((old-file buffer-file-name)
              ((derived-mode-p 'org-mode))
              ((not (bound-and-true-p org-capture-mode)))
              (rule (my/org-update-filename-slug--rule old-file))
              (old-name (file-name-nondirectory old-file))
              ((string-match (concat "\\`" (cdr rule)) old-name))
              (prefix (match-string 0 old-name))
              ;; read from the buffer: the DB may still hold the old title
              (title (cadr (assoc "TITLE" (org-collect-keywords '("TITLE")))))
              (slug (org-roam-node-slug (org-roam-node-create :title title)))
              ((not (string-empty-p slug))))
    (let ((new-file (expand-file-name (concat prefix slug ".org")
                                      (file-name-directory old-file))))
      (cond
       ((string-equal old-file new-file) nil)
       ((file-exists-p new-file)
        (message "Not renaming %s: %s already exists"
                 old-name (file-name-nondirectory new-file))
        nil)
       (t
        (rename-file old-file new-file)
        (set-visited-file-name new-file t t)
        (org-roam-db-clear-file old-file)
        (org-roam-db-update-file new-file)
        (my/org--set-file-property "PREV_FILENAME" old-name)
        ;; re-runs this hook, but the name matches the title now
        (save-buffer)
        (run-hook-with-args 'my/org-update-filename-slug-functions old-file new-file)
        new-file)))))

(defun my/org-update-filename-slug ()
  "Rename the current file slug according to the #+TITLE."
  (interactive)
  (if-let* ((new-file (my/org-update-filename-slug--rename)))
      (message "Renamed to %s" (file-name-nondirectory new-file))
    (message "Nothing to rename")))

(defun my/org-update-filename-slug-on-save ()
  ;; demoted: autosave runs this every few seconds, an error would repeat
  (with-demoted-errors "Filename slug update failed: %S"
    (when-let* ((new-file (my/org-update-filename-slug--rename)))
      (message "Renamed to %s" (file-name-nondirectory new-file)))))

(defun my/org-update-filename-slug-all ()
  "Rename every file whose slug doesn't match its #+TITLE.
Only files covered by `my/org-update-filename-slug-rules' are checked."
  (interactive)
  (let ((n 0))
    (dolist (rule my/org-update-filename-slug-rules)
      (let ((dir (expand-file-name (car rule) org-roam-directory)))
        (when (file-directory-p dir)
          (dolist (file (my/org--files dir))
            ;; an earlier rename's hooks may have renamed this file already
            (when (file-exists-p file)
              (my/org--call-in-file
               file
               (lambda ()
                 (when (my/org-update-filename-slug--rename)
                   (cl-incf n)))))))))
    (message "Renamed %d file(s)." n)))

(after! org-roam
  (add-hook 'after-save-hook #'my/org-update-filename-slug-on-save))
