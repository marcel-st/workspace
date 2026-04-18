# Security policy

## Supported versions

Security fixes are applied by **rebuilding** the Docker image so base packages pick up Debian security updates. There is no long-term LTS guarantee for this example project; pin your own base image digest or fork if you need a controlled supply chain.

## Reporting a vulnerability

If you believe you have found a security issue in **this repository** (for example, the Dockerfile, entrypoint, or Compose defaults—not third-party applications inside the image), please report it responsibly:

1. **Do not** open a public GitHub issue for undisclosed vulnerabilities.
2. Use **GitHub private vulnerability reporting** for this repository (Security → Advisories), if enabled by the maintainer.
3. If private reporting is unavailable, open a generic issue asking for a security contact, or use the maintainer’s preferred channel.

Include:

- A short description of the issue and its impact
- Steps to reproduce (commands, configuration)
- Any suggested fix or mitigation you have in mind

We aim to acknowledge reports within a few business days; resolution time depends on severity and maintainer availability.

## Scope and expectations

- **In scope**: Misconfiguration or weakness in the Docker/Compose/scripts that materially affects confidentiality, integrity, or availability of deployments built from this repo.
- **Out of scope**: Vulnerabilities in upstream packages (Chromium, TigerVNC, SoftMaker, Debian); report those to the respective vendors or Debian security team. SoftMaker licensing and product security are handled by SoftMaker.

## Hardening reminders for operators

- Put the desktop **behind TLS** and strict access controls; the default Compose file binds the published port to **127.0.0.1** so only the host (or a local proxy) should reach noVNC.
- Use a **strong VNC password** via `secrets/vnc_password.txt` and rotate it if leaked.
- This stack is a **full interactive desktop**; treat exposure like any powerful remote-access surface.
