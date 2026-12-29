FROM debian:bookworm

ARG xh_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG XH_RELEASE
ARG XH_DEPENDS

RUN mkdir -p /output/DEBIAN /output/usr/bin /output/usr/share/doc/xh

# Same layout as Debian's own xh (source rust-xh): /usr/bin/xh plus the xhs
# symlink (xh defaults to https when called as xhs), the man page with an
# xhs.1.gz symlink, and bash, zsh and fish completions.
COPY ${XH_RELEASE}/xh /output/usr/bin/xh
RUN ln -s xh /output/usr/bin/xhs

COPY ${XH_RELEASE}/doc/xh.1 /output/usr/share/man/man1/xh.1
RUN gzip -9n /output/usr/share/man/man1/xh.1 && ln -s xh.1.gz /output/usr/share/man/man1/xhs.1.gz

COPY ${XH_RELEASE}/completions/xh.bash /output/usr/share/bash-completion/completions/xh
COPY ${XH_RELEASE}/completions/_xh /output/usr/share/zsh/vendor-completions/_xh
COPY ${XH_RELEASE}/completions/xh.fish /output/usr/share/fish/vendor_completions.d/xh.fish

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/xh/
COPY output/changelog.Debian /output/usr/share/doc/xh/
COPY ${XH_RELEASE}/doc/CHANGELOG.md /output/usr/share/doc/xh/changelog

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/xh/changelog.Debian
RUN gzip -9n /output/usr/share/doc/xh/changelog.Debian /output/usr/share/doc/xh/changelog
RUN sed -i "s/xh_VERSION/$xh_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control
RUN sed -i "s/XH_DEPENDS/$XH_DEPENDS/" /output/DEBIAN/control
# amd64 and arm64 are static: never ship an empty Depends field
RUN sed -i '/^Depends:[[:space:]]*$/d' /output/DEBIAN/control

# Normalise modes: COPY keeps the build host's (a 002 umask makes files group-writable)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/xh /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /xh_${FULL_VERSION}.deb
