#!/bin/bash
# ============================================================
# menu.sh - Menu principal de SYSDASH (tableau de bord système)
# Projet 1 - Systèmes d'Exploitation (UIR / ESIN)
#
# Rôle : afficher un menu en boucle, lire le choix de
#        l'utilisateur et lancer l'option correspondante.
# Usage : ./menu.sh [--help]
# Codes de retour : 0 = sortie normale, 1 = option inconnue,
#                   130 = interruption (Ctrl+C)
# ============================================================
#Charge les modules : monitoring (CPU, memoire...), audit (permissions) et logs (analyse)  
source "$(dirname "$0")/monitoring.sh"
source "$(dirname "$0")/audit.sh"
source "$(dirname "$0")/logs.sh"
# Affiche les options du menu principal
afficher_menu() {
    echo "=============================="
    echo "      SYSDASH - Tableau de bord"
    echo "=============================="
    echo "1) Moniteur système"
    echo "2) Analyse des logs"
    echo "3) Audit des permissions"
    echo "4) Quitter"
    echo "=============================="
}
# Affiche l'aide du script (option --help)
afficher_aide() {
    echo "Usage : ./menu.sh [--help]"
    echo ""
    echo "SYSDASH est un tableau de bord système en Bash."
    echo "Options du menu :"
    echo "  1) Moniteur système : CPU, mémoire, charge, processus"
    echo "  2) Analyse des logs : top IP, erreurs 404, échecs d'authentification"
    echo "  3) Audit des permissions : /etc/passwd, SUID/SGID, umask"
    echo "  4) Quitter"
}
# Appelée par trap : message de sortie propre puis arrêt (code 130)
nettoyer() {
    echo ""
    echo "Interruption reçue. Sortie propre de SYSDASH."
    exit 130
}
# Intercepte Ctrl+C (INT) et l'arrêt système (TERM)
trap nettoyer INT TERM
# Gestion des arguments : --help affiche l'aide, tout autre argument est une erreur (code 1)
if [ "$1" = "--help" ]; then
    afficher_aide
    exit 0
elif [ -n "$1" ]; then
    echo "Erreur : option inconnue '$1'" >&2
    echo "Utilisez ./menu.sh --help pour l'aide."
    exit 1
fi
# Boucle principale : afficher le menu, lire le choix, agir
while true; do
    afficher_menu
#Lit le choix de l'utilisateur dans la variable choix
    read -p "Votre choix : " choix
#Lance la fonction correspondant au choix 
    case $choix in
         #Sous-menu monitoring (defini dans monitoring.sh)
        1)  monitoring_menu ;;
        #Analyse des logs : top IP, 404, echecs d'authentification (logs.sh)
        2) logs_analyse ;;
        #Sous-menu audit des permissions (defini dans audit.sh)
        3) audit_permissions ;;
        #Quitte proprement avec le code 0 
        4) echo "Au revoir !"; exit 0 ;;
        #Tout autre choix : message d;erreur , puis le menu reapparait 
        *) echo "Choix invalide" ;;
    esac
done
