;;; modules/org-templates.el -*- lexical-binding: t; -*-

(after! org-roam
    (setq org-roam-capture-templates
        '(
            ("d" "Default" plain "%?"
            :target (file+head "roam/%<%Y%m%d%H%M%S>-${slug}.org"
                                ":PROPERTIES:\n:CREATED: %U\n:END:\n#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n")
            :unnarrowed t)
            ("p" "Project" plain "%?"
            :target (file+head "log/projects/project-%<%Y>-%(my/org-roam-project-next-index)-${slug}.org"
                                "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+CATEGORY: Project\n#+STARTUP: show2levels\n* PROJ ${title}")
            :unnarrowed t)
            ("j" "Journal" entry "* %<%d> %? %<%Y>"
            :target (file+head "log/journals/journal-%<%Y>-%<%m>.org"
                            "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+STARTUP: fold\n")
            :unnarrowed t)
            ))

    (setq org-roam-dailies-capture-templates
        '(("j" "Journal" entry "* %<%d> %(my/month-russian-genitive) %<%Y>\n%?"
            :target (file+head "journals/journal-%<%Y>-%<%m>.org"
                            "#+TITLE: ${title}\n#+AUTHOR: Denis Slyusar\n#+STARTUP: fold\n")
            :unnarrowed t
            :prepare-finalize org-id-get-create)))
)

(setq org-capture-templates
    '(("g" "Videogame" entry
       (file+headline "videogames.org" "Библиотека")
       "** %?\n:PROPERTIES:\n:RELEASE_DATE:\n:DEVELOPER:\n:PUBLISHER:\n:FIRST_LAUNCH:\n:LAST_LAUNCH:\n:PLAYTIME:\n:END:\n"
       :prepare-finalize org-id-get-create)
      ("i" "Idea" entry
       (file+headline "log/ideas.org" "Обдумать")
       "** IDEA %?")
      ))
