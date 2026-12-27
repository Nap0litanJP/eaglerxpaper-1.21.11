#!/bin/sh
set -eu

if [ "${EULA:-FALSE}" != "TRUE" ]; then
    echo "EULA=TRUE is required."
    exit 1
fi

mkdir -p /data/plugins
cd /data

download_plugin() {
    name="$1"
    url="$2"
    file="/data/plugins/${name}.jar"

    if [ ! -f "$file" ]; then
        echo "Downloading ${name}..."
        curl -fL --retry 3 "$url" -o "$file"
    fi
}

# EaglerXPaper latest stable release
if [ ! -f /data/plugins/EaglerXPaper.jar ]; then
    URL=$(curl -fsSL \
      https://api.github.com/repos/PlanetDogeCodes/EaglerXPaper/releases/latest \
      | jq -r '.assets[] | select(.name | test("EaglerXPaper.*\\.jar$")) | .browser_download_url' \
      | head -n 1)

    if [ -z "$URL" ]; then
        echo "EaglerXPaper release JAR not found."
        exit 1
    fi

    curl -fL --retry 3 "$URL" \
      -o /data/plugins/EaglerXPaper.jar
fi

# ViaVersion family from Hangar
download_hangar() {
    project="$1"

    VERSION=$(curl -fsSL \
      "https://hangar.papermc.io/api/v1/projects/${project}/versions?limit=1&channel=Release&platform=PAPER" \
      | jq -r '.result[0].name')

    if [ -z "$VERSION" ] || [ "$VERSION" = "null" ]; then
        echo "Could not find release: $project"
        exit 1
    fi

    URL="https://hangar.papermc.io/api/v1/projects/${project}/versions/${VERSION}/PAPER/download"

    download_plugin "$project" "$URL"
}

download_hangar ViaVersion
download_hangar ViaBackwards
download_hangar ViaRewind

# Copy additional manually supplied plugins
for file in /plugins/*.jar; do
    [ -f "$file" ] || continue
    name=$(basename "$file")
    if [ ! -f "/data/plugins/$name" ]; then
        cp "$file" "/data/plugins/$name"
    fi
done

if [ ! -f /data/eula.txt ]; then
    echo "eula=true" > /data/eula.txt
fi

if [ ! -f /data/server.properties ]; then
    cp /server/server.properties /data/server.properties
fi

exec java \
    -Xms512M \
    -Xmx2G \
    -jar /server/paper.jar \
    --nogui
