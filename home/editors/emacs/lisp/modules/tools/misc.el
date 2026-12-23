;;; -*- lexical-binding: t; -*-
(use-package devdocs
  :commands (devdocs-lookup devdocs-install devdocs-peruse))
(use-package tldr
  :commands tldr)

(use-package git-modes
  :defer t)

(use-package envrc
  :hook (after-init . envrc-global-mode))
