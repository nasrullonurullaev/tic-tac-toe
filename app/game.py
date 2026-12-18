"""Логика игры «крестики-нолики».

Доска — список из 9 клеток: "" (пусто), "X" или "O".
Индексы клеток:
    0 | 1 | 2
    3 | 4 | 5
    6 | 7 | 8

Человек всегда играет за X и ходит первым, компьютер — за O.
"""

import random
from functools import lru_cache
from typing import Optional

HUMAN = "X"
AI = "O"
EMPTY = ""

LINES = [
    (0, 1, 2), (3, 4, 5), (6, 7, 8),  # строки
    (0, 3, 6), (1, 4, 7), (2, 5, 8),  # столбцы
    (0, 4, 8), (2, 4, 6),             # диагонали
]


class InvalidMove(ValueError):
    """Недопустимый ход или некорректная доска."""


def winner(board) -> Optional[str]:
    for a, b, c in LINES:
        if board[a] and board[a] == board[b] == board[c]:
            return board[a]
    return None


def empty_cells(board) -> list[int]:
    return [i for i, cell in enumerate(board) if cell == EMPTY]


def game_status(board) -> str:
    """Возвращает: "x_won", "o_won", "draw" или "in_progress"."""
    w = winner(board)
    if w == HUMAN:
        return "x_won"
    if w == AI:
        return "o_won"
    if not empty_cells(board):
        return "draw"
    return "in_progress"


def validate_board(board) -> None:
    if len(board) != 9:
        raise InvalidMove("Доска должна содержать 9 клеток")
    if any(cell not in (EMPTY, HUMAN, AI) for cell in board):
        raise InvalidMove('Клетки могут быть только "", "X" или "O"')
    x, o = board.count(HUMAN), board.count(AI)
    # Перед ходом человека крестиков и ноликов должно быть поровну.
    if x != o:
        raise InvalidMove("Сейчас не ход игрока X")


@lru_cache(maxsize=None)
def _minimax(board: tuple, player: str, depth: int) -> int:
    """Оценка позиции для O: >0 — O выигрывает, <0 — проигрывает, 0 — ничья.
    depth нужен, чтобы ИИ выигрывал как можно быстрее и проигрывал как можно позже."""
    w = winner(board)
    if w == AI:
        return 10 - depth
    if w == HUMAN:
        return depth - 10
    cells = empty_cells(board)
    if not cells:
        return 0

    next_player = HUMAN if player == AI else AI
    scores = []
    for i in cells:
        new_board = list(board)
        new_board[i] = player
        scores.append(_minimax(tuple(new_board), next_player, depth + 1))
    return max(scores) if player == AI else min(scores)


def best_move(board, difficulty: str = "hard") -> int:
    cells = empty_cells(board)
    if not cells:
        raise InvalidMove("Нет свободных клеток")
    if difficulty == "easy":
        return random.choice(cells)

    def score(i: int) -> int:
        new_board = list(board)
        new_board[i] = AI
        return _minimax(tuple(new_board), HUMAN, 1)

    return max(cells, key=score)


def play_turn(board, position: int, difficulty: str = "hard") -> dict:
    """Ход человека + ответный ход компьютера.

    Сервер не хранит состояние: клиент присылает доску целиком.
    Поэтому приложение легко масштабировать в Kubernetes на несколько реплик.
    """
    board = list(board)
    validate_board(board)
    if game_status(board) != "in_progress":
        raise InvalidMove("Игра уже закончена")
    if not 0 <= position <= 8:
        raise InvalidMove("Позиция должна быть от 0 до 8")
    if board[position] != EMPTY:
        raise InvalidMove("Клетка уже занята")

    board[position] = HUMAN
    ai_move = None
    if game_status(board) == "in_progress":
        ai_move = best_move(board, difficulty)
        board[ai_move] = AI

    return {"board": board, "status": game_status(board), "ai_move": ai_move}
