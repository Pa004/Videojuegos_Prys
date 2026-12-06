import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'medium_ai_controller.dart';

void main() {
  runApp(const TicTacToeApp());
}

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic-Tac-Toe',
      debugShowCheckedModeBanner: false,
      home: const TicTacToePage(),
    );
  }
}

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  static const double canvasWidth = 275;
  static const double canvasHeight = 420;
  static const Color controlColor = Color(0xFFF0F0F0);
  static const Color groupBorderColor = Color(0xFFA0A0A0);
  static const Color buttonBorderColor = Color(0xFFB4B4B4);
  static const Color disabledTextColor = Color(0xFF808080);

  final MediumAIController _mediumAI = MediumAIController();

  void _initializeGame() {
    setState(_mediumAI.initializeGameData);
  }

  Future<void> _onCellTapped(int index) async {
    if (!_mediumAI.playUser(index)) {
      return;
    }
    if (_mediumAI.gameControl == GameState.active) {
      _mediumAI.playNPC();
    }
    setState(() {});
    await _showGameResult();
  }

  Future<void> _showGameResult() async {
    if (_mediumAI.gameControl != GameState.gameOver) {
      return;
    }

    final winner = _mediumAI.winner;
    final message = winner == Player.none
        ? '¡Empate!'
        : '¡Ganó ${_mediumAI.flagForPlayer(winner)}!';

    if (!mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Resultado'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );
  }

  void _onExit() {
    if (!kIsWeb) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: canvasWidth,
            height: canvasHeight,
            child: Stack(
              children: <Widget>[
                _menuBar(),
                _informationGroup(),
                _boardGroup(),
                _optionsGroup(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _menuBar() {
    return const Positioned(
      left: 0,
      top: 0,
      width: canvasWidth,
      height: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(color: controlColor),
        child: Padding(
          padding: EdgeInsets.only(left: 4, top: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'File',
                style: TextStyle(
                  fontFamily: 'Open Sans',
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Help',
                style: TextStyle(
                  fontFamily: 'Open Sans',
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
              SizedBox(width: 8),
              Text(
                'View',
                style: TextStyle(
                  fontFamily: 'Open Sans',
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _informationGroup() {
    return Positioned(
      left: 9,
      top: 30,
      width: 259,
      height: 95,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: controlColor,
          border: Border.fromBorderSide(BorderSide(color: groupBorderColor)),
        ),
        child: const Stack(
          children: <Widget>[
            Positioned(
              left: 6,
              top: 19,
              child: Image(
                image: AssetImage('assets/pic_character.gif'),
                width: 64,
                height: 64,
                fit: BoxFit.fill,
              ),
            ),
            Positioned(
              left: 76,
              top: 45,
              width: 109,
              height: 20,
              child: Text(
                'Hours of fun',
                style: TextStyle(
                  fontFamily: 'Open Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boardGroup() {
    return Positioned(
      left: 9,
      top: 132,
      width: 259,
      height: 225,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: controlColor,
          border: Border.fromBorderSide(BorderSide(color: groupBorderColor)),
        ),
        child: Stack(
          children: <Widget>[
            for (var index = 0; index < 9; index++)
              Positioned(
                left: 30 + (index % 3) * 66,
                top: 19 + (index ~/ 3) * 66,
                child: _cell(index),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(int index) {
    final player = _mediumAI.arrayMoves[index];
    final active = _mediumAI.gameControl == GameState.active;
    final text = switch (player) {
      Player.user => 'X',
      Player.npc => 'O',
      Player.none => '',
    };

    return OutlinedButton(
      onPressed: active ? () => _onCellTapped(index) : null,
      style: OutlinedButton.styleFrom(
        backgroundColor: controlColor,
        disabledBackgroundColor: controlColor,
        foregroundColor: Colors.black,
        disabledForegroundColor: disabledTextColor,
        side: const BorderSide(color: buttonBorderColor),
        padding: EdgeInsets.zero,
        minimumSize: const Size(60, 60),
        maximumSize: const Size(60, 60),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        textStyle: const TextStyle(
          fontFamily: 'Open Sans',
          fontSize: 27,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(text),
    );
  }

  Widget _optionsGroup() {
    return Positioned(
      left: 10,
      top: 363,
      width: 259,
      height: 52,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: controlColor,
          border: Border.fromBorderSide(BorderSide(color: groupBorderColor)),
        ),
        child: Stack(
          children: <Widget>[
            _actionButton(
              label: 'New',
              left: 30,
              top: 19,
              width: 88,
              onPressed: _initializeGame,
            ),
            _actionButton(
              label: 'Exit',
              left: 135,
              top: 19,
              width: 87,
              onPressed: _onExit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required double left,
    required double top,
    required double width,
    required VoidCallback? onPressed,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: SizedBox(
        width: width,
        height: 23,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: controlColor,
            foregroundColor: Colors.black,
            side: const BorderSide(color: buttonBorderColor),
            padding: EdgeInsets.zero,
            minimumSize: Size(width, 23),
            maximumSize: Size(width, 23),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
            textStyle: const TextStyle(fontFamily: 'Open Sans', fontSize: 12),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
