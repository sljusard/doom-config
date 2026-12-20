;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
(setq shell-file-name (executable-find "bash"))

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

(load! "modules/org/org-mode.el")
(load! "modules/dashboard.el")

;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

(setq doom-font (font-spec :family "JetBrainsMono Nerd Font"
                            :size 14
                            :weight 'regular)

      doom-big-font (font-spec :family "JetBrainsMono Nerd Font"
                                :size 20)

      doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font"
                                           :size 14)

      doom-symbol-font (font-spec :family "JetBrainsMono Nerd Font"
                                   :size 14))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; using RU layout for commands
(use-package reverse-im
  :config
  (require 'quail)
  (quail-define-package
   "russian-colemak" "Russian" "RU-CMK" nil
   "russian-computer Colemak override."
   nil t t t t nil nil nil nil nil t)

  (quail-define-rules
   ("q" ?й) ("w" ?ц) ("f" ?у) ("p" ?к) ("g" ?е)
   ("j" ?н) ("l" ?г) ("u" ?ш) ("y" ?щ) (";" ?з)
   ("[" ?х) ("]" ?ъ)
   ("a" ?ф) ("r" ?ы) ("s" ?в) ("t" ?а) ("d" ?п)
   ("h" ?р) ("n" ?о) ("e" ?л) ("i" ?д) ("o" ?ж)
   ("'" ?э)
   ("z" ?я) ("x" ?ч) ("c" ?с) ("v" ?м) ("b" ?и)
   ("k" ?т) ("m" ?ь) ("," ?б) ("." ?ю)
   ("Q" ?Й) ("W" ?Ц) ("F" ?У) ("P" ?К) ("G" ?Е)
   ("J" ?Н) ("L" ?Г) ("U" ?Ш) ("Y" ?Щ) (":" ?З)
   ("{" ?Х) ("}" ?Ъ)
   ("A" ?Ф) ("R" ?Ы) ("S" ?В) ("T" ?А) ("D" ?П)
   ("H" ?Р) ("N" ?О) ("E" ?Л) ("I" ?Д) ("O" ?Ж)
   ("\"" ?Э)
   ("Z" ?Я) ("X" ?Ч) ("C" ?С) ("V" ?М) ("B" ?И)
   ("K" ?Т) ("M" ?Ь) ("<" ?Б) (">" ?Ю))

  (setq reverse-im-input-methods '("russian-colemak"))
  (reverse-im-mode 1))

;; 'elfeed' settings
;; (setq elfeed-feeds
;;      '(("https://www.factorio.com/blog/rss" videogame)
;;        ("https://planet.emacslife.com/atom.xml" software)
;;        ("https://ru.themoscowtimes.com/rss/news" news politics)
;;        ("https://www.nasa.gov/feeds/iotd-feed" space)))

(map! :leader
     "e o" #'elfeed)
(map! :leader
     "e t" #'elfeed-tree)

;; Render image enclosures (e.g. the NASA "Image of the Day" feed) inline in the
;; entry buffer. By default elfeed only lists them as links under "Enclosures:".
(after! elfeed-show
  (defadvice! +rss-show-enclosure-images-a (&rest _)
    :after #'elfeed-show-refresh
    (when-let* ((entry elfeed-show-entry)
                (enclosures (elfeed-entry-enclosures entry)))
      (let ((inhibit-read-only t))
        (save-excursion
          (goto-char (point-max))
          (dolist (enc enclosures)
            (let ((url  (car enc))
                  (type (cadr enc)))
              (when (and (stringp url)
                         (or (and (stringp type) (string-prefix-p "image/" type))
                             (string-match-p "\\.\\(?:png\\|jpe?g\\|gif\\|webp\\)\\(?:\\?.*\\)?\\'" url)))
                (insert "\n")
                (elfeed-insert-html (format "<img src=\"%s\">" url))))))))))

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
