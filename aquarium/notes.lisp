;;;; notes.lisp - a file full of notes about lisp and common lisp quirks that
;;;; I want to remember. This file is not meant to run in sbcl, instead run
;;;; regions separately to see output.

;;; ------------------------------------------------------------------------
;;; Let: there is weirdness in defining values in a closure
;;; IMPORTANT DEFINITION: Lexical variables - variables whose accessibility is
;;; determined by physical location within source code

;; `let' binds variables in parallel so they can't reference each other
;; example of a failure
(let ((x 3)
      (y (+ x 1)))
  (+ x y)) ; => The variable X is unbound.

;; instead, we can use `let*'
(let* ((x 3)
       (y (+ x 1)))
  (+ x y)) ; => 7

;;; ------------------------------------------------------------------------
;;; Variables: `defparameter' and `defvar' behave differently

;; `defvar' only sets a value if one isn't already defined
(defvar *my-name* "Bash")
*my-name* ; => "Bash"
(defvar *my-name* "John Doe")
*my-name* ; => "Bash"

;; `defparameter' resets values that already exist
(defparameter *greeting* "Hello, world!")
*greeting* ; => "Hello, world!"
(defparameter *greeting* "Hello, Bash!")
*greeting* ; => "Hello, Bash!"
