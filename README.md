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
| [`docs/TEACHING.md`](docs/TEACHING.md) | 60-minute session to teach the team the code, with exercises and quiz |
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

Canonical repo: `http://localhost:3000/kuumin/asem-arc.git` (Forgejo, private). Clone with
`git clone http://localhost:3000/kuumin/asem-arc.git`.
