(in-package #:nyxt-user)

(let ((config-dir (uiop:ensure-directory-pathname
                   (or (uiop:getenv "XDG_CONFIG_HOME") #p"~/.config/"))))
  (dolist (relative '("flake-themes/nyxt/theme.lisp"
                      "flake-nyxt/slynk.lisp"
                      "flake-nyxt/paths.lisp"))
    (let ((generated (merge-pathnames relative config-dir)))
      (when (probe-file generated)
        (load generated)))))

;; Load order matters: later files use what earlier ones define.
(defparameter *components*
  '("styles" "search-engines" "session" "start-page" "browser"
    "status-buffer" "message-buffer" "prompt-buffer"
    "mirrors" "site-modes" "userscripts" "web-buffer"
    "view-source" "passwords" "links" "emacs" "reader" "pdf" "hints"
    "navigation" "browsing" "window-splits" "emacsisms" "which-key" "keys"))

;; A broken file is skipped instead of taking the browser down.  Errors also go
;; to a log, since stderr is lost when Nyxt starts from the launcher.
(dolist (component *components*)
  (handler-case (load (merge-pathnames (format nil "lisp/~a.lisp" component) *load-truename*))
    (error (condition)
      (let ((message (format nil "Nyxt config: skipped ~a: ~a~%" component condition))
            (log (merge-pathnames "nyxt/config-errors.log" (uiop:xdg-data-home))))
        (format *error-output* "~a" message)
        (ignore-errors
         (ensure-directories-exist log)
         (alexandria:write-string-into-file message log :if-exists :append
                                                        :if-does-not-exist :create))))))
