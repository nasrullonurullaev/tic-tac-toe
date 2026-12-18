import pytest

from app.game import (
    AI, HUMAN, InvalidMove, best_move, game_status, play_turn, winner,
)


def b(s: str) -> list[str]:
    """Удобная запись доски: "XO.X....." -> ["X","O","","X",...]"""
    return ["" if c == "." else c for c in s]


def test_winner_row_column_diagonal():
    assert winner(b("XXX......")) == "X"
    assert winner(b("O..O..O..")) == "O"
    assert winner(b("X...X...X")) == "X"
    assert winner(b(".........")) is None


def test_status_draw():
    assert game_status(b("XOXXOOOXX")) == "draw"


def test_ai_takes_winning_move():
    # O может выиграть, поставив в клетку 2
    assert best_move(b("OO.XX.X..")) == 2


def test_ai_blocks_human():
    # X угрожает выиграть в клетке 2
    assert best_move(b("XX..O....")) == 2


@pytest.mark.parametrize("bad", [
    b("XX......."),       # не очередь X
    ["A"] + [""] * 8,     # недопустимый символ
])
def test_invalid_board(bad):
    with pytest.raises(InvalidMove):
        play_turn(bad, 8)


def test_occupied_cell():
    with pytest.raises(InvalidMove):
        play_turn(b("XO......."), 0)


def _all_games(board):
    """Перебирает все возможные партии человека против сложного ИИ."""
    if game_status(board) != "in_progress":
        yield game_status(board)
        return
    for pos in [i for i, c in enumerate(board) if c == ""]:
        result = play_turn(board, pos, "hard")
        yield from _all_games(result["board"])


def test_hard_ai_never_loses():
    results = set(_all_games([""] * 9))
    assert "x_won" not in results


def test_easy_ai_makes_legal_move():
    for _ in range(20):
        result = play_turn([""] * 9, 4, "easy")
        assert result["board"].count(HUMAN) == 1
        assert result["board"].count(AI) == 1
