FROM archlinux:latest

RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm \
        base-devel \
        git \
        wget \
        clang \
        crystal \
        shards \
        lld \
        ruby \
        tcc \
        zig \
        vim less mc \
    && pacman -Scc --noconfirm

ENV CC=clang
WORKDIR /opt

RUN git clone https://github.com/kostya/qbe.git && \
    make -C qbe

ENV PATH="/opt/qbe:${PATH}"

RUN git clone https://github.com/michaelforney/cproc.git && \
    make -C cproc

ENV PATH="/opt/cproc:${PATH}"

RUN git clone https://github.com/kostya/myc.git

ENV PATH="/opt/myc:${PATH}"

ARG gm_version="0.13.1"
RUN mkdir -p /opt/myc/plugins/cppgm && \
    wget -qO- https://github.com/vishvananda/cppgm/releases/download/v${gm_version}/cppgm-v${gm_version}-linux-x86_64.tar.gz | \
    tar -xz -C /opt/myc/plugins/cppgm --strip-components=1

ENV PATH="/opt/myc/plugins/cppgm/bin:${PATH}"

ARG myc_version="v0.13.0"
RUN cd /opt/myc && \
    git fetch && \
    git checkout ${myc_version} && \
    shards && \
    crystal build src/cli/mycc.cr --release -o ./mycc

RUN git clone https://codeberg.org/lsof/antcc && \
    cd antcc && \
    ./configure && \
    make CFLAGS="-Wall -std=c11 -pedantic -O2 -DNDEBUG" && \
    make install

ARG madc_version=0.106.1
RUN mkdir -p /opt/madc && \
    wget -qO- https://github.com/derekbsnider/madc/releases/download/v$madc_version/madc-$madc_version-linux-x86_64.tar.gz | \
    tar -xz -C /opt/madc --strip-components=1
ENV PATH="/opt/madc/bin:$PATH"

RUN curl -Lo mucc https://github.com/Dom-Yan/Mucc/releases/latest/download/mucc-$(uname -m)-linux \
    && chmod +x mucc

ENV PATH="/opt:$PATH"

RUN git clone https://github.com/programs2004/fastcc.git /opt/fastcc
RUN pacman -S --noconfirm \
        cmake \
        ninja \
        just \
        rust
RUN cd /opt/fastcc \
    && just build release
ENV PATH="/opt/fastcc/build/x86_64-pc-linux-gnu/stage1/bin:$PATH"
RUN mkdir -p /usr/lib/x86_64-linux-gnu && \
    ln -sf /usr/lib/crt1.o /usr/lib/x86_64-linux-gnu/crt1.o && \
    ln -sf /usr/lib/crti.o /usr/lib/x86_64-linux-gnu/crti.o && \
    ln -sf /usr/lib/crtn.o /usr/lib/x86_64-linux-gnu/crtn.o && \
    ln -sf /usr/lib/gcc/x86_64-pc-linux-gnu/16/libgcc_s.so /usr/lib/x86_64-linux-gnu/libgcc_s.so && \
    ln -sf /usr/lib/gcc/x86_64-pc-linux-gnu/16/libgcc.a /usr/lib/x86_64-linux-gnu/libgcc.a
