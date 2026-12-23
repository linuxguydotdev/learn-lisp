;;;; aquarium.lisp - a fish tank in your terminal that you change while it runs.

(defpackage :aquarium
  (:use :cl)
  (:export #:start #:stop #:add-fish #:feed))

(in-package :aquarium)

;;; ----------------------------------------------------------------------------
;;; Knobs: DEFPARAMETER, so reloading the file resets them.

(defparameter *width* 64)
(defparameter *height* 18)
(defparameter *water-color* 44
  "ANSI background color: 44 is blue, 40 black, 46 cyan.")

;;; State: DEFVAR, so reloading the file leaves it alone.

(defvar *fish* '()
  "Every fish is a property list: (:x 3 :y 4 :speed 6 :look :minnow :color 33)")
(defvar *screen* *standard-output*
  "Where the tank is drawn.")

;;; ----------------------------------------------------------------------------
;;; How fish look, facing right and facing left

(defparameter *looks*
  '(:minnow  ("><>" "<><")
    :guppy   ("><(*>" "<*)><")
    :grouper ("><((('>" "<')))><")
    :puffer  ("<( o )>" "<( o )>")
    :eel     ("~~~~~=:>" "<:=~~~~~")))

(defun look-string (look facing-right)
  "The text for a fish with LOOK, facing right or left."
  (destructuring-bind (right left) (getf *looks* look)
    (if facing-right right left)))

;;; ----------------------------------------------------------------------------
;;; ANSI escape code helpers

(defconstant +esc+ (code-char 27))

(defun move-to (x y)
  (format *screen* "~C[~D;~DH" +esc+ (1+ y) (1+ x)))

(defun set-color (foreground &optional (background *water-color*))
  (format *screen* "~C[~D;~Dm" +esc+ foreground background))

(defun reset-colors ()
  (format *screen* "~C[0m" +esc+))

;;; ----------------------------------------------------------------------------
;;; Drawing functions

(defun put (x y text color)
  "Draw TEXT at column X, row Y, cut off at tank's edges."
  (let ((x (round x)) (y (round y)))
    (when (and (<= 0 y (1- *height*)) (< x *width*))
      (let* ((start (max 0 (- x)))
             (end (min (length text) (- *width* x))))
        (when (< start end)
          (move-to (+ x start) y)
          (set-color color)
          (write-string text *screen* :start start :end end))))))

(defun draw-title ()
  (put 2 0 (format nil " ~A fish " (length *fish*)) 97))

(defun draw-water ()
  (loop for y below *height*
        do (move-to 0 y)
           (set-color 37)
           (write-string
            (make-string *width* :initial-element #\Space) *screen*)))

(defun draw-sand ()
  (put 0 (1- *height*)
       (with-output-to-string (s)
         (dotimes (i *width*)
           (write-char (if (zerop (mod (* i 7) 5)) #\. #\_) s)))
       33))

(defun draw-fish (fish)
  (put (getf fish :x) (getf fish :y)
       (look-string (getf fish :look) (plusp (getf fish :speed)))
       (getf fish :color)))

(defun draw-frame ()
  (draw-water)
  (draw-sand)
  (mapc #'draw-fish *fish*)
  (draw-title)
  (reset-colors)
  (move-to 0 *height*)
  (finish-output *screen*))

;;; ----------------------------------------------------------------------------
;;; Making fish.

(defun random-between (low high)
  "A random integer from LOW up to, but not including, HIGH."
  (+ low (random (- high low))))

(defun random-look ()
  (let ((names (loop for (name) on *looks* by #'cddr collect name)))
    (nth (random (length names)) names)))

(defun add-fish (&key (look (random-look)) (color (random-between 31 37)))
  "Add a fish. Try (add-fish :look :eel :color 35)."
  (push (list :x (random-between 0 (- *width* 10))
              :y (random-between 1 (- *height* 3))
              :speed (* (random-between 4 12) (if (zerop (random 2)) 1 -1))
              :look look
              :color color)
        *fish*)
  (length *fish*))
