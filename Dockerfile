FROM eclipse-temurin:25-jre

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl jq \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /server

ARG MC_VERSION=1.21.11

RUN BUILD=$(curl -fsSL \
    "https://api.papermc.io/v2/projects/paper/versions/${MC_VERSION}" \
    | jq -r '.builds[-1]') \
    && curl -fL \
    "https://api.papermc.io/v2/projects/paper/versions/${MC_VERSION}/builds/${BUILD}/downloads/paper-${MC_VERSION}-${BUILD}.jar" \
    -o /server/paper.jar

COPY start.sh /start.sh
COPY server.properties /server/server.properties

RUN chmod +x /start.sh

EXPOSE 25565

ENTRYPOINT ["/start.sh"]
