;; -*- mode: scheme; -*-

(define-module (desktop home)
  #:use-module (guix gexp)
  #:use-module (guix channels)
  #:use-module (gnu services containers)
  #:use-module (gnu home)
  #:use-module (gnu home services)
  #:use-module (gnu home services guix)
  #:use-module (gnu home services gnupg)
  #:use-module (gnu home services shells)
  #:use-module (gnu home services ssh)
  #:use-module (gnu home services sound)
  #:use-module (gnu home services desktop)
  #:use-module (gnu home services containers)
  #:use-module (gnu packages)
  #:use-module (gnu packages package-management)
  #:use-module (gnu packages emacs)
  #:use-module (gnu packages emacs-xyz)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages gnome-xyz)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg)
  #:use-module (gnu packages qt)
  #:use-module (gnu packages pdf)
  #:use-module (gnu packages xfce)
  #:use-module (gnu packages bittorrent)
  #:use-module (gnu packages commencement)
  #:use-module (gnu packages containers)
  #:use-module (gnu packages compression)
  #:use-module (gnu packages guile)
  #:use-module (gnu packages messaging)
  #:use-module (gnu packages password-utils)
  #:use-module (gnu packages librewolf)
  #:use-module (gnu packages chromium)
  #:use-module (gnu packages image-viewers)
  #:use-module (gnu packages video)
  #:use-module (gnu packages ncdu)
  #:use-module (gnu packages rust-apps)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages hunspell)
  #:use-module (gnu packages enchant)
  #:use-module (gnu packages tree-sitter)
  #:use-module (gnu packages wine)
  #:use-module (gnu packages gnupg)
  #:use-module (nongnu packages mozilla)
  #:use-module (nongnu packages compression)
  #:use-module (xyz jackfaller discord)
  #:use-module (desktop services containers)
  #:use-module (holo nongnu packages game-client)
  #:use-module (holo packages music)
  #:use-module (holo packages gtk)
  #:use-module (holo packages wm))

(home-environment
 (packages (list emacs-pgtk
                 emacs-paredit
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
                 emacs-apheleia
                 emacs-auctex
                 emacs-plantuml-mode
                 ;; config
                 stow
                 ;; desktop env
                 xdg-desktop-portal
                 xdg-desktop-portal-gtk
                 xdg-desktop-portal-wlr
                 xdg-utils
                 xdg-user-dirs
                 xclip
                 wl-clipboard
                 labwc-menu-generator
                 xfconf
                 xfce4-settings
                 xfce4-notifyd
                 xfce4-power-manager
                 libei
                 exo
                 wlr-randr
                 gammastep
                 swayidle
                 ;; applications
                 guix-compose
                 pinentry
                 keepassxc
                 htop
                 tree-sitter
                 discord
                 wine64
                 fooyin-dev-headers
                 foo-scrobbler-yin
                 ;; compression
                 xarchiver
                 unzip
                 unrar
                 7zip
                 ;; file explorer
                 thunar
                 thunar-volman
                 tumbler
                 ffmpegthumbnailer
                 ;; games
                 steam
                 heroic
                 ;; browsers
                 firefox
                 ;; media
                 (specification->package "gallery-dl@1.32.10")
                 imv
                 mpv
                 poppler
                 qbittorrent
                 ;; font
                 font-iosevka
                 font-terminus
                 font-google-noto
                 font-google-noto-sans-cjk
                 font-openmoji
                 font-adobe-source-code-pro
                 ;; themes & icons
                 qt6ct
                 papirus-icon-theme
                 arc-theme
                 raleigh-theme
                 raleigh-olive-theme
                 hackneyed-x11-cursors
                 ;; spellcheck
                 enchant
                 hunspell
                 hunspell-dict-en-gb))
 (services
  (append
   (list
    (service home-bash-service-type
             (home-bash-configuration
              ;; Set false as using guix system
              (guix-defaults? #f)
              (variables
               `(("PS1"
                  . "\\[\\e]0;\\w${GUIX_ENVIRONMENT:+ [env]} - ${TERM} \\l\\a\\]\\u@\\h \\w${GUIX_ENVIRONMENT:+ [env]}\\$ ")))
              (aliases '(("grep" . "grep --color=auto")
                         ("ip" . "ip -color=auto")
                         ("ll" . "ls -l")
                         ("ls" . "ls -p --color=auto")))))
    (simple-service 'env-vars-service
                    home-environment-variables-service-type
                    `(("GUIX_SANDBOX_EXTRA_SHARES"
                       . "$HOME/mnt/local/hdd:$HOME/Games")
                      ("QT_QPA_PLATFORMTHEME" . "qt6ct")
                      ("QT_PLUGIN_PATH"
                       . "$HOME/.guix-home/profile/lib/qt6/plugins")))
    (simple-service 'channels-configuration
                    home-channels-service-type
                    (list
                     (channel
                      (name 'holo-guix-local)
                      (branch "main")
                      (url (string-append "file://" "/home/jake/Source/holo-guix"))
                      (introduction
                       (make-channel-introduction
                        "0577b714400845460a53b88be285a8cbae3c788b"
                        (openpgp-fingerprint
                         "13D6 D1F3 D74F 7FBD BBB4  D160 C283 60B4 633B 543C"))))
                     (channel
                      (name 'nonguix)
                      (url "https://gitlab.com/nonguix/nonguix")
                      (introduction
                       (make-channel-introduction
                        "897c1a470da759236cc11798f4e0a5f7d4d59fbc"
                        (openpgp-fingerprint
                         "2A39 3FFF 68F4 EF7A 3D29  12AF 6F51 20A0 22FB B2D5"))))
                     (channel
                      (name 'guix-discord)
                      (url "https://github.com/jack-faller/guix-discord")
                      (introduction
                       (make-channel-introduction
                        "78e9fecec8b671771153505323f3face650d478a"
                        (openpgp-fingerprint
                         "D97A 5464 A392 0366 1ED9  5C07 A043 7B42 9C10 4C61"))))))
    (service home-dbus-service-type)
    (service home-pipewire-service-type)
    (service home-openssh-service-type
             (home-openssh-configuration
              (authorized-keys
               (list (local-file "/home/jake/.ssh/laptop.pub")))))
    (service home-ssh-agent-service-type)
    (service home-gpg-agent-service-type
             (home-gpg-agent-configuration
              (pinentry-program
               (file-append pinentry "/bin/pinentry-gtk-2"))
              (extra-content "
allow-emacs-pinentry
allow-loopback-pinentry
")))
    (service home-oci-service-type
             (for-home
              (oci-configuration
               (runtime 'podman))))
    home-oci-adb-free-service)
   %base-home-services)))
