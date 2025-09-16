import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/sound_manager.dart';
import '../core/progression_manager.dart';
import '../core/happiness_manager.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _dragonController;
  late AnimationController _buttonsController;
  late AnimationController _hudController;
  late AnimationController _breathingController;
  late AnimationController _floatingController;
  late AnimationController _sparkleController;
  late AnimationController _bubblesController;
  late AnimationController _fishController;
  late AnimationController _messageController;
  late AnimationController _quickStatsController; // New controller for QuickStats

  late Animation<double> _dragonAnimation;
  late Animation<double> _buttonsAnimation;
  late Animation<Offset> _hudSlideAnimation;
  late Animation<double> _breathingAnimation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _sparkleAnimation;
  late Animation<double> _messageAnimation;
  late Animation<double> _quickStatsAnimation; // New animation for QuickStats
  late Animation<Offset> _quickStatsSlideAnimation; // New slide animation

  bool dailyBonusAvailable = true;
  int _dragonTapCount = 0;
  bool _showLevelUpEffect = false;
  bool _showQuickStats = false; // New state for QuickStats visibility
  List<Offset> _sparklePositions = [];
  String _currentMessage = "Tap to care for your dragon!";
  bool _showMessage = true;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _playBackgroundMusic();
    _initProgression();
    _initHappinessManager();
  }

  void _initAnimations() {
    // Main entrance animations
    _dragonController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    );
    _buttonsController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _hudController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    // Message animation controller
    _messageController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );

    // QuickStats animation controller
    _quickStatsController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    // Continuous animations for life-like behavior
    _breathingController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );
    _floatingController = AnimationController(
      duration: Duration(seconds: 4),
      vsync: this,
    );
    _sparkleController = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    );

    // Animation controllers for environmental elements
    _bubblesController = AnimationController(
      duration: Duration(seconds: 8),
      vsync: this,
    );
    _fishController = AnimationController(
      duration: Duration(seconds: 10),
      vsync: this,
    );

    _dragonAnimation = CurvedAnimation(
      parent: _dragonController,
      curve: Curves.elasticOut,
    );
    _buttonsAnimation = CurvedAnimation(
      parent: _buttonsController,
      curve: Curves.easeOutBack,
    );
    _hudSlideAnimation = Tween<Offset>(
      begin: Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _hudController,
      curve: Curves.easeOutCubic,
    ));

    // Breathing animation for dragon
    _breathingAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _breathingController,
      curve: Curves.easeInOut,
    ));

    // Floating animation for dragon
    _floatingAnimation = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));

    // Sparkle animation
    _sparkleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _sparkleController,
      curve: Curves.easeOut,
    ));

    // Message animation
    _messageAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _messageController,
      curve: Curves.easeInOut,
    ));

    // QuickStats animations
    _quickStatsAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _quickStatsController,
      curve: Curves.easeOutCubic,
    ));

    _quickStatsSlideAnimation = Tween<Offset>(
      begin: Offset(1.0, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _quickStatsController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations in sequence
    _dragonController.forward();
    Future.delayed(Duration(milliseconds: 500), () {
      _hudController.forward();
    });
    Future.delayed(Duration(milliseconds: 800), () {
      _buttonsController.forward();
    });
    Future.delayed(Duration(milliseconds: 1200), () {
      _messageController.forward();
    });

    // Start continuous animations
    _breathingController.repeat(reverse: true);
    _floatingController.repeat(reverse: true);
    _bubblesController.repeat();
    _fishController.repeat();

    // Generate random sparkle positions
    _generateSparkles();
  }

  void _initHappinessManager() async {
    await HappinessManager.instance.initialize();

    // Listen to happiness manager changes
    HappinessManager.instance.addListener(() {
      if (mounted) {
        setState(() {
          _updateMessageBasedOnDragonState();
        });
      }
    });

    _updateMessageBasedOnDragonState();
  }

  void _updateMessageBasedOnDragonState() {
    final manager = HappinessManager.instance;
    final recommendations = manager.getCareRecommendations();

    if (recommendations.isNotEmpty) {
      // Use very short, simple messages
      if (recommendations.first.contains("food") ||
          recommendations.first.contains("hungry")) {
        _currentMessage = "Drago is hungry";
      } else if (recommendations.first.contains("tired") ||
          recommendations.first.contains("sleep")) {
        _currentMessage = "Drago is sleepy";
      } else if (recommendations.first.contains("play") ||
          recommendations.first.contains("bored")) {
        _currentMessage = "Drago wants to play";
      } else if (recommendations.first.contains("sick") ||
          recommendations.first.contains("health")) {
        _currentMessage = "Drago needs care";
      } else {
        _currentMessage = "Drago needs attention";
      }
    } else {
      // Simple positive messages
      final positiveMessages = [
        "Drago feels good",
        "Drago is happy",
        "Drago loves you",
        "Drago is content",
        "Drago is playful"
      ];
      _currentMessage =
      positiveMessages[math.Random().nextInt(positiveMessages.length)];
    }

    // Animate message change
    _messageController.reverse().then((_) {
      setState(() {});
      _messageController.forward();
    });
  }

  void _generateSparkles() {
    _sparklePositions.clear();
    for (int i = 0; i < 8; i++) {
      _sparklePositions.add(Offset(
        math.Random().nextDouble() * 300 - 150,
        math.Random().nextDouble() * 300 - 150,
      ));
    }
  }

  void _initProgression() async {
    await ProgressionManager.instance.initialize();
    setState(() {});
  }

  void _playBackgroundMusic() async {
    await SoundManager.instance.playContextualMusic('home');
  }

  @override
  void dispose() {
    _dragonController.dispose();
    _buttonsController.dispose();
    _hudController.dispose();
    _breathingController.dispose();
    _floatingController.dispose();
    _sparkleController.dispose();
    _bubblesController.dispose();
    _fishController.dispose();
    _messageController.dispose();
    _quickStatsController.dispose(); // Dispose new controller
    super.dispose();
  }

  void _onNavigate(String routeName) async {
    await SoundManager.instance.playButtonSound();
    Navigator.pushNamed(context, routeName);
  }

  void _toggleQuickStats() {
    setState(() {
      _showQuickStats = !_showQuickStats;
    });

    if (_showQuickStats) {
      _quickStatsController.forward();
    } else {
      _quickStatsController.reverse();
    }
  }

  void _onDragonTap() async {
    setState(() {
      _dragonTapCount++;
    });

    // Toggle QuickStats visibility
    _toggleQuickStats();

    // Interact with happiness manager
    final result = await HappinessManager.instance.petDragon();

    // Different responses based on tap count
    if (_dragonTapCount % 10 == 0) {
      await SoundManager.instance.playMagicSound();
      _showSpecialEffect();
      _showEncouragementMessage("Amazing! Your dragon feels so loved!");
    } else if (_dragonTapCount % 5 == 0) {
      await SoundManager.instance.playGemSound();
      _showSparkleEffect();
      _showEncouragementMessage(result.message);
    } else {
      await SoundManager.instance.playHappySound();
      _showEncouragementMessage(result.message);
    }

    // Add a small bounce effect
    _dragonController.reverse().then((_) {
      _dragonController.forward();
    });

    // Update message based on dragon state
    _updateMessageBasedOnDragonState();
  }

  void _showSpecialEffect() {
    setState(() {
      _showLevelUpEffect = true;
    });

    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        _showLevelUpEffect = false;
      });
    });
  }

  void _showSparkleEffect() {
    _generateSparkles();
    _sparkleController.forward().then((_) {
      _sparkleController.reset();
    });
  }

  void _showEncouragementMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: 160, // Reduced to fix overflow
          left: 16,
          right: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  Widget _buildFloatingBubbles() {
    return AnimatedBuilder(
      animation: _bubblesController,
      builder: (context, child) {
        return Stack(
          children: List.generate(12, (index) {
            final delay = index * 0.7;
            final progress = (_bubblesController.value + delay) % 1.0;
            final size = 15.0 + (index % 4) * 8.0;
            final x = 50.0 + (index % 6) * 60.0;
            final startY = MediaQuery
                .of(context)
                .size
                .height + 50;
            final endY = -100.0;
            final currentY = startY - (progress * (startY - endY));

            return Positioned(
              left: x + math.sin(progress * 4 * math.pi) * 20,
              top: currentY,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.3 + math.sin(progress * 2 *
                      math.pi) * 0.1),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSwimmingFish() {
    return AnimatedBuilder(
      animation: _fishController,
      builder: (context, child) {
        return Stack(
          children: List.generate(6, (index) {
            final delay = index * 0.3;
            final progress = (_fishController.value + delay) % 1.0;
            final isReversed = index % 2 == 0;
            final screenWidth = MediaQuery
                .of(context)
                .size
                .width;
            final y = 100.0 + (index * 80.0);

            double x;
            if (isReversed) {
              x = screenWidth + 100 - (progress * (screenWidth + 200));
            } else {
              x = -100.0 + (progress * (screenWidth + 200));
            }

            return Positioned(
              left: x,
              top: y + math.sin(progress * 6 * math.pi) * 15,
              child: Transform.scale(
                scaleX: isReversed ? -1 : 1,
                child: GestureDetector(
                  onTap: () {
                    SoundManager.instance.playCreatureSound();
                    _showEncouragementMessage("You found a friend!");
                  },
                  child: Text(
                    ['🐠', '🐡', '🦈', '🐟', '🐙', '🦀'][index % 6],
                    style: TextStyle(fontSize: 30),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildInteractiveSeaweed() {
    return Positioned(
      left: 30,
      bottom: 200, // Adjusted to prevent overflow
      child: GestureDetector(
        onTap: () {
          SoundManager.instance.playMagicSound();
          _showSparkleEffect();
          ProgressionManager.instance.addCoins(5);
          _showEncouragementMessage("Magic seaweed! +5 coins!");
        },
        child: AnimatedBuilder(
          animation: _floatingController,
          builder: (context, child) {
            return Transform.rotate(
              angle: _floatingController.value * 0.2,
              child: Column(
                children: [
                  Text('🌿', style: TextStyle(fontSize: 40)),
                  Text('🌿', style: TextStyle(fontSize: 35)),
                  Text('🌿', style: TextStyle(fontSize: 30)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTreasureChest() {
    return Positioned(
      right: 40,
      bottom: 180, // Adjusted to prevent overflow
      child: GestureDetector(
        onTap: () async {
          await SoundManager.instance.playMagicSound();
          final reward = math.Random().nextInt(20) + 10;
          await ProgressionManager.instance.addCoins(reward);
          _showSparkleEffect();
          _showEncouragementMessage("Treasure found! +$reward coins!");

          // Disable for a moment
          setState(() {});
          Future.delayed(Duration(seconds: 3), () {
            setState(() {});
          });
        },
        child: AnimatedBuilder(
          animation: _breathingController,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + _breathingController.value * 0.1,
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.yellow.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text('💰', style: TextStyle(fontSize: 35)),
              ),
            );
          },
        ),
      ),
    );
  }

  void _onDailyBonusPressed() async {
    await SoundManager.instance.playMagicSound();

    // Give rewards through progression manager
    await ProgressionManager.instance.addCoins(50);
    await ProgressionManager.instance.addStars(5);

    setState(() {
      dailyBonusAvailable = false;
    });

    _showDailyBonusDialog();
  }

  void _onWatchAdPressed() async {
    await SoundManager.instance.playButtonSound();
    _showAdRewardDialog();
  }

  void _showDailyBonusDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                colors: AppColors.sunsetGradient,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.celebration,
                  size: 50,
                  color: AppColors.textOnPrimary,
                ),
                SizedBox(height: 10),
                Text(
                  'Daily Bonus!',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.textOnPrimary,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Amazing! You received:\n+50 Coins\n+5 Stars',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textOnPrimary,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    SoundManager.instance.playSuccessSound();
                    Navigator.of(context).pop();
                  },
                  child: Text('Awesome!'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardBackground,
                    foregroundColor: AppColors.textPrimary,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAdRewardDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.play_circle_outline, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Watch Ad', style: AppTextStyles.dialogTitle),
            ],
          ),
          content: Text(
            'Watch a fun video to earn bonus rewards for your dragon!',
            style: AppTextStyles.dialogContent,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Maybe Later'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Simulate ad completion
                ProgressionManager.instance.addCoins(25);
                SoundManager.instance.playCoinSound();
                _showEncouragementMessage("Great job! +25 coins earned!");
              },
              child: Text('Watch'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonSuccess,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          // Hide QuickStats when tapping outside
          if (_showQuickStats) {
            _toggleQuickStats();
          }
        },
        child: AnimatedBuilder(
          animation: HappinessManager.instance,
          builder: (context, child) {
            return Stack(
              children: [
                // Background Image
                _buildBackground(),

                // Floating bubbles
                _buildFloatingBubbles(),

                // Swimming fish
                _buildSwimmingFish(),

                // Interactive elements
                _buildInteractiveSeaweed(),
                _buildTreasureChest(),

                // Sparkle effects
                if (_sparkleAnimation.value > 0) _buildSparkles(),

                // Main Content
                _buildMainContent(),

                // Level up effect
                if (_showLevelUpEffect) _buildLevelUpEffect(),

                // Top HUD
                _buildTopHUD(),

                // Dragon Status Card - now animated
                _buildDragonStatusCard(),

                // Bottom Navigation
                _buildBottomNavigation(),

                // Floating Ad Button
                _buildFloatingAdButton(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Image.asset(
        'assets/images/background.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Fallback underwater theme gradient for kids
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF87CEEB), // Sky blue
                  Color(0xFF4682B4), // Steel blue
                  Color(0xFF20B2AA), // Light sea green
                  Color(0xFF3CB371), // Medium sea green
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSparkles() {
    return AnimatedBuilder(
      animation: _sparkleAnimation,
      builder: (context, child) {
        return Stack(
          children: _sparklePositions.map((position) {
            return Positioned(
              left: MediaQuery
                  .of(context)
                  .size
                  .width / 2 + position.dx,
              top: MediaQuery
                  .of(context)
                  .size
                  .height / 2 + position.dy,
              child: Opacity(
                opacity: _sparkleAnimation.value,
                child: Transform.scale(
                  scale: _sparkleAnimation.value,
                  child: Icon(
                    Icons.star,
                    color: Colors.yellow,
                    size: 20,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMainContent() {
    final manager = HappinessManager.instance;

    return Positioned.fill(
      child: Column(
        children: [
          SizedBox(height: 120), // Space for top HUD
          Expanded(
            child: Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _dragonAnimation,
                  _breathingAnimation,
                  _floatingAnimation,
                ]),
                builder: (context, child) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Dragon with enhanced interaction
                      Transform.translate(
                        offset: Offset(0, _floatingAnimation.value),
                        child: Transform.scale(
                          scale: _dragonAnimation.value *
                              _breathingAnimation.value,
                          child: GestureDetector(
                            onTap: _onDragonTap,
                            child: Container(
                              width: 220,
                              height: 220,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Dragon shadow
                                  Container(
                                    width: 200,
                                    height: 50,
                                    margin: EdgeInsets.only(top: 170),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(100),
                                    ),
                                  ),
                                  // Mood-based glow effect
                                  Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          _getMoodColor().withOpacity(0.3),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Dragon image
                                  ClipOval(
                                    child: Container(
                                      width: 180,
                                      height: 180,
                                      child: Image.asset(
                                        'assets/images/happy baby.jpg',
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error,
                                            stackTrace) {
                                          return Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: RadialGradient(
                                                colors: [
                                                  AppColors.dragonBaby,
                                                  AppColors.primary,
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.3),
                                                  blurRadius: 15,
                                                  offset: Offset(0, 8),
                                                ),
                                              ],
                                            ),
                                            child: Center(
                                              child: Text(
                                                '🐲',
                                                style: TextStyle(fontSize: 100),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      // Dynamic message with better positioning - made more concise
                      AnimatedBuilder(
                        animation: _messageAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _messageAnimation.value,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery
                                    .of(context)
                                    .size
                                    .width * 0.7, // Reduced width
                              ),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              // Reduced padding
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground.withOpacity(
                                    0.95),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: Offset(0, 5),
                                  ),
                                ],
                                border: Border.all(
                                  color: _getMoodColor().withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        manager.moodEmoji,
                                        style: TextStyle(
                                            fontSize: 18), // Reduced size
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        manager.dragonName,
                                        style: AppTextStyles.labelLarge
                                            .copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14, // Reduced size
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.touch_app,
                                        size: 14, // Reduced size
                                        color: AppColors.primary,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    _currentMessage,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 12, // Reduced size
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 140), // Reduced space for bottom navigation
        ],
      ),
    );
  }

  Color _getMoodColor() {
    switch (HappinessManager.instance.currentMood) {
      case DragonMood.happy:
      case DragonMood.excited:
      case DragonMood.playful:
        return Colors.green;
      case DragonMood.sad:
        return Colors.blue;
      case DragonMood.angry:
        return Colors.red;
      case DragonMood.tired:
      case DragonMood.sleeping:
        return Colors.purple;
      case DragonMood.hungry:
        return Colors.orange;
      case DragonMood.sick:
        return Colors.red.shade700;
      case DragonMood.loving:
        return Colors.pink;
      default:
        return AppColors.primary;
    }
  }

  Widget _buildDragonStatusCard() {
    final manager = HappinessManager.instance;

    return Positioned(
      right: 16,
      top: 180, // Adjusted position
      child: SlideTransition(
        position: _quickStatsSlideAnimation,
        child: FadeTransition(
          opacity: _quickStatsAnimation,
          child: Visibility(
            visible: _showQuickStats,
            child: Container(
              width: 110, // Reduced width
              padding: EdgeInsets.all(10), // Reduced padding
              decoration: BoxDecoration(
                color: AppColors.cardBackground.withOpacity(0.95),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: _getMoodColor().withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Quick Stats',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  SizedBox(height: 6),
                  _buildMiniStat('😊', manager.happiness, Colors.yellow),
                  _buildMiniStat('⚡', manager.energy, Colors.blue),
                  _buildMiniStat('🍎', 100 - manager.hunger, Colors.green),
                  _buildMiniStat('💖', manager.love, Colors.pink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String emoji, double value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.5), // Reduced padding
      child: Row(
        children: [
          Text(emoji, style: TextStyle(fontSize: 10)), // Reduced size
          SizedBox(width: 3),
          Expanded(
            child: Container(
              height: 5, // Reduced height
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.5),
              ),
              child: FractionallySizedBox(
                widthFactor: value / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelUpEffect() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            Colors.yellow.withOpacity(0.3),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.celebration,
              size: 100,
              color: Colors.yellow,
            ),
            SizedBox(height: 20),
            Text(
              'Amazing Care!',
              style: AppTextStyles.headline.copyWith(
                color: Colors.yellow,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              HappinessManager.instance.getRandomPositiveMessage(),
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: Colors.yellow.shade700,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHUD() {
    return SlideTransition(
      position: _hudSlideAnimation,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Resources with progression data
              Row(
                children: [
                  _buildResourceCounter(
                    icon: Icons.monetization_on,
                    color: AppColors.coins,
                    count: ProgressionManager.instance.totalCoins,
                    label: 'Coins',
                  ),
                  SizedBox(width: 12),
                  _buildResourceCounter(
                    icon: Icons.star,
                    color: AppColors.gems,
                    count: ProgressionManager.instance.totalStars,
                    label: 'Stars',
                  ),
                ],
              ),

              // Level and Daily Bonus
              Row(
                children: [
                  _buildLevelIndicator(),
                  SizedBox(width: 12),
                  _buildDailyBonusButton(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCounter({
    required IconData icon,
    required Color color,
    required int count,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withOpacity(0.95),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                count.toString(),
                style: AppTextStyles.currency.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: color.withOpacity(0.8),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_up,
            color: AppColors.textOnPrimary,
            size: 18,
          ),
          SizedBox(width: 6),
          Text(
            'Lv.${ProgressionManager.instance.currentLevel}',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textOnPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyBonusButton() {
    return GestureDetector(
      onTap: dailyBonusAvailable ? _onDailyBonusPressed : null,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dailyBonusAvailable
              ? AppColors.accent.withOpacity(0.95)
              : AppColors.textLight.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              dailyBonusAvailable ? Icons.card_giftcard : Icons.check_circle,
              color: dailyBonusAvailable
                  ? AppColors.textOnAccent
                  : AppColors.textLight,
              size: 20,
            ),
            if (dailyBonusAvailable) ...[
              SizedBox(width: 6),
              Text(
                'Bonus!',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textOnAccent,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 1),
          end: Offset.zero,
        ).animate(_buttonsAnimation),
        child: Container(
          padding: EdgeInsets.all(16), // Reduced padding
          decoration: BoxDecoration(
            color: AppColors.cardBackground.withOpacity(0.95),
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavButton(
                  icon: Icons.games,
                  label: 'Mini Games',
                  color: Colors.purple,
                  onTap: () => _onNavigate('/mini-games'),
                ),
                _buildNavButton(
                  icon: Icons.pets,
                  label: 'Dragon Care',
                  color: Colors.green,
                  onTap: () => _onNavigate('/dragon-care'),
                  isHighlighted: HappinessManager.instance.needsAttention,
                ),
                _buildNavButton(
                  customIcon: _buildShopIcon(),
                  label: 'Shop',
                  color: Colors.orange,
                  onTap: () => _onNavigate('/shop'),
                ),
                _buildNavButton(
                  icon: Icons.settings,
                  label: 'Settings',
                  color: Colors.blue,
                  onTap: () => _onNavigate('/settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShopIcon() {
    return Image.asset(
      'assets/images/shop.png',
      width: 28,
      height: 28,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.store, size: 28, color: Colors.orange);
      },
    );
  }

  Widget _buildNavButton({
    IconData? icon,
    Widget? customIcon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isHighlighted = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        // Reduced padding
        decoration: BoxDecoration(
          color: isHighlighted
              ? color.withOpacity(0.2)
              : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16), // Reduced radius
          border: Border.all(
            color: isHighlighted
                ? color.withOpacity(0.6)
                : color.withOpacity(0.3),
            width: isHighlighted ? 3 : 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                customIcon ?? Icon(
                  icon,
                  size: 26, // Reduced size
                  color: color,
                ),
                if (isHighlighted)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 4), // Reduced spacing
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: color,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                fontSize: 10, // Reduced font size
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingAdButton() {
    return Positioned(
      right: 20,
      bottom: 100, // Adjusted position to prevent overflow
      child: ScaleTransition(
        scale: _buttonsAnimation,
        child: FloatingActionButton(
          onPressed: _onWatchAdPressed,
          backgroundColor: AppColors.buttonSuccess,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow, size: 18, color: AppColors.textOnPrimary),
              // Reduced size
              Text(
                'AD',
                style: TextStyle(
                  fontSize: 9, // Reduced size
                  fontWeight: FontWeight.bold,
                  color: AppColors.textOnPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}