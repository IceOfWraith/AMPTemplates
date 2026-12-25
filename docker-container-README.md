# Docker Container template

Runs one container image from an AMP instance, using the host's Podman or Docker. Experimental, and meant for trusted administrators: anyone who can change the image runs code of their choice on your host's network.

The instance itself must not run in a container. If ADS creates instances in containers by default, turn that off for this instance in its settings in ADS before running Update.

## How it stays contained

Each start checks every setting, recreates the container with fixed security options, and then runs `start -a <name>`. No setting reaches a command line that AMP runs directly. The container never gets extra privileges, the engine's socket or free-form engine arguments.

Limit who can change the settings with AMP's role permissions, especially **Container Image**, **Container User** and **Host Mounts**.

## Host policy

Some options need the host's administrator. Create `/etc/amp-docker-container.conf`, owned by root and not writable by anyone else:

```
# Only allow images from these registries. Any registry is allowed if none is listed
registry=docker.io
registry=ghcr.io

# Host paths that Host Mounts may use. Must match exactly; add :ro to forbid writing
mount=/srv/media:ro

# Allow "Image default" as Container User when the engine runs as root. Files the
# container writes may then belong to root. Not needed with rootless Podman
allow_image_user=yes

# Show the application's data in File Manager. An untrusted image could use links in
# that folder to expose AMP's other files to anyone with File Manager access
browsable_data=yes
```

Changing `browsable_data` switches to a different folder. Move existing data between `docker-container/data` and `docker-container/volumes/<path>` yourself.

## Known limits

- AMP's own CPU and memory graphs show the Podman or Docker client. Use **Container CPU Percent** (share of the whole host) and **Container RAM MB** instead. They cover every process in the container, update about every 10 seconds, and keep their last value after a stop.
- Memory and CPU limits are ignored by rootless Podman on hosts that still use cgroups v1.
- The instance shows as ready as soon as the container starts.
- The console is read-only.
- If a container ignores Stop, use Kill. The container is then stopped within about 15 seconds.
- Deleting the instance leaves its stopped container behind. Remove it with `podman rm` or `docker rm`; it is named `amp-ct-<application port>`.
