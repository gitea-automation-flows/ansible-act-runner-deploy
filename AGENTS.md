# Repository Guidelines

## Project Structure & Module Organization
- `docker-compose.yml`: Runs a self‑hosted Gitea Actions runner container.
- `setup.sh`: Helper notes/env exports for local runner setup.
- `actionsdemo.yaml`: Example Gitea Actions workflow.
- `.gitea/workflows/`: Example GitHub Actions workflow.
- `playbook/main/site.yml`: Ansible playbook to install/run the runner (Linux via Podman, Windows via NSSM).
- `playbook/templates/`: Jinja2 templates (e.g., systemd service).
- `ca-certificates.crt`, `homenetwork.pem`: TLS assets (use placeholders; avoid real secrets).

## Build, Test, and Development Commands
- Compose up: `docker compose up -d`
  - Starts the `gitea/act_runner` container defined in `docker-compose.yml`.
- Logs: `docker compose logs runner --tail 100`
  - Shows recent runner logs for troubleshooting.
- Stop/remove: `docker compose down`
- Generate config: `docker run --entrypoint="" --rm -it gitea/act_runner:latest act_runner generate-config > config.yaml`
- Validate Compose: `docker compose config`
- Ansible dry run: `ansible-playbook -i <inventory> playbook/main/site.yml --check`
- Apply Ansible: `ansible-playbook -i <inventory> playbook/main/site.yml`

## Coding Style & Naming Conventions
- YAML: 2‑space indent, lowercase booleans, snake_case vars.
- Ansible: imperative task names (e.g., “Ensure package installed”), templates in `playbook/templates/*.j2`.
- Env vars: UPPER_SNAKE_CASE (e.g., `INSTANCE_URL`, `RUNNER_NAME`).
- Keep repo‑specific paths stable; prefer adding roles/files under `playbook/` over ad‑hoc scripts.

## Testing Guidelines
- Lint YAML/Ansible (if installed): `yamllint .` and `ansible-lint playbook/main/site.yml`.
- Validate changes with `--check` first; then run once without `--check`.
- For Compose edits, run `docker compose config` and a short `up` to verify logs are healthy.

## Commit & Pull Request Guidelines
- Use Conventional Commits (emojis optional):
  - Example: `feat(playbook): add windows NSSM install step` or `🚑 fix(compose): mount CA bundle`
- PRs should include:
  - Purpose, linked issue, and scope.
  - Config notes (e.g., required `.env` keys: `INSTANCE_URL`, `REGISTRATION_TOKEN`, `RUNNER_NAME`, `RUNNER_LABELS`).
  - Validation evidence: commands run, key log excerpts, screenshots of runner “online”.

## Security & Configuration Tips
- Do not commit real tokens, certs, or private keys. Use `.env` for Compose and Ansible Vault/group_vars for secrets.
- If custom CAs are required, mount/update `ca-certificates.crt` and document host trust-store changes.
- Keep `/etc/hosts` and labels consistent with runner names to avoid scheduling surprises.
