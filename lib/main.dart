import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const HandCricketApp());
}

class HandCricketApp extends StatelessWidget {
  const HandCricketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hand Cricket',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum GameStage {
  welcome,
  tossChoice,
  tossResult,
  chooseBatOrBowl,
  userBattingFirst,
  userBowlingFirst,
  inningsBreak,
  userChasing,
  computerChasing,
  result,
  rules,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Random _random = Random();
  GameStage _stage = GameStage.welcome;

  int _userTotal = 0;
  int _computerTotal = 0;

  int _target = 0;
  bool _userBatsFirst = true;

  String _message = '';
  String _tossMessage = '';
  int? _lastUserNumber;
  int? _lastComputerNumber;

  // Utility: generate random 1–6 like dieset in Python.
  int _rollDie() => 1 + _random.nextInt(6);

  void _resetGame() {
    setState(() {
      _userTotal = 0;
      _computerTotal = 0;
      _target = 0;
      _userBatsFirst = true;
      _message = '';
      _tossMessage = '';
      _lastUserNumber = null;
      _lastComputerNumber = null;
      _stage = GameStage.welcome;
    });
  }

  // Welcome actions
  void _startGame() {
    setState(() {
      _stage = GameStage.tossChoice;
      _message = 'Choose Heads or Tails for the toss.';
    });
  }

  void _showRules() {
    setState(() {
      _stage = GameStage.rules;
    });
  }

  // Toss logic
  void _userChoosesToss(int choice) {
    // choice: 1 = heads, 2 = tails
    final int tossResult = _random.nextInt(2) + 1; // 1 or 2
    if (choice == tossResult) {
      _tossMessage = 'You won the toss!';
      _stage = GameStage.chooseBatOrBowl;
      _message = 'Choose to bat or bowl.';
    } else {
      // Computer wins toss: choose randomly bat or bowl
      bool computerBats = _random.nextBool();
      if (computerBats) {
        _tossMessage = 'Computer won the toss and chose to bat.';
        _userBatsFirst = false;
        _stage = GameStage.userBowlingFirst;
        _message = 'You are bowling now!';
      } else {
        _tossMessage = 'Computer won the toss and chose to bowl.';
        _userBatsFirst = true;
        _stage = GameStage.userBattingFirst;
        _message = 'You are batting now!';
      }
    }
    setState(() {});
  }

  void _userChoosesBatOrBowl(bool batFirst) {
    setState(() {
      _userBatsFirst = batFirst;
      if (batFirst) {
        _stage = GameStage.userBattingFirst;
        _message = 'You are batting now!';
      } else {
        _stage = GameStage.userBowlingFirst;
        _message = 'You are bowling now!';
      }
    });
  }

  // User batting (either first or chasing)
  void _userBatAction(int userNumber) {
    final int compNumber = _rollDie();
    _lastUserNumber = userNumber;
    _lastComputerNumber = compNumber;

    if (userNumber < 1 || userNumber > 6) {
      _message = 'Invalid input. Choose a number between 1 and 6.';
      setState(() {});
      return;
    }

    if (_stage == GameStage.userBattingFirst) {
      // First innings user batting
      if (userNumber == compNumber) {
        // Out
        _message = 'You are OUT! Your total: $_userTotal';
        _target = _userTotal + 1;
        _stage = GameStage.inningsBreak;
      } else {
        _userTotal += userNumber;
        _message = 'You scored $userNumber run(s). Keep going!';
      }
    } else if (_stage == GameStage.userChasing) {
      // Second innings user chasing
      if (userNumber == compNumber) {
        // Out while chasing
        _message = 'You are OUT while chasing! You scored $_userTotal.';
        _stage = GameStage.result;
      } else {
        _userTotal += userNumber;
        if (_userTotal >= _target) {
          _message = 'You chased the target!';
          _stage = GameStage.result;
        } else {
          _message =
              'You scored $userNumber run(s). Need ${_target - _userTotal} more.';
        }
      }
    }

    setState(() {});
  }

  // User bowling (either first or defending)
  void _userBowlAction(int userNumber) {
    final int compNumber = _rollDie();
    _lastUserNumber = userNumber;
    _lastComputerNumber = compNumber;

    if (userNumber < 1 || userNumber > 6) {
      _message = 'Invalid input. Choose a number between 1 and 6.';
      setState(() {});
      return;
    }

    if (_stage == GameStage.userBowlingFirst) {
      // First innings: computer batting
      if (userNumber == compNumber) {
        // Computer out
        _message = 'Computer is OUT! It scored $_computerTotal.';
        _target = _computerTotal + 1;
        _stage = GameStage.inningsBreak;
      } else {
        _computerTotal += compNumber;
        _message =
            'Computer scored $compNumber run(s). Total: $_computerTotal.';
      }
    } else if (_stage == GameStage.computerChasing) {
      // Second innings: computer chasing
      if (userNumber == compNumber) {
        // Computer out while chasing
        _message = 'Computer is OUT while chasing! It scored $_computerTotal.';
        _stage = GameStage.result;
      } else {
        _computerTotal += compNumber;
        if (_computerTotal >= _target) {
          _message = 'Computer chased the target!';
          _stage = GameStage.result;
        } else {
          _message =
              'Computer scored $compNumber run(s). Needs ${_target - _computerTotal} more.';
        }
      }
    }

    setState(() {});
  }

