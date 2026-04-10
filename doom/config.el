;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

;;; Variables
(setq frame-title-format "Emacs")
(setq doom-theme 'modus-operandi-tritanopia)

(setq display-line-numbers-type nil)
(setq confirm-kill-emacs nil)
(setq org-directory "~/org/")

(add-to-list 'default-frame-alist '(width  . 120)) ; character columns
(add-to-list 'default-frame-alist '(height . 50))  ; lines of text
(set-face-attribute 'default nil :height 150)

;;; Hooks
;; Center Doom Emacs frame on startup and set background
(defun my/setup-frame ()
  "Set background color and center the frame."
  (set-background-color "#f0f0f0")
  (let ((frame (selected-frame)))
    (set-frame-position frame
                        (/ (- (display-pixel-width) (frame-pixel-width)) 2)
                        (/ (- (display-pixel-height) (frame-pixel-height)) 2))))
(add-hook 'window-setup-hook #'my/setup-frame)

;; Open ~/work/notes.org on startup if it exists
(defun my/open-notes-on-startup ()
  "Open ~/work/notes.org on startup if it exists."
  (let ((notes-file (expand-file-name "~/work/notes.org")))
    (when (file-exists-p notes-file)
      (find-file notes-file))))
(add-hook 'emacs-startup-hook #'my/open-notes-on-startup)


;;; Keybindings
(defun my/previous-lines ()
  (interactive)
  (evil-previous-line 10))
(defun my/next-lines ()
  (interactive)
  (evil-next-line 10))

(defun my/toggle-line-numbers-on-off ()
  "Toggle line numbers on or off, avoiding relative."
  (interactive)
  (if (or (not display-line-numbers-type) (eq display-line-numbers-type 'relative))
      (progn
        (setq display-line-numbers-type t)
        (when (fboundp 'global-display-line-numbers-mode)
          (global-display-line-numbers-mode 1)))
    (progn
      (setq display-line-numbers-type nil)
      (when (fboundp 'global-display-line-numbers-mode)
        (global-display-line-numbers-mode -1)))))

(map! :n "J" #'my/next-lines)
(map! :n "K" #'my/previous-lines)
(map! "C-l" #'my/toggle-line-numbers-on-off)
(map! :desc "Delete current buffer" :leader "d" #'kill-current-buffer)


;; For focusing on a current node element in Org mode only
(defun my/org-narrow-and-save-to-register-and-recenter ()
  "Narrow subtree, save current point to register 'p', and recenter."
  (interactive)
  (point-to-register ?p)
  (org-narrow-to-subtree))

(defun my/widen-and-jump-from-register-and-recenter ()
  "Widen, jump to point stored in register 'p', and recenter."
  (interactive)
  (widen)
  (register-to-point ?p)
  (recenter-top-bottom nil)) ; Recenter to middle of window

(map! :after org
      :map org-mode-map
      "s-." #'my/org-narrow-and-save-to-register-and-recenter
      "s-," #'my/widen-and-jump-from-register-and-recenter)
