;;; modules/org/org-roam.el -*- lexical-binding: t; -*-

(setq org-roam-directory org-directory)
(setq org-roam-db-location (expand-file-name "org-roam.db" org-directory))
(setq org-roam-dailies-directory "log/")
(org-roam-db-autosync-mode)

;; ================================================ ;;
;; === 'org-roam' node RU -> EN transliteration === ;;
;; ================================================ ;;

(after! org-roam

  (defconst my/sbgn-table
    '((?а . "a")  (?б . "b")    (?в . "v")   (?г . "g")  (?д . "d")
      (?е . "e")  (?ё . "yo")   (?ж . "zh")  (?з . "z")  (?и . "i")
      (?й . "y")  (?к . "k")    (?л . "l")   (?м . "m")  (?н . "n")
      (?о . "o")  (?п . "p")    (?р . "r")   (?с . "s")  (?т . "t")
      (?у . "u")  (?ф . "f")    (?х . "kh")  (?ц . "ts") (?ч . "ch")
      (?ш . "sh") (?щ . "shch") (?ъ . "")    (?ы . "y")  (?ь . "")
      (?э . "e")  (?ю . "yu")   (?я . "ya"))
    "Simplified BGN/PCGN romanization of Russian used by Wikipedia.
Depends on `my/sbgn-y-triggers'.")

  (defconst my/sbgn-y-triggers
    '(?а ?е ?ё ?и ?о ?у ?ы ?э ?ю ?я ?й ?ъ ?ь)
    "Cyrillic characters after which е romanizes as ye rather than e.
The ten vowels plus й, ъ and ь.")

  (defun my/translit-sbgn (str)
    "Romanize STR from Russian Cyrillic using simplified BGN/PCGN."
    (let ((prev nil)   ; previous Cyrillic char, nil at a word boundary
          (acc  nil))
      (dolist (ch (append str nil))
        (let* ((lc   (downcase ch))
               (base (alist-get lc my/sbgn-table nil nil #'eq)))
          (push (cond
                 ((null base) (char-to-string ch))
                 ((eq lc ?е)
                  (if (or (null prev) (memq prev my/sbgn-y-triggers)) "ye" "e"))
                 (t base))
                acc)
          ;; nil for anything not in the table, so punctuation, spaces and
          ;; Latin all count as word boundaries for the rule above.
          (setq prev (and base lc))))
      (replace-regexp-in-string "\\(?:iy\\|yy\\)\\b" "y"
                                (apply #'concat (nreverse acc)))))

  (defconst my/icao-table
    '((?а . "a")  (?б . "b")    (?в . "v")   (?г . "g")  (?д . "d")
      (?е . "e")  (?ё . "e")    (?ж . "zh")  (?з . "z")  (?и . "i")
      (?й . "i")  (?к . "k")    (?л . "l")   (?м . "m")  (?н . "n")
      (?о . "o")  (?п . "p")    (?р . "r")   (?с . "s")  (?т . "t")
      (?у . "u")  (?ф . "f")    (?х . "kh")  (?ц . "ts") (?ч . "ch")
      (?ш . "sh") (?щ . "shch") (?ъ . "ie")  (?ы . "y")  (?ь . "")
      (?э . "e")  (?ю . "iu")   (?я . "ia"))
    "ICAO romanization of Russian.
Keys are lowercase characters; callers downcase before lookup.")

  (defun my/translit-icao (str)
    "Romanize STR from Russian Cyrillic using ICAO standard.
Context-free. Non-Cyrillic characters pass through. Output is lowercase."
    (mapconcat (lambda (ch)
                 (or (alist-get (downcase ch) my/icao-table nil nil #'eq)
                     (char-to-string ch)))
               str ""))

  (defvar my/slug-transliterator #'my/translit-icao
    "Function used to romanize a node title before slugification")

  (defun my/org-roam-slug (node)
    "Generate ${slug} for NODE, romanizing Cyrillic via `my/slug-transliterator'"
    (let* ((title (org-roam-node-title node))
        (translitted (funcall my/slug-transliterator title))
        ;; `downcase' still matters: Latin text in the title is passed
        ;; through by the transliterators with its case intact.
        (slug (replace-regexp-in-string
               "[^a-z0-9]+" "-"
               (downcase translitted))))
    (string-trim slug "-+" "-+")))

;;  (advice-add 'org-roam-node-slug :override #'my/org-roam-slug) ;; disable for using default slug
)

;; ========================= ;;
;; === Backlinks sidebar === ;;
;; ========================= ;;

(defvar my/org-roam-backlinks-sidebar t
  "When non-nil, keep the backlinks buffer shown beside org-roam notes.")

(defun my/org-roam-show-backlinks (&optional _frame)
  "Show the backlinks sidebar when the selected window visits an org-roam note."
  (when (and my/org-roam-backlinks-sidebar
             (not (eq (org-roam-buffer--visibility) 'visible))
             (with-current-buffer (window-buffer)
               (and buffer-file-name
                    (not (bound-and-true-p org-capture-mode))
                    (org-roam-file-p))))
    (org-roam-buffer-toggle)))

(defun my/org-roam-toggle-backlinks ()
  "Toggle the backlinks sidebar and whether it reopens on its own."
  (interactive)
  (setq my/org-roam-backlinks-sidebar
        (not (eq (org-roam-buffer--visibility) 'visible)))
  (org-roam-buffer-toggle))

(set-popup-rule! "^\\*org-roam\\*$"
  :side 'right :width 0.3 :quit nil :ttl nil :select nil :modeline nil)

(after! org-roam
  ;; The unlinked references section needs ripgrep built with PCRE2.
  (setq org-roam-mode-sections
        '(org-roam-backlinks-section
          org-roam-reflinks-section
          org-roam-unlinked-references-section))
  (add-hook 'window-buffer-change-functions #'my/org-roam-show-backlinks))

(map! :leader "n r r" #'my/org-roam-toggle-backlinks)

;; ================== ;;
;; === Graph view === ;;
;; ================== ;;

(use-package! org-roam-ui
  :after org-roam
  :commands (org-roam-ui-mode org-roam-ui-open)
  :config
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t
        org-roam-ui-open-on-start nil))

(map! :leader "n r g" #'org-roam-ui-open)
