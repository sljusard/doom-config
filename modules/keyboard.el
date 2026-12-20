;;; modules/keyboard.el -*- lexical-binding: t; -*-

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
