(in-package #:nyxt-user)

(defun %file-entries (file)
  (ignore-errors (coerce (files:content file) 'list)))

(defun %entry-label (entry)
  (if (str:emptyp (title entry)) (render-url (url entry)) (title entry)))

(defun %web-entry-p (entry)
  (let ((url (url entry)))
    (or (quri:uri-http-p url) (quri:uri-https-p url))))

(defun %recent-entries (count)
  "The last COUNT distinct web pages visited, newest first."
  (let ((entries (remove-duplicates
                  (remove-if-not #'%web-entry-p
                                 (reverse (%file-entries (make-instance 'history-file))))
                  :key (lambda (entry) (render-url (url entry)))
                  :test #'string= :from-end t)))
    (subseq entries 0 (min count (length entries)))))

(defun %start-page-style ()
  (theme:themed-css (theme *browser*)
    `(body
      :max-width "72rem"
      :padding "8vh 32px"
      :font-family ,(%sans-stack theme:font-family))
    `(h2
      :margin "0 0 12px"
      :font-family ,(%mono-stack theme:monospace-font-family)
      :font-size "13px"
      :font-weight "600"
      :letter-spacing "0"
      :color ,theme:on-background-color)
    '(.columns
      :display "grid"
      :grid-template-columns "repeat(auto-fit, minmax(280px, 1fr))"
      :gap "40px 48px")
    '(ul :list-style "none" :margin "0" :padding "0")
    '(li :display "flex" :align-items "baseline" :gap "12px" :margin "0 0 8px")
    '("li a"
      :flex "0 1 auto"
      :min-width "0"
      :overflow "hidden"
      :text-overflow "ellipsis"
      :white-space "nowrap")
    `("a:focus-visible, button:focus-visible"
      :outline ,(format nil "2px solid ~a" theme:action-color)
      :outline-offset "2px")
    `(.host
      :flex "0 1000 auto"
      :min-width "0"
      :overflow "hidden"
      :text-overflow "ellipsis"
      :white-space "nowrap"
      :font-family ,(%mono-stack theme:monospace-font-family)
      :font-size "12px"
      :color ,theme:primary-color)
    '(.session :margin "0 0 40px")
    `(".session button"
      :margin "0 0 0 8px"
      :padding "4px 12px"
      :border ,(format nil "1px solid ~a" theme:action-color)
      :border-radius "4px"
      :background-color "transparent"
      :color ,theme:action-color
      :font "inherit"
      :cursor "pointer")
    `(".session button:hover"
      :opacity "1"
      :background-color ,theme:action-color
      :color ,theme:on-action-color)
    `(.empty :color ,theme:primary-color)))

(declaim (ftype function start-page))

(define-internal-page-command-global start-page ()
    (buffer "*Start*")
  "Previous session, bookmarks and recent history."
  (flet ((entries (heading entries empty)
           (spinneret:with-html
             (:section
              (:h2 heading)
              (if entries
                  (:ul (dolist (entry entries)
                         (:li (:a :href (render-url (url entry)) (%entry-label entry))
                              (alexandria:when-let ((host (quri:uri-host (url entry))))
                                (:span.host host)))))
                  (:p.empty empty))))))
    (spinneret:with-html-string
      (:nstyle (style buffer))
      (:nstyle (%start-page-style))
      (alexandria:when-let ((urls (and (not *session-restored-p*) (previous-session-urls))))
        (:p.session (format nil "~a buffer~:p from the last session." (length urls))
            (:nbutton :buffer buffer :text "Restore" '(restore-session))))
      (:div.columns
       (entries "Bookmarks"
                (%file-entries (make-instance 'nyxt/mode/bookmark:bookmarks-file))
                "No bookmarks. Add one with bookmark-current-url.")
       (entries "Recent"
                (%recent-entries 12)
                "No pages visited yet. Open one with set-url.")))))
