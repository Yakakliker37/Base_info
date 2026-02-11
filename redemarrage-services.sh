#!/bin/bash

# Version PRY260211

# --- Configuration ---
# Liste des services à redémarrer (séparés par un espace)
SERVICES=("analyse-images" "diagnostic" "autogen_agentic" "chat_wiki" "gh_mantis_chat" "gh_svp_chat")
LOG_DIR="/var/log/app_restarts"
TIMEOUT=30

# Création du dossier de log s'il n'existe pas
mkdir -p "$LOG_DIR"

# --- Fonction de redémarrage sécurisé ---
restart_service() {
    local SERVICE_NAME=$1
    local LOG_FILE="$LOG_DIR/${SERVICE_NAME}_restart.log"
    
    # Fonction locale pour horodater
    log_it() { echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"; }

    log_it "--- Début du cycle pour $SERVICE_NAME ---"

    # 1. Arrêt
    systemctl stop "$SERVICE_NAME"
    
    # 2. Vérification de l'arrêt
    local SECONDS_WAIT=0
    while systemctl is-active --quiet "$SERVICE_NAME"; do
        if [ $SECONDS_WAIT -ge $TIMEOUT ]; then
            log_it "ERREUR : $SERVICE_NAME refuse de s'arrêter après $TIMEOUT s."
            return 1 # On sort de la fonction avec une erreur
        fi
        sleep 1
        ((SECONDS_WAIT++))
    done
    log_it "Confirmation : $SERVICE_NAME est bien arrêté."

    # 3. Relance
    systemctl start "$SERVICE_NAME"
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        log_it "SUCCÈS : $SERVICE_NAME a redémarré correctement."
        log_it "-------------------------------------------"
        return 0
    else
        log_it "ERREUR : Échec du démarrage de $SERVICE_NAME."
        return 1
    fi
}

# --- Exécution ---
for SERVICE in "${SERVICES[@]}"; do
    restart_service "$SERVICE"
done