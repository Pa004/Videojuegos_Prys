import 'dart:math';

enum Player { none, user, npc }

enum GameState { gameOver, active }

class MediumAIController {
  Player _currentPlayerFlag = Player.user;
  int _moveCount = 0;
  GameState _currentGameState = GameState.active;
  late List<Player> _boardState;
  late List<int> _arrayMoves;
  Player _winner = Player.none;

  static const int centerIndex = 4;

  static const List<List<int>> winningLines = <List<int>>[
    <int>[0, 1, 2],
    <int>[3, 4, 5],
    <int>[6, 7, 8],
    <int>[0, 3, 6],
    <int>[1, 4, 7],
    <int>[2, 5, 8],
    <int>[0, 4, 8],
    <int>[2, 4, 6],
  ];

  MediumAIController() {
    initializeGameData();
  }

  String get flag => _currentPlayerFlag == Player.user ? 'X' : 'O';

  set flag(String value) {
    _currentPlayerFlag = value == 'X' ? Player.user : Player.npc;
  }

  int get moveNumber => _moveCount;

  set moveNumber(int value) => _moveCount = value;

  GameState get gameControl => _currentGameState;

  set gameControl(GameState value) => _currentGameState = value;

  Player get winner => _winner;

  List<Player> get arrayMoves => _boardState;

  set arrayMoves(List<Player> value) => _boardState = value;

  void initializeGameData() {
    _arrayMoves = List<int>.filled(9, 0);
    _boardState = List<Player>.filled(9, Player.none);
    _currentPlayerFlag = Player.user;
    _moveCount = 0;
    _currentGameState = GameState.active;
    _winner = Player.none;
  }

  GameState checkWinner() {
    for (final line in winningLines) {
      final cell1 = _boardState[line[0]];
      final cell2 = _boardState[line[1]];
      final cell3 = _boardState[line[2]];

      if (cell1 != Player.none && cell1 == cell2 && cell2 == cell3) {
        _winner = cell1;
        return GameState.gameOver;
      }
    }

    if (_moveCount == 9) {
      return GameState.gameOver;
    }

    return GameState.active;
  }

  String flagForPlayer(Player player) {
    return player == Player.user ? 'X' : 'O';
  }

  void showUserMove(int index) {
    _boardState[index] = Player.user;
    _moveCount++;
    _currentPlayerFlag = Player.npc;
    _arrayMoves[index] = 1;
  }

  bool playUser(int index) {
    if (index >= 0 &&
        index < _boardState.length &&
        _boardState[index] == Player.none &&
        _currentGameState == GameState.active) {
      if (_currentPlayerFlag == Player.user) {
        showUserMove(index);
        _currentGameState = checkWinner();
        return true;
      }
    }
    return false;
  }

  int generateRandomNPCMove() {
    final random = Random();
    while (true) {
      final index = random.nextInt(9);
      if (_arrayMoves[index] == 0 && index < _arrayMoves.length) {
        return index;
      }
    }
  }

  void showNPCMove(int index) {
    _boardState[index] = Player.npc;
    _moveCount++;
    _currentPlayerFlag = Player.user;
    _arrayMoves[index] = 3;
  }

  int heuristicNumericalMethod() {
    var index = 0;
    if (_arrayMoves[0] + _arrayMoves[1] + _arrayMoves[2] == 6) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[2] == 0)
        index = 2;
      return index;
    } else if (_arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5] == 6) {
      if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[5] == 0)
        index = 5;
      return index;
    } else if (_arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8] == 6) {
      if (_arrayMoves[6] == 0)
        index = 6;
      else if (_arrayMoves[7] == 0)
        index = 7;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6] == 6) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[6] == 0)
        index = 6;
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7] == 6) {
      if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[7] == 0)
        index = 7;
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8] == 6) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[5] == 0)
        index = 5;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8] == 6) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6] == 6) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[6] == 0)
        index = 6;
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[1] + _arrayMoves[2] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[2] == 0)
        index = 2;
      return index;
    } else if (_arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5] == 2) {
      if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[5] == 0)
        index = 5;
      return index;
    } else if (_arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8] == 2) {
      if (_arrayMoves[6] == 0)
        index = 6;
      else if (_arrayMoves[7] == 0)
        index = 7;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[6] == 0)
        index = 6;
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7] == 2) {
      if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[7] == 0)
        index = 7;
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8] == 2) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[5] == 0)
        index = 5;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[8] == 0)
        index = 8;
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6] == 2) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[6] == 0)
        index = 6;
      return index;
    } else {
      return generateRandomNPCMove();
    }
  }

  void playNPC() {
    if (_currentGameState != GameState.active) {
      return;
    }

    final index = _arrayMoves[centerIndex] == 0
        ? centerIndex
        : heuristicNumericalMethod();
    showNPCMove(index);
    _currentGameState = checkWinner();
  }
}
