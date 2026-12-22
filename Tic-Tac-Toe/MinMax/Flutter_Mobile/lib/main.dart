import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'minimax_controller.dart';

void main() => runApp(const TicTacToeApp());

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic-Tac-Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF345DEE)),
      home: const MainPage(),
    );
  }
}

// Equivalente de MainPage.xaml + MainPage.xaml.cs.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const String aiPlayer = MinimaxController.aiPlayer;
  static const String humanPlayer = MinimaxController.humanPlayer;
  static const String empty = MinimaxController.empty;

  static const Color _blue = Color(0xFF345DEE);
  static const Color _orange = Color(0xFFBC571F);
  static const Color _ink = Color(0xFF182C50);
  static const Color _muted = Color(0xFF65738D);

  final List<List<String>> board =
      List.generate(3, (_) => List.filled(3, empty));
  final MinimaxController aiController = MinimaxController();
  bool isHumanTurn = true;
  bool isGameOver = false;

  @override
  void initState() {
    super.initState();
    resetBoard();
  }

  void resetBoard() {
    setState(() {
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          board[i][j] = empty;
        }
      }
      isHumanTurn = true;
      isGameOver = false;
    });
  }

  Future<void> onCellClicked(int index) async {
    if (isGameOver || !isHumanTurn) return;

    final int row = index ~/ 3;
    final int col = index % 3;

    if (board[row][col] == empty) {
      makeMove(index, humanPlayer);

      if (await checkGameEnd()) return;

      isHumanTurn = false;
      await aiMove();
    }
  }

  Future<void> aiMove() async {
    if (isGameOver) return;

    final int bestMove = aiController.getBestMove(board);
    if (bestMove != -1) {
      makeMove(bestMove, aiPlayer);
      await checkGameEnd();
    }

    isHumanTurn = true;
  }

  void makeMove(int index, String player) {
    setState(() => board[index ~/ 3][index % 3] = player);
  }

  Future<bool> checkGameEnd() async {
    String? message;
    if (checkWin(humanPlayer)) {
      message = 'You Win!';
    } else if (checkWin(aiPlayer)) {
      message = 'AI Wins!';
    } else if (isBoardFull()) {
      message = "It's a Draw!";
    }
    if (message == null) return false;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tic Tac Toe'),
        content: Text(message!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    isGameOver = true;
    return true;
  }

  bool checkWin(String player) {
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == player && board[i][1] == player && board[i][2] == player) return true;
      if (board[0][i] == player && board[1][i] == player && board[2][i] == player) return true;
    }

    if (board[0][0] == player && board[1][1] == player && board[2][2] == player) return true;
    if (board[0][2] == player && board[1][1] == player && board[2][0] == player) return true;

    return false;
  }

  bool isBoardFull() {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == empty) return false;
      }
    }
    return true;
  }

  void onExitClicked() => SystemNavigator.pop();

  // Igual que DisplayActionSheetAsync en MAUI: muestra las opciones y descarta
  // la selección (las opciones originales no tienen manejadores).
  Future<void> showActionSheet(String title, List<String> options) {
    return showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in options)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context),
              child: Text(option),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
                child: LayoutBuilder(
                  builder: (context, constraints) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(),
                      const SizedBox(height: 22),
                      _playerCards(),
                      const SizedBox(height: 22),
                      // Como OnSizeAllocated en MAUI: tablero cuadrado de hasta 340.
                      Center(child: _board(min(constraints.maxWidth - 20, 340))),
                      const SizedBox(height: 22),
                      const Text(
                        'Elige una casilla y comienza a jugar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: _muted),
                      ),
                      const SizedBox(height: 22),
                      _mainButtons(),
                      const SizedBox(height: 22),
                      _menuButtons(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tic-Tac-Toe',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: _ink)),
              SizedBox(height: 4),
              Text('Horas de diversión', style: TextStyle(fontSize: 15, color: _muted)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            color: const Color(0xFFDCEFFA),
            child: Image.asset(
              'assets/pic_character.png',
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              semanticLabel: 'Personaje de Tic-Tac-Toe',
            ),
          ),
        ),
      ],
    );
  }

  Widget _playerCards() {
    return const Row(
      children: [
        Expanded(child: _PlayerCard('X', _blue, Color(0xFFE5EBFF), 'Tú', 'Comienzas', _muted)),
        SizedBox(width: 12),
        Expanded(
            child: _PlayerCard('O', _orange, Color(0xFFFFF0E6), 'Minimax', 'Tu rival', Color(0xFF80674F))),
      ],
    );
  }

  Widget _board(double size) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE4F4),
        borderRadius: BorderRadius.circular(26),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (int i = 0; i < 9; i++) _cell(i)],
        ),
      ),
    );
  }

  Widget _cell(int index) {
    final String value = board[index ~/ 3][index % 3];
    final bool isEmpty = value == empty;
    final Color color = value == humanPlayer ? _blue : _orange;
    return Semantics(
      identifier: 'btnTicTacToe${index + 1}',
      child: TextButton(
        // Como IsEnabled=false en MAUI: una casilla ocupada no acepta toques.
        onPressed: isEmpty ? () => onCellClicked(index) : null,
        style: TextButton.styleFrom(
          backgroundColor: Colors.white,
          disabledBackgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          isEmpty ? '' : value,
          semanticsLabel: 'Casilla ${index + 1}, ${isEmpty ? 'vacía' : value}',
          style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

  Widget _mainButtons() {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: resetBoard,
            style: FilledButton.styleFrom(
              backgroundColor: _blue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(54),
              shape: shape,
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            child: const Text('Nuevo'),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(
          onPressed: onExitClicked,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFE5EAF3),
            foregroundColor: _ink,
            minimumSize: const Size(0, 54),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            shape: shape,
            textStyle: const TextStyle(fontSize: 16),
          ),
          child: const Text('Salir'),
        ),
      ],
    );
  }

  Widget _menuButtons() {
    Widget menu(String title, List<String> options) => Expanded(
          child: TextButton(
            onPressed: () => showActionSheet(title, options),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF52627C),
              textStyle: const TextStyle(fontSize: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(title),
          ),
        );
    return Row(
      children: [
        menu('Archivo', ['Nuevo', 'Salir']),
        const SizedBox(width: 8),
        menu('Ver', ['Puntajes', 'Resetear puntajes']),
        const SizedBox(width: 8),
        menu('Ayuda', ['Acerca de...', 'Contenido']),
      ],
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard(this.symbol, this.symbolColor, this.background, this.name, this.subtitle,
      this.subtitleColor);

  final String symbol;
  final Color symbolColor;
  final Color background;
  final String name;
  final String subtitle;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Text(symbol,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: symbolColor)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF182C50))),
              Text(subtitle, style: TextStyle(fontSize: 12, color: subtitleColor)),
            ],
          ),
        ],
      ),
    );
  }
}
