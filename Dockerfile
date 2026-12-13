FROM quay.io/biocontainers/stringtie@sha256:221523fd04f7ffaf76e78617cbb6069e002ee0f16b0068c3033e4bb0869014ee

LABEL org.opencontainers.image.title="mm-lr-benchmark/stringtie" \
      org.opencontainers.image.version="3.0.3-drna1" \
      org.opencontainers.image.description="StringTie 3.0.3 with the exact parameters used in the MM ONT direct-RNA benchmark" \
      mm.project="MM long-read transcript discovery benchmark" \
      mm.params="-L -G <annotation> -p <threads>"

COPY run_stringtie_drna.sh /usr/local/bin/run_stringtie_drna.sh
RUN chmod +x /usr/local/bin/run_stringtie_drna.sh
ENV MM_IMAGE_TAG="mm-lr-benchmark/stringtie:3.0.3-drna1"

LABEL org.opencontainers.image.title="stringtie" org.opencontainers.image.version="3.0.3"
ENTRYPOINT ["stringtie"]
CMD []
