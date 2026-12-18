(define-module (desktop services containers)
  #:use-module (gnu services)
  #:use-module (gnu services containers)
  #:use-module (gnu home services containers))

(define-public home-oci-adb-free-service
  (simple-service
   'home-oci-adb-free
   home-oci-service-type
   (oci-extension
    (containers
     (list (oci-container-configuration
            (environment
             '("WORKLOAD_TYPE=ATP"
	       ;; Purely development passwords
               "ADMIN_PASSWORD=o5RhcTMrZpU5EATQ99l4otUN8PCn4Y"
               "WALLET_PASSWORD=o5RhcTMrZpU5EATQ99l4otUN8PCn4Y"))
            (extra-arguments '("--cap-add=SYS_ADMIN"))
            (image "container-registry.oracle.com/database/adb-free:latest-26ai")
            (ports '("1521:1522" "1522:1522" "8443:8443" "27017:27017"))
            (provision "adb-free")
            (volumes '("adb_data:/u01/data"))
	    (log-file ".local/state/sheperd/adb-free")
	    (auto-start? #f))))
    (volumes (list (oci-volume-configuration (name "adb_data")))))))
