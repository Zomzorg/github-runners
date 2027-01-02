FROM eclipse-temurin:25.0.5.1_2-jdk AS jdk
# setup-java only finds a folder named with three numbers, and a patch release of the JDK has four.
RUN . /opt/java/openjdk/release \
    && version="$(echo "$JAVA_VERSION.0.0" | cut -d. -f1-3)" \
    && home="/tools/Java_Temurin-Hotspot_jdk/$version/x64" \
    && mkdir -p "$(dirname "$home")" \
    && cp -a /opt/java/openjdk "$home" \
    && touch "$home.complete"

FROM ghcr.io/actions/actions-runner:2.339.1
LABEL org.opencontainers.image.source=https://github.com/Zomzorg/github-runners
ENV RUNNER_TOOL_CACHE=/opt/hostedtoolcache
COPY --from=jdk --chown=runner:runner /tools /opt/hostedtoolcache
