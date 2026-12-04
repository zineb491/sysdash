#!/bin/bash
# Chargement des fichiers contenant les fonctions du projet
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/monitoring.sh"
source "$SCRIPT_DIR/logs.sh"
source "$SCRIPT_DIR/audit.sh"
source "$SCRIPT_DIR/menu.sh"

# Gestion de l'interruption avec Ctrl+C
trap 'echo -e "\nFermeture de SYSDASH..."; exit 0' SIGINT

# Lancement du menu principal
menu_principal
