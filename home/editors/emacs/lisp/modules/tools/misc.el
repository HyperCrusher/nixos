;;; -*- lexical-binding: t; -*-
(use-package devdocs)
(use-package tldr)

(use-package git-modes)

(use-package envrc
  :hook (after-init . envrc-global-mode))
