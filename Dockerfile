FROM ubuntu:26.04
ARG ORCA_URL=https://github.com/OrcaSlicer/OrcaSlicer/releases/download/v2.5.2/OrcaSlicer_Linux_AppImage_Ubuntu2404_V2.5.2.AppImage
ARG SNAPMAKER_URL=https://github.com/Snapmaker/OrcaSlicer/releases/download/v2.4.1/Snapmaker_Orca_Linux_AppImage_Ubuntu2404_V2.4.1.AppImage
ARG ANYCUBIC_URL=https://cdn-universe-slicer.anycubic.com/prod/pool/main/a/anycubicslicernext/AnycubicSlicerNext_linux-v2.0.0.5-20260913065625.deb
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && \
    curl -fL --retry 3 "$ANYCUBIC_URL" -o /tmp/anycubic.deb && \
    echo "fe087a56014ed25cdfe4c3c293b517adaee0a9b2e1ded79f5e394b7968817c15  /tmp/anycubic.deb" | sha256sum -c - && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        /tmp/anycubic.deb openscad python3 xvfb xauth libgl1-mesa-dri libfuse2t64 && \
    rm -rf /var/lib/apt/lists/* /tmp/anycubic.deb
WORKDIR /opt/slicers
RUN set -eu; for vendor in orca snapmaker; do \
        case "$vendor" in orca) url="$ORCA_URL";; snapmaker) url="$SNAPMAKER_URL";; esac; \
        curl -fL --retry 3 "$url" -o slicer.AppImage; chmod +x slicer.AppImage; \
        ./slicer.AppImage --appimage-extract >/dev/null; mv squashfs-root "$vendor"; \
        profiles=$(find "$vendor" -type d -path '*/resources/profiles' -print -quit); \
        test -n "$profiles"; ln -s "/opt/slicers/$profiles" "$vendor-profiles"; \
    done; rm slicer.AppImage
# Orca packages its stock JSON as OPC archives. The exporter reads the
# matching release's editable JSON to resolve profile inheritance.
RUN set -eu; apt-get update; apt-get install -y --no-install-recommends libtiff6 git; \
    rm -rf /var/lib/apt/lists/*; chmod -R a+rX orca snapmaker; \
    git clone --quiet --filter=blob:none --no-checkout --depth 1 --branch v2.5.2 \
        https://github.com/OrcaSlicer/OrcaSlicer.git /tmp/orca-source; \
    cd /tmp/orca-source; git sparse-checkout set --no-cone \
        '/resources/profiles/Custom/**/*.json' '/resources/profiles/Anycubic/**/*.json' \
        '/resources/profiles/Snapmaker/**/*.json' '/resources/profiles/OrcaFilamentLibrary/**/*.json'; \
    git checkout --quiet; mv resources/profiles /opt/slicers/orca-json; \
    cd /; rm -rf /tmp/orca-source
ENV HOME=/home/ubuntu PYTHONDONTWRITEBYTECODE=1 MVAVE_CASHDESK_CONFIG=/app/slicers.json
WORKDIR /app
COPY container/slicers.json .
COPY LICENSE .
COPY src/ src/
COPY designs/ designs/
COPY index.html ./
COPY assets/assembly.png assets/assembly-mixer.png assets/
RUN chown ubuntu:ubuntu /app
USER ubuntu
EXPOSE 8765
CMD ["xvfb-run", "-a", "python3", "-u", "src/generator.py", "--host", "0.0.0.0"]
