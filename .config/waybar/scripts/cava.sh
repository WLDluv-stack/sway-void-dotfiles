#!/bin/bash

# Esperar hasta que PipeWire / PulseAudio responda (máximo 15 segundos)
for i in {1..30}; do
    if pactl info >/dev/null 2>&1; then
        break
    fi
    sleep 0.5
done

bar="▁▂▃▄▅▆▇█"
dict="s/;//g;"
for ((i=0; i<${#bar}; i++)); do
    dict="${dict}s/$i/${bar:$i:1}/g;"
done

# Ejecutar Cava en bucle por si el servidor de audio tarda o se reinicia
while true; do
    cava -p /home/wld/.config/cava/waybar.conf | sed -u "$dict"
    sleep 1
done
