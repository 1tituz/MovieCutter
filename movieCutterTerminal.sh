#!/bin/bash

clear
FIND () {
    echo -e "	Video Cutter"
    echo -e "	°°°°°°°°°°°°"
    echo
    echo
    read -p "	Videoname: " name
    mapfile -t filme < <(find . -type f -iname "*$name*")
    echo;echo;
    x=0
    for mov in "${filme[@]}"; do
        mov=$(basename "$mov")
        echo "	$x - "$mov""
        ((x++))
    done
    echo;echo;
    read -p "	Select: " slct
    slctMOV=$(echo "${filme[$slct]}")
    mpv "$slctMOV"
    echo;echo;
CUT
}

CUT () {

    read -p "	 Vorne x Sekunden löschen: " vorn
    read -p "	Hinten x Sekunden löschen: " hinten
    echo;echo;
    if [[ -n $vorn && -z $hinten ]]; then

	echo "if 1"
	
	ffmpeg -i "$slctMOV" -ss "$vorn" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	
	
	elif [[ -n $hinten && -z $vorn ]]; then
	
	echo "if 2"
	
	# neue videolänge ermitteln und die länge des films minus der cut dauer hinten abspeichern.
	DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$slctMOV")
	NEW_DURATION=$(echo "$DURATION" | cut -d'.' -f1)
	NEW_DURATION=$(($NEW_DURATION-$hinten))
	ffmpeg -i "$slctMOV" -t "$NEW_DURATION" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	
	
	else
	
	
	ffmpeg -i "$slctMOV" -ss "$vorn" -c copy cutOUTPUTfile2.mp4
	
	# neue videolänge ermitteln und die länge des films minus der cut dauer hinten abspeichern.
	DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 cutOUTPUTfile2.mp4)
	NEW_DURATION=$(echo "$DURATION" | cut -d'.' -f1)
	NEW_DURATION=$(($NEW_DURATION-$hinten))
	
	echo;echo;

	ffmpeg -i cutOUTPUTfile2.mp4 -t "$NEW_DURATION" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	
	
	
fi



if [[ -f cutOUTPUTfile.mp4 ]]; then
	rm cutOUTPUTfile.mp4
fi
if [[ -f cutOUTPUTfile2.mp4 ]]; then
	rm cutOUTPUTfile2.mp4
fi

}

FIND