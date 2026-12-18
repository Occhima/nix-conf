(in-package #:nyxt-user)

(defun %file-entries (file)
  (ignore-errors (coerce (files:content file) 'list)))

(defun %entry-label (entry)
  (if (str:emptyp (title entry)) (render-url (url entry)) (title entry)))

(defun %start-page-style ()
  (theme:themed-css (theme *browser*)
    `(body
      :max-width "none"
      :padding "8vh 6vw"
      :font-family ,(%sans-stack theme:font-family))
    `(h2
      :margin "0 0 12px"
      :font-family ,(%mono-stack theme:monospace-font-family)
      :font-size "11px"
      :font-weight "400"
      :text-transform "lowercase"
      :color ,theme:primary-color)
    '(.columns
      :display "grid"
      :grid-template-columns "repeat(auto-fit, minmax(280px, 1fr))"
      :gap "40px")
    '(ul :list-style "none" :margin "0" :padding "0")
    '(li
      :margin "0 0 8px"
      :overflow "hidden"
      :text-overflow "ellipsis"
      :white-space "nowrap")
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
                         (:li (:a :href (render-url (url entry)) (%entry-label entry)))))
                  (:p.empty empty))))))
    (spinneret:with-html-string
      (:nstyle (style buffer))
      (:nstyle (%start-page-style))
      (alexandria:when-let ((urls (and (not *session-restored-p*) (previous-session-urls))))
        (:p (format nil "~a buffer~:p from the last session. " (length urls))
            (:nbutton :buffer buffer :text "restore" '(restore-session))))
      (:div.columns
       (entries "bookmarks"
                (%file-entries (make-instance 'nyxt/mode/bookmark:bookmarks-file))
                "none")
       (entries "recent"
                (let ((history (reverse (%file-entries (make-instance 'history-file)))))
                  (subseq history 0 (min 12 (length history))))
                "nothing yet")))))
