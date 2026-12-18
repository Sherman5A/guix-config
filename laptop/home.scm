(define-module (laptop home)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services gnupg)
  #:use-module (gnu home services shells)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages chromium)
  #:use-module (gnu packages commencement)
  #:use-module (gnu packages emacs)
  #:use-module (gnu packages emacs-xyz)
  #:use-module (gnu packages enchant)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages gnome-xyz)
  #:use-module (gnu packages gnupg)
  #:use-module (gnu packages guile)
  #:use-module (gnu packages hunspell)
  #:use-module (gnu packages image-viewers)
  #:use-module (gnu packages librewolf)
  #:use-module (gnu packages messaging)
  #:use-module (gnu packages ncdu)
  #:use-module (gnu packages password-utils)
  #:use-module (gnu packages qt)
  #:use-module (gnu packages rust-apps)
  #:use-module (gnu packages tree-sitter)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xfce)
  #:use-module (gnu packages xorg)
  #:use-module (guix gexp)
  #:use-module (holo packages gtk)
  #:use-module (holo packages wm))

(home-environment
 (packages (list emacs-pgtk
                 emacs-vterm
                 emacs-markdown-mode
                 emacs-meow
                 emacs-avy
                 emacs-guix
                 emacs-ef-themes
                 emacs-treemacs
                 emacs-geiser
                 emacs-geiser-guile
                 emacs-smartparens
                 emacs-magit
                 emacs-forge
                 emacs-vertico
                 emacs-marginalia
                 emacs-embark
                 emacs-consult
                 emacs-orderless
                 emacs-corfu
                 emacs-cape
                 emacs-helpful
                 emacs-jinx
                 emacs-pinentry
                 pinentry
                 tree-sitter
                 hexchat
                 keepassxc
                 labwc-menu-generator
                 librewolf
                 ungoogled-chromium
                 thunar
                 tumbler
                 imv
                 wlr-randr
                 font-iosevka
                 font-terminus
                 font-google-noto
                 font-google-noto-sans-cjk
                 font-openmoji
                 papirus-icon-theme
                 arc-theme
                 qt5ct
                 raleigh-theme
                 raleigh-olive-theme
                 hackneyed-x11-cursors
                 font-adobe-source-code-pro
                 gammastep
                 gcc-toolchain
                 htop
                 enchant
                 hunspell
                 hunspell-dict-en-gb))
 (services
  (append (list (service home-bash-service-type
                         (home-bash-configuration
                          ;; Set false as using guix system
                          (guix-defaults? #f)
                          (variables `(("PS1" . "\\[\\e]0;\\w${GUIX_ENVIRONMENT:+ [env]} - ${TERM} \\l\\a\\]\\u@\\h \\w${GUIX_ENVIRONMENT:+ [env]}\\$ ")))
                          (aliases '(("grep" . "grep --color=auto")
                                     ("ip" . "ip -color=auto")
                                     ("ll" . "ls -l")
                                     ("ls" . "ls -p --color=auto")))))
                (simple-service 'env-vars-service
                                home-environment-variables-service-type
                                `(("QT_QPA_PLATFORMTHEME" . "qt5ct")
                                  ("QT_PLUGIN_PATH" . "$HOME/.guix-home/profile/lib/qt5/plugins")))
                (service home-gpg-agent-service-type
                         (home-gpg-agent-configuration (pinentry-program (file-append
                                                                          pinentry
                                                                          "/bin/pinentry-gtk-2"))
                                                       (ssh-support? #t)
                                                       (extra-content
                                                        "
allow-emacs-pinentry
allow-loopback-pinentry
"))))
          %base-home-services)))

