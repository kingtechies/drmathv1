import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';
import 'math.dart';
import 'buy.dart';
import 'leaderboard.dart';

const int questionsPerLevel = 5;
const int coinEarned = 50;
const int coinLost = 100;
const int maxLevel = 800099;

final List<String> bgMusics = [
  'assets/audio/game-music-loop-3-144252.mp3',
  'assets/audio/game-music-loop-6-144641.mp3',
  'assets/audio/video-game-music-loop-27629.mp3',
  'assets/audio/music-for-game-fun-kid-game-163649.mp3',
  'assets/audio/cheerful-joyful-playful-music-380550.mp3',
];

class GameScreen extends StatefulWidget {
  final int startLevel;
  const GameScreen({Key? key, this.startLevel = 1}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late int level;
  int subLevel = 1;
  int questionIndex = 0;
  int coins = 0;
  bool showSettings = false;
  bool soundOn = true;
  late AudioPlayer bgPlayer;
  late AudioPlayer fxPlayer;

  List<MathQuestion> questions = [];
  int? selectedOption;
  bool checked = false;
  bool correct = false;
  String feedback = '';
  bool showLevelUp = false;
  late SharedPreferences prefs;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initGame();
  }

  Future<void> _initGame() async {
    prefs = await SharedPreferences.getInstance();
    coins = prefs.getInt('coins') ?? 200;
    soundOn = prefs.getBool('soundOn') ?? true;
    level = widget.startLevel;
    subLevel = 1;
    questionIndex = 0;
    _loadQuestions();
    _initAudio();
  }

  Future<void> _initAudio() async {
    bgPlayer = AudioPlayer();
    fxPlayer = AudioPlayer();
    if (soundOn) {
      await bgPlayer.setLoopMode(LoopMode.all);
      await bgPlayer.setAudioSource(ConcatenatingAudioSource(
        children: bgMusics.map((file) => AudioSource.uri(Uri.parse(file))).toList(),
      ));
      bgPlayer.play();
    }
  }

  void _loadQuestions() {
    questions = MathGenerator().generateQuestionsBatch(level, subLevel, count: questionsPerLevel);
    questionIndex = 0;
    selectedOption = null;
    checked = false;
    correct = false;
    feedback = '';
    setState(() {});
  }

  void _playFx(String asset) async {
    if (!soundOn) return;
    try {
      await fxPlayer.setAsset(asset);
      fxPlayer.play();
    } catch (_) {}
  }

  String _levelInstruction() {
    return "Level $level: Solve $questionsPerLevel questions to advance. Each correct answer earns $coinEarned coins, each wrong answer loses $coinLost coins. Tap the coin to buy coins.";
  }

  void _onOptionTap(int i) {
    if (checked) return;
    setState(() => selectedOption = i);
  }

