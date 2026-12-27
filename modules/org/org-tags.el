;;; modules/org/org-tags.el -*- lexical-binding: t; -*-

(require 'my-org-lib (expand-file-name "org-lib" (dir!)))

(after! org
    (setq org-tag-alist
        `(("draft" . ?w)
            ("revise" . ?r)
            ("outdated" . ?o)
            ("WIP" . ?W)
            (,org-archive-tag . ?a)
            ("temp" . ?t)
            )))

(setq org-archive-tag "ARCHIVE")
(setq org-tags-exclude-from-inheritance '("journal" "log" "index"))

;; =============================
;; === WIP tag functionality ===
;; =============================

(defun my/org-unfold-wip ()
  "Reveal the path to each explicitly tagged WIP heading and expand its subtree."
  (when (derived-mode-p 'org-mode)
    (let ((org-use-tag-inheritance nil))
      (org-map-entries
       (lambda ()
         (org-fold-show-context 'link)
         (org-fold-show-subtree))
       "WIP" nil 'archive))))

(add-hook 'find-file-hook #'my/org-unfold-wip t)

(defface my/org-wip-heading
  '((t :inherit warning :weight bold))
  "Face for the title of a WIP heading."
  :group 'org-faces)

(defun my/org-match-wip-heading (limit)
  "Find the next heading explicitly tagged WIP before LIMIT."
  (let ((case-fold-search nil))
    (catch 'found
      (while (re-search-forward org-complex-heading-regexp limit t)
        (when (and (match-beginning 5)
                   (string-match-p ":WIP:" (match-string-no-properties 5)))
          (throw 'found t))))))

(defun my/org-highlight-wip ()
  (font-lock-add-keywords
   nil '((my/org-match-wip-heading (4 'my/org-wip-heading prepend lax))) 'append))

(add-hook 'org-mode-hook #'my/org-highlight-wip)

;; ==================
;; === Tag rename ===
;; ==================

(defconst my/org-rename-tag--filetags-re "^[ \t]*#\\+FILETAGS:\\(.*\\)$")

(defun my/org-rename-tag--split (string)
  (split-string string "[: \t]+" t))

(defun my/org-rename-tag--replace (tags old new)
  (delete-dups (mapcar (lambda (tag) (if (string= tag old) new tag)) tags)))

(defun my/org-rename-tag--collect ()
  "Return the sorted tags used in headlines and #+FILETAGS of all notes."
  (require 'org)
  (let (tags)
    (with-temp-buffer
      (dolist (file (my/org--files))
        (erase-buffer)
        (insert-file-contents file)
        (let ((case-fold-search nil))
          (goto-char (point-min))
          (while (re-search-forward org-tag-line-re nil t)
            (setq tags (nconc (my/org-rename-tag--split (match-string 2)) tags))))
        (let ((case-fold-search t))
          (goto-char (point-min))
          (while (re-search-forward my/org-rename-tag--filetags-re nil t)
            (setq tags (nconc (my/org-rename-tag--split (match-string 1)) tags))))))
    (sort (delete-dups tags) #'string<)))

(defun my/org-rename-tag--in-buffer (old new)
  "Rename tag OLD to NEW in the current buffer.
Return the number of changed headlines and #+FILETAGS lines."
  (let ((n 0))
    (let ((case-fold-search nil))
      (goto-char (point-min))
      (while (re-search-forward org-tag-line-re nil t)
        (let ((tags (org-get-tags nil t)))
          (when (and (org-at-heading-p) (member old tags))
            (org-set-tags (my/org-rename-tag--replace tags old new))
            (cl-incf n)))
        (end-of-line)))
    (let ((case-fold-search t))
      (goto-char (point-min))
      (while (re-search-forward my/org-rename-tag--filetags-re nil t)
        (let* ((beg (match-beginning 1))
               (end (match-end 1))
               (tags (my/org-rename-tag--split (buffer-substring-no-properties beg end))))
          (when (member old tags)
            (delete-region beg end)
            (goto-char beg)
            (insert " :" (string-join (my/org-rename-tag--replace tags old new) ":") ":")
            (cl-incf n)))))
    n))

(defun my/org-rename-tag (old new)
  "Rename tag OLD to NEW in headlines and #+FILETAGS of every note."
  (interactive
   (let ((old (completing-read "Rename tag: " (my/org-rename-tag--collect) nil t)))
     (list old (string-trim (read-string (format "Rename :%s: to: " old))
                            "[: \t]+" "[: \t]+"))))
  (unless (string-match-p "\\`[[:alnum:]_@#%]+\\'" new)
    (user-error "Invalid tag name: %S" new))
  (when (string= old new)
    (user-error "Tag is already named :%s:" new))
  (let ((places 0)
        (files 0))
    (dolist (file (my/org--files))
      ;; a save below can rename another note via the slug hook
      (when (and (file-exists-p file)
                 (my/org--file-contains-p file old))
        (let ((n (my/org--call-in-file
                  file
                  (lambda ()
                    (let ((n (my/org-rename-tag--in-buffer old new)))
                      (when (> n 0)
                        (my/org--save-keeping-modified))
                      n)))))
          (when (> n 0)
            (cl-incf places n)
            (cl-incf files)))))
    (message "Renamed :%s: to :%s: in %d place(s) across %d file(s).%s"
             old new places files
             (if (or (assoc old org-tag-alist)
                     (equal old org-archive-tag)
                     (member old org-tags-exclude-from-inheritance))
                 " It is also set in org-tags.el: update it there."
               ""))))
