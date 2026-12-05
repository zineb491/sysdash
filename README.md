# sysdash

**sysdash** est un tableau de bord système interactif écrit en Bash . Il regroupe surveillance système, analyse de logs et audit de permissions dans un seul menu.

## Description du projet
Le projet est organisé autour de scripts lancés depuis un point d'entrée:
- `code/main.sh`: Point d'entrée qui charge les différents modules et lance le menu principal.
- `code/menu.sh`:Gestion du menu interactif (`menu_principal`) et de l'aide (`menu_help`).
- `code/monitoring.sh`:Surveillance système (tri CPU/mémoire et rapport instantané via `monitoring_menu`).
- `code/logs.sh`:Analyse des journaux (`logs_analyse`) à partir de `access.log` et `auth_test.log` placés à la racine du dépôt.
- `code/audit.sh`:Audit des permissions système (`/etc/passwd`, binaires SUID/SGID, `umask`).
-`access.log` et `auth_test.log`:Fichiers de logs d'exemple utilisés par l'analyse de logs.

## Instructions d'exécution
Cloner et se placer dans le dépôt 
```bash
git clone [https://github.com/zineb491/sysdash.git](https://github.com/zineb491/sysdash.git)
cd sysdash
./code/main.sh
## Démonstration

Une vidéo de démonstration (`demo.mp4`) est disponible dans le dépôt :

- [Télécharger ou ouvrir la vidéo de démonstration (raw)](https://raw.githubusercontent.com/zineb491/sysdash/main/demo.mp4)
