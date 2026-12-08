#!/bin/bash
# logs.sh - Module d'analyse des logs de SYSDASH
# Fournit la fonction logs_analyse , appelee depuis menu.sh (option 2).
# Elle lit deux fichiers places dans le dossier parent: access.log et auth_test.log
logs_analyse() {
# Chemins des fichiers de logs : dossier parent via ../
# (BASH_SOURCE[0] = ce fichier , meme quand il est charge par source)
# "Local" : variables visibles seulement dans la fonction 
  local acces="$(dirname "${BASH_SOURCE[0]}")/../access.log"
  local auth="$(dirname "${BASH_SOURCE[0]}")/../auth_test.log"
# --- 1. Top 5 des adresses IP ---
  echo "====== TOP 5 DES ADRESSES IP ======"
# awk garde la colonne 1 (L'IP), sort regroupe les IP identiques,
# uniq -c les compte, sort -nr trie du plus frequent au moins frequent,
# head -n 5 garde les cinq premieres 
  awk '{print $1}' "$acces" | sort | uniq -c | sort -nr | head -n 5

# --- 2. Erreurs 404 (page introuvable) ---
  echo "====== ERREURS 404 ======"
# Nombre total de lignes contenant le code 404
  grep -c "404" "$acces"
# Detail : IP du visiteur ($1) et page demandee ($7)
  grep "404" "$acces" | awk '{print $1, $7}'

# --- 3. Echecs d'authentification ---
  echo "====== ÉCHECS D'AUTHENTIFICATION ======"
# grep garde les lignes "Failed password", sed extrait l' IP qui suit"from",
# puis on compte et on trie comme pour le top des IP
  grep "Failed password" "$auth" | sed -E 's/.* from ([0-9.]+) .*/\1/' | sort | uniq -c | sort -nr
}
