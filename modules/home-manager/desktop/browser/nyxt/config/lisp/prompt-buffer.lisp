(in-package #:nyxt-user)

(defvar *prompt-height* 304
  "Prompt height in pixels that fits the eight rows a source shows.")

(defmethod (setf height) :around (value (prompt-buffer prompt-buffer))
  (if (or (not (eq value :default))
          (some (lambda (source) (typep source 'nyxt/mode/hint::hint-source))
                (prompter:sources prompt-buffer)))
      (call-next-method)
      (call-next-method (min *prompt-height*
                             (floor (ffi-height (window prompt-buffer)) 2))
                        prompt-buffer)))

(defvar *prompt-settle-delay* 0.25
  "Seconds to wait for every source before drawing partial results.")

(defvar *prompt-input-time* nil
  "When the input being followed last changed; bound while Nyxt follows it.")

(defvar *watch-prompt-input* #'nyxt::watch-prompt-input)
(defvar *prompt-render-loading* #'nyxt::prompt-render-loading)

(defun %prompt-loading-p (prompt-buffer)
  (notevery #'prompter:ready-p (prompter:sources prompt-buffer)))

(defun %prompt-settling-p (prompt-buffer)
  (and *prompt-input-time*
       (%prompt-loading-p prompt-buffer)
       (< (- (get-internal-real-time) *prompt-input-time*)
          (* *prompt-settle-delay* internal-time-units-per-second))))

(sb-ext:with-unlocked-packages (:nyxt)
  (defun nyxt::watch-prompt-input (prompt-buffer)
    (let ((*prompt-input-time* (get-internal-real-time)))
      (funcall *watch-prompt-input* prompt-buffer)))

  (defun nyxt::prompt-render-loading (prompt-buffer)
    (setf *prompt-input-time* (get-internal-real-time))
    (when (%prompt-loading-p prompt-buffer)
      (bt:make-thread
       (lambda ()
         (sleep *prompt-settle-delay*)
         (ignore-errors
          (when (%prompt-loading-p prompt-buffer)
            (nyxt::prompt-render-suggestions prompt-buffer)
            (funcall *prompt-render-loading* prompt-buffer))))
       :name "Nyxt prompt loading mark")
      t))

  (defmethod nyxt::prompt-render-suggestions :around ((prompt-buffer prompt-buffer))
    (when (and (nyxt::prompt-current-p prompt-buffer)
               (not (%prompt-settling-p prompt-buffer)))
      (call-next-method))))

(define-configuration composite-source
  ((prompter:name "Top matches")))

(define-configuration prompt-buffer
  ((style
    (str:concat
     %slot-value%
     (theme:themed-css (theme *browser*)
       `("html, body"
         :height "100%"
         :margin "0"
         :padding "0"
         :background ,theme:background-color
         :box-sizing "border-box")
       `(body
         :color ,theme:on-background-color
         :font-family ,(%mono-stack theme:monospace-font-family)
         :font-size "13px"
         :letter-spacing "0.01em")
       `("#root"
         :height "100%"
         :box-sizing "border-box"
         :display "grid"
         :grid-template-rows "auto 1fr"
         :row-gap "6px"
         :padding "10px 0 6px 0"
         :background-color ,theme:background-color
         :border-top ,(format nil "1px solid ~a"
                              (%hairline theme:on-background-color 0.18)))
       `("#prompt-area"
         :margin "0 0 4px 0"
         :height "34px"
         :grid-template-columns "auto minmax(0, 1fr) auto"
         :align-items "center"
         :border "none"
         :border-radius "0"
         :background-color "transparent"
         :box-shadow ,(format nil "inset 0 -1px 0 0 ~a"
                              (%hairline theme:on-background-color 0.10)))
       `("#prompt"
         :background-color "transparent"
         :color ,theme:primary-color
         :font-size "12px"
         :line-height "34px"
         :padding "0 2px 0 14px"
         :max-width "40ch")
       '("#prompt-input"
         :line-height "34px"
         :padding "0 6px"
         :min-width "12ch")
       `("#prompt-extra"
         :order "1"
         :background-color "transparent"
         :color ,theme:primary-color
         :font-size "12px"
         :line-height "34px"
         :padding-right "14px")
       '(".count-total"
         :display "inline"
         :width "auto"
         :vertical-align "baseline"
         :font-variant-numeric "tabular-nums")
       '("#prompt-modes, #close-button"
         :display "none")
       '("#previous-source, #next-source, #toggle-attributes"
         :display "none")
       `(input
         :font-family ,(%mono-stack theme:monospace-font-family))
       `("#input"
         :height "34px"
         :border "none"
         :border-radius "0"
         :padding "0"
         :background-color "transparent"
         :color ,theme:on-background-color
         :font-family ,(%mono-stack theme:monospace-font-family)
         :font-size "14px"
         :font-variant-ligatures "none"
         :letter-spacing "0"
         :box-shadow "none"
         :outline "none"
         :caret-color ,theme:action-color)
       '("#input:focus"
         :box-shadow "none")
       '("#suggestions"
         :margin "0"
         :min-height "0"
         :overflow-y "auto"
         :overflow-x "hidden")
       '(".source"
         :margin "0 0 14px 0")
       '(".source:not(:has(td))"
         :display "none")
       '(".source:last-of-type"
         :margin-bottom "0")
       `(".source-name"
         :background-color "transparent"
         :color ,theme:primary-color
         :font-size "12px"
         :border-radius "0"
         :border "none"
         :padding "0 0 6px 14px")
       '(".source-name > div"
         :line-height "14px")
       '("#suggestions:not(:has(.source + .source)) .suggestion-and-mark-count"
         :display "none")
       `("#suggestions:not(:has(.source))::before"
         :content "'No matches'"
         :display "block"
         :padding "6px 22px"
         :color ,theme:highlight-color)
       '(".source-content th"
         :display "none")
       `(".source-content"
         :padding-left "0"
         :margin-left "0"
         :border-spacing "0 2px"
         :table-layout "fixed"
         (td
          :height "24px"
          :padding "0 14px 0 0"
          :border-radius "0"
          :color ,theme:primary-color
          :overflow "hidden"
          :text-overflow "ellipsis"
          :white-space "nowrap")
         ("td:first-child"
          :padding-left "14px")
         ("td:not(.mark):first-child, .mark + td"
          :color ,theme:on-background-color)
         ("tr:hover td"
          :background-color ,(%hairline theme:on-background-color 0.07)))
       '(".source-content col.mark"
         :width "38px !important")
       '(".source-content .mark"
         :padding "0 10px 0 14px")
       `(".source-content .mark input"
         :appearance "none"
         :width "14px"
         :height "14px"
         :border ,(format nil "1px solid ~a" theme:primary-color)
         :border-radius "3px")
       `(".source-content .mark input:checked"
         :border-color ,theme:action-color
         :background-color ,theme:action-color
         :box-shadow ,(format nil "inset 0 0 0 2px ~a" theme:background-color))
       `("#selection"
         :background-color ,theme:secondary-color)
       `("#selection td"
         :background-color ,theme:secondary-color
         :color ,theme:on-background-color)
       `(".marked:not(#selection) td"
         :background-color ,(%hairline theme:action-color 0.16)
         :color ,theme:on-background-color)
       `(.selected
         :background-color "transparent"
         :color ,theme:on-background-color)
       '("::-webkit-scrollbar"
         :width "6px")
       '("::-webkit-scrollbar-track"
         :background "transparent")
       `("::-webkit-scrollbar-thumb"
         :background-color ,(%hairline theme:on-background-color 0.18)
         :border-radius "6px"))))))
