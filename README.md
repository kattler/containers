<p align="center"><a href="https://github.com/kattler"><img src="https://raw.githubusercontent.com/kattler/assets/main/logos/cow/cow-head-green.svg" width="96" alt="kattler"></a></p>

# kattler containers

[![Container](https://img.shields.io/badge/ghcr.io-aws--emulator-black?style=flat-square&logo=docker&logoColor=white)](https://github.com/kattler/containers/pkgs/container/aws-emulator)
[![Platforms](https://img.shields.io/badge/platforms-linux%2Famd64%20%2B%20linux%2Farm64-black?style=flat-square&logo=linux&logoColor=white)](#containers)
[![License](https://img.shields.io/github/license/kattler/containers?style=flat-square&color=black)](https://github.com/kattler/containers/blob/main/LICENSE)

Container images maintained by kattler, published to `ghcr.io/kattler` for `linux/amd64` and `linux/arm64`.

## Containers

| Container | Description |
| --- | --- |
| [aws-emulator](containers/aws-emulator) | [AWS Emulator](https://github.com/aws/aws-emulator), a local emulator of the AWS APIs. AWS publishes no prebuilt image |

## Usage

```console
crane ls ghcr.io/kattler/aws-emulator
docker pull ghcr.io/kattler/aws-emulator:1.0.620
```

### aws-emulator

The image tag is the upstream AWS Emulator version. The build installs the upstream RPM after verifying its signature against the AWS publishing key.

```console
docker run --rm --memory=2g --memory-swap=2g -p 127.0.0.1:9297:9297 \
  -v "$HOME/.aws/emulator:/home/emulator/.aws/emulator" \
  ghcr.io/kattler/aws-emulator:1.0.620
```

On Linux, add `--user "$(id -u):$(id -g)"` so the mounted files belong to you.

The emulator serves HTTPS on port 9297 and writes `ca.pem`, `config` and `emulator_credentials` to `/home/emulator/.aws/emulator/<port>/`. Point the AWS CLI or an SDK at it with those files:

```console
export AWS_ENDPOINT_URL=https://127.0.0.1:9297
export AWS_CA_BUNDLE=$HOME/.aws/emulator/9297/ca.pem
export AWS_SHARED_CREDENTIALS_FILE=$HOME/.aws/emulator/9297/emulator_credentials
curl --cacert "$AWS_CA_BUNDLE" "$AWS_ENDPOINT_URL/__admin/health"
```

| Setting | Image default | Upstream default |
| --- | --- | --- |
| User | `65532:65532` | `1000` in the upstream Dockerfile |
| `EMULATOR_BIND_ADDRESS` | `0.0.0.0` | `127.0.0.1` |
| `EMULATOR_TELEMETRY` | `off` | `on` |

Arguments after the image name go to `aws-emulator`, such as `-p <port>` or `--telemetry on`. See the [CLI reference](https://docs.aws.amazon.com/emulator/latest/userguide/cli-reference.html).

AWS Emulator is for building and testing, not for production workloads.

## Releases

A push to `main` that changes a `containers/*/Dockerfile` builds every container whose `ARG VERSION` is not yet a tag on GHCR. Each platform builds on its native runner and the two digests are merged into one multi-arch tag. A version that is already published is skipped. To re-publish the same version, run the Release Containers workflow manually with `force` enabled.

## Development

```console
docker build -t aws-emulator:local containers/aws-emulator
docker run --rm -i ghcr.io/hadolint/hadolint:v2.15.1 < containers/aws-emulator/Dockerfile
```

## License

[Apache License 2.0](LICENSE) for the files in this repository. Each image carries the license of the software it packages. AWS Emulator is CC0-1.0, with Apache-2.0 vendored code.
