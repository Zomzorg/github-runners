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

A merge that changes a folder publishes its image. The tag of `java` is `<runner>-jdk<JDK>-<number of the run>`, for example
`2.339.1-jdk25.0.5.1-3`. Renovate proposes the new versions of the runner and of the tools here.

Where the image is used, Renovate needs a rule to read that tag. It keeps the major version of Java:

```json5
{
  matchPackageNames: ["ghcr.io/zomzorg/github-runners/java"],
  versioning: "regex:^(?<major>\\d+)\\.(?<minor>\\d+)\\.(?<patch>\\d+)-jdk(?<compatibility>\\d+)[\\d.]*-(?<build>\\d+)$",
}
```

## Rules

- The images are public: no secret, and no private configuration.
- The workflows of this repository use GitHub's runners only. A pull request from outside must never run on a self-hosted
  runner.
