;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
(setq doom-font (font-spec :family "Iosevka Nerd Font" :size 20 :weight 'ultra-heavy))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'modus-vivendi)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")
(setq projectile-project-search-path '("/Projects/"))

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(use-package! inhibit-mouse
  :ensure t
  :config
  (inhibit-mouse-mode))

(setq shell-file-name (executable-find "bash"))
(setq-default vterm-shell
      "/run/current-system/sw/bin/fish") 
(setq-default
      explicit-shell-file-name "/run/current-system/sw/bin/fish")
(setq coq-compile-before-require t)

(setq frame-title-format
      '("Doom Emacs – "
        (:eval (let ((proj (projectile-project-name)))
                 (unless (string= proj "-")
                   (format "[%s] " proj))))
        "%b"))
(add-to-list 'default-frame-alist '(undecorated . t))
(setq org-agenda-clockreport-parameter-plist '(:stepskip0 t :link t :maxlevel 2 :fileskip0 t))
(setq org-highest-priority 1
      org-default-priority 5
      org-lowest-priority 9)

(setq! org-agenda-archives-mode t)
(setq org-agenda-archives-mode t)

;(add-to-list 'evil-collection-mode-list '(w3m))

(defun my/find-file-in-org ()
  "Search for a file in `org-directory'."
  (interactive)
  (doom-project-find-file org-directory))

(defun my/find-file-in-projects ()
  "Search for a file in /Projects."
  (interactive)
  (find-file "/Projects"))

(map! :leader
      :desc "Open org folder"
      "o o" #'my/find-file-in-org)

(map! :leader
      :desc "Open /Projects directory"
      "o p" #'my/find-file-in-projects)
(after! corfu
  (setq corfu-auto nil))

(setq TeX-engine 'xetex)
;; (use-package! haskell-ts-mode
;;   :ensure t
;;   :custom
;;   (haskell-ts-font-lock-level 4)
;;   (haskell-ts-use-indent t)
;;   (haskell-ts-ghci "ghci")
;;   (haskell-ts-use-indent t)
;;   :config
;;   (add-hook 'haskell-ts-mode 'prettify-symbols-mode)
;;   )
(flycheck-define-checker haskell-cabal-ghc
  "A Haskell syntax and type checker using cabal ghc."
  :command ("cabal" "exec" "ghc" "--" "-Wall" "-no-link"
            "-outputdir" (eval (flycheck-haskell-ghc-cache-directory))
            (option-flag "-no-user-package-db"
                         flycheck-ghc-no-user-package-database)
            (option-list "-package-db" flycheck-ghc-package-databases)
            (option-list "-i" flycheck-ghc-search-path concat)
            ;; Include the parent directory of the current module tree, to
            ;; properly resolve local imports
            (eval (concat
                   "-i"
                   (flycheck-module-root-directory
                    (flycheck-find-in-buffer flycheck-haskell-module-re))))
            (option-list "-X" flycheck-ghc-language-extensions concat)
            (eval flycheck-ghc-args)
            "-x" (eval
                  (pcase major-mode
                    (`haskell-mode "hs")
                    (`haskell-literate-mode "lhs")))
            source)
  :error-patterns
  ((warning line-start (file-name) ":" line ":" column ":"
            (or " " "\n    ") (in "Ww") "arning:"
            (optional " " "[" (id (one-or-more not-newline)) "]")
            (optional "\n")
            (message
             (one-or-more " ") (one-or-more not-newline)
             (zero-or-more "\n"
                           (one-or-more " ")
                           (one-or-more (not (any ?\n ?|)))))
            line-end)
   (error line-start (file-name) ":" line ":" column ":" (optional " error:")
          (optional " " "[" (id (one-or-more not-newline)) "]")
          (or (message (one-or-more not-newline))
              (and "\n"
                   (message
                    (one-or-more " ") (one-or-more not-newline)
                    (zero-or-more "\n"
                                  (one-or-more " ")
                                  (one-or-more (not (any ?\n ?|)))))))
          line-end))
  :error-filter
  (lambda (errors)
    (flycheck-sanitize-errors (flycheck-dedent-error-messages errors)))
  :modes (haskell-mode haskell-literate-mode)
  :next-checkers ((warning . haskell-hlint))
  :working-directory flycheck-haskell--ghc-find-default-directory)

(add-to-list 'flycheck-checkers 'haskell-cabal-ghc 'append)
(defun my-haskell-mode-setup ()
  "Set my preferred Flycheck checker for Haskell."
  (setq-local flycheck-checker 'haskell-cabal-ghc))

(add-hook 'haskell-mode-hook #'my-haskell-mode-setup)
