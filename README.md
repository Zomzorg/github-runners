# GitHub runners

Images of self-hosted GitHub Actions runners that already hold the tools our jobs need. A job then reads them from the image
instead of downloading and writing them on the disk at each run.

Each image starts from the [official runner](https://github.com/actions/runner/pkgs/container/actions-runner), has its own
folder and is published on `ghcr.io`.

| Folder | Image | Adds |
|---|---|---|
| [`java`](java/Dockerfile) | `ghcr.io/zomzorg/github-runners/java` | Eclipse Temurin JDK 25 (amd64) |

## Java

The JDK is in the runner's tool cache, where [`actions/setup-java`](https://github.com/actions/setup-java) looks first. A
workflow changes nothing:

```yaml
- uses: actions/setup-java@v6
  with:
    distribution: temurin
    java-version: "25"
```

Another version or distribution is downloaded, as on the official image.

## Versions

A merge that changes a folder publishes its image as `1.0.<number of the run>`. Renovate proposes the new versions of the
runner and of the tools, and merges them once the tests pass. Only a new major version waits for someone to merge it.

Each image published also gets a [release](https://github.com/Zomzorg/github-runners/releases), `java-1.0.<number>`, that lists
what changed since the previous one. Where the image is used, Renovate copies it in its pull request.

## Rules

- The images are public: no secret, and no private configuration.
- The workflows of this repository use GitHub's runners only. A pull request from outside must never run on a self-hosted
  runner.
