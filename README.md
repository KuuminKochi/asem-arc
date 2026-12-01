# ASEM ARC 2026 — REC UM humanoid football agent

Competition agent for the **AI Robotics Challenge (ARC) 2026 – Malaysia Open**, Robot Challenge track (2–7 Dec 2026, ASEM Cyberjaya / Pavilion Damansara Heights).

Based on Booster's `sim-3v3-simple-framework` template (MIT). The strategy here is **S1**, the bot that qualified: 5-0-0 vs v5clone (goals 21-4) and a rated 3-0 win over MARS AI. It is frozen; do not change it before the event unless a physical-robot test forces it.

`build.toml` targets `sim_x86_64`, `sim_aarch64` and `real_jetson`, so the same agent deploys to the Booster T1/K1 and to the simulator.

## Run it

1. Install [Booster Studio](https://studio.booster.tech/) and Docker, pull `virtual-robot:0.9.10-alpha-humble`.
2. Open this folder as a project in Booster Studio.
3. Pick a model (Booster T1 or K1).
4. Activate → build → deploy → run agent.

Watch the yellow phase label and the red teammate markers in the sim; they are the debug view (`_analyze_and_draw`).

## Docs

| File | What |
|---|---|
| [`docs/CODE.md`](docs/CODE.md) | Architecture: phases, roles, params, where to change what |
| [`docs/COMPETITION.md`](docs/COMPETITION.md) | Robot-track format, schedule, match-day roles and checklist |
| [`CHANGE.md`](CHANGE.md) | Exactly what S1 adds to the template |

## Layout

```
agent.toml        agent id, version, supported models (T1, K1)
build.toml        sim + real_jetson targets
src/main.py       phase state machine + team strategy  ← edit tactics here
src/player.py     per-robot skills (attack, guard, support, walk_to, kick)
src/param.py      every tunable number                ← edit tuning here
src/utils/        geometry, obstacles, A* path planner
src/framework/    platform plumbing — do not edit
tests/            unit tests for S1 rules
```

## Competition laptop setup

Two things must be ready before 2 Dec, on every laptop that will run the robot:

- Docker daemon running and the simulator image pulled (do it on campus Wi-Fi, not on a hotspot at the venue).
- This repo cloned and opened once in Booster Studio, so the environment has finished preparing.

Repo: `https://github.com/KuuminKochi/asem-arc.git` (GitHub, public). Clone with
`git clone https://github.com/KuuminKochi/asem-arc.git`.

## Windows auto-setup

Double-click `windows\ASEM-Setup.bat` (or download just that file from GitHub). It installs Git + Docker, pulls the simulator image, clones this repo and checks out the newest S-version:

Or the same thing in PowerShell: `irm https://raw.githubusercontent.com/KuuminKochi/asem-arc/main/windows/setup.ps1 | iex`

Afterwards, double-click **Update ASEM bot** on the Desktop (or `windows\ASEM-Update.bat`) to get new versions. `update.ps1 s1` rolls back, `update.ps1 -List` shows versions.

Releasing a new version (maintainer): bump `agent.toml`, commit, then `git tag s2 && git push github main --tags`.

## macOS auto-setup

Download `mac/ASEM-Setup.command`, right-click it → Open (first time only, macOS blocks downloads), or in Terminal:

```
bash -c "$(curl -fsSL https://raw.githubusercontent.com/KuuminKochi/asem-arc/main/mac/setup.sh)"
```

Installs Homebrew, Git, Docker Desktop, pulls the image, clones to `~/asem-arc` and puts **Update ASEM bot** on the Desktop. `mac/update.sh s1` rolls back, `--list` shows versions.
