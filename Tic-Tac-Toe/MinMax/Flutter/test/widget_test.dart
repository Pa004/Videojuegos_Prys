import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_minmax/main.dart';
import 'package:tic_tac_toe_minmax/minimax.dart';

Finder cell(int number) => find.byKey(ValueKey('cell-${number - 1}'));

Finder mark(int number, String value) =>
    find.descendant(of: cell(number), matching: find.text(value));

Future<void> openGame(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(412, 915));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const TicTacToeApp());
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  test('Minimax never loses against any sequence of legal player moves', () {
    final board = List<Mark?>.filled(9, null);

    void visit() {
      for (var index = 0; index < board.length; index++) {
        if (board[index] != null) continue;

        board[index] = Mark.x;
        expect(Minimax.winner(board), isNull);
        if (board.contains(null)) {
          final reply = Minimax.bestMove(board)!;
          expect(board[reply], isNull);
          board[reply] = Mark.o;
          if (Minimax.winner(board) == null) visit();
          board[reply] = null;
        }
        board[index] = null;
      }
    }

    visit();
  });

  testWidgets('original blocking and winning moves, then reset', (
    tester,
  ) async {
    await openGame(tester);
    await tap(tester, cell(1));
    await tap(tester, cell(1));
    expect(mark(1, 'X'), findsOneWidget);
    expect(mark(5, 'O'), findsOneWidget);

    await tap(tester, cell(4));
    expect(mark(7, 'O'), findsOneWidget);
    await tap(tester, cell(8));
    expect(find.text('AI Wins!'), findsOneWidget);
    await tap(tester, find.text('OK'));
    final freeCell = find.descendant(
      of: cell(9),
      matching: find.byType(TextButton),
    );
    expect(tester.widget<TextButton>(freeCell).onPressed, isNull);

    await tap(tester, find.text('Nuevo'));
    expect(tester.widget<TextButton>(freeCell).onPressed, isNotNull);
    for (var number = 1; number <= 9; number++) {
      expect(mark(number, ''), findsOneWidget);
    }
  });

  testWidgets('original draw sequence and menu choices', (tester) async {
    await openGame(tester);
    await tap(tester, cell(1));
    await tap(tester, find.text('Archivo'));
    await tap(
      tester,
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('Nuevo'),
      ),
    );
    expect(mark(1, 'X'), findsOneWidget);
    await tap(tester, find.text('Ver'));
    expect(find.text('Resetear puntajes'), findsOneWidget);
    await tap(tester, find.text('Cancelar'));
    await tap(tester, find.text('Ayuda'));
    expect(find.text('Contenido'), findsOneWidget);
    await tap(tester, find.text('Cancelar'));

    for (final number in [2, 7, 6, 9]) {
      await tap(tester, cell(number));
    }
    expect(find.text("It's a Draw!"), findsOneWidget);
    await tap(tester, find.text('OK'));
    const expected = ['X', 'X', 'O', 'O', 'O', 'X', 'X', 'O', 'X'];
    for (var index = 0; index < expected.length; index++) {
      expect(mark(index + 1, expected[index]), findsOneWidget);
    }
  });
}
