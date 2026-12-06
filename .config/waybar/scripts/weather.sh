#!/bin/sh
CACHE="$HOME/.cache/waybar_weather.json"
# El caché no se guarda si ~/.cache no existe (equipo recién instalado).
mkdir -p "$(dirname "$CACHE")"

for i in $(seq 1 6); do
    TEMP=$(curl -sf --max-time 5 'https://wttr.in/?format=%t' | tr -d '+')
    COND=$(curl -sf --max-time 5 'https://wttr.in/?format=%C&lang=es')
    if [ -n "$TEMP" ]; then
        OUT="{\"text\": \"󰖕 $TEMP\", \"tooltip\": \"$COND\"}"
        echo "$OUT" > "$CACHE"
        echo "$OUT"
        exit 0
    fi
    sleep 5
done

if [ -f "$CACHE" ]; then
    cat "$CACHE"
else
    echo '{"text": "󰖕 --°C", "tooltip": "Sin conexión"}'
fi
