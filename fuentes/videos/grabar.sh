#!/bin/zsh
# Graba los vídeos de la pantalla de minijuegos y los deja en assets/videos. Hacen falta Godot y ffmpeg.
#
#   fuentes/videos/grabar.sh          los cuatro a la vez
#   fuentes/videos/grabar.sh hielo    solo ese
#
# De cada partida se queda con un trozo: desde qué segundo y cuánto dura. Si cambia el juego, cambia la partida, y hay que volver a elegirlo.
set -eu
cd "$(git rev-parse --show-toplevel)"
godot=~/Applications/Godot.app/Contents/MacOS/Godot
aqui=$PWD/fuentes/videos
temporal=$(mktemp -d)
trap 'rm -rf "$temporal"' EXIT

grabar() { # nombre, juego (Partida.Cual), npc, semilla, desde, cuánto
	local t=$temporal/$1
	mkdir -p $t/fotos $t/proyecto
	$godot --path . --resolution 1280x720 --always-on-top --disable-vsync --write-movie $t/partida.avi --fixed-fps 30 --quit-after 1100 \
		--script $aqui/partida.gd -- juego=$2 npc=$3 semilla=$4 segundos=$(($5 + $6 + 0.5)) > $t/dice.txt 2>&1
	if grep -q "SCRIPT ERROR" $t/dice.txt; then
		echo "$1: la partida ha dado error, y se queda el vídeo que había." >&2
		grep -m 3 "SCRIPT ERROR" $t/dice.txt >&2
		return 1
	fi
	local inicio=$(sed -n 's/^INI //p' $t/dice.txt)
	local acaba=$(($6 - 0.3))
	ffmpeg -v error -ss $((inicio / 30.0 + $5)) -t $6 -i $t/partida.avi \
		-vf "scale=640:360:flags=lanczos,fade=in:st=0:d=0.3,fade=out:st=$acaba:d=0.3" $t/fotos/%04d.png
	printf 'config_version=5\n[display]\nwindow/size/viewport_width=640\nwindow/size/viewport_height=360\n[editor]\nmovie_writer/video_quality=0.7\nmovie_writer/ogv/encoding_speed=0\n' > $t/proyecto/project.godot
	$godot --path $t/proyecto --always-on-top --disable-vsync --rendering-method gl_compatibility --write-movie $PWD/assets/videos/$1.ogv --fixed-fps 30 --quit-after 600 \
		--script $aqui/a_ogv.gd -- $t/fotos >> $t/dice.txt 2>&1
}

typeset -A cuales
cuales=(
	futbol "0 4 3 4.0 7.8"
	bombas "1 4 5 2.0 8.0"
	lluvia "2 4 7 15.0 8.0"
	hielo  "3 4 2 0.9 6.6"
)
for cual in ${@:-${(k)cuales}}; do
	grabar $cual ${=cuales[$cual]} &
done
wait
ls -l assets/videos
