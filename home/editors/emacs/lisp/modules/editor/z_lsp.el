;;; -*- lexical-binding: t; -*-
(defun eglot-ensure-if-available ()
  (require 'eglot)
  (when-let* ((contact (and buffer-file-name
                            (ignore-errors (nth 3 (eglot--guess-contact)))))
              (program (car-safe contact)))
    (when (or (not (stringp program)) (executable-find program))
      (eglot-ensure))))

(use-package eglot
  :straight (:type built-in)
  :hook (prog-mode . eglot-ensure-if-available)
  :config
  (setq eglot-autoshutdown t
        eglot-events-buffer-config '(:size 0)
        eglot-ignored-server-capabilities
        '(:inlayHintProvider
          :documentHighlightProvider
          :codeActionProvider
          :documentFormattingProvider
          :documentRangeFormattingProvider
          :signatureHelpProvider))
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nixd")))
  (setq eldoc-echo-area-use-multiline-p nil))

(use-package apheleia
  :init
  (apheleia-global-mode)
  :config
  (setf (alist-get 'bash-ts-mode apheleia-mode-alist) '(shfmt))
  (setf (alist-get 'css-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'glsl-mode apheleia-mode-alist) '(clang-format))
  (setf (alist-get 'glsl-ts-mode apheleia-mode-alist) '(clang-format))
  (setf (alist-get 'go-ts-mode apheleia-mode-alist) '(gofmt))
  (setf (alist-get 'hlsl-ts-mode apheleia-mode-alist) '(clang-format))
  (setf (alist-get 'html-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'java-ts-mode apheleia-mode-alist) '(google-java-format))
  (setf (alist-get 'js-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'json-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'kotlin-ts-mode apheleia-mode-alist) '(ktlint))
  (setf (alist-get 'nix-ts-mode apheleia-mode-alist) '(nixfmt))
  (setf (alist-get 'prettier-svelte apheleia-formatters)
        '("npx" "prettier" "--stdin-filepath" filepath "--parser" "svelte"))
  (setf (alist-get 'python-ts-mode apheleia-mode-alist) '(black))
  (setf (alist-get 'rust-ts-mode apheleia-mode-alist) '(rustfmt))
  (setf (alist-get 'tsx-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'typescript-ts-mode apheleia-mode-alist) '(prettier))
  (setf (alist-get 'wgsl-ts-mode apheleia-mode-alist) '(clang-format))
  (setf (alist-get 'zig-ts-mode apheleia-mode-alist) '(zig-fmt))
  (add-to-list 'apheleia-mode-alist '(svelte-mode . prettier-svelte)))
