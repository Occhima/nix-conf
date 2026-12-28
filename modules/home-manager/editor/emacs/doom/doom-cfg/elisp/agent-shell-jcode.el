;;; agent-shell-jcode.el --- Jcode agent configuration for agent-shell -*- lexical-binding: t; -*-

(defvar agent-shell-agent-configs)

(declare-function agent-shell-make-agent-config "agent-shell")
(declare-function agent-shell--make-acp-client "agent-shell")
(declare-function agent-shell--dwim "agent-shell")

(defcustom agent-shell-jcode-acp-command '("jcode" "acp")
  "Command and parameters for the Jcode ACP adapter."
  :type '(repeat string)
  :group 'agent-shell)

(defcustom agent-shell-jcode-default-config-options nil
  "Alist of (OPTION . VALUE) applied when a Jcode session starts.
Jcode offers \"model\" and \"reasoning_effort\".  Put \"model\" first,
since the available efforts depend on it."
  :type '(alist :key-type string :value-type string)
  :group 'agent-shell)

(defun agent-shell-jcode-make-client (buffer)
  "Create a Jcode ACP client using BUFFER as context."
  (agent-shell--make-acp-client
   :command (car agent-shell-jcode-acp-command)
   :command-params (cdr agent-shell-jcode-acp-command)
   :context-buffer buffer))

(defun agent-shell-jcode-make-agent-config ()
  "Create a Jcode agent configuration."
  (agent-shell-make-agent-config
   :identifier 'jcode
   :mode-line-name "Jcode"
   :buffer-name "Jcode"
   :shell-prompt "Jcode> "
   :shell-prompt-regexp "Jcode> "
   :client-maker #'agent-shell-jcode-make-client
   :default-config-options (lambda () agent-shell-jcode-default-config-options)
   :install-instructions "See https://github.com/1jehuang/jcode for installation."))

(defun agent-shell-jcode-start-agent ()
  "Start an interactive Jcode agent shell."
  (interactive)
  (require 'agent-shell)
  (agent-shell--dwim :config (agent-shell-jcode-make-agent-config)
                     :new-shell t))

(with-eval-after-load 'agent-shell
  (add-to-list 'agent-shell-agent-configs #'agent-shell-jcode-make-agent-config t))

(provide 'agent-shell-jcode)
;;; agent-shell-jcode.el ends here
