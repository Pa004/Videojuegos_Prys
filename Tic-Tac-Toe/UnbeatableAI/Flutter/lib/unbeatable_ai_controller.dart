import 'dart:math';

enum Player { none, user, npc }

enum GameState { gameOver, active }

class UnbeatableAIController {
  static const int centerIndex = 4;
  static const List<int> cornerIndices = <int>[0, 2, 6, 8];
  static const List<int> sideIndices = <int>[1, 3, 5, 7];
  static const int minInt = -1000000;
  static const int maxInt = 1000000;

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

  Player _currentPlayerFlag = Player.user;
  int _moveCount = 0;
  GameState _currentGameState = GameState.active;
  late List<Player> _boardState;
  int _heuristicSum = 0;
  late List<int> _arrayMoves;
  Player _winner = Player.none;

  UnbeatableAIController() {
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
    _heuristicSum = 0;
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
      _heuristicSum = _arrayMoves[0] + _arrayMoves[1] + _arrayMoves[2];
      return index;
    } else if (_arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5] == 6) {
      if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[5] == 0)
        index = 5;
      _heuristicSum = _arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5];
      return index;
    } else if (_arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8] == 6) {
      if (_arrayMoves[6] == 0)
        index = 6;
      else if (_arrayMoves[7] == 0)
        index = 7;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6] == 6) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[6] == 0)
        index = 6;
      _heuristicSum = _arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6];
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7] == 6) {
      if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[7] == 0)
        index = 7;
      _heuristicSum = _arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7];
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8] == 6) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[5] == 0)
        index = 5;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8] == 6) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6] == 6) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[6] == 0)
        index = 6;
      _heuristicSum = _arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[1] + _arrayMoves[2] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[2] == 0)
        index = 2;
      _heuristicSum = _arrayMoves[0] + _arrayMoves[1] + _arrayMoves[2];
      return index;
    } else if (_arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5] == 2) {
      if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[5] == 0)
        index = 5;
      _heuristicSum = _arrayMoves[3] + _arrayMoves[4] + _arrayMoves[5];
      return index;
    } else if (_arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8] == 2) {
      if (_arrayMoves[6] == 0)
        index = 6;
      else if (_arrayMoves[7] == 0)
        index = 7;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[6] + _arrayMoves[7] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[3] == 0)
        index = 3;
      else if (_arrayMoves[6] == 0)
        index = 6;
      _heuristicSum = _arrayMoves[0] + _arrayMoves[3] + _arrayMoves[6];
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7] == 2) {
      if (_arrayMoves[1] == 0)
        index = 1;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[7] == 0)
        index = 7;
      _heuristicSum = _arrayMoves[1] + _arrayMoves[4] + _arrayMoves[7];
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8] == 2) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[5] == 0)
        index = 5;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[2] + _arrayMoves[5] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8] == 2) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[8] == 0)
        index = 8;
      _heuristicSum = _arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8];
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6] == 2) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[4] == 0)
        index = 4;
      else if (_arrayMoves[6] == 0)
        index = 6;
      _heuristicSum = _arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6];
      return index;
    } else if (_arrayMoves[0] + _arrayMoves[4] + _arrayMoves[8] == 5) {
      if (_arrayMoves[2] == 0)
        index = 2;
      else if (_arrayMoves[6] == 0)
        index = 6;
      else
        index = generateRandomNPCMove();
      _heuristicSum = 5;
      return index;
    } else if (_arrayMoves[2] + _arrayMoves[4] + _arrayMoves[6] == 5) {
      if (_arrayMoves[0] == 0)
        index = 0;
      else if (_arrayMoves[8] == 0)
        index = 8;
      else
        index = generateRandomNPCMove();
      _heuristicSum = 5;
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[3] == 2 && _arrayMoves[0] == 0) {
      _heuristicSum = 2;
      index = cornerIndices[0];
      return index;
    } else if (_arrayMoves[1] + _arrayMoves[5] == 2 && _arrayMoves[2] == 0) {
      _heuristicSum = 2;
      index = cornerIndices[1];
      return index;
    } else if (_arrayMoves[3] + _arrayMoves[7] == 2 && _arrayMoves[6] == 0) {
      _heuristicSum = 2;
      index = cornerIndices[2];
      return index;
    } else if (_arrayMoves[5] + _arrayMoves[7] == 2 && _arrayMoves[8] == 0) {
      _heuristicSum = 2;
      index = cornerIndices[3];
      return index;
    } else {
      return generateRandomNPCMove();
    }
  }

  int getMinimaxScore(Player player, int depth) {
    for (final line in winningLines) {
      if (_boardState[line[0]] != Player.none &&
          _boardState[line[0]] == _boardState[line[1]] &&
          _boardState[line[1]] == _boardState[line[2]]) {
        return _boardState[line[0]] == Player.npc ? 10 - depth : depth - 10;
      }
    }

    var boardIsFull = true;
    for (var i = 0; i < _boardState.length; i++) {
      if (_boardState[i] == Player.none) {
        boardIsFull = false;
        break;
      }
    }

    if (boardIsFull) {
      return 0;
    }

    final maximizing = player == Player.npc;
    var bestScore = maximizing ? minInt : maxInt;
    for (var i = 0; i < _boardState.length; i++) {
      if (_boardState[i] != Player.none) {
        continue;
      }

      _boardState[i] = player;
      final score = getMinimaxScore(
        maximizing ? Player.user : Player.npc,
        depth + 1,
      );
      _boardState[i] = Player.none;

      if (maximizing) {
        bestScore = max(bestScore, score);
      } else {
        bestScore = min(bestScore, score);
      }
    }

    return bestScore;
  }

  int findBestNPCMove() {
    var bestMove = -1;
    var bestScore = minInt;
    final moveOrder = <int>[
      centerIndex,
      cornerIndices[0],
      cornerIndices[1],
      cornerIndices[2],
      cornerIndices[3],
      sideIndices[0],
      sideIndices[1],
      sideIndices[2],
      sideIndices[3],
    ];

    for (final move in moveOrder) {
      if (_boardState[move] != Player.none) {
        continue;
      }

      _boardState[move] = Player.npc;
      final score = getMinimaxScore(Player.user, 1);
      _boardState[move] = Player.none;

      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }

    return bestMove;
  }

  void playNPC() {
    if (_currentGameState != GameState.active) {
      return;
    }

    final index = findBestNPCMove();
    if (index >= 0) {
      showNPCMove(index);
      _currentGameState = checkWinner();
    }
  }
}
