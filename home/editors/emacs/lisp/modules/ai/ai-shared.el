;;; -*- lexical-binding: t; -*-

(require 'auth-source)

(defun ai-deepseek-key ()
  (or (getenv "DEEPSEEK_API_KEY")
      (auth-source-pick-first-password :host "api.deepseek.com" :user "apikey")))

(provide 'ai-shared)