  Future<void> _checkAnswer() async {
    if (selectedOption == null) return;
    setState(() {
      checked = true;
      correct = questions[questionIndex].options[selectedOption!] == questions[questionIndex].answer;
      feedback = correct
          ? "Correct! +$coinEarned coins"
          : "Incorrect! The correct answer is ${questions[questionIndex].answer}";
    });

    if (correct) {
      _playFx('assets/audio/coin-recieved-230517.mp3');
      coins += coinEarned;
    } else {
      _playFx('assets/audio/clear-combo-4-394493.mp3');
      coins -= coinLost;
      if (coins < 0) coins = 0;
    }
    await prefs.setInt('coins', coins);

    if (coins == 0) {
      _promptBuyCoins();
    } else {
      Future.delayed(Duration(milliseconds: correct ? 800 : 1200), _nextQuestion);
    }

    // Show toast
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          feedback,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
            fontSize: 16,
          ),
        ),
        duration: const Duration(milliseconds: 1200),
        backgroundColor: correct ? Colors.green[200] : Colors.red[200],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _nextQuestion() {
    if (questionIndex + 1 < questionsPerLevel) {
      setState(() {
        questionIndex++;
        selectedOption = null;
        checked = false;
        feedback = '';
      });
    } else {
      _levelUp();
    }
  }

  void _levelUp() async {
    _playFx('assets/audio/winner-game-sound-404167.mp3');
    setState(() => showLevelUp = true);
    await Future.delayed(Duration(seconds: 2));
    setState(() {
      showLevelUp = false;
      level++;
      if (level > maxLevel) level = 1;
      _loadQuestions();
    });
  }

  void _toggleSound() async {
    soundOn = !soundOn;
    await prefs.setBool('soundOn', soundOn);
    if (soundOn) bgPlayer.play();
    else bgPlayer.pause();
    setState(() {});
  }

  void _promptBuyCoins() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => BuyScreen(
      onBought: (amount) {
        setState(() { coins += amount; prefs.setInt('coins', coins); });
        _loadQuestions();
      },
    )));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    bgPlayer.dispose();
    fxPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      bgPlayer.pause();
    } else if (state == AppLifecycleState.resumed && soundOn) {
      bgPlayer.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions.isNotEmpty ? questions[questionIndex] : null;

    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BuyScreen(
                onBought: (amount) { setState(() { coins += amount; prefs.setInt('coins', coins); }); },
              ))),
              child: Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                      SizedBox(width: 4),
                      Text(
                        "$coins",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Spacer(),
            IconButton(
              icon: Icon(soundOn ? Icons.volume_up : Icons.volume_off, color: Colors.black, size: 26),
              onPressed: _toggleSound,
              tooltip: soundOn ? "Mute" : "Unmute",
            ),
            IconButton(
              icon: Icon(Icons.pause, color: Colors.black, size: 26),
              onPressed: () => setState(() => showSettings = !showSettings),
              tooltip: "Pause / Settings",
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        child: Icon(Icons.leaderboard, color: Colors.white),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardScreen())),
        tooltip: "Leaderboard",
      ),
      body: Stack(
        children: [
          if (showLevelUp)
            Center(child: _levelUpCard()),
          if (!showLevelUp)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: q == null
                  ? Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      physics: BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _instructionCard(),
                          SizedBox(height: 16),
                          Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(22.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Question ${questionIndex + 1} of $questionsPerLevel",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    q.question,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 24),
                                  ...List.generate(q.options.length, (i) => _optionTile(q.options[i], i)),
                                  SizedBox(height: 24),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo,
                                      padding: EdgeInsets.symmetric(vertical: 14),
                                      elevation: 4,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                    ),
                                    onPressed: checked
                                        ? null
                                        : () {
                                            _playFx('assets/audio/button-394464.mp3');
                                            _checkAnswer();
                                          },
                                    child: Text(
                                      "Check",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  if (checked)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 20.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: correct ? Colors.green[100] : Colors.red[100],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        padding: EdgeInsets.all(14),
                                        child: Row(
                                          children: [
                                            Icon(
                                              correct ? Icons.check_circle : Icons.cancel,
                                              color: correct ? Colors.green : Colors.red,
                                              size: 28,
                                            ),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                feedback,
                                                style: TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          if (showSettings) _settingsDialog(),
        ],
      ),
    );
  }

  Widget _optionTile(dynamic option, int i) {
    final selected = selectedOption == i;
    return InkWell(
      onTap: () => _onOptionTap(i),
      child: Card(
        elevation: selected ? 5 : 2,
        color: selected ? Colors.indigo : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? Colors.white : Colors.indigo,
                  border: Border.all(
                    color: selected ? Colors.indigo : Colors.indigo,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 19, color: Colors.indigo)
                    : null,
              ),
              SizedBox(width: 14),
              Flexible(
                child: Text(
                  option.toString(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _instructionCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      color: Colors.indigo,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            _levelInstruction(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _levelUpCard() {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: Colors.amber[100],
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, color: Colors.amber[800], size: 52),
            SizedBox(height: 12),
            Text(
              "Level Up!",
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.amber[900],
              ),
            ),
            SizedBox(height: 12),
            Text(
              "Congratulations, you've completed level $level!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsDialog() {
    return Positioned(
      top: 72,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: Card(
          elevation: 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Text(
                  "Settings",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 18),
                Row(
                  children: [
                    Icon(
                      soundOn ? Icons.volume_up : Icons.volume_off,
                      color: Colors.indigo,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Sound",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Switch(value: soundOn, onChanged: (_) => _toggleSound()),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.monetization_on, color: Colors.amber),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Buy Coins",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      child: Text(
                        "Buy",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => BuyScreen(
                          onBought: (amount) { setState(() { coins += amount; prefs.setInt('coins', coins); }); },
                        )));
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "How to play",
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      child: Text(
                        "Help",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(
                              "How to Play",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.indigo,
                              ),
                            ),
                            content: Text(
                              _levelInstruction(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            actions: [
                              TextButton(
                                child: Text(
                                  "OK",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                                onPressed: () => Navigator.pop(ctx),
                              )
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TextButton(
                  child: Text(
                    "Close",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                  onPressed: () => setState(() => showSettings = false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

