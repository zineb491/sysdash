menu_help() {
    cat << 'USAGE'
Usage : ./menu.sh [--help]

SYSDASH est un tableau de bord système en Bash.
Options du menu :
  1) Moniteur système : CPU, mémoire, charge, processus
  2) Analyse des logs : top IP, erreurs 404, échecs d'authentification
  3) Audit des permissions : /etc/passwd, SUID/SGID, umask
  4) Quitter
USAGE
}

menu_principal() {
    case "${1:-}" in
        --help|-h)
            menu_help
            return 0
            ;;
    esac

    while true; do
        menu_help
        printf "Choix : "
        read -r choix || break
        case "$choix" in
            1) monitoring_menu ;;
            2) logs_analyse ;;
            3) audit_permissions ;;
            4) break ;;
            *) echo "Choix invalide." ;;
        esac
    done
}
