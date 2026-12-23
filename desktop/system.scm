;; -*- mode: scheme; -*-
(define-module (desktop system)
  #:use-module (gnu)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages cryptsetup)
  #:use-module (gnu packages emacs)
  #:use-module (gnu packages fonts)
  #:use-module (gnu packages games)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages gnome)
  #:use-module (gnu packages gnome-xyz)
  #:use-module (gnu packages gnupg)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages mate)
  #:use-module (gnu packages python)
  #:use-module (gnu packages ssh)
  #:use-module (gnu packages terminals)
  #:use-module (gnu packages text-editors)
  #:use-module (gnu packages version-control)
  #:use-module (gnu packages window-management)
  #:use-module (gnu packages xfce)
  #:use-module (gnu packages xorg)
  #:use-module (gnu services base)
  #:use-module (gnu services containers)
  #:use-module (gnu services desktop)
  #:use-module (gnu services lightdm)
  #:use-module (gnu services networking)
  #:use-module (gnu services pam-mount)
  #:use-module (gnu services pm)
  #:use-module (gnu services sddm)
  #:use-module (gnu services sound)
  #:use-module (gnu services spice)
  #:use-module (gnu services ssh)
  #:use-module (gnu services virtualization)
  #:use-module (gnu services xorg)
  #:use-module (gnu system accounts)
  #:use-module (gnu system nss)
  #:use-module (guix utils)
  #:use-module (holo packages gtk)
  #:use-module (holo packages wm)
  #:use-module (nongnu packages linux)
  #:use-module (nongnu system linux-initrd))

(define %default-console-font
  ;; #~(file-append font-terminus "/share/consolefonts/ter-132n.psf.gz")
  #~(string-append #+font-terminus "/share/consolefonts/ter-132n.psf.gz"))

(define pam-mount-rules
  `((debug (@ (enable "0")))
    (path ,(file-append util-linux "/sbin:")
          ,(file-append btrfs-progs "/bin:")
          ,(file-append e2fsprogs "/sbin"))
    (fsck ,(file-append util-linux "/sbin/fsck -p %(FSCKTARGET)"))
    (volume (@ (user "jake")
               (fstype "btrfs")
               (path "/dev/disk/by-uuid/2948c216-2805-45b5-a056-89ad354ff0d5")
               (mountpoint "~/mnt/local/hdd")
               (options "defaults,compress=zstd,autodefrag")))
    (mkmountpoint (@ (enable "1")
                     (remove "true")))))

(operating-system
 (kernel linux)
 (initrd microcode-initrd)
 (firmware (list linux-firmware))
 (host-name "niko")
 (timezone "Europe/London")
 (locale "en_GB.utf8")
 (keyboard-layout (keyboard-layout "us"))
 ;; Use the UEFI variant of GRUB with the EFI System
 ;; Partition mounted on /efi.
 (bootloader (bootloader-configuration
              (bootloader grub-efi-bootloader)
              (targets '("/efi"))
              (keyboard-layout keyboard-layout)
              (menu-entries (list (menu-entry
                                   (label "Windows")
                                   (device (uuid "2D27-BD02" 'fat))
                                   (chain-loader "/efi/Microsoft/Boot/bootmgfw.efi"))))))
 (file-systems
  (append (list
           (file-system
            (device (uuid "a67103ae-0505-44d4-a234-21bd859089f0"))
            (mount-point "/")
            (type "btrfs")
            (flags '(no-atime))
            (options "subvol=@,compress=zstd"))
           (file-system
            (device (uuid "a67103ae-0505-44d4-a234-21bd859089f0"))
            (mount-point "/home")
            (type "btrfs")
            (flags '(no-atime))
            (options "subvol=@home,compress=zstd"))
           (file-system
            (device (uuid "a67103ae-0505-44d4-a234-21bd859089f0"))
            (mount-point "/gnu")
            (type "btrfs")
            (flags '(no-atime))
            (options "subvol=@gnu,compress=zstd"))
           (file-system
            (device (uuid "a67103ae-0505-44d4-a234-21bd859089f0"))
            (mount-point "/var/log")
            (type "btrfs")
            (flags '(no-atime))
            (options "subvol=@var_log,compress=zstd"))
           (file-system
            (device (uuid "F400-7CD6" 'fat))
            (mount-point "/efi")
            (type "vfat")))
          %base-file-systems))
 ;; Specify a swap file for the system, which resides on the
 ;; root file system.
 (swap-devices (list (swap-space
                      (target (uuid "736d3da0-2b3d-4941-9a8b-e322a93005d5")))))
 ;; Create user
 (users (cons (user-account
               (name "jake")
               (group "users")
               (supplementary-groups '("wheel" "netdev" "audio" "video"
                                       "input")))
              %base-user-accounts))
 ;; (groups %base-groups)
 ;; This is where we specify system-wide packages.
 (packages (append (list
                    gvfs
                    font-terminus
                    kanshi
                    brightnessctl
                    swaybg
                    foot
                    labwc
                    mate-polkit
                    sfwbar
                    htop
                    helix
                    git
                    openssh
                    cryptsetup
                    mesa
                    gnupg)
                   %base-packages))
 ;; labwc only
 ;; Uses "desktop" services, which
 ;; include the log-in service, networking with
 ;; NetworkManager, and more.
 (services
  (append (list
           (service openssh-service-type
                    (openssh-configuration (permit-root-login #f)
                                           (password-authentication? #f)))
           (udev-rules-service 'steam-devices steam-devices-udev-rules)
           (service greetd-service-type
                    (greetd-configuration
                     (greeter-supplementary-groups
                      (list
                       "video"
                       "input"))
                     (terminals
                      (list (greetd-terminal-configuration
                             ;; (extra-shepherd-requirement `(seatd))
                             (terminal-vt "1")
                             (terminal-switch #t)
                             (default-session-command
                               (greetd-agreety-session
                                (command (greetd-user-session
                                          (command
                                           (file-append
                                            labwc
                                            "/bin/labwc"))
                                          (command-args '())
                                          (xdg-session-type
                                           "wayland"))))))
                            (greetd-terminal-configuration
                             (terminal-vt "2"))
                            (greetd-terminal-configuration
                             (terminal-vt "3"))
                            (greetd-terminal-configuration
                             (terminal-vt "4"))
                            (greetd-terminal-configuration
                             (terminal-vt "5"))
                            (greetd-terminal-configuration
                             (terminal-vt "6"))))))
           (service mingetty-service-type
                    (mingetty-configuration (tty "tty7")))
           (service iptables-service-type)
           (service rootless-podman-service-type
                    (rootless-podman-configuration
                     (subgids (list (subid-range (name "jake"))))
                     (subuids (list (subid-range (name "jake"))))))
           (service pam-mount-service-type
                    (pam-mount-configuration
                     (rules pam-mount-rules))))
          ;; (set-xorg-configuration
          ;; (xorg-configuration (keyboard-layout keyboard-layout)))
          (modify-services
           %desktop-services
           (delete gdm-service-type)
           ;; (delete login-service-type)
           (delete mingetty-service-type)
           (console-font-service-type
            config =>
            (map (lambda (tty)
                   (cons tty %default-console-font))
                 '("tty1"
                   "tty2"
                   "tty3"
                   "tty4"
                   "tty5"
                   "tty6"
                   "tty7")))
           (guix-service-type config =>
                              (guix-configuration
                               (inherit config)
                               (substitute-urls
                                (append (list
                                         "https://substitutes.nonguix.org"
                                         "https://cache-test.guix.moe"
                                         "https://cache-fi.guix.moe")
                                        %default-substitute-urls))
                               (authorized-keys
                                (append
                                 (list
                                  (plain-file
                                   "non-guix.pub"
                                   "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")
                                  (plain-file
                                   "guix-moe.pub"
                                   "(public-key (ecc (curve Ed25519) (q #552F670D5005D7EB6ACF05284A1066E52156B51D75DE3EBD3030CD046675D543#)))"))
                                 %default-authorized-guix-keys)))))))
 ;; Allow resolution of '.local' host names with mDNS.
 (name-service-switch %mdns-host-lookup-nss))
