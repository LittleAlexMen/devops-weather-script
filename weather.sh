#!/bin/bash

CITY="$1"
OUTPUT="/var/www/html/index.nginx-debian.html"

# Координаты
case "$CITY" in
    Perm|perm|Пермь)
        LAT="58.010"
        LON="56.250"
        CITY_NAME="Perm"
        ;;
    Moscow|moscow|Москва)
        LAT="55.755"
        LON="37.617"
        CITY_NAME="Moscow"
        ;;
    *)
        echo "Usage: $0 {Perm|Moscow}" >&2
        exit 1
        ;;
esac

# Запрос к Open-Meteo (текущая погода)
URL="https://api.open-meteo.com/v1/forecast?latitude=$LAT&longitude=$LON&current_weather=true&hourly=temperature_2m,relativehumidity_2m"

DATA=$(curl -s --max-time 10 "$URL")

TEMP=$(echo "$DATA" | jq -r '.current_weather.temperature')
HUMIDITY=$(echo "$DATA" | jq -r '.hourly.relativehumidity_2m[0]')

if [ "$TEMP" = "null" ] || [ -z "$TEMP" ]; then
    echo "Failed to get weather for $CITY_NAME" >&2
    exit 1
fi

DATE=$(date "+%a %b %d %I:%M:%S %p %Z %Y")

cat > "$OUTPUT" <<HTML
<!DOCTYPE html>
<html>
<head><title>Weather in $CITY_NAME</title></head>
<body>
<h1>Weather in $CITY_NAME</h1>
<p>Temperature: $TEMP °C</p>
<p>Humidity: $HUMIDITY %</p>
<p>Last update: $DATE</p>
</body>
</html>
HTML

echo "Updated $CITY_NAME: $TEMP°C, $HUMIDITY%"