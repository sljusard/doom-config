;;; modules/elfeed.el -*- lexical-binding: t; -*-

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
