# act-runners: Automated Gitea Actions Runner via Ansible

This repository now provides a fully automatic Ansible playbook and role that installs dependencies, configures a service account, and deploys the `gitea/act_runner` container to run job containers via the host container engine. Podman (rootless) is preferred; Docker is used as a fallback when Podman is unavailable.

## What It Does
- Installs Podman (rootless) or Docker depending on platform.
- Creates a service account and a persistent `data` directory for runner state.
- Generates `config.yaml` on first run and registers the runner using your token.
- Deploys a systemd service that survives reboot.
- Mounts the host trust store `/etc/ssl/certs` into the container for TLS trust.
- Exposes the host container socket to the runner so it can start job containers.

## Prerequisites
- Control machine: Ansible 2.12+.
- Targets: Linux hosts reachable via SSH with `become` privileges.
- Values: Gitea URL and a runner registration token.

## Inventory
Copy and edit `inventory.example.yml`:
```
all:
  children:
    runners:
      hosts:
        my-runner:
          ansible_host: 192.0.2.10
          runner_user: gitea
          data_dir: /srv/gitea-act-runner
          gitea_url: https://gitea.example.com
          runner_token: "REPLACE_WITH_TOKEN"
          runner_name: my-runner
          runner_labels: linux,podman
```

Group-wide defaults live in `playbook/group_vars/runners.yml` (image, engine preference, TLS path, labels, extra env/volumes/args). Override per-host in the inventory as needed.

## Run
- Dry run: `ansible-playbook -i inventory.yml playbook/main/site.yml --check`
- Apply (sudo on targets): `ansible-playbook -i inventory.yml playbook/main/site.yml -K`
  - `-K` / `--ask-become-pass` prompts for the remote sudo password when privilege escalation is required.
  - If your SSH user differs, add `-u <remote_user>` or set `ansible_user` per host in the inventory.
  - To uninstall/clean: `ansible-playbook -i inventory.yml playbook/main/site.yml -K -e act_runner_state=absent -e act_runner_purge=true`

## Verify
- Service: `systemctl status gitea-act-runner`
- Logs: `journalctl -u gitea-act-runner -f`
- Gitea UI: Runner should appear online with configured name/labels.

## Notes
- Podman rootless: the role enables user lingering and starts `podman.socket` for the service account; the runner connects via `DOCKER_HOST` to that socket.
- Docker fallback: the role installs and starts Docker and mounts `/var/run/docker.sock` read‑only into the runner.

### Optional Tunables
- `runner_labels`: comma-separated labels visible in Gitea.
- `service_restart_sec`: systemd restart backoff seconds.
- `act_runner_env`: map of extra environment variables to pass to the container.
- `container_additional_volumes`: list of `-v` mounts (e.g., `/cache:/cache:rw`).
- `container_additional_args`: list of extra engine args (e.g., `--network host`).

## Troubleshooting
- Socket errors: ensure `podman.socket` (user scope) or `docker` daemon is active.
- TLS errors: verify the host trust store and network reachability to `gitea_url`.
- Hanging on image pull or config generation:
  - The role pre-pulls `{{ act_runner_image }}` when `act_runner_pull_image: true` (default). Adjust timeouts via `act_runner_pull_timeout` and `act_runner_config_timeout` in group_vars.
  - If your inventory uses `data_dir: $HOME/...` or `~...`, the role expands it to the runner’s real home. Prefer absolute paths to avoid surprises.

See `AGENTS.md` for contributor guidelines.
