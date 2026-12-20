;;; modules/org/org-autosave.el -*- lexical-binding: t; -*-

(defun my/org-autosave-p ()
  (and buffer-file-name (derived-mode-p 'org-mode)))

(setq auto-save-visited-interval 5
      auto-save-visited-predicate #'my/org-autosave-p)
(auto-save-visited-mode 1)

(defun my/org-autosave-on-blur ()
  (unless (seq-some #'frame-focus-state (frame-list))
    (save-some-buffers t #'my/org-autosave-p)))

(add-function :after after-focus-change-function #'my/org-autosave-on-blur)
