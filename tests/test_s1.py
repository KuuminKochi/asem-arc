import math, sys, types, unittest
from pathlib import Path
from types import SimpleNamespace as NS
from unittest.mock import Mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
stub = types.ModuleType("booster_agent_framework"); stub.AgentBase = object
stub.__getattr__ = lambda name: type(name, (), {})
sys.modules.setdefault("booster_agent_framework", stub)
from src import main as m
from src.framework.types import FieldDimensions, GameState, Pose2D, SetPlay
from src.player import Player
from src.param import *

F = FieldDimensions(14, 9, 2.1, 2.6, 1.5, 3, 6, 1, 4)

def player(i, x, y, ctx):
    p = Player(i, NS(team_id=1), None); p.context = ctx
    ctx.teammates[i] = NS(pose=Pose2D(x, y, 0.0)); return p

def ctx(ball, set_play=SetPlay.NONE, kicking=255, sec=30):
    return NS(ball=NS(x=ball[0], y=ball[1]), field=F, teammates={}, opponents={}, team_id=1,
              game=NS(set_play=set_play, kicking_team=kicking, secondary_time=sec, state=GameState.PLAYING, stopped=False))

class S1(unittest.TestCase):
    def test_clear_limited_near_goal(self):
        c = ctx((-5.5, 0.5)); p = player(1, -5.5, -1.0, c); d, power = p.plan_kick()
        self.assertLessEqual(abs(d), CLEAR_MAX_ANGLE + 1e-9); self.assertEqual(power, 5.0)
    def test_shoots_at_goal_elsewhere(self):
        c = ctx((3.0, 1.0)); p = player(1, 2.0, 1.0, c); d, _ = p.plan_kick()
        self.assertAlmostEqual(d, math.atan2(-1.0, 4.0 + GOAL_TARGET_DEPTH_M))
    def test_keeper_stays_deep(self):
        for bx in (-7, 0, 7):
            c = ctx((bx, 4.0)); p = player(1, -5, 0, c); p.walk_to = Mock(); p.guard()
            x, y = p.walk_to.call_args.args[0]
            self.assertTrue(KEEPER_DEEP_X - 1e-9 <= x <= KEEPER_HIGH_X + 1e-9); self.assertLessEqual(abs(y), KEEPER_Y_MAX)
    def test_handoff_only_when_stalled(self):
        c = ctx((0, 0), SetPlay.THROW_IN, 1, 30); a = player(1, 1, 0, c); b = player(2, 2, 0, c)
        s = NS(restart_key=None, restart_taker=None, restart_best=math.inf, restart_clock=0.0, normal_attacker=None)
        self.assertIs(m._restart_taker(c, [a, b], s), a)
        c.game.secondary_time = 23
        self.assertIs(m._restart_taker(c, [a, b], s), b)
    def test_stays_out_of_their_area(self):
        c = ctx((6.5, 0), SetPlay.GOAL_KICK, 2); a = player(1, -6, 0, c); b = player(2, 5, 1, c); e = player(3, 5, -1, c)
        for p in (a, b, e): p.guard = Mock(); p.move_to_position = Mock()
        m._act_opp_set_play(c, [a, b, e], NS())
        for p in (b, e):
            self.assertLessEqual(p.move_to_position.call_args.args[0][0], 7 - 3 - PENALTY_AREA_MARGIN_M)
    def test_kickoff_hold_after_touch(self):
        c = ctx((1.0, 0.0), SetPlay.NONE, 1, 8); a = player(1, 0.4, 0, c); a.walk_to = Mock(); a.kick = Mock()
        m._act_our_kickoff(c, [a], NS(prev_phase=m.Phase.OUR_KICKOFF, kickoff_taker=1))
        a.kick.assert_not_called(); self.assertEqual(a.walk_to.call_args.args[0][0], KICKOFF_HOLD_X)
    def test_kickoff_forward_soft(self):
        c = ctx((0, 0), SetPlay.NONE, 1, 8); a = player(1, -0.5, 0, c); a.kick = Mock()
        m._act_our_kickoff(c, [a], NS(prev_phase=None, kickoff_taker=None))
        d, power = a.kick.call_args.args; self.assertAlmostEqual(abs(d), KICKOFF_ANGLE); self.assertEqual(power, RESTART_TOUCH_POWER)

if __name__ == "__main__":
    unittest.main()
