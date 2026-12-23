;;; -*- lexical-binding: t; -*-
(setq treesit-language-source-alist
      '((hlsl "https://github.com/tree-sitter-grammars/tree-sitter-hlsl")))

(defun treesit-install-missing-grammars ()
  (interactive)
  (dolist (lang treesit-language-source-alist)
    (unless (treesit-language-available-p (car lang))
      (treesit-install-language-grammar (car lang)))))

(use-package nix-ts-mode
  :mode "\\.nix\\'")

(use-package fasm-mode :mode ("\\.asm\\'" . fasm-mode))

(use-package asm-mode
  :straight (:type built-in)
  :mode "\\.[sS]\\'")

(use-package glsl-mode
  :commands glsl-mode)

(use-package haskell-mode
  :commands haskell-mode)

(use-package hyprlang-ts-mode
  :mode ("/hypr/.*\\.conf\\'"))

(use-package kotlin-mode
  :commands kotlin-mode)

(use-package markdown-mode
  :commands (markdown-mode))

(use-package odin-ts-mode
  :straight (:host github :repo "Sampie159/odin-ts-mode")
  :mode ("\\.odin\\'" . odin-ts-mode))

(use-package rust-mode
  :init
  (setq rust-mode-treesitter-derive t)
  :commands (rust-mode rust-ts-mode))

(use-package svelte-mode
  :commands svelte-mode)

(use-package wgsl-mode
  :commands wgsl-mode)

(use-package web-mode
  :commands web-mode)

(use-package yuck-mode
  :commands yuck-mode)

(use-package zig-mode
  :commands zig-mode)

(use-package slint-mode
  :straight (:host github :repo "nilclass/slint-mode")
  :commands (slint-mode slint-ts-mode))

(define-derived-mode slint-ts-mode slint-mode "Slint TS"
  :group 'slint
  (when (treesit-ready-p 'slint)
    (treesit-parser-create 'slint)
    (setq-local treesit-simple-indent-rules
                '((slint
                   ((parent-is "source_file") column-0 0)
                   ((node-is "}") parent-bol 0)
                   ((node-is "]") parent-bol 0)
                   ((parent-is "component") parent-bol 2)
                   ((parent-is "element") parent-bol 2)
                   ((parent-is "callback") parent-bol 2)
                   ((parent-is "property") parent-bol 2)
                   (no-node parent-bol 2))))
    (setq-local indent-line-function 'treesit-indent)
    (treesit-major-mode-setup)))

(setq major-mode-remap-alist
      '((c-mode              . c-ts-mode)
        (c++-mode            . c++-ts-mode)
        (c-or-c++-mode       . c-or-c++-ts-mode)
        (csharp-mode         . csharp-ts-mode)
        (css-mode            . css-ts-mode)
        (go-mode             . go-ts-mode)
        (html-mode           . html-ts-mode)
        (js-mode             . js-ts-mode)
        (js-json-mode        . json-ts-mode)
        (python-mode         . python-ts-mode)
        (rust-mode           . rust-ts-mode)
        (sh-mode             . bash-ts-mode)
        (toml-mode           . toml-ts-mode)
        (typescript-mode     . typescript-ts-mode)
        (conf-toml-mode      . toml-ts-mode)))

(mapc (lambda (pair)
        (add-to-list 'auto-mode-alist pair))
      '(("CMakeLists\\.txt\\'" . cmake-ts-mode)
        ("\\.cmake\\'" . cmake-ts-mode)
        ("\\.cs\\'" . csharp-ts-mode)
        ("\\.frag\\'" . glsl-mode)
        ("\\.glsl\\'" . glsl-mode)
        ("\\.hlsl\\'" . glsl-mode)
        ("\\.slint\\'" . slint-ts-mode)
        ("\\.svelte\\'" . svelte-mode)
        ("\\.vert\\'" . glsl-mode)
        ("\\.wgsl\\'" . wgsl-mode)
        ("\\.yuck\\'" . yuck-mode)
        ("\\.zig\\'" . zig-mode)))
