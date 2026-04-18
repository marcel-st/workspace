# Contributing

Thank you for helping improve this project.

## How to contribute

1. **Open an issue** first for substantial changes (new features, security-sensitive behavior, or breaking Compose/Docker changes) so direction can be agreed early.
2. **Fork the repository** and create a branch from the default branch.
3. **Make focused changes**: keep pull requests small and aligned with a single goal.
4. **Test your change** locally:
   - `docker compose --env-file desktop-in-docker/sample.env` (with a real `secrets/vnc_password.txt` under `desktop-in-docker/secrets/`) should build and start.
   - Confirm noVNC loads and you can sign in with the VNC password.
5. **Open a pull request** using the PR template and describe what changed and why.

## Guidelines

- Match existing **shell style** and **Compose** conventions in `desktop-in-docker/`.
- Do not commit **secrets**, real passwords, or personal `.env` files.
- Avoid unrelated drive-by refactors in the same PR as a bugfix.
- If you change runtime behavior, update **README.md** (and `desktop-in-docker/NOTES.txt` if it is operator-facing).

## Development environment

- Docker Engine and Compose v2 are required.
- Image builds need **network** access (Debian mirrors and SoftMaker installer).

## Code of conduct

All contributors are expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
