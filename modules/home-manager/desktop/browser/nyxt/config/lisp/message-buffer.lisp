(in-package #:nyxt-user)

(define-configuration message-buffer
  ((height 20)
   (style
    (str:concat
     %slot-value%
     (theme:themed-css (theme *browser*)
       `(body
         :background-color "transparent"
         :color ,theme:on-background-color
         :font-family ,(%mono-stack theme:monospace-font-family)
         :font-size "12px"
         :line-height "20px"
         :letter-spacing "0.01em"
         :padding "0 8px")
       `(".warning"
         :color ,theme:highlight-color))))))

(defmethod ffi-print-message :around ((message-buffer message-buffer) html-body)
  (if (str:starts-with-p "Warning: " html-body)
      (call-next-method message-buffer
                        (spinneret:with-html-string (:span.warning (:raw html-body))))
      (call-next-method)))
