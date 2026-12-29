(in-package #:nyxt-user)

(defvar *which-key-delay* 0.4
  "Seconds to wait after a prefix key before showing its continuations.")

(defvar *which-key-max-height-ratio* 0.6
  "Largest share of the window the popup may cover; it scrolls past that.")

(defvar *which-key-labels* (make-hash-table :synchronized t :test 'equal)
  "Prefix keyspec -> group name shown instead of +prefix, as which-key's")

(defvar *which-key-views* (make-hash-table :synchronized t :test 'eq :weakness :key)
  "Window -> the `message-buffer' used as that window's popup.")

(defvar *which-key-shown* (make-hash-table :synchronized t :test 'eq :weakness :key)
  "Window -> T while its popup is attached.")

(defun %binding-label (value)
  (string-downcase
   (typecase value
     (symbol (symbol-name value))
     (command (symbol-name (name value)))
     (t (princ-to-string value)))))

(defun %key-label (key)
  "KEY as typed: Shift chords become the shifted character."
  (let ((base (str:replace-all "hyphen" "-" key)))
    (cond ((string= base "s-=") "+")
          ((and (= (length base) 3) (str:starts-with-p "s-" base)
                (alpha-char-p (char base 2)))
           (string-upcase (subseq base 2)))
          (t base))))

(defun %which-key-entries (keymaps prefix)
  "Sorted (KEY LABEL PREFIX-P) for every key that can follow PREFIX in KEYMAPS."
  (let ((start (str:concat prefix " "))
        (candidates '()))
    (dolist (keymap keymaps)
      (maphash (lambda (keyspec value)
                 (declare (ignore value))
                 (when (str:starts-with-p start keyspec)
                   (pushnew (first (str:split " " (subseq keyspec (length start))))
                            candidates :test #'string=)))
               (keymaps:keymap-with-parents->map keymap)))
    (sort (loop for key in candidates
                for keyspec = (str:concat start key)
                for bound = (ignore-errors (keymaps:lookup-key keyspec keymaps))
                when bound
                  collect (if (keymaps:keymap-p bound)
                              (list (%key-label key)
                                    (gethash keyspec *which-key-labels* "+prefix") t)
                              (list (%key-label key) (%binding-label bound) nil)))
          (lambda (a b)
            (cond ((not (eq (third a) (third b))) (third a))
                  ((string-equal (first a) (first b)) (string> (first a) (first b)))
                  (t (string-lessp (first a) (first b))))))))

(defun %which-key-css ()
  (theme:themed-css (theme *browser*)
    `(body
      :display "block"
      :white-space "normal"
      :margin "0"
      :box-sizing "border-box"
      :height "100vh"
      :overflow-y "auto"
      :padding "10px 16px 12px"
      :background-color ,theme:background-color
      :color ,theme:on-background-color
      :font-family ,(%mono-stack theme:monospace-font-family)
      :font-size "12px"
      :line-height "18px")
    `(".wk-prefix"
      :color ,theme:primary-color
      :margin-bottom "8px")
    '(".wk-grid"
      :columns "220px"
      :column-gap "24px")
    '(".wk-item"
      :display "flex"
      :gap "10px"
      :break-inside "avoid"
      :white-space "nowrap"
      :overflow "hidden")
    `(".wk-key"
      :flex "0 0 auto"
      :min-width "3ch"
      :color ,theme:action-color)
    `(".wk-cmd"
      :overflow "hidden"
      :text-overflow "ellipsis"
      :color ,theme:primary-color)
    `(".wk-cmd.prefix"
      :color ,theme:highlight-color)))

(defun %which-key-html (prefix entries)
  "Body markup for `ffi-print-message', which wraps it in the view's own head."
  (spinneret:with-html-string
    (:style (:raw (%which-key-css)))
    (:div.wk-prefix prefix)
    (:div.wk-grid
     (loop for (key label prefix-p) in entries
           do (:div.wk-item
               (:span.wk-key key)
               (:span :class (if prefix-p "wk-cmd prefix" "wk-cmd") label))))))

(defun %which-key-view (window)
  "WINDOW's popup view, made on first use."
  (or (gethash window *which-key-views*)
      (setf (gethash window *which-key-views*)
            (make-instance 'message-buffer :window window))))

(defun %which-key-height (entries width window-height)
  (let* ((columns (max 1 (floor (- width 32) 244)))
         (rows (ceiling (length entries) columns)))
    (min (+ 48 (* 18 rows))
         (floor (* window-height *which-key-max-height-ratio*)))))

(defun %which-key-show (window prefix entries)
  "Stack the popup under the page, above the status bar, as Nyxt does the prompt."
  (alexandria:when-let* ((view (%which-key-view window))
                         (bounds (cef:get-content-bounds window)))
    (let ((height (%which-key-height entries
                                     (alexandria:assoc-value bounds :width)
                                     (alexandria:assoc-value bounds :height))))
      (ffi-print-message view (%which-key-html prefix entries))
      (nyxt::ffi-buffer-set-background-color view "transparent")
      (nyxt::ffi-buffer-set-insets view :top 12 :left 12 :bottom 0 :right 12)
      (nyxt::ffi-buffer-set-corner-radius view 6)
      (nyxt::ffi-buffer-set-background-blur view 20)
      (cef:set-bar-height view (+ height 12))
      (unless (find view (cef:views window))
        (cef:add-view-at window view 1))
      (setf (gethash window *which-key-shown*) t))))

(defun %which-key-hide (window)
  (when (gethash window *which-key-shown*)
    (setf (gethash window *which-key-shown*) nil)
    (alexandria:when-let ((view (gethash window *which-key-views*)))
      (cef:remove-view window view :kill-view-p nil))))

(define-mode which-key-mode ()
  "Show the keys that can follow a prefix key, like Emacs' which-key."
  ((visible-in-status-p nil)))

;; Runs in its own thread per key, so the sleep only delays the popup.
(defmethod on-signal-key-press ((mode which-key-mode) key)
  (declare (ignore key))
  (ignore-errors
   (let* ((buffer (buffer mode))
          (window (window buffer))
          (stack (copy-list (nyxt::key-stack buffer)))
          (keymaps (current-keymaps buffer)))
     (when window
       (if (and stack (keymaps:keymap-p (keymaps:lookup-key stack keymaps)))
           (progn
             (%which-key-view window)
             (sleep *which-key-delay*)
             (when (equal stack (nyxt::key-stack buffer))
               (let ((prefix (keymaps:keys->keyspecs stack)))
                 (%which-key-show window prefix (%which-key-entries keymaps prefix)))))
           (%which-key-hide window))))))

(define-configuration web-buffer
  ((default-modes (cons 'which-key-mode %slot-value%))))
