;;; -*- lexical-binding: t; -*-
(use-package visual-fill-column)
(use-package adaptive-wrap)
(add-hook 'visual-line-mode-hook #'visual-fill-column-mode)

(use-package hl-todo
  :hook (prog-mode . hl-todo-mode))

(use-package indent-bars
  :hook ((python-ts-mode yaml-ts-mode nix-ts-mode) . indent-bars-mode))
