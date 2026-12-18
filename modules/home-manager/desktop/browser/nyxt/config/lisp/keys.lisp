(in-package #:nyxt-user)

(defvar *leader* "C-M-o"
  "Prefix for every binding below.")

(defun leader (&rest keys-and-commands)
  "KEYS-AND-COMMANDS with `*leader*' prepended to every keyspec."
  (loop for (keys command) on keys-and-commands by #'cddr
        append (list (str:concat *leader* " " keys) command)))

(defun define-leader-group (keys name)
  "Label the prefix `*leader*' KEYS as NAME in which-key."
  (setf (gethash (if (str:emptyp keys) *leader* (str:concat *leader* " " keys))
                 *which-key-labels*)
        name))

(define-leader-group "h" "+hint")
(define-leader-group "x" "+macro")
(define-leader-group "s-w" "+window")

(define-configuration base-mode
  ((keyscheme-map
    ;; notinline skips the compiler macro that rejects computed binding lists.
    (locally (declare (notinline keymaps:define-keyscheme-map))
     (keymaps:define-keyscheme-map
      "research" (list :import %slot-value%)
      nyxt/keyscheme:default
      (list* "C-'" 'edit-with-external-editor
             (leader
              ;; Emacs and research
              "r" 'capture-in-org-roam
              "l" 'read-later
              "p" 'add-paper
              "e" 'open-in-emacs
              "s" 'save-article-to-roam
              "d" 'open-pdf-in-emacs-current
              ;; Reading and annotating
              "m" 'reader-mode
              "a" 'nyxt/mode/annotate:annotate-highlighted-text
              "A" 'nyxt/mode/annotate:annotate-current-url
              "v" 'nyxt/mode/annotate:show-annotations-for-current-url
              "V" 'nyxt/mode/annotate:show-annotations
              "f" 'nyxt/mode/search-buffer:search-buffers
              ;; Copying
              "y" 'copy-org-link
              "Y" 'copy-markdown-link
              "c" 'copy-clean-url
              ;; Navigation
              "u" 'go-up
              "U" 'go-root
              "+" 'increment-url
              "hyphen" 'decrement-url
              ;; Site state and session
              "t" 'remember-site-modes
              "T" 'forget-site-modes
              "q" 'toggle-mute
              "R" 'restore-session
              "i" 'fill-login
              "w" 'play-in-mpv-current
              "P" 'picture-in-picture
              "z" 'hibernate-background-buffers
              "I" 'make-isolated-buffer
              "g" 'translate-page
              "G" 'translate-selection
              "S" 'split-view
              "j" 'jump-to-register
              "J" 'point-to-register
              "n" 'narrow-to-element
              "N" 'widen
              "o" 'nyxt/mode/search-buffer:search-buffer
              "k" 'copy-from-clipboard-ring
              "x s" 'start-macro
              "x e" 'end-macro
              "x x" 'call-macro
              ;; Splits, as Vim's C-w
              "W v" 'split-right
              "W V" 'split-left
              "W w" 'split-focus-next
              "W h" 'split-focus-left
              "W l" 'split-focus-right
              "W q" 'split-close
              "W o" 'split-only
              "W =" 'balance-splits
              "W >" 'widen-split
              "W <" 'narrow-split
              ;; Hints
              "h w" 'hint-play-in-mpv
              "h e" 'hint-open-in-emacs
              "h r" 'hint-capture-in-org-roam
              "h p" 'hint-add-paper
              "h y" 'hint-copy-org-link
              "h c" 'hint-copy-clean-url
              "h d" 'hint-open-pdf-in-emacs
              "h i" 'hint-open-isolated)))))))
