#!/bin/bash

# Variables
export selection="(◕_◕)"
export var25042301="(°_°)"
export var25070203="°(◕_◕)°"
export ver="PRY.261115"
export var24051101=$(date +%y%m%d)
export var26102101=$(date +%d/%m/%Y)
export var26062501=""

# Variables couleurs --- Pour faire sympa --- Oh la belle bleue !
export red="\033[31m"
export turquoise="\033[36m"
export gras="\033[1m"
export rougegras="\033[1;31m"
export reset="\033[0m"

# Couleurs des interfaces
export alert="root=,red;window=,white;border=black,white;textbox=black,white;button=red,white"
export info="root=,blue;window=,white;border=black,white;textbox=black,white;button=red,white"

###########################################################
# Le code ? C'est le code !

fct26111501() {

pry26111501=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Adresse IP du NAS" --title "$ver" 10 60 3>&1 1>&2 2>&3)
pry26111502=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Partage" --title "$ver" 10 60 3>&1 1>&2 2>&3)
pry26111503=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Point de montage" --title "$ver" 10 60 3>&1 1>&2 2>&3)
pry26111504=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Login" --title "$ver" 10 60 3>&1 1>&2 2>&3)
#pry26111505=$(NEWT_COLORS="$info" whiptail --passwordbox "$var25070203 : Mot de passe" --title "$ver" 10 60 3>&1 1>&2 2>&3)

pry26111506=credentials-$pry26111503
pry26111507=mnt-$pry26111503.mount
pry26111508=verif-$pry26111503
pry26111509=attendre-$pry26111503

}

fct26111401(){
# 	Mot de passe de connexion
while true; do
    pry26082805=$(NEWT_COLORS="$info" whiptail --passwordbox "$var25070203 : Mot de passe" --title "$ver" 10 60 3>&1 1>&2 2>&3)
    status=$?

    if [ "$status" -ne 0 ]; then
        unset pry26082805 pry26082806
        echo "Saisie annulée par l'utilisateur."
    NEWT_COLORS="$alert" whiptail --msgbox "Saisie annulée." --title "Annulation" 10 60

        return 1
    fi

    if [ -z "$pry26082805" ]; then
        unset pry26082805
        NEWT_COLORS="$alert" whiptail --msgbox "$var25042301 : Le mot de passe ne peut pas être vide !" --title "Erreur de saisie" 10 60
        continue
    fi

    pry26082806=$(NEWT_COLORS="$info" whiptail --passwordbox "Confirme le mot de passe" --title "$ver" 10 60 3>&1 1>&2 2>&3)
    status=$?

    if [ "$status" -ne 0 ]; then
        unset pry26082805 pry26082806
        echo "Confirmation annulée par l'utilisateur."
    NEWT_COLORS="$alert" whiptail --msgbox "Confirmation annulée." --title "Annulation" 10 60

        return 1
    fi

    if [ "$pry26082805" = "$pry26082806" ]; then
        pry26111505=$pry26082805
        unset pry26082805 pry26082806
        break
    fi

    unset pry26082805 pry26082806
    NEWT_COLORS="$alert" whiptail --msgbox "Les mots de passe ne correspondent pas. Recommencez." --title "Erreur de saisie" 10 60
done

}

fct26111502() {
# Création du credential

sudo mkdir -p /etc/samba
sudo touch /etc/samba/$pry26111506

sudo tee /etc/samba/"$pry26111506" <<EOF
username=$pry26111504
password=$pry26111505
EOF

sudo chown root:root /etc/samba/$pry26111506
sudo chmod 600 /etc/samba/$pry26111506

}


fct26111503(){
# Création du service de montage
sudo mkdir -p /mnt/$pry26111503
sudo chmod 777 /mnt/$pry26111503
sudo touch /etc/systemd/system/"$pry26111507"
sudo tee /etc/systemd/system/"$pry26111507" <<EOF
[Unit]
Description=Montage sur Partage NAS
After=network-online.target
Wants=network-online.target

[Mount]
What=//$pry26111501/$pry26111502
Where=/mnt/$pry26111503
Type=cifs
Options=credentials=/etc/samba/$pry26111506,uid=1000,gid=1000,file_mode=0777,dir_mode=0777,vers=2.1,_netdev

[Install]
WantedBy=multi-user.target

EOF

sudo systemctl daemon-reload

}


