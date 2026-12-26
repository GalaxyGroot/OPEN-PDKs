# open-pdks: three open PDKs for rMagic, rSVsim and the asic-tools image: SKY130 (sky130A)
# and IHP's ihp-sg13g2 and ihp-sg13cmos5l.
#
#   docker build -t open-pdks .
#
# The files are copied from the IIC-OSIC-TOOLS image, which adapts them to open-source tools.
# To update, put the new image here (see README.md). It is about 17 GB, needed only to build.

ARG SOURCE=hpretl/iic-osic-tools@sha256:2a21dd4f866df8b10a2ec1754348306339087e0315be6b7915a699a2aa869c19

# the same files for every computer, so this part always runs on Intel/AMD
FROM --platform=linux/amd64 $SOURCE AS source
USER root
COPY collect.sh fix.sh /build/
RUN bash /build/collect.sh /foss/pdks /pdks && bash /build/fix.sh /pdks

FROM busybox:stable
COPY --from=source /pdks /pdks
COPY --chmod=755 pdk.sh /bin/pdk
LABEL org.opencontainers.image.source=https://github.com/GalaxyGroot/OPEN-PDKs
ENTRYPOINT ["/bin/pdk"]
