import 'package:flutter/material.dart';

class DragonCareScreen extends StatefulWidget {
  @override
  _DragonCareScreenState createState() => _DragonCareScreenState();
}

class _DragonCareScreenState extends State<DragonCareScreen>
    with TickerProviderStateMixin {
  late AnimationController _dragonAnimationController;
  late Animation<double> _dragonPulseAnimation;
  late Animation<double> _dragonRotateAnimation;

  double happiness = 0.8;
  double energy = 0.6;
  double hunger = 0.4;
  String dragonMood = 'Happy';
  String dragonEmoji = '😊';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _updateDragonMood();
  }

  void _initAnimations() {
    _dragonAnimationController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _dragonPulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _dragonAnimationController,
      curve: Curves.easeInOut,
    ));

    _dragonRotateAnimation = Tween<double>(
      begin: -0.05,
      end: 0.05,
    ).animate(CurvedAnimation(
      parent: _dragonAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  void _updateDragonMood() {
    double averageStats = (happiness + energy + (1 - hunger)) / 3;
    setState(() {
      if (averageStats > 0.8) {
        dragonMood = 'Very Happy';
        dragonEmoji = '😍';
      } else if (averageStats > 0.6) {
        dragonMood = 'Happy';
        dragonEmoji = '😊';
      } else if (averageStats > 0.4) {
        dragonMood = 'Okay';
        dragonEmoji = '😐';
      } else if (averageStats > 0.2) {
        dragonMood = 'Sad';
        dragonEmoji = '😢';
      } else {
        dragonMood = 'Very Sad';
        dragonEmoji = '😭';
      }
    });
  }

  void _feedDragon() {
    setState(() {
      hunger = (hunger - 0.3).clamp(0.0, 1.0);
      happiness = (happiness + 0.1).clamp(0.0, 1.0);
    });
    _updateDragonMood();
    _showActionFeedback('Fed the dragon! 🍖');
  }

  void _playWithDragon() {
    setState(() {
      happiness = (happiness + 0.2).clamp(0.0, 1.0);
      energy = (energy - 0.1).clamp(0.0, 1.0);
    });
    _updateDragonMood();
    _showActionFeedback('Played with the dragon! 🎾');
  }

  void _letDragonSleep() {
    setState(() {
      energy = (energy + 0.3).clamp(0.0, 1.0);
      happiness = (happiness + 0.05).clamp(0.0, 1.0);
    });
    _updateDragonMood();
    _showActionFeedback('Dragon is well rested! 😴');
  }

  void _cleanDragon() {
    setState(() {
      happiness = (happiness + 0.15).clamp(0.0, 1.0);
    });
    _updateDragonMood();
    _showActionFeedback('Dragon is sparkling clean! ✨');
  }

  void _showActionFeedback(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    _dragonAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFB6C1), // Light pink
              Color(0xFF87CEEB), // Sky blue
              Color(0xFF98FB98), // Pale green
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildDragonDisplay(),
                      _buildStatsSection(),
                      _buildCareActions(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(Icons.arrow_back, color: Color(0xFF4A4A4A)),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                '🐲 Dragon Care',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      blurRadius: 4,
                      color: Colors.black.withOpacity(0.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 50), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildDragonDisplay() {
    return AnimatedBuilder(
      animation: _dragonAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _dragonPulseAnimation.value,
          child: Transform.rotate(
            angle: _dragonRotateAnimation.value,
            child: Container(
              margin: EdgeInsets.all(20),
              padding: EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          Color(0xFFFF6B6B),
                          Color(0xFFFF8E8E),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(60),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.3),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '🐉',
                        style: TextStyle(fontSize: 60),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Drago $dragonEmoji',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A4A4A),
                    ),
                  ),
                  Text(
                    'Feeling $dragonMood',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF666666),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dragon Stats',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF4A4A4A),
            ),
          ),
          SizedBox(height: 15),
          _buildStatBar('😊 Happiness', happiness, Colors.yellow),
          SizedBox(height: 12),
          _buildStatBar('⚡ Energy', energy, Colors.green),
          SizedBox(height: 12),
          _buildStatBar('🍖 Hunger', hunger, Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4A4A4A),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 25,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCareActions() {
    return Container(
      margin: EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Care Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _buildCareButton('🍖', 'Feed', _feedDragon)),
              SizedBox(width: 15),
              Expanded(child: _buildCareButton('🎾', 'Play', _playWithDragon)),
            ],
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildCareButton('😴', 'Sleep', _letDragonSleep)),
              SizedBox(width: 15),
              Expanded(child: _buildCareButton('✨', 'Clean', _cleanDragon)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCareButton(String emoji, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              emoji,
              style: TextStyle(fontSize: 40),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4A4A4A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}