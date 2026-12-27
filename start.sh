
#!/bin/sh
set -eu

cd /server

if [ "${EULA:-FALSE}" != "TRUE" ]; then
    echo "EULA=TRUE is required."
    exit 1
fi

mkdir -p /data/plugins

if [ ! -f /data/eula.txt ]; then
    echo "eula=true" > /data/eula.txt
fi

if [ ! -f /data/server.properties ]; then
    cp /server/server.properties /data/server.properties
fi

# Copy plugin JARs if they are not already installed.
for file in /plugins/*.jar; do
    [ -f "$file" ] || continue
    name=$(basename "$file")
    if [ ! -f "/data/plugins/$name" ]; then
        cp "$file" "/data/plugins/$name"
    fi
done

exec java \
    -Xms1G \
    -Xmx3G \
    -jar /server/paper.jar \
    --nogui \
    --plugins /data/plugins
