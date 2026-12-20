FROM alpine:3.25
ARG TARGETPLATFORM
WORKDIR /app
COPY artifacts/$TARGETPLATFORM/tress /usr/local/bin/tress
RUN chmod +x /usr/local/bin/tress
# COPY artifacts/tress-ui /app/ui/dist
CMD ["/usr/local/bin/tress"]
