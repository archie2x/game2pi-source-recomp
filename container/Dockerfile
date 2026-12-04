# Native Linux arm64 build environment for source-recomp: the pinned Raspberry Pi
# OS build box the cross sysroot comes from (toolchain/sysroot-image.json), plus clang.
FROM ghcr.io/archie2x/raspios-build-box@sha256:a050a823707e7378272155a06cbec08c523c79176cbb07f9c4c396a37a4d3a5e
RUN apt-get update && apt-get install -y --no-install-recommends \
      clang-19 llvm-19 libfontconfig-dev libopenal-dev libsdl2-dev libfreetype-dev libgl-dev fonts-dejavu-core fonts-liberation \
 && rm -rf /var/lib/apt/lists/* \
 && ln -sf /usr/bin/clang-19 /usr/local/bin/clang \
 && mkdir -p /opt/llvm-shim && ln -s /usr/lib/llvm-19/bin/llvm-objdump /opt/llvm-shim/objdump
ENV PATH=/opt/llvm-shim:$PATH
WORKDIR /work
