#!/bin/bash
# rsync -av -e "ssh -i $HOME/.ssh/id_rsync_vlin090prd -o IdentitiesOnly=yes" deployuser@vlin090prd:Scripts/ "$HOME/"

############ Actions préalables
fct999() {
    [ -f "$var25052101" ] && rm -f "$var25052101"
# Information de fin d'exécution du script	
	clear
}

cd ~ || exit 1
export var25052101
var25052101=$(mktemp /tmp/script.XXXXXX)

# Environnements  à exclure
export rem001=imdeo
export rem002=montages
export rem003=prtg

# Création de la liste des environnements
cd /home || exit
for env00 in *; do
	echo "$env00" >> "$var25052101"
done

# Suppression des environnements exclus
sed -i "/$rem001/d" "$var25052101"
sed -i "/$rem002/d" "$var25052101"
sed -i "/$rem003/d" "$var25052101"


# Les variables
export selection="(◕_◕)"
export var25042301="(°_°)"
export var25070203="°(◕_◕)°"
export ver="PRY.261203"
export var24051101=$(date +%y%m%d)
export var26102101=$(date +%d/%m/%Y)
export var26062501=""
export var26011203="/etc/haproxy/haproxy.cfg"
export var26011204="$var26011203.$var24051101"
export var26080701="franck.parisy.ext@imdeo.com"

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





##########################################################
###########################################################################
## Les Interfaces graphiques


fct997() {
    ######## Menu de Gestion des environnements ########################

	var26042002=$var25052104

pry26081404=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Nom de serveur" --title "$ver" 10 60 3>&1 1>&2 2>&3)
var26051903=$(NEWT_COLORS="$info" whiptail --inputbox "$var25070203 : Utilisateur" --title "$ver" 10 60 3>&1 1>&2 2>&3)

ssh-copy-id $var26051903@$pry26081404

    exit 1
}




############# Fin du script ############################
#### The Ultimate Software ! ####

fct997

## That's all