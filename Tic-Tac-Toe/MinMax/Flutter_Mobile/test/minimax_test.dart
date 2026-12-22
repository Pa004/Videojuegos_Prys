import 'package:flutter_test/flutter_test.dart';
import 'package:tictactoe_minmax/minimax_controller.dart';

const x = MinimaxController.humanPlayer;
const o = MinimaxController.aiPlayer;
const e = MinimaxController.empty;

/// Construye la matriz 3x3 a partir de 9 casillas en orden lineal.
List<List<String>> boardOf(List<String> cells) =>
    [for (int r = 0; r < 3; r++) cells.sublist(r * 3, r * 3 + 3)];

const lines = [
  [0, 1, 2], [3, 4, 5], [6, 7, 8], // filas
  [0, 3, 6], [1, 4, 7], [2, 5, 8], // columnas
  [0, 4, 8], [2, 4, 6], // diagonales
];

String? winner(List<List<String>> b) {
  String at(int i) => b[i ~/ 3][i % 3];
  for (final l in lines) {
    if (at(l[0]) != e && at(l[0]) == at(l[1]) && at(l[1]) == at(l[2])) return at(l[0]);
  }
  return null;
}

bool full(List<List<String>> b) => b.every((row) => !row.contains(e));

void main() {
  final ai = MinimaxController();

  // Los casos con tablero fijo reproducen los escenarios de las evidencias MAUI
  // (verificar.py), así se comprueba que Dart elige las mismas casillas que C#.
  test('responde en el centro cuando X abre en la esquina 1', () {
    expect(ai.getBestMove(boardOf([x, e, e, e, e, e, e, e, e])), 4);
  });

  test('bloquea la columna amenazada por X', () {
    expect(ai.getBestMove(boardOf([x, e, e, x, o, e, e, e, e])), 6);
  });

  test('completa la diagonal ganadora cuando puede', () {
    expect(ai.getBestMove(boardOf([x, e, e, x, o, e, o, x, e])), 2);
  });

  test('reproduce la partida empatada de las evidencias MAUI', () {
    final b = boardOf(List.filled(9, e));
    for (final human in [0, 1, 6, 5, 8]) {
      b[human ~/ 3][human % 3] = x;
      final m = ai.getBestMove(b);
      if (m != -1) b[m ~/ 3][m % 3] = o;
    }
    expect(b, boardOf([x, x, o, o, o, x, x, o, x]));
    expect(winner(b), isNull);
  });

  test('devuelve -1 si no quedan casillas', () {
    expect(ai.getBestMove(boardOf([x, x, o, o, o, x, x, o, x])), -1);
  });

  test('no modifica el tablero recibido', () {
    final b = boardOf([x, e, e, e, e, e, e, e, e]);
    ai.getBestMove(b);
    expect(b, boardOf([x, e, e, e, e, e, e, e, e]));
  });

  test('la búsqueda más costosa (tablero vacío) tarda menos de 1 s', () {
    final sw = Stopwatch()..start();
    ai.getBestMove(boardOf(List.filled(9, e)));
    sw.stop();
    // ignore: avoid_print
    print('getBestMove en tablero vacío: ${sw.elapsedMilliseconds} ms');
    expect(sw.elapsed, lessThan(const Duration(seconds: 1)));
  });

  test('ninguna secuencia de jugadas humanas vence a la IA', () {
    var games = 0, humanWins = 0;
    void play(List<List<String>> b) {
      for (int i = 0; i < 9; i++) {
        if (b[i ~/ 3][i % 3] != e) continue;
        b[i ~/ 3][i % 3] = x;
        if (winner(b) == x) {
          humanWins++;
          games++;
        } else if (full(b)) {
          games++;
        } else {
          final m = ai.getBestMove(b);
          b[m ~/ 3][m % 3] = o;
          if (winner(b) == o || full(b)) {
            games++;
          } else {
            play(b);
          }
          b[m ~/ 3][m % 3] = e;
        }
        b[i ~/ 3][i % 3] = e;
      }
    }

    play(boardOf(List.filled(9, e)));
    // ignore: avoid_print
    print('Partidas completas recorridas: $games; victorias humanas: $humanWins');
    expect(humanWins, 0);
    expect(games, greaterThan(0));
  });
}
