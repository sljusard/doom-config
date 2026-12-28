;;; modules/org/org-typography.el -*- lexical-binding: t; -*-

(defun my/typography-prose-p ()
  (and (not (save-excursion
              (skip-chars-backward "^ \t\n")
              (looking-at-p "\\(?:[[:alpha:]]+://\\|www\\.\\)")))
       (or (not (derived-mode-p 'org-mode))
           (not (or (org-element-lineage
                     (org-element-context)
                     '(src-block example-block export-block inline-src-block
                       code verbatim link keyword node-property comment comment-block)
                     t)
                    ;; Org doesn't recognize unfinished inline markup yet.
                    (save-excursion
                      (re-search-backward
                       "\\(?:^\\|[ \t]\\)\\(?:~[^~\n]*\\|=[^=\n]*\\)\\="
                       (line-beginning-position) t)))))))

(defun my/typography-inside-guillemets-p ()
  (save-excursion
    (save-match-data
      (and (re-search-backward "[«»]" (save-excursion (backward-paragraph) (point)) t)
           (eq (char-after) ?«)))))

(defun my/typography-quote ()
  "Pair Russian quotes or step over an existing closing quote."
  (interactive)
  (cond ((not (my/typography-prose-p)) (self-insert-command 1))
        ((eq (char-after) ?“) (forward-char))
        ;; After a space, open a nested quote even before the automatic ».
        ((and (eq (char-after) ?»)
              (not (memq (char-before) '(?\s ?\t ?\n ?\u00A0 ?\( ?\[))))
         (forward-char))
        ((my/typography-inside-guillemets-p) (insert "„“") (backward-char))
        (t (insert "«»") (backward-char))))

(defun my/typography-post-insert ()
  (when (memq last-command-event '(?. ?- ?\s))
    (save-match-data
      (let ((start (max (point-min) (- (point) 3))))
        (cond
         ((and (looking-back "\\.\\.\\." start) (my/typography-prose-p))
          (delete-char -3)
          (insert "…"))
         ((and (looking-back "--" start) (my/typography-prose-p))
          (delete-char -2)
          (insert "—"))
         ((and (looking-back "[ \t]- " start)
               (save-excursion
                 (backward-char 2)
                 (skip-chars-backward " \t")
                 (not (bolp)))
               (my/typography-prose-p))
          (delete-char -2)
          (insert "— ")))))))

(define-minor-mode typography-mode
  "Use nested Russian quotes, ellipses and em dashes while typing prose."
  :lighter " «…»"
  :keymap (let ((map (make-sparse-keymap)))
            (define-key map "\"" #'my/typography-quote)
            map)
  (if typography-mode
      (add-hook 'post-self-insert-hook #'my/typography-post-insert nil t)
    (remove-hook 'post-self-insert-hook #'my/typography-post-insert t)))

(map! :leader :desc "Typography" "t t" #'typography-mode)

(defvar-local my/typography-journal-p nil)

(defun my/org-sync-typography ()
  (let ((journal
         (save-restriction
           (widen)
           (seq-some (lambda (tags)
                       (member "journal" (split-string tags "[: \t]+" t)))
                     (cdr (assoc "FILETAGS" (org-collect-keywords '("FILETAGS"))))))))
    (unless (eq my/typography-journal-p (and journal t))
      (setq my/typography-journal-p (and journal t))
      (typography-mode (if journal 1 -1)))))

(defun my/org-setup-typography ()
  (my/org-sync-typography)
  (add-hook 'after-save-hook #'my/org-sync-typography nil t))

(add-hook 'org-mode-hook #'my/org-setup-typography)
(add-hook 'org-capture-mode-hook #'my/org-setup-typography)
