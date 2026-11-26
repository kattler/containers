FROM public.ecr.aws/amazonlinux/amazonlinux:2023.12.20261120.0-minimal

ARG TARGETARCH
ARG VERSION=1.0.620
ARG BASE_URL=https://downloads.aws.com/aws-emulator/packages/aws-emulator/LTS
ARG KEY_URL=https://downloads.aws.com/keys/gpg/current.asc
ARG PUBLISHER_FINGERPRINT=98BCF336A3BE53B734E967C52E5BF49BD940F624

LABEL org.opencontainers.image.title="aws-emulator" \
      org.opencontainers.image.description="AWS Emulator, a local emulator of the AWS APIs" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="CC0-1.0 AND Apache-2.0" \
      org.opencontainers.image.base.name="public.ecr.aws/amazonlinux/amazonlinux:2023.12.20261120.0-minimal" \
      org.opencontainers.image.deprecated="false"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

WORKDIR /tmp/aws-emulator
RUN case "${TARGETARCH}" in \
      amd64) arch=x86_64 ;; \
      arm64) arch=aarch64 ;; \
      *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && rpm="aws-emulator-${VERSION}-1-${arch}.rpm" \
    && curl -fsSL -o aws-emulator.rpm "${BASE_URL}/${rpm}" \
    && curl -fsSL -o aws-emulator.rpm.sig "${BASE_URL}/${rpm}.sig" \
    && curl -fsSL -o aws-publishing.asc "${KEY_URL}" \
    && gpg --batch --with-colons --show-keys aws-publishing.asc | grep -q "^fpr:::::::::${PUBLISHER_FINGERPRINT}:" \
    && gpg --batch --dearmor -o aws-publishing.gpg aws-publishing.asc \
    && gpg --batch --no-default-keyring --keyring ./aws-publishing.gpg --verify aws-emulator.rpm.sig aws-emulator.rpm \
    && rpm -i aws-emulator.rpm \
    && rm -rf /tmp/aws-emulator /root/.gnupg \
    && mkdir -p /home/emulator \
    && chown 65532:65532 /home/emulator

WORKDIR /home/emulator
USER 65532:65532
ENV HOME=/home/emulator \
    EMULATOR_BIND_ADDRESS=0.0.0.0 \
    EMULATOR_TELEMETRY=off
EXPOSE 9297
ENTRYPOINT ["aws-emulator"]