  // Move from innings break to second innings
  void _startSecondInnings() {
    setState(() {
      if (_userBatsFirst) {
        _stage = GameStage.computerChasing;
        _message =
            'You scored $_userTotal. Target for computer: $_target. You are bowling now.';
      } else {
        _stage = GameStage.userChasing;
        _message =
            'Computer scored $_computerTotal. Target for you: $_target. You are batting now.';
      }
    });
  }

  String _resultText() {
    if (_userTotal > _computerTotal) {
      return 'You won! 😆';
    } else if (_userTotal < _computerTotal) {
      return 'Computer won! 😆';
    } else {
      return 'Match tied! 😆';
    }
  }

  Widget _numberButtons(void Function(int) onTap) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(6, (index) {
        int n = index + 1;
        return ElevatedButton(onPressed: () => onTap(n), child: Text('$n'));
      }),
    );
  }

  Widget _buildWelcome() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '🏏 WELCOME TO HAND CRICKET 🏏',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _startGame, child: const Text('Start')),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: _showRules, child: const Text('Rules')),
      ],
    );
  }

  Widget _buildToss() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('TOSS', style: TextStyle(fontSize: 20)),
        const SizedBox(height: 8),
        const Text('Choose Heads or Tails'),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => _userChoosesToss(1),
          child: const Text('Heads'),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () => _userChoosesToss(2),
          child: const Text('Tails'),
        ),
      ],
    );
  }

  Widget _buildChooseBatOrBowl() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(_tossMessage, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 16),
        const Text('Choose to bat or bowl first:'),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => _userChoosesBatOrBowl(true),
          child: const Text('Bat'),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () => _userChoosesBatOrBowl(false),
          child: const Text('Bowl'),
        ),
      ],
    );
  }

  Widget _buildInningsScreen({
    required String title,
    required bool isUserBatting,
    required void Function(int) onNumberTap,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 12),
        if (_lastUserNumber != null && _lastComputerNumber != null)
          Text(
            'You: $_lastUserNumber | Computer: $_lastComputerNumber',
            style: const TextStyle(fontSize: 16),
          ),
        const SizedBox(height: 12),
        Text(
          'Your total: $_userTotal   |   Computer total: $_computerTotal',
          textAlign: TextAlign.center,
        ),
        if (_target > 0) ...[
          const SizedBox(height: 4),
          Text('Target: $_target'),
        ],
        const SizedBox(height: 16),
        Text(_message, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text(
          isUserBatting ? 'Choose your run (1–6):' : 'Choose your ball (1–6):',
        ),
        const SizedBox(height: 12),
        _numberButtons(onNumberTap),
      ],
    );
  }

  Widget _buildInningsBreak() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Innings Over', style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 8),
        Text(_message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _startSecondInnings,
          child: const Text('Start Second Innings'),
        ),
      ],
    );
  }

  Widget _buildResult() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Match Result',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text('Your total: $_userTotal'),
        Text('Computer total: $_computerTotal'),
        const SizedBox(height: 12),
        Text(_resultText(), style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _resetGame, child: const Text('Play Again')),
      ],
    );
  }

  Widget _buildRules() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Hand Cricket Rules',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            '1. The game is between YOU and the COMPUTER.\n'
            '2. Each player chooses a number between 1 and 6.\n'
            '3. During batting, if both numbers are the same, the batsman is OUT; otherwise, the batsman’s number is added to the total.\n'
            '4. During bowling, the same rule applies for getting OUT.\n'
            '5. First innings sets a target; second innings tries to chase that target.\n'
            '6. Higher score at the end wins; equal scores result in a tie.',
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: _resetGame, child: const Text('Back')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    switch (_stage) {
      case GameStage.welcome:
        body = _buildWelcome();
        break;
      case GameStage.tossChoice:
        body = _buildToss();
        break;
      case GameStage.tossResult:
        body = _buildToss();
        break;
      case GameStage.chooseBatOrBowl:
        body = _buildChooseBatOrBowl();
        break;
      case GameStage.userBattingFirst:
        body = _buildInningsScreen(
          title: 'You are batting (1st Innings)',
          isUserBatting: true,
          onNumberTap: _userBatAction,
        );
        break;
      case GameStage.userBowlingFirst:
        body = _buildInningsScreen(
          title: 'You are bowling (1st Innings)',
          isUserBatting: false,
          onNumberTap: _userBowlAction,
        );
        break;
      case GameStage.inningsBreak:
        body = _buildInningsBreak();
        break;
      case GameStage.userChasing:
        body = _buildInningsScreen(
          title: 'You are batting (Chasing)',
          isUserBatting: true,
          onNumberTap: _userBatAction,
        );
        break;
      case GameStage.computerChasing:
        body = _buildInningsScreen(
          title: 'You are bowling (Defending)',
          isUserBatting: false,
          onNumberTap: _userBowlAction,
        );
        break;
      case GameStage.result:
        body = _buildResult();
        break;
      case GameStage.rules:
        body = _buildRules();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hand Cricket'),
        actions: [
          IconButton(onPressed: _resetGame, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Center(child: body),
    );
  }
}
