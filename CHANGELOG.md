# Changelog

All notable changes to this project will be documented in this file.

## [0.2.0] - 2025-08-30
- Add preflight network and engine checks:
  - Registry reachability (`/v2/`) and `podman info`/`docker info` on Linux.
  - Windows role: preflight + config generation via Docker; service management TBD.
- Add image pre-pull and timeouts for long operations:
  - `act_runner_pull_image`, `act_runner_pull_timeout`, `act_runner_config_timeout`.
- Fully-qualified image name `docker.io/gitea/act_runner:nightly`.
- Expand `data_dir` when starting with `$HOME` or `~` to the runner's home.
- Add uninstall/cleanup path via `act_runner_state: absent` and `act_runner_purge`.
- Improve check-mode behavior to avoid user-scoped/system changes.
- Quiet Python interpreter warnings and reduce ACL friction.

## [0.1.0] - 2025-08-29
- Initial automated Linux role for Gitea act_runner (Podman preferred, Docker fallback).
- Example inventory, compose, workflows, and templates.
