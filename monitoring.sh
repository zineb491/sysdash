#!/bin/bash
# =====================================================================
# monitoring.sh - Module "Monitoring" du projet sysdash
# Rôle : afficher CPU, mémoire (RAM/Swap), charge et processus
#        en lisant directement /proc (sans ps ni top).
#
# Ce fichier est un MODULE : il ne fait rien tant qu'on n'appelle pas
# ses fonctions. Les autres fichiers du groupe l'utilisent ainsi :
#       source ./monitoring.sh
#       monitoring_menu            # sous-menu monitoring (pour menu.sh)
#       monitoring_boucle cpu 2    # moniteur en direct (tri, intervalle)
#       monitoring_rapport mem     # un seul affichage
#       monitoring_help            # aide (pour l'option --help de main.sh)
#
# Test seul :  ./monitoring.sh         -> sous-menu
#              ./monitoring.sh cpu 2   -> moniteur en direct
#              ./monitoring.sh --help  -> aide
# Codes de retour : 0 = OK, 2 = argument invalide
# Toutes les fonctions commencent par "monitoring_" pour éviter les
# conflits de noms avec les fichiers des autres membres.
# =====================================================================

# ---------- Aide ----------
monitoring_help() {
    echo "Monitoring : affiche CPU, RAM/Swap, charge et top processus (lecture de /proc)"
    echo "  Usage direct : monitoring.sh [cpu|mem] [secondes]"
    echo "  Tri : cpu (temps CPU) ou mem (mémoire) - Ctrl+C pour quitter"
}

# ---------- 1. CPU : /proc/stat ----------
# Ligne "cpu" : user nice system idle iowait irq softirq steal
# usage % = (total - idle) / total, mesuré entre 2 lectures espacées de 1 s
monitoring_cpu() {
    local u1 n1 s1 i1 w1 q1 sq1 st1 u2 n2 s2 i2 w2 q2 sq2 st2 total idle
    read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
    sleep 1
    read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat

    total=$(( (u2+n2+s2+i2+w2+q2+sq2+st2) - (u1+n1+s1+i1+w1+q1+sq1+st1) ))
    idle=$(( (i2+w2) - (i1+w1) ))
    [ "$total" -eq 0 ] && total=1                    # évite la division par 0
    echo "CPU  : $(( 100 * (total - idle) / total ))%"
}

# ---------- 2. Mémoire : /proc/meminfo (RAM et Swap) ----------
monitoring_memoire() {
    local rt rd st sl
    rt=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
    rd=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
    st=$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)
    sl=$(awk '/^SwapFree:/ {print $2}' /proc/meminfo)

    echo "RAM  : $(( (rt-rd)/1024 )) Mo / $(( rt/1024 )) Mo ($(( 100*(rt-rd)/rt ))%)"
    if [ "$st" -gt 0 ]; then
        echo "SWAP : $(( (st-sl)/1024 )) Mo / $(( st/1024 )) Mo ($(( 100*(st-sl)/st ))%)"
    else
        echo "SWAP : aucun swap configuré"
    fi
}

# ---------- 3. Charge moyenne : /proc/loadavg ----------
monitoring_charge() {
    local l1 l5 l15
    read -r l1 l5 l15 _ < /proc/loadavg
    echo "Load : $l1 (1 min)  $l5 (5 min)  $l15 (15 min)"
}

# ---------- 4. Processus : /proc/PID/stat ----------
# Format : PID (nom) ETAT ... utime(champ 14) stime(champ 15) ... rss(champ 24)
# On coupe après ") " car le nom du processus peut contenir des espaces.
# Sortie : PID TEMPS_CPU MEM_Ko ETAT NOM
monitoring_lire_processus() {
    local f ligne reste page nom
    page=$(getconf PAGESIZE 2>/dev/null || echo 4096)
    for f in /proc/[0-9]*/stat; do
        ligne=$(cat "$f" 2>/dev/null) || continue    # le processus a pu disparaître
        [ -z "$ligne" ] && continue
        reste=(${ligne##*) })                        # champs à partir de l'état
        nom=${ligne#*(}; nom=${nom%)*}
        echo "${ligne%% *} $(( reste[11] + reste[12] )) $(( reste[21] * page / 1024 )) ${reste[0]} $nom"
    done
}

# États : R=running S=sleeping D=attente disque Z=zombie T=stoppé I=idle
monitoring_etats() {
    monitoring_lire_processus | awk '{n[$4]++; t++}
        END { printf "Proc : %d total |", t
              for (e in n) printf " %s=%d", e, n[e]
              printf "\n" }'
}

# $1 = cpu ou mem
monitoring_top() {
    local col=2                                      # colonne 2 = temps CPU
    [ "$1" = "mem" ] && col=3                        # colonne 3 = mémoire
    printf "%-7s %-10s %-10s %-5s %s\n" PID TEMPS_CPU MEM_Ko ETAT NOM
    monitoring_lire_processus | sort -k"$col","$col" -nr | head -n 10 |
        awk '{printf "%-7s %-10s %-10s %-5s %s\n", $1, $2, $3, $4, $5}'
}

# ---------- 5. Rapport : regroupe tout ----------
monitoring_rapport() {
    local tri="${1:-cpu}"
    echo "======== MONITORING ($(date '+%H:%M:%S')) ========"
    monitoring_cpu
    monitoring_memoire
    monitoring_charge
    monitoring_etats
    echo "------ Top 10 processus (tri : $tri) ------"
    monitoring_top "$tri"
}

# ---------- 6. Boucle de rafraîchissement ----------
# $1 = tri (cpu|mem)   $2 = intervalle en secondes
monitoring_boucle() {
    local tri="${1:-cpu}" intervalle="${2:-2}" ancien_trap
    case "$tri" in cpu|mem) ;; *) echo "Erreur : tri invalide '$tri' (cpu|mem)" >&2; return 2 ;; esac
    case "$intervalle" in ''|*[!0-9]*|0) echo "Erreur : intervalle invalide '$intervalle'" >&2; return 2 ;; esac

    # Sortie propre : Ctrl+C arrête seulement la boucle (on garde l'ancien trap)
    ancien_trap=$(trap -p INT)
    MONITORING_STOP=0
    trap 'MONITORING_STOP=1' INT

    while [ "$MONITORING_STOP" -eq 0 ]; do
        clear
        monitoring_rapport "$tri"
        echo "[Ctrl+C pour quitter]"
        sleep "$intervalle" &
        wait $! 2>/dev/null
    done

    trap - INT
    [ -n "$ancien_trap" ] && eval "$ancien_trap"
    echo
    echo "Monitoring arrêté proprement."
    return 0
}

# ---------- 7. Sous-menu (à appeler depuis menu.sh) ----------
monitoring_menu() {
    local choix
    while true; do
        echo
        echo "========== MENU MONITORING =========="
        echo "1) Moniteur en direct (tri CPU)"
        echo "2) Moniteur en direct (tri mémoire)"
        echo "3) Rapport instantané"
        echo "0) Retour"
        read -r -p "Choix : " choix
        case "$choix" in
            1) monitoring_boucle cpu 2 ;;
            2) monitoring_boucle mem 2 ;;
            3) monitoring_rapport cpu ;;
            0) return 0 ;;
            *) echo "Choix invalide." ;;
        esac
    done
}

# ---------- Lancement direct (pour tester son fichier seul) ----------
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    case "$1" in
        "")          monitoring_menu ;;
        --help|-h)   monitoring_help ;;
        *)           monitoring_boucle "$1" "$2" ;;
    esac
    exit $?
fi
