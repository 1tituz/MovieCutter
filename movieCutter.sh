#!/bin/bash

FIND2 () {
slctMOV=$(yad --file --title="Choose a video" --width=1200 --height=600)
[ -z "$slctMOV" ] && exit 0

WERTE
}


WERTE () {
mpv "$slctMOV"
result=$(yad --form --title="Enter Values" --width=300\
		--text="The values have to be seconds:" \
		--field="From the Front"  \
		--field="From the Back"  \
		--button="CUT:0" --button="Abort:1")

		if [ $? -eq 0 ] && [ -n "$result" ]; then
    	IFS='|' read -r vorn hinten <<< "$result"
    	else
    	exit
		fi
ZUSCHNEIDEN	
}

ZUSCHNEIDEN () {
if [[ -n $vorn && -z $hinten ]]; then
	# VORNE ABSCHNEIDEN
	ffmpeg -i "$slctMOV" -ss "$vorn" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	
	# Film starten
	mpv "$slctMOV"
	
	elif [[ -n $hinten && -z $vorn ]]; then
	# HINTEN ABSCHNEIDEN
	# neue videolänge ermitteln und die länge des films minus der cut dauer hinten abspeichern.
	DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$slctMOV")
	NEW_DURATION=$(echo "$DURATION" | cut -d'.' -f1)
	NEW_DURATION=$(($NEW_DURATION-$hinten))
	ffmpeg -i "$slctMOV" -t "$NEW_DURATION" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	
	# Film starten
	mpv "$slctMOV"
	
	else
	# VORNE UND HINTEN CUTTEN
	ffmpeg -i "$slctMOV" -ss "$vorn" -c copy cutOUTPUTfile2.mp4
	# neue videolänge ermitteln und die länge des films minus der cut dauer hinten abspeichern.
	DURATION=$(ffprobe -v error -show_entries format=duration -of csv=p=0 cutOUTPUTfile2.mp4)
	NEW_DURATION=$(echo "$DURATION" | cut -d'.' -f1)
	NEW_DURATION=$(($NEW_DURATION-$hinten))
	
	ffmpeg -i cutOUTPUTfile2.mp4 -t "$NEW_DURATION" -c copy cutOUTPUTfile.mp4
	mv cutOUTPUTfile.mp4 "$slctMOV"
	sleep 1s
	
	# Film starten
	mpv "$slctMOV"
	
fi


if [[ -f cutOUTPUTfile.mp4 ]]; then
	rm cutOUTPUTfile.mp4
fi
if [[ -f cutOUTPUTfile2.mp4 ]]; then
	rm cutOUTPUTfile2.mp4
fi

}


FIND2

