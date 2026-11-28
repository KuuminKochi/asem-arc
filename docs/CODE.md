# Code walkthrough — S1

Everything in the bot is one of three things: **a phase**, **a role**, or **a number**.

## 1. The loop

Booster calls `SoccerSimAgent.play(context, players, store)` every frame (`src/main.py`).

`play()` does four things, in order:

1. `get_phase(context)` reads the GameController and picks one phase.
2. Draws the debug overlay (yellow phase label + red teammate markers).
3. Calls `ensure_ready()` on each robot; fallen, switching-mode, penalised or pose-less robots are dropped from `active`.
4. Dispatches the remaining robots to that phase's `_act_*` function.

The `store` object is the only memory between frames (previous phase, locked kickoff taker, restart handoff state). It is reset in `init_store()`.

## 2. The phases

| Phase | When | What the team does |
|---|---|---|
| `NORMAL` | PLAYING, no set play, no kickoff countdown | nearest attacks; next-nearest guards; rest support |
| `OUR_KICKOFF` | we take the kickoff, ball still on the spot | one robot soft-touches 18° off straight, everyone else waits legally in our half |
| `OPP_KICKOFF` | they take the kickoff | one guards, two wait outside the centre circle |
| `OUR_SET_PLAY` | our throw-in / free kick / corner / goal kick | nearest takes it (handoff after 6 s without progress); soft touch where a direct goal isn't allowed |
| `OPP_SET_PLAY` | their restart | keep clear; stay out of their penalty area on their goal kick |
| `READY` | pre-kickoff placement | fixed slots: centre-circle edge, goal-area centre, then deep |
| `STOPPED` | SET / INITIAL / FINISHED / stopped | stand still |

Read `get_phase()` bottom-up: READY, then PLAYING with set play, then PLAYING with kickoff countdown, then normal, else stopped.

## 3. The roles

Every `_act_*` assigns exactly one of these, then calls it. They live in `src/player.py`:

- **`attack(aim=None, power=None)`** — run at the ball, line up behind it relative to the aim, kick when close and roughly facing. Aim defaults to the opponent goal; power defaults to `KICK_POWER_DEFAULT` (5).
- **`guard()`** — stand between the ball and our goal on an interpolated keeper line (`KEEPER_DEEP_X`…`KEEPER_HIGH_X`), following a share of the ball's y (`KEEPER_Y_RATIO`), capped at `KEEPER_Y_MAX`.
- **`support(lane, max_x)`** — stay goal-side of the ball at `SUPPORT_LANE_M` sideways offset, so a loose ball is ours next.
- **`walk_to(target, face, avoid_ball, avoid_robots)`** — global A* path, then local VFH steering; the only movement primitive used anywhere.
- **`take_kickoff()`**, **`move_to_position()`**, **`face_to()`**, **`ensure_ready()`**, **`get_up()`** — template primitives, unchanged.

`attack()` is deliberately the only thing that touches the ball in open play. There is **no passing**. That was measured: removing passing raised S1 from ~2.8 goals a game to 4.5.

## 4. The numbers

All in `src/param.py`. The ones that matter:

| Param | Value | Effect |
|---|---|---|
| `KICK_POWER_DEFAULT` | 5.0 | shot power; 7 and 9 lost in testing |
| `RESTART_TOUCH_POWER` | 1.5 | soft kickoff / throw-in / indirect FK touch |
| `KICKOFF_ANGLE` | 18° | kickoff direction; 63° (template) was losing the ball |
| `KICK_ENTER_M` / `KICK_EXIT_M` | 2.0 / 2.5 | when the attacker may kick / stops trying |
| `CHASE_BEHIND_M` | 0.35 | how far behind the ball the run targets |
| `KEEPER_DEEP_X` / `KEEPER_HIGH_X` | -6.2 / -4.3 | keeper line when ball is at our / their goal |
| `KEEPER_Y_RATIO` / `KEEPER_Y_MAX` | 0.38 / 1.3 m | how far the keeper follows the ball sideways |
| `SUPPORT_LANE_M` | 1.2 | lateral gap of the supporting robot |
| `DANGER_X` / `DANGER_Y` | -4.6 / 2.6 | clear the ball at once inside this |
| `CLEAR_MAX_ANGLE` | 35° | clears may not go further sideways than this |
| `RESTART_HANDOFF_S` | 6.0 | give the restart to another robot after this long without progress |
| `PENALTY_AREA_MARGIN_M` | 0.4 | stay this far outside their area on their goal kick |
| `MAX_LINEAR` / `MAX_ANGULAR` | 2.0 / 2.0 | walking speed caps |

Do not tune more than one of these at a time; that is the one-change ladder rule that produced S1.

## 5. Fine/coarse structure

- **Fine**: `src/framework/` — ROS source, codecs, backend, debugdraw. Treat as read-only.
- **Coarse**: `src/main.py` roles and `src/param.py` numbers. This is where 95% of any future change belongs.
- **Tests**: `tests/test_s1.py` covers the S1 rules (kickoff legality, restart handoff, keeper depth, clear angle). Run before and after any change.

## 6. Known weaknesses (do not "fix" them now)

- Cannot intercept a moving ball: it chases the ball's current position. Two interception builds (S2 full-lead, S2 short-lead) lost to S1.
- Attacker is isolated in the opponent third; closer-support builds also lost.
- Slow final-third kick setup (~3.7 s median vs MARS).
- Takes more penalties than the v-series bots.

These are real, but every attempt to fix them before the event lost. Keep S1.
