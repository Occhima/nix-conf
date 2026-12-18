(in-package #:nyxt-user)

;; The CEF renderer only recognises `status-buffer' itself, not subclasses, so
;; the shipped methods are removed and redefined on it.
(dolist (name '(format-status format-status-load-status format-status-url
                format-status-tabs format-status-modes))
  (let ((gf (fdefinition name)))
    (alexandria:when-let ((method (find-method gf '() (list (find-class 'status-buffer)) nil)))
      (remove-method gf method))))

(defun %status-target (status)
  (alexandria:when-let ((window (window status)))
    (buffer window)))

(defmethod format-status :around ((status status-buffer))
  (if (window status) (call-next-method) ""))

(defmethod mode-status ((status status-buffer) (mode nyxt/mode/vi:vi-normal-mode))
  "normal")

(defmethod mode-status ((status status-buffer) (mode nyxt/mode/vi:vi-insert-mode))
  "insert")

(defun %mode-labels (status buffer)
  "Labels of BUFFER's visible modes, keyscheme first."
  (loop for mode in (ignore-errors (nyxt::sort-modes-for-status (nyxt::enabled-modes buffer)))
        for label = (mode-status status mode)
        when label
          collect (cons (typep mode 'nyxt/mode/keyscheme:keyscheme-mode)
                        (str:replace-all "-mode" "" label))))

(defun %active-downloads ()
  (remove-if (lambda (download)
               (member (nyxt/mode/download:status download) '(:finished :canceled :unloaded)))
             (nyxt:downloads *browser*)))

(defun %download-name (download)
  (let ((path (file-namestring (nyxt/mode/download:destination-path download))))
    (when (str:emptyp path)
      (setf path (string-left-trim
                  "/" (or (quri:uri-path (quri:uri (nyxt/mode/download::url download))) ""))))
    (unless (str:emptyp path)
      (str:shorten 16 path))))

;; Upstream focuses the list-downloads page when a download starts; the bar
;; shows progress instead.
(let ((download (find-class 'nyxt/mode/download:download)))
  (alexandria:when-let ((method (find-method #'initialize-instance '(:after) (list download) nil)))
    (remove-method #'initialize-instance method))
  (alexandria:when-let ((method (find-method #'(setf nyxt/mode/download:status) '()
                                             (list (find-class t) download) nil)))
    (remove-method #'(setf nyxt/mode/download:status) method)))

(defmethod initialize-instance :after ((download nyxt/mode/download:download) &key &allow-other-keys)
  (hooks:run-hook (nyxt/mode/download::before-download-hook download) download)
  (echo "Downloading ~a" (or (%download-name download) "file")))

(defmethod (setf nyxt/mode/download:status) (value (download nyxt/mode/download:download))
  (sb-ext:with-unlocked-packages (:nyxt/mode/download)
    (setf (slot-value download 'nyxt/mode/download::status) value))
  (setf (user-interface:text (nyxt/mode/download::status-text download))
        (format nil "Status: ~(~a~)." value))
  (case value
    (:finished
     (echo "Downloaded ~a" (or (%download-name download) "file"))
     (hooks:run-hook (nyxt/mode/download::after-download-hook download) download))
    (:failed
     (echo-warning "Failed to download ~a" (or (%download-name download) "file")))))

(defmethod format-status-load-status ((status status-buffer))
  (alexandria:when-let ((buffer (%status-target status)))
    (spinneret:with-html
      (loop for (keyscheme-p . label) in (%mode-labels status buffer)
            when keyscheme-p
              do (:span :class (format nil "keyscheme keyscheme-~a" label) label))
      (when (and (web-buffer-p buffer) (eq (nyxt::status buffer) :loading))
        (:span.spinner))
      (dolist (download (%active-downloads))
        (:span.dl (format nil "↓ ~d%~@[ ~a~]"
                          (round (nyxt/mode/download:completion-percentage download))
                          (%download-name download)))))))

(defmethod format-status-url ((status status-buffer))
  (alexandria:when-let* ((buffer (%status-target status))
                         (url (url buffer)))
    (let ((tail (format nil "~@[~a~]~@[?~a~]" (quri:uri-path url) (quri:uri-query url))))
      (spinneret:with-html
        (:button.button
         :title (title buffer)
         :onclick (ps:ps (nyxt/ps:lisp-eval (:title "set-url" :buffer status)
                                            (nyxt:set-url (%status-target status))))
         (cond ((internal-url-p url)
                (:span.url-host (render-url url)))
               (t
                (when (quri:uri-http-p url)
                  (:span.insecure "http://"))
                (:span.url-host (or (quri:uri-host url) (render-url url)))
                (unless (member tail '("" "/") :test #'string=)
                  (:span.url-tail tail)))))))))

(defun %tab-label (buffer)
  (let ((url (url buffer)))
    (cond ((not (str:emptyp (title buffer))) (title buffer))
          ((internal-url-p url) (render-url url))
          (t (or (quri:uri-domain url) (render-url url))))))

(defmethod format-status-tabs ((status status-buffer))
  (let ((current (%status-target status)))
    (spinneret:with-html
      (dolist (buffer (reverse (buffer-list)))
        (let ((buffer buffer))
          (:span :class (if (eq buffer current) "tab selected-tab" "tab")
                 :title (title buffer)
                 :onclick (ps:ps (nyxt/ps:lisp-eval (:title "select-tab" :buffer status)
                                                    (set-current-buffer buffer)))
                 (:span.tab-label (%tab-label buffer))
                 (:button.tab-close
                  :title "Close"
                  :onclick (ps:ps (ps:chain event (stop-propagation))
                                  (nyxt/ps:lisp-eval (:title "close-tab" :buffer status)
                                                     (nyxt:delete-buffer :buffers (list buffer))))
                  "×")))))))

(defun %baseline-mode-names (buffer)
  "Names of the modes BUFFER starts with, keyscheme modes excepted."
  (remove-if (lambda (name) (subtypep name 'nyxt/mode/keyscheme:keyscheme-mode))
             (default-modes buffer)))

(defun %active-mode-names (buffer)
  "Names of BUFFER's enabled modes, keyscheme modes excepted."
  (loop for mode in (nyxt::enabled-modes buffer)
        unless (typep mode 'nyxt/mode/keyscheme:keyscheme-mode)
          collect (class-name (class-of mode))))

(defmethod format-status-modes ((status status-buffer))
  (alexandria:when-let ((buffer (%status-target status)))
    (spinneret:with-html
      (loop for (keyscheme-p . label) in (%mode-labels status buffer)
            unless keyscheme-p
              do (:span.mode-name label))
      (:nbutton :buffer status
        :class (if (set-exclusive-or (%baseline-mode-names buffer) (%active-mode-names buffer))
                   "modes-toggle changed"
                   "modes-toggle")
        :text "≡"
        :title (nyxt::modes-string buffer)
        `(nyxt:toggle-modes ,buffer)))))

