"""Support tolerates transient missing observations without restarting the Agent."""

import sys
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from src.player import Player


class SupportObservationTest(unittest.TestCase):
    def test_missing_ball_recovers_on_next_valid_observation(self):
        player = Player.__new__(Player)
        player.stop = Mock()
        player.move_to_position = Mock()
        context = SimpleNamespace(
            ball=None, field=SimpleNamespace(length=14.0, width=9.0),
        )
        player.context = context
        player.support()
        player.stop.assert_called_once_with()
        player.move_to_position.assert_not_called()
        self.assertIs(player.context, context)

        context.ball = SimpleNamespace(x=0.0, y=0.0)
        player.support()
        player.move_to_position.assert_called_once()
        player.stop.assert_called_once_with()

    def test_missing_context_is_safe(self):
        player = Player.__new__(Player)
        player.context = None
        player.stop = Mock()
        player.support()
        player.stop.assert_called_once_with()


if __name__ == '__main__':
    unittest.main()