fct26111504(){
# Création du script de test IP
sudo touch /$HOME/$pry26111509.sh
sudo tee /$HOME/$pry26111509.sh <<EOF
#!/bin/bash
# Usage : attendre-XXX.sh <IP> <unité> [intervalle en secondes]

IP="${1:-$pry26111501}" # Adresse IP VPN du NAS à contrôler avant montage
SERVICE="${2:-$pry26111507}" # Service de montage à lancer
INTERVALLE="${3:-10}"

log() { echo "\$(date '+%F %T') : \$*"; }

while true; do
    if ping -c 1 -W 2 "\$IP" >/dev/null 2>&1; then
        if systemctl is-active --quiet "\$SERVICE"; then
            log "\$SERVICE est actif, fin du script"
            exit 0
        fi
        log "\$IP repond, demarrage de \$SERVICE"
        systemctl start "\$SERVICE" || log "echec du demarrage de \$SERVICE, nouvelle tentative"
    else
        log "\$IP ne repond pas, nouvelle tentative dans \${INTERVALLE}s"
    fi
    sleep "\$INTERVALLE"
done
EOF

sudo install -m 755 /$HOME/$pry26111509.sh /usr/local/bin/

}


fct26111505(){
# Création du service de test IP
sudo touch /etc/systemd/system/$pry26111509.service
sudo tee /etc/systemd/system/$pry26111509.service <<EOF
[Unit]
Description=Attendre la reponse du VPN puis demarrer mnt-Montage.mount
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/bin/$pry26111509.sh $pry25111501 $pry25111507 10
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now $pry26111509.service

}


fct26111506(){
# Contrôle du point de montage
sudo touch /$HOME/$pry26111508.sh
sudo tee /$HOME/$pry26111508.sh <<EOF
#!/bin/bash
UNITE="$pry26111507"
POINT="/mnt/$pry26111503"
TAG="$pry26111508"

# Test d'accès réel au partage (lecture seule, borné à 5 secondes)
if mountpoint -q "\$POINT" && timeout 5 ls -A "\$POINT" >/dev/null 2>&1; then
    exit 0
fi

logger -t "\$TAG" "\$POINT inaccessible, relance de \$UNITE"

# Démontage propre, avec démontage forcé en repli si le partage est bloqué
timeout 30 systemctl stop "\$UNITE" 2>/dev/null || umount -l "\$POINT" 2>/dev/null

if ! systemctl start "\$UNITE"; then
    logger -t "\$TAG" "échec de la relance de \$UNITE (partage probablement toujours injoignable)"
fi
EOF

sudo install -m 755 /$HOME/$pry26111508.sh /usr/local/bin/

}

fct26111507(){
# Création du service de vérification du montage
sudo touch /etc/systemd/system/$pry26111508.service
sudo tee /etc/systemd/system/$pry26111508.service <<EOF
[Unit]
Description=Verification du montage Montage

[Service]
Type=oneshot
ExecStart=/usr/local/bin/$pry26111508.sh
EOF


# Création du timer qui va avec
sudo touch /etc/systemd/system/$pry26111508.timer
sudo tee /etc/systemd/system/$pry26111508.timer <<EOF
[Unit]
Description=Verification periodique du montage Montage

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min

[Install]
WantedBy=timers.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now $pry26111508.timer
sudo systemctl restart $pry26111508.timer


}


fct001(){

fct26111501
fct26111401
fct26111502
fct26111503
fct26111504
fct26111505
fct26111506
fct26111507

unset pry26111501
unset pry26111502
unset pry26111503
unset pry26111504
unset pry26111505
unset pry26111506
unset pry26111507
unset pry26111508
unset pry26111509
}


fct997() {
    ######## Menu de Gestion des environnements ########################

    while true; do
        var25062503=$(NEWT_COLORS="$info" whiptail --menu "$var25070203 : Que souhaitez vous faire ?" --title "$ver" 25 60 15 \
            "fct001" "    Création d'un point de montage" \
            3>&1 1>&2 2>&3)

        [ $? -ne 0 ] && break

        case "$var25062503" in
            "fct001") 	fct001 ;;
            *) 		fct001 ;; # Valeur par défaut
        esac
    done

#    fct999

}


############# Fin du script ############################
#### The Ultimate Software ! ####

fct997
