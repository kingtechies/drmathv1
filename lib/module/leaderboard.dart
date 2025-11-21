import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

class LeaderboardScreen extends StatefulWidget {
  final dynamic user;
  const LeaderboardScreen({Key? key, this.user}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Player> players = [];
  final List<String> nigeriaNames = [
    'Chinedu', 'Ngozi', 'Emeka', 'Amina', 'Bola', 'Tunde', 'Kemi', 'Ifeanyi', 'Uche', 'Sade', 'Gbenga', 'Funmi', 'Segun', 'Ada', 'Yemi'
  ];
  final List<String> indiaNames = [
    'Amit', 'Priya', 'Rahul', 'Sneha', 'Vikram', 'Anjali', 'Ravi', 'Neha', 'Arjun', 'Pooja', 'Suresh', 'Kiran', 'Deepak', 'Meera', 'Raj'
  ];
  final List<String> chineseNames = [
    'Wei', 'Li', 'Chen', 'Wang', 'Zhang', 'Liu', 'Yang', 'Huang', 'Zhao', 'Wu', 'Zhou', 'Xu', 'Sun', 'Ma', 'Hu'
  ];

  int leaderboardType = 0; // 0: Today, 1: All Time, 2: Monthly

  @override
  void initState() {
    super.initState();
    _generatePlayers();
    _startRealtimeUpdate();
  }

  void _startRealtimeUpdate() {
    Timer.periodic(const Duration(minutes: 1), (_) => _generatePlayers(topUpdate: true));
    Timer.periodic(const Duration(hours: 4), (_) => _generatePlayers(topUpdate: false));
  }

  void _generatePlayers({bool topUpdate = false}) {
    final now = DateTime.now();
    final rand = Random(now.millisecondsSinceEpoch + leaderboardType * 100000);
    List<Player> temp = [];

    int jephthahPos = rand.nextInt(3);

    for (int i = 0; i < 300; i++) {
      String name;
      if (i == jephthahPos) {
        name = 'Jephthah';
      } else {
        int country = rand.nextInt(3);
        if (country == 0) {
          name = nigeriaNames[rand.nextInt(nigeriaNames.length)];
        } else if (country == 1) {
          name = indiaNames[rand.nextInt(indiaNames.length)];
        } else {
          name = chineseNames[rand.nextInt(chineseNames.length)];
        }
      }
      int coins;
      if (i < 3 && topUpdate) {
        coins = 10000000 - rand.nextInt(2000000) + rand.nextInt(1200000) + i * 100000;
      } else if (i < 3 && !topUpdate) {
        coins = 10000000 - rand.nextInt(3000000) + rand.nextInt(800000) + i * 70000;
      } else {
        coins = 7000000 - rand.nextInt(3000000) + rand.nextInt(500000) + (i % 15) * 1000;
      }
      temp.add(Player(name, coins));
    }

    if (widget.user != null) {
      temp.insert(0, Player("You", widget.user.coins));
    }

    temp.sort((a, b) => b.coins.compareTo(a.coins));
    setState(() {
      players = temp;
    });
  }

  Color getRankColor(int rank) {
    if (rank == 1) return const Color(0xFFFFD700); // Gold
    if (rank == 2) return const Color(0xFFC0C0C0); // Silver
    if (rank == 3) return const Color(0xFFCD7F32); // Bronze
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final dateString = intl.DateFormat('MMM dd, yyyy – HH:mm').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text('Leaderboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.indigo)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.indigo),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'Last Update: $dateString',
              style: const TextStyle(color: Colors.indigo, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            _buildTop3Widget(),
            const SizedBox(height: 22),
            _buildLeaderboardTabs(),
            const SizedBox(height: 10),
            Expanded(
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: Colors.white,
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: ListView.builder(
                    itemCount: players.length > 50 ? 50 : players.length,
                    padding: const EdgeInsets.symmetric(vertical: 0),
                    itemBuilder: (ctx, i) => _buildPlayerRow(players[i], i + 1),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTop3Widget() {
    List<Player> topPlayers = players.take(3).toList();
    List<String> medals = ['🥈', '🥇', '🥉'];
    List<int> order = [1, 0, 2]; // Show 2nd, 1st, 3rd
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (idx) {
        int i = order[idx];
        Player p = topPlayers.length > i ? topPlayers[i] : Player("---", 0);
        Color bg = getRankColor(i + 1);
        return Card(
          elevation: 7,
          color: bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Container(
            width: 95,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Column(
              children: [
                Text(medals[idx], style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 7),
                Text(
                  p.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: i == 0 ? Colors.amber[900] : Colors.indigo,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    shadows: [const Shadow(color: Colors.black12, blurRadius: 2)],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${p.coins} coins',
                  style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLeaderboardTabs() {
    List<String> tabs = ["Today", "All Time", "Monthly"];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (i) => GestureDetector(
          onTap: () {
            setState(() {
              leaderboardType = i;
              _generatePlayers();
            });
          },
          child: Card(
            elevation: leaderboardType == i ? 4 : 0,
            color: leaderboardType == i ? Colors.indigo : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Text(
                tabs[i],
                style: TextStyle(
                  color: leaderboardType == i ? Colors.white : Colors.indigo,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerRow(Player player, int rank) {
    Color bgColor = getRankColor(rank);
    bool isUser = player.name == "You";
    bool isJephthah = player.name == "Jephthah";
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isUser ? Colors.indigo.withOpacity(0.13) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: rank <= 3 ? bgColor : Colors.indigo.withOpacity(0.08), width: rank <= 3 ? 2 : 1),
        boxShadow: rank <= 3
            ? [BoxShadow(color: bgColor.withOpacity(0.11), blurRadius: 7, spreadRadius: 1)]
            : [],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: bgColor,
            child: Text('$rank', style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              player.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isUser
                    ? Colors.indigo
                    : isJephthah
                        ? Colors.purple
                        : Colors.indigo[900],
                fontSize: 16,
              ),
            ),
          ),
          if (rank <= 3)
            const Icon(Icons.emoji_events, color: Colors.amber, size: 24),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.amber, size: 17),
                const SizedBox(width: 3),
                Text(
                  '${player.coins}',
                  style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Player {
  final String name;
  final int coins;
  Player(this.name, this.coins);
}