(in-package #:nyxt-user)

(defun %mono-stack (family)
  (format nil "~a, 'dejavu sans mono', ui-monospace, monospace" family))

(defun %sans-stack (family)
  (format nil "~a, 'public sans', ui-sans-serif, sans-serif" family))

(defun %hairline (color alpha)
  "COLOR at ALPHA opacity."
  (format nil "color-mix(in srgb, ~a ~a%, transparent)" color (round (* alpha 100))))
