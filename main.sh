
#!/bin/bash

# Chargement des fichiers contenant les fonctions du projet
source monitoring.sh
source logs.sh
source audit.sh
source menu.sh

# Gestion de l'interruption avec Ctrl+C
trap 'echo -e "\nFermeture de SYSDASH..."; exit 0' SIGINT

# Lancement du menu principal
menu_principal
