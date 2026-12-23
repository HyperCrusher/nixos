;;; -*- lexical-binding: t; -*-

(use-package vterm
  :commands vterm
  :custom
  (vterm-shell "zsh")
  (vterm-max-scrollback 10000)
  :hook
  (vterm-mode . (lambda ()
                  (compilation-shell-minor-mode 1)
                  (centered-cursor-mode -1)))
  :config
  (setq vterm-timer-delay 0.02)
  (setenv "COLORTERM" "truecolor")
  (define-key vterm-mode-map (kbd "M-n") #'compilation-next-error)
  (define-key vterm-mode-map (kbd "M-p") #'compilation-previous-error)
  (evil-set-initial-state 'vterm-mode 'insert))

(use-package vterm-toggle
  :commands (vterm-toggle vterm-toggle-cd)
  :custom
  (vterm-toggle-fullscreen-p nil))

;; Display vterm popups at the bottom
(add-to-list 'display-buffer-alist
             '((lambda (buf _)
                 (when-let* ((b (get-buffer buf)))
                   (with-current-buffer b
                     (derived-mode-p 'vterm-mode))))
               (display-buffer-reuse-window display-buffer-at-bottom)
               (reusable-frames . visible)
               (window-height . 0.3)))

(defun make-terminal ()
  "Create and return a fresh vterm buffer."
  (require 'vterm)
  (let ((buffer (get-buffer-create (generate-new-buffer-name "*vterm*"))))
    (with-current-buffer buffer
      (vterm-mode))
    buffer))

(defun frame-vterm (&optional frame)
  "Return the vterm buffer owned by FRAME, creating one if needed."
  (let* ((frame (or frame (selected-frame)))
         (buffer (frame-parameter frame 'vterm-buffer)))
    (unless (and (buffer-live-p buffer) (get-buffer-process buffer))
      (setq buffer (make-terminal))
      (set-frame-parameter frame 'vterm-buffer buffer))
    buffer))

(defun frame-vterm-p (buffer)
  "Return non-nil if BUFFER is some frame's vterm."
  (seq-some (lambda (frame) (eq (frame-parameter frame 'vterm-buffer) buffer))
            (frame-list)))

(defun setup-term ()
  "Return this frame's vterm buffer in insert state."
  (let ((buffer (frame-vterm)))
    (with-current-buffer buffer
      (when (fboundp 'evil-insert-state)
        (evil-insert-state)))
    buffer))

(defun kill-frame-vterm (frame)
  "Kill FRAME's vterm unless a job is still running in it."
  (let* ((buffer (frame-parameter frame 'vterm-buffer))
         (proc (and (buffer-live-p buffer) (get-buffer-process buffer))))
    (when (and buffer (buffer-live-p buffer)
               (or (not proc) (not (process-running-child-p proc))))
      (kill-buffer buffer))))

(if (daemonp)
    (progn
      (add-hook 'after-make-frame-functions
                (lambda (frame)
                  (when (eq (frame-parameter frame 'client) nil)
                    (with-selected-frame frame
                      (switch-to-buffer (setup-term)))))
                t)
      (add-hook 'server-after-make-frame-hook
                (lambda () (switch-to-buffer (setup-term))))
      (add-hook 'delete-frame-functions #'kill-frame-vterm))
  (setq initial-buffer-choice #'setup-term))

;; Optional: explicit compile-in-vterm command
(defun vterm-compile (command)
  "Run COMMAND in a dedicated vterm buffer."
  (interactive (list (compilation-read-command (or compile-command "make -k "))))
  (let ((buffer (get-buffer-create "*vterm-compilation*"))
        (default-directory (or (when-let* ((proj (project-current)))
                                 (project-root proj))
                               default-directory)))
    (pop-to-buffer buffer)
    (with-current-buffer buffer
      (unless (derived-mode-p 'vterm-mode)
        (vterm-mode))
      (vterm-send-string (concat command "\n")))))

(defun vterm-cd (&optional dir)
  (interactive)
  (let ((explicit-dir (and dir t)))
    (if (and (not explicit-dir) (derived-mode-p 'vterm-mode))
        (if (fboundp 'vterm-toggle)
            (vterm-toggle)
          (switch-to-prev-buffer))
      (let ((dir (expand-file-name (or dir default-directory)))
            (buffer (frame-vterm)))
        (with-current-buffer buffer
          (setq default-directory dir))
        (pop-to-buffer buffer)
        (with-current-buffer buffer
          (vterm-send-string
           (concat "builtin cd " (shell-quote-argument dir) " && clear"))
          (vterm-send-return))))))