(defmethod format-status ((status status-buffer))
  (spinneret:with-html-string
    (:div :id "container"
          (:div :id "url" (format-status-load-status status) (format-status-url status))
          (:div :id "tabs" (format-status-tabs status))
          (:div :id "modes" (format-status-modes status)))))

(defun %status-css (theme)
  (format nil "
:root { --fg: ~a; --muted: ~a; --accent: ~a; --warn: ~a; --bg: ~a; --hover: ~a; --active: ~a; --line: ~a; }
* { box-sizing: border-box; }
body {
  margin: 0;
  overflow: hidden;
  background: var(--bg);
  color: var(--muted);
  font: 12px/1 ~a;
}
::-webkit-scrollbar { display: none; }
button { font: inherit; color: inherit; background: none; border: 0; margin: 0; padding: 0; cursor: pointer; }
#container {
  display: grid;
  grid-template-columns: minmax(10rem, 2fr) minmax(0, 3fr) auto;
  align-items: center;
  gap: 10px;
  height: 28px;
  padding: 0 8px;
}
#url, #tabs, #modes { display: flex; align-items: center; gap: 6px; min-width: 0; }
#tabs { overflow-x: auto; }
#modes { justify-content: flex-end; }
#url > button, .tab, #modes > button {
  display: flex;
  align-items: center;
  gap: 6px;
  min-width: 0;
  height: 22px;
  padding: 0 8px;
  border-radius: 4px;
  overflow: hidden;
}
#url > button:hover, .tab:hover, #modes > button:hover { background: var(--hover); color: var(--fg); }
.url-host { flex: none; color: var(--fg); }
.url-tail, .tab-label { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.insecure { color: var(--warn); }
.keyscheme { padding-left: 8px; border-left: 2px solid var(--line); text-transform: uppercase; font-size: 10px; }
.keyscheme-insert { border-color: var(--accent); color: var(--accent); }
.spinner { width: 8px; height: 8px; border-radius: 50%; border: 1px solid var(--line); border-top-color: var(--fg); animation: spin 700ms linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
.dl, .changed { color: var(--accent); }
.tab { flex: 0 1 10rem; padding-right: 4px; cursor: pointer; }
.selected-tab { background: var(--active); color: var(--fg); }
.tab-close { flex: none; width: 16px; opacity: 0; }
.tab:hover .tab-close, .selected-tab .tab-close { opacity: 0.6; }
.mode-name { padding: 3px 6px; border-radius: 4px; background: var(--active); color: var(--fg); font-size: 10px; text-transform: uppercase; }
"
          (theme:on-background-color theme)
          (theme:primary-color theme)
          (theme:action-color theme)
          (theme:warning-color theme)
          (theme:background-color theme)
          (%hairline (theme:on-background-color theme) 0.07)
          (%hairline (theme:on-background-color theme) 0.12)
          (%hairline (theme:on-background-color theme) 0.30)
          (%mono-stack (theme:monospace-font-family theme))))

(define-configuration status-buffer
  ((glyph-mode-presentation-p nil)
   (height 45)
   (style (%status-css (theme *browser*)))))
