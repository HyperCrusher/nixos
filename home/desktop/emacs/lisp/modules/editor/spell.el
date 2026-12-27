;;; -*- lexical-binding: t; -*-
(use-package jinx
  :straight (:type built-in)
  :hook (emacs-startup . global-jinx-mode)
  :config
  (setq jinx-languages "en_US"))
