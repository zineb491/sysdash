
#!/bin/bash

# Fonction d'audit des permissions
audit_permissions() {
    local choix
    local fichier
    local permissions

    # Boucle du menu d'audit
    while true; do
        echo "=========================================="
        echo "          AUDIT DES PERMISSIONS"
        echo "=========================================="
        echo "1. Afficher les permissions"
        echo "2. Detecter les permissions faibles"
        echo "3. Rechercher les fichiers SUID/SGID"
        echo "4. Afficher l'umask"
        echo "0. Retour au menu principal"
        echo

        # Lecture du choix de l'utilisateur
        read -r -p "Votre choix : " choix

        case "$choix" in
            1)
                # Affichage des permissions et proprietaires
                for fichier in /etc/passwd /etc/shadow; do
                    if [[ -e "$fichier" ]]; then
                        stat -c "Permissions : %A | Octal : %a | Proprietaire : %U | Groupe : %G | Fichier : %n" "$fichier"
                    else
                        echo "Fichier introuvable : $fichier"
                    fi
                done
                ;;
            2)
                # Detection des permissions d'ecriture trop ouvertes
                for fichier in /etc/passwd /etc/shadow; do
                    if [[ -e "$fichier" ]]; then
                        permissions=$(stat -c "%a" "$fichier")

                        # Verification des bits d'ecriture groupe/autres
                        if (( (8#$permissions & 0022) != 0 )); then
                            echo "[ALERTE] $fichier : permissions d'ecriture trop ouvertes ($permissions)"
                        else
                            echo "[OK] $fichier : aucune ecriture pour le groupe ou les autres ($permissions)"
                        fi
                    fi
                done
                ;;
            3)
                # Recherche des fichiers SUID/SGID
                for fichier in /usr/bin /usr/sbin /bin /sbin; do
                    if [[ -d "$fichier" ]]; then
                        find "$fichier" -xdev -type f -perm /6000 -print 2>/dev/null
                    fi
                done | sort -u | head -n 50
                ;;
            4)
                # Affichage de l'umask actuel
                echo "Umask actuel : $(umask)"
                echo "Exemple avec umask 022 : fichier 644, dossier 755"
                ;;
            0)
                # Retour au menu principal
                return
                ;;
            *)
                echo "Choix invalide."
                ;;
        esac

        # Pause avant de revenir au menu
        echo
        read -r -p "Appuyez sur Entree pour continuer..."
    done
}

