;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!

(setq frame-title-format "Emacs")
(setq doom-theme 'modus-operandi-tritanopia)

(setq display-line-numbers-type nil)
(setq confirm-kill-emacs nil)
(setq org-directory "~/org/")

(add-to-list 'default-frame-alist '(width  . 120)) ; character columns
(add-to-list 'default-frame-alist '(height . 50))  ; lines of text
(set-face-attribute 'default nil :height 150)

;; Center Doom Emacs frame on startup and set background
(defun my/setup-frame ()
  "Set background color and center the frame."
  (set-background-color "#f0f0f0")
  (let ((frame (selected-frame)))
    (set-frame-position frame
                        (/ (- (display-pixel-width) (frame-pixel-width)) 2)
                        (/ (- (display-pixel-height) (frame-pixel-height)) 2))))
(add-hook 'window-setup-hook #'my/setup-frame)

;; Keybindings
(defun previous-lines ()
  (interactive)
  (evil-previous-line 10))
(defun next-lines ()
  (interactive)
  (evil-next-line 10))

(map! :n "J" #'next-lines)
(map! :n "K" #'previous-lines)
(map! "C-l" #'doom/toggle-line-numbers)
(map! :desc "Delete current buffer" :leader "d" #'kill-current-buffer)


;; For focusing on a current node element in Org mode only
(map! :after org
      :map org-mode-map
      "s-." #'org-narrow-to-subtree
      "s-," #'widen)

;; Open ~/work/notes.org on startup if it exists
(add-hook 'emacs-startup-hook (lambda ()
                                (let ((notes-file (expand-file-name "~/work/notes.org")))
                                  (when (file-exists-p notes-file)
                                    (find-file notes-file)))))