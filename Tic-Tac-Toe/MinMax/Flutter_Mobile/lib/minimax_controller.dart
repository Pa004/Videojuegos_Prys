// Traducción directa de MinimaxController.cs (versión C# MAUI).
// Conserva las constantes, la puntuación ±10 ∓ profundidad y el orden de
// recorrido 0..8, de modo que elige las mismas jugadas que la versión MAUI.
import 'dart:math';

class MinimaxController {
  static const String aiPlayer = 'O';
  static const String humanPlayer = 'X';
  static const String empty = ' ';

  // Equivalentes a int.MinValue / int.MaxValue de C# (enteros de 32 bits).
  static const int _intMin = -2147483648;
  static const int _intMax = 2147483647;

  int getBestMove(List<List<String>> board) {
    int bestScore = _intMin;
    int bestMove = -1;

    for (int i = 0; i < 9; i++) {
      final int row = i ~/ 3;
      final int col = i % 3;

      if (board[row][col] == empty) {
        board[row][col] = aiPlayer;
        final int score = _minimax(board, 0, false);
        board[row][col] = empty;

        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    return bestMove;
  }

  int _minimax(List<List<String>> board, int depth, bool isMaximizing) {
    final int score = _evaluateBoard(board);

    if (score == 10) return score - depth;
    if (score == -10) return score + depth;
    if (!_isMovesLeft(board)) return 0;

    if (isMaximizing) {
      int best = _intMin;
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == empty) {
            board[i][j] = aiPlayer;
            best = max(best, _minimax(board, depth + 1, false));
            board[i][j] = empty;
          }
        }
      }
      return best;
    } else {
      int best = _intMax;
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == empty) {
            board[i][j] = humanPlayer;
            best = min(best, _minimax(board, depth + 1, true));
            board[i][j] = empty;
          }
        }
      }
      return best;
    }
  }

  int _evaluateBoard(List<List<String>> board) {
    // Filas
    for (int row = 0; row < 3; row++) {
      if (board[row][0] == board[row][1] && board[row][1] == board[row][2]) {
        if (board[row][0] == aiPlayer) return 10;
        if (board[row][0] == humanPlayer) return -10;
      }
    }

    // Columnas
    for (int col = 0; col < 3; col++) {
      if (board[0][col] == board[1][col] && board[1][col] == board[2][col]) {
        if (board[0][col] == aiPlayer) return 10;
        if (board[0][col] == humanPlayer) return -10;
      }
    }

    // Diagonales
    if (board[0][0] == board[1][1] && board[1][1] == board[2][2]) {
      if (board[0][0] == aiPlayer) return 10;
      if (board[0][0] == humanPlayer) return -10;
    }

    if (board[0][2] == board[1][1] && board[1][1] == board[2][0]) {
      if (board[0][2] == aiPlayer) return 10;
      if (board[0][2] == humanPlayer) return -10;
    }

    return 0;
  }

  bool _isMovesLeft(List<List<String>> board) {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == empty) return true;
      }
    }
    return false;
  }
}
