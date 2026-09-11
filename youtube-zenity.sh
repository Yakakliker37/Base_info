#!/bin/bash

## Les variables
: ${VAR01=zenity}
: ${url=}

############ Les variables
export selection="(◕_◕)"
export var25042301="(°_°)"
export var25070203="°(◕_◕)°"
export ver="PRY.260911"

export var24051101
var24051101=$(date +%y%m%d) # Variable date année-mois-jour

# Variables couleurs
export red="\033[31m"
export turquoise="\033[36m"
export gras="\033[1m"
export rougegras="\033[1;31m"
export reset="\033[0m"	

fct000() {
	# 1. Installation si absent
	if ! command -v yt-dlp &> /dev/null; then
		zenity --question \
			--title="$ver" \
			--text="<b>yt-dlp</b> n'est pas installé sur votre système.\n\nVoulez-vous l'installer via Snap maintenant ?" \
			--width=400

		if [ $? -eq 0 ]; then
			(
				echo "# Installation de yt-dlp via Snap..."
				pkexec snap install yt-dlp
			) | zenity --progress \
				--title="$ver" \
				--text="Installation en cours..." \
				--pulsate \
				--auto-close \
				--width=400

			if ! command -v yt-dlp &> /dev/null; then
				zenity --error \
					--title="$ver" \
					--text="L'installation a échoué. Le script va s'arrêter." \
					--width=400
				exit 1
			fi
		else
			exit 1
		fi
	fi

	# 2. Vérification et recherche de mises à jour
	(
		echo "# Verification des mises a jour de yt-dlp..."
		if snap list yt-dlp &> /dev/null; then
			# Si installé via Snap
			pkexec snap refresh yt-dlp
		else
			# Si installé en binaire manuel
			pkexec yt-dlp -U
		fi
	) | zenity --progress \
		--title="$ver" \
		--text="Recherche de mises à jour..." \
		--pulsate \
		--auto-close \
		--width=400
}


fct001(){
	url=$(zenity --entry \
		--title="$ver" \
		--text="Entrez l'URL de la playlist :" \
		--width=450)

	if [ $? -eq 0 ] && [ -n "$url" ]; then
		yt-dlp --newline \
			--progress-template "download:[%(progress._percent_str)s] %(info.title)s (%(progress._speed_str)s)" \
			-f "ba[ext=webm]/ba" -x --audio-format opus \
			--js-runtime node --remote-components ejs:github --cookies-from-browser chrome \
			"$url" | zenity --text-info \
			--title="(◕_◕) - Suivi de la playlist" \
			--width=650 \
			--height=700 \
			--auto-scroll
	fi

	fct999
}

fct002(){
	url=$(zenity --entry \
		--title="$ver" \
		--text="Entrez l'URL de la chanson :" \
		--width=450)

	if [ $? -eq 0 ] && [ -n "$url" ]; then
		yt-dlp --newline \
			--progress-template "download:[%(progress._percent_str)s] %(info.title)s (%(progress._speed_str)s)" \
			-f "ba[ext=webm]/ba" -x --audio-format opus \
			--js-runtime node --remote-components ejs:github --cookies-from-browser chrome \
			--no-playlist \
			"$url" | zenity --text-info \
			--title="(◕_◕) - Suivi du téléchargement" \
			--width=650 \
			--height=400 \
			--auto-scroll
	fi

	fct999
}

#####################################################

fct995() {
	############# Sélection de l'action à exécuter ############################

	var25062504=$(zenity --list \
		--radiolist \
		--title="$ver" \
		--text="$var25070203 : Que souhaitez-vous faire ?" \
		--column="Choix" --column="Code" --column="Action" \
		--hide-column=2 \
		TRUE "fct001" "Télécharger une playlist" \
		FALSE "fct002" "Télécharger une chanson" \
		--width=450 \
		--height=220)

	if [ $? -eq 0 ] && [ -n "$var25062504" ]; then
		$var25062504 # Lancement de la fonction choisie
	else
		fct999
	fi
}

#########################################################

############# Fin du script ############################
fct999() {
	echo -e "${turquoise}(◕_◕) : That's all folks !${reset}"
}

#### The Ultimate Software ! ####

fct000 # Vérification / Installation de yt-dlp
fct995 # Lancement du menu principal

## That's all