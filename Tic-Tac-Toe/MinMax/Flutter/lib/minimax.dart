import 'dart:math' as math;

enum Mark { x, o }

class Minimax {
  static const _winningLines = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  static Mark? winner(List<Mark?> board) {
    for (final [first, second, third] in _winningLines) {
      final mark = board[first];
      if (mark != null && mark == board[second] && mark == board[third]) {
        return mark;
      }
    }
    return null;
  }

  static int? bestMove(List<Mark?> board) {
    if (winner(board) != null) return null;

    final position = List<Mark?>.of(board);
    int? bestIndex;
    var bestScore = -11;
    for (var index = 0; index < position.length; index++) {
      if (position[index] != null) continue;

      position[index] = Mark.o;
      final score = _score(position, Mark.x, 0);
      position[index] = null;
      if (score > bestScore) {
        bestScore = score;
        bestIndex = index;
      }
    }
    return bestIndex;
  }

  static int _score(List<Mark?> board, Mark turn, int depth) {
    switch (winner(board)) {
      case Mark.o:
        return 10 - depth;
      case Mark.x:
        return depth - 10;
      case null:
        if (!board.contains(null)) return 0;
    }

    final opponent = turn == Mark.o ? Mark.x : Mark.o;
    var best = turn == Mark.o ? -11 : 11;
    for (var index = 0; index < board.length; index++) {
      if (board[index] != null) continue;

      board[index] = turn;
      final score = _score(board, opponent, depth + 1);
      board[index] = null;
      best = turn == Mark.o ? math.max(best, score) : math.min(best, score);
    }
    return best;
  }
}
