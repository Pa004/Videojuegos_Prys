import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'minimax.dart';

const _background = Color(0xFFF3F6FC);
const _ink = Color(0xFF182C50);
const _muted = Color(0xFF65738D);
const _blue = Color(0xFF345DEE);
const _orange = Color(0xFFBC571F);

void main() => runApp(const TicTacToeApp());

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic-Tac-Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _blue),
        scaffoldBackgroundColor: _background,
        dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(),
        ),
      ),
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
  final _board = List<Mark?>.filled(9, null);
  bool _finished = false;

  void _reset() {
    setState(() {
      _board.fillRange(0, _board.length, null);
      _finished = false;
    });
  }

  void _exit() {
    if (!kIsWeb) SystemNavigator.pop();
  }

  Future<void> _play(int index) async {
    if (_finished || _board[index] != null) return;

    String? result;
    setState(() {
      _board[index] = Mark.x;
      final reply = Minimax.bestMove(_board);
      if (reply != null) _board[reply] = Mark.o;

      result = switch (Minimax.winner(_board)) {
        Mark.x => 'You Win!',
        Mark.o => 'AI Wins!',
        null => _board.contains(null) ? null : "It's a Draw!",
      };
      _finished = result != null;
    });

    final message = result;
    if (message == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tic Tac Toe'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showMenu(String title, List<String> options) {
    return showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          for (final option in options)
            SimpleDialogOption(
              onPressed: Navigator.of(context).pop,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(option, style: const TextStyle(fontSize: 14)),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 8, right: 8),
              child: TextButton(
                onPressed: Navigator.of(context).pop,
                child: const Text('Cancelar'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 408),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
                  child: Column(
                    spacing: 22,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Header(),
                      const Row(
                        spacing: 12,
                        children: [
                          Expanded(child: _PlayerCard(mark: Mark.x)),
                          Expanded(child: _PlayerCard(mark: Mark.o)),
                        ],
                      ),
                      _buildBoard(),
                      const Text(
                        'Elige una casilla y comienza a jugar.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 13),
                      ),
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _reset,
                              style: _actionStyle(_blue, Colors.white),
                              child: const Text(
                                'Nuevo',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: _exit,
                            style: _actionStyle(const Color(0xFFE5EAF3), _ink),
                            child: const Text('Salir'),
                          ),
                        ],
                      ),
                      Row(
                        spacing: 8,
                        children: [
                          _menuButton('Archivo', ['Nuevo', 'Salir']),
                          _menuButton('Ver', ['Puntajes', 'Resetear puntajes']),
                          _menuButton('Ayuda', ['Acerca de...', 'Contenido']),
                        ],
                      ),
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

  ButtonStyle _actionStyle(Color background, Color foreground) {
    return FilledButton.styleFrom(
      minimumSize: const Size(0, 54),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: background,
      foregroundColor: foreground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: const TextStyle(fontSize: 16),
    );
  }

  Widget _menuButton(String title, List<String> options) {
    return Expanded(
      child: TextButton(
        onPressed: () => _showMenu(title, options),
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF52627C),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          textStyle: const TextStyle(fontSize: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(title),
      ),
    );
  }

  Widget _buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFDCE4F4),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            spacing: 8,
            children: [
              for (var row = 0; row < 3; row++)
                Expanded(
                  child: Row(
                    spacing: 8,
                    children: [
                      for (var col = 0; col < 3; col++)
                        Expanded(child: _buildCell(row * 3 + col)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCell(int index) {
    final mark = _board[index];
    final color = mark == Mark.o ? _orange : _blue;
    final label = mark?.name.toUpperCase();
    final enabled = mark == null && !_finished;
    return Semantics(
      key: ValueKey('cell-$index'),
      label: 'Casilla ${index + 1}, ${label ?? 'vacía'}',
      child: SizedBox.expand(
        child: TextButton(
          onPressed: enabled ? () => _play(index) : null,
          style: TextButton.styleFrom(
            backgroundColor: Colors.white,
            disabledBackgroundColor: Colors.white,
            foregroundColor: color,
            disabledForegroundColor: color,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label ?? '',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                'Tic-Tac-Toe',
                style: TextStyle(
                  color: _ink,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Horas de diversión',
                style: TextStyle(color: _muted, fontSize: 15),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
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
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({required this.mark});

  final Mark mark;

  @override
  Widget build(BuildContext context) {
    final human = mark == Mark.x;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: human ? const Color(0xFFE5EBFF) : const Color(0xFFFFF0E6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Text(
              mark.name.toUpperCase(),
              style: TextStyle(
                color: human ? _blue : _orange,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: Column(
                spacing: 1,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    human ? 'Tú' : 'Minimax',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    human ? 'Comienzas' : 'Tu rival',
                    style: TextStyle(
                      color: human ? _muted : const Color(0xFF80674F),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
