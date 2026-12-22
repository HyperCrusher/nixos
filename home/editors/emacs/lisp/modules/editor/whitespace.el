;;; -*- lexical-binding: t; -*-
(use-package ws-butler
  :straight (:host github :repo "emacsmirror/ws-butler" :inherit nil)
  :hook (prog-mode . ws-butler-mode))
