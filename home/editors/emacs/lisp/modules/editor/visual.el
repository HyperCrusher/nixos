;;; -*- lexical-binding: t; -*-
(use-package visual-fill-column
  :hook (visual-line-mode . visual-fill-column-mode))
(use-package adaptive-wrap
  :defer t)

(use-package hl-todo
  :hook (prog-mode . hl-todo-mode))

(use-package indent-bars
  :hook ((python-ts-mode yaml-ts-mode nix-ts-mode) . indent-bars-mode))
