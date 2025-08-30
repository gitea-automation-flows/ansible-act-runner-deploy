# act-runners: Automated Gitea Actions Runner via Ansible

This repository now provides a fully automatic Ansible playbook and role that installs dependencies, configures a service account, and deploys the `gitea/act_runner` container to run job containers via the host container engine. Podman (rootless) is preferred; Docker is used as a fallback when Podman is unavailable.

## What It Does
- Installs Podman (rootless) or Docker depending on platform.
- Creates a service account and a persistent `data` directory for runner state.
- Generates `config.yaml` on first run and registers the runner using your token.
- Deploys a systemd service that survives reboot.
- Mounts the host trust store `/etc/ssl/certs` into the container for TLS trust.
- Exposes the host container socket to the runner so it can start job containers.
- On SELinux systems, the data directory bind mount is labeled automatically (`:Z`) to allow writes from the container.
- Trust store is copied into the runner’s home under `~svc-gitea/.local/share/ca-certificates/certs` and the entire directory is mounted read-only into the container at `/etc/ssl/certs`:
  - Copies actual files (not symlinks). Sources detected per distro:
    - Debian/Ubuntu: `/etc/ssl/certs/ca-certificates.crt` → copies as `ca-certificates.crt` and `ca-bundle.crt`.
    - RHEL/Fedora: `/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem` → copies as `ca-certificates.crt` and `ca-bundle.crt`.
      Optional: `/etc/pki/ca-trust/extracted/openssl/ca-bundle.trust.crt` → copies as `ca-bundle.trust.crt`.
    - Alpine: `/etc/ssl/cert.pem` → copies as `cert.pem` and `ca-certificates.crt`.
- Set `tls_selinux_flag: ":Z"` if SELinux denies reads from the copied trust store.
  - On SELinux enforcing hosts, the role now auto-applies relabeling on the certs mount (",Z"). You can still override via `tls_selinux_flag`.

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
- Linux only: `ansible-playbook -i inventory.yml playbook/linux/site.yml -K`
- Windows only: `ansible-playbook -i inventory.yml playbook/windows/site.yml`
- Combined (auto-selects role per OS): `ansible-playbook -i inventory.yml playbook/main/site.yml -K`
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
- `act_runner_state`: `present` (default) or `absent` for uninstall.
- `act_runner_purge`: delete `data_dir` when uninstalling.
- `act_runner_pull_image`: pre-pull the runner image before use (default: true).
- `act_runner_pull_timeout`: seconds allowed for image pull (default: 1200).
- `act_runner_config_timeout`: seconds allowed for generate-config (default: 300).
- `selinux_vol_flag`: defaults to `""`. Set to `":Z"` to force SELinux relabel on data-dir bind mounts even if detection is unavailable.
- `tls_selinux_flag`: defaults to `""`. Set to `":Z"` to relabel the trust store mount when SELinux denies read access.

## Troubleshooting
- Socket errors: ensure `podman.socket` (user scope) or `docker` daemon is active.
- TLS errors: verify the host trust store and network reachability to `gitea_url`.
- Registry/Network preflight: the role checks `https://registry-1.docker.io/v2/` and engine health before generating config.
- Hanging on image pull or config generation:
  - The role pre-pulls `{{ act_runner_image }}` when `act_runner_pull_image: true` (default).
  - Adjust timeouts via `act_runner_pull_timeout` (pull) and `act_runner_config_timeout` (generate-config).
  - Prefer absolute `data_dir` paths. If using `$HOME`/`~`, the role expands to the runner’s home.
- ACL/tempfile warnings when becoming user: `ansible_remote_tmp` is set to `/tmp/.ansible/tmp`. Installing `acl` is attempted where supported but skipped on immutable distros.

### SELinux bind-mount labeling
- Automatic: On enforcing hosts the role sets the volume flag to `:Z` so the container can write to the data dir.
- Force on (example): `ansible-playbook -i inventory.yml playbook/linux/site.yml -K -e selinux_vol_flag=':Z'`
- Force off (example): `ansible-playbook -i inventory.yml playbook/linux/site.yml -K -e selinux_vol_flag=''`
- Inventory override (group_vars):
  ``
  # group_vars/runners.yml
  selinux_vol_flag: ":Z"
  ``
  Use this if facts collection is limited or SELinux detection fails but you know labeling is required.

### Windows Support (Preflight)
- Verifies `docker` is installed (`docker version`) and Docker Hub is reachable.
- Windows automation (service management) is not yet included; use Docker Desktop or NSSM per your standards. Open an issue to track a dedicated `act_runner_windows` role.

See `AGENTS.md` for contributor guidelines.
