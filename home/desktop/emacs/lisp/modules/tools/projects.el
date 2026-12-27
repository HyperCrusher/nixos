;;; -*- lexical-binding: t; -*-
(use-package project
  :straight (:type built-in)
  :demand t
  :config
  (setq project-switch-commands #'project-find-file
        project-prompter #'project-prompt-project-name)
  (project-remember-projects-under "~/Repos"))
