# Teaching session — 60 minutes

Goal: after this session every team member can (a) open the repo, build and run the agent, (b) read the debug overlay and say what phase/role each robot is playing, and (c) change one number and re-run without help. Nobody needs to be able to design a new tactic; they need to be able to operate, watch and report.

Run it on Discord with screen share. One person drives; everyone else has the repo open.

## Before the session (10 min, them)

1. Install Docker Desktop / `docker` and [Booster Studio](https://studio.booster.tech/). Start Docker.
2. `git clone https://github.com/KuuminKochi/asem-arc.git` (or pull latest).
3. Open the folder in Booster Studio → let the environment finish preparing → pick **Booster T1**.
4. If it fails, screenshot the error; don't debug alone.

## Session plan

### 0. What we are doing (3 min)
We qualified for the **Robot Challenge**, not the Simulation Challenge. We bring one robot, teams are mixed 2v2, 20-minute matches, 2–3 Dec training, 4–6 Dec matches. The same agent runs on the real T1/K1 and in the sim. The event is 2 Dec; today is 28 Nov. We have four days to make five people able to run and watch this.

### 1. Run the thing (8 min)
Share screen: Booster Studio → Activate → Build → Deploy → Run. Let one match play.

While it plays, point at the screen:
- **Yellow label** outside the field: `phase=... state=... set=... secondary=...` — this is the whole state machine on one line.
- **Red cubes/spheres** on our robots: cube = kicking, sphere = not; label = robot id + action (`attack`, `guard`, `support`, `restart`).

Ask each person to say the phase and each teammate's role. That is the reading skill for the whole event.

### 2. The code in three files (12 min)
Open `src/main.py`, don't scroll: explain the loop in 30 seconds.
- Frame arrives → `get_phase()` → `_act_*` → roles act.
- Then open the `Phase` enum: seven values. That's it.
- Open `_act_normal()`: nearest attacks, next-nearest guards, rest support. Three lines of assignment.
- Open `src/player.py` → `attack()`: run at the ball, line up behind it, kick at goal. No passing.
- Open `src/param.py` → point at `KICK_POWER_DEFAULT`, `KICKOFF_ANGLE`, `KEEPER_DEEP_X`.

Say plainly: **we are not adding features. Every feature we added before this lost. The job at the venue is to keep it running and tell me what we see.**

### 3. Hands-on: change one number (15 min)
Everyone does this, not just the driver.

1. Open `src/param.py`, change `KEEPER_DEEP_X` from `-6.2` to `-5.8`.
2. Rebuild and run one match.
3. Watch: does the keeper stand further out? Does it concede more?
4. Change it back to `-6.2`.

Then, on the shared screen, the same with `KICKOFF_ANGLE` (18° → 0° and back), so they see a tactic change that is visible in the first five seconds of a match.

Rule they must repeat back: **one change at a time, then a match, then decide.** Never two.

### 4. Watch a match like a coach (10 min)
Play one match and use this observation sheet. Everyone fills it in; compare notes after.

| Minute | Phase | Who is on the ball | What went wrong | Where the ball is |
|---|---|---|---|---|
| 0–5 | | | | |
| 5–10 | | | | |
| 10–15 | | | | |
| 15–20 | | | | |

Look for exactly three things:
1. **Stoppages** — throw-ins, goal kicks, corners. S1 wins by keeping the ball in play; every stoppage is a reset for the opponent.
2. **Slow kick setup** — the attacker takes seconds to line up in their third.
3. **Loose balls** — who reaches the second ball, us or them.

### 5. Match-day roles (7 min)
Assign now, not on the day.

| Role | Who | Does |
|---|---|---|
| **Lead / code** | Anthonny | owns the repo, builds, deploys, makes the one change if needed |
| **Operator** | YH Tan | laptop with Studio open as backup; starts/stops the agent; keeps time |
| **Eyes** | Adian | observation sheet, calls out stoppages and loose balls |
| **Runner** | Jing Hau | robot handling, placement, battery/charging, carrying |
| **Comms / log** | Sze Xian | photos, scores, incident notes, messages to Dr Wong / organisers |

Backup rule: if the lead's laptop dies, the operator's laptop already has the repo, Docker image and Studio warmed up. That is why step "Before the session" matters.

### 6. Quiz (5 min, verbal)
1. Which phase are we in during a kickoff countdown? (`OUR_KICKOFF` / `OPP_KICKOFF`)
2. What does a red cube mean? (that robot is in kicking state)
3. Which file do you edit for a tactic change? (`src/main.py`; numbers in `src/param.py`)
4. What do we do if the match looks bad? (write it on the observation sheet; no code changes at the venue unless the lead says so)
5. Who runs the backup laptop? (operator)
6. Why no passing? (it was measured; removing it raised goals from ~2.8 to 4.5 a game)

## Homework (before 1 Dec)

- [ ] Everyone: clone, open in Studio, run one match, screenshot the yellow phase label.
- [ ] Everyone: change one param and revert it. Send the before/after goal score.
- [ ] Operator: confirm Docker image `virtual-robot:0.9.10-alpha-humble` is pulled and a match runs with Wi-Fi off (hotspot only).
- [ ] Eyes + comms: read [`COMPETITION.md`](COMPETITION.md) and bring a printed observation sheet.
- [ ] Runner: learn where the robot's power switch, e-stop and battery charger are during the 2 Dec training.
