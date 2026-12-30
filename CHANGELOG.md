# Changelog

## Unreleased

- CI: ShellCheck, Lua syntax, `install.sh` for every skin, a search for secrets. Dependabot keeps the GitHub Actions up to date.
- README: a table of contents for both languages; documentation only.

## 1.0.0 — 2026-12-30

First release.

- 19 original skins drawn with Lua and cairo (MIT) and 2 adapted MX Linux themes (LGPL-3+).
- `install.sh` lists the skins, copies one to `~/.conky/<skin>/`, starts it and stops it. No root.
- Demo mode (`P4C_CONKY_DEMO=1`) hides the IP, the host name, the interface and the VPN exit for screenshots.
