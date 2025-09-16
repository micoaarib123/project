import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import '../core/sound_manager.dart';
import '../core/happiness_manager.dart';
import '../core/progression_manager.dart';
import '../core/monetization_manager.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/storage_util.dart';
import 'dart:ui';
import 'dart:math' as math;

class EnhancedMiniGamesScreen extends StatefulWidget {
  const EnhancedMiniGamesScreen({Key? key}) : super(key: key);

  @override
  State<EnhancedMiniGamesScreen> createState() => _EnhancedMiniGamesScreenState();
}

class _EnhancedMiniGamesScreenState extends State<EnhancedMiniGamesScreen>
    with TickerProviderStateMixin {

  // Animation Controllers
  late AnimationController _backgroundController;
  late AnimationController _sparkleController;
  late AnimationController _dragonController;
  late List<AnimationController> _gameCardControllers;
  late AnimationController _heartController;
  late AnimationController _coinController;
  late AnimationController _statsController;
  late AnimationController _orbController;
  late AnimationController _bounceController;

  // Animations
  late Animation<double> _backgroundAnimation;
  late Animation<double> _sparkleAnimation;
  late Animation<double> _dragonFloatAnimation;
  late Animation<double> _heartAnimation;
  late Animation<double> _coinAnimation;
  late Animation<Offset> _statsSlideAnimation;
  late Animation<double> _orbAnimation;
  late Animation<double> _bounceAnimation;

  // Game Stats
  int totalCoinsEarned = 0;
  int totalGamesPlayed = 0;
  int totalStars = 0;
  double dragonHappiness = 100.0;
  String dragonMood = "happy";
  Map<String, int> bestScores = {};

  // UI State
  bool _showHeartEffect = false;
  bool _showCoinEffect = false;
  bool _showLevelUpEffect = false;
  int _celebrationCoins = 0;
  Timer? _statsUpdateTimer;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadGameStats();
    _startStatsUpdater();
    SoundManager.instance.playContextualMusic('minigame');
  }

  void _initAnimations() {
    // Background animation - slower, more stable for children
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _backgroundAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _backgroundController,
      curve: Curves.easeInOut,
    ));

    // Sparkle animation - gentler movement for children
    _sparkleController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    _sparkleAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _sparkleController,
      curve: Curves.easeInOut,
    ));

    // Dragon floating animation - very gentle
    _dragonController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _dragonFloatAnimation = Tween<double>(
      begin: -5,
      end: 5,
    ).animate(CurvedAnimation(
      parent: _dragonController,
      curve: Curves.easeInOut,
    ));

    // Bounce animation - more subtle for children
    _bounceController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(
      begin: 0.98,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeInOut,
    ));

    // Energy orb animation - calmer
    _orbController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _orbAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _orbController,
      curve: Curves.easeInOut,
    ));

    // Stats slide-in animation
    _statsController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _statsSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _statsController,
      curve: Curves.easeOut,
    ));

    // Heart effect animation
    _heartController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _heartAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _heartController,
      curve: Curves.easeOut,
    ));

    // Coin effect animation
    _coinController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _coinAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _coinController,
      curve: Curves.easeOut,
    ));

    // Initialize game card controllers
    _gameCardControllers = List.generate(4, (index) {
      return AnimationController(
        duration: Duration(milliseconds: 600 + (index * 100)),
        vsync: this,
      );
    });

    // Start entrance animations
    _animateEntrance();
  }

  void _animateEntrance() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _statsController.forward();
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      for (int i = 0; i < _gameCardControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 150), () {
          if (mounted) _gameCardControllers[i].forward();
        });
      }
    });
  }

  void _startStatsUpdater() {
    _statsUpdateTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        _loadGameStats();
      }
    });
  }

  void _loadGameStats() async {
    final progression = ProgressionManager.instance;
    final happiness = HappinessManager.instance;
    final monetization = MonetizationManager.instance;

    setState(() {
      totalCoinsEarned = progression.totalCoins;
      totalGamesPlayed = progression.totalGamesPlayed;
      totalStars = progression.totalStars;
      dragonHappiness = happiness.happiness;
      dragonMood = happiness.currentMood.toString().split('.').last;

      bestScores = {
        'bubble': progression.getBestScore('bubble_pop'),
        'feeding': progression.getBestScore('feeding_frenzy'),
        'memory': progression.getBestScore('memory_match'),
        'dress': progression.getBestScore('dress_up'),
      };
    });
  }

  void _playGame(String gameType) async {
    SoundManager.instance.playButtonSound();
    _showGameStartEffect();

    Future.delayed(const Duration(milliseconds: 800), () async {
      String route = _getGameRoute(gameType);
      final result = await Navigator.pushNamed(context, route);

      if (result != null && result is Map<String, dynamic>) {
        await _handleGameCompletion(gameType, result);
      }

      _loadGameStats();
    });
  }

  String _getGameRoute(String gameType) {
    switch (gameType) {
      case 'bubble':
        return '/mini-game/bubble-pop';
      case 'feeding':
        return '/mini-game/feeding-frenzy';
      case 'memory':
        return '/mini-game/memory-match';
      case 'dress':
        return '/mini-game/dress-up';
      default:
        return '/mini-game/bubble-pop';
    }
  }

  Future<void> _handleGameCompletion(String gameType, Map<String, dynamic> result) async {
    final score = result['score'] ?? 0;
    final coinsEarned = result['coins'] ?? 0;
    final starsEarned = result['stars'] ?? 0;

    final gameReward = await ProgressionManager.instance.completeGame(
      gameType: gameType,
      score: score,
      coinsEarned: coinsEarned,
      starsEarned: starsEarned,
    );

    MonetizationManager.instance.onGameCompleted(
      baseCoins: coinsEarned,
      score: score,
      gameType: gameType,
    );

    if (gameReward.hasSpecialRewards) {
      _showSpecialRewardEffect(gameReward);
    } else {
      _showCoinCelebration(coinsEarned);
    }

    if (score > bestScores[gameType]!) {
      await HappinessManager.instance.petDragon();
    }
  }

  void _showGameStartEffect() {
    setState(() {
      _showHeartEffect = true;
    });

    _heartController.forward().then((_) {
      _heartController.reset();
      setState(() {
        _showHeartEffect = false;
      });
    });
  }

  void _showCoinCelebration(int coins) {
    setState(() {
      _showCoinEffect = true;
      _celebrationCoins = coins;
    });

    SoundManager.instance.playCoinSound();

    _coinController.forward().then((_) {
      _coinController.reset();
      setState(() {
        _showCoinEffect = false;
      });
    });
  }

  void _showSpecialRewardEffect(GameReward reward) {
    if (reward.dragonEvolved) {
      SoundManager.instance.playLevelUpSound();
      _showRewardDialog('Dragon Evolution!', 'Your dragon has evolved!');
    } else if (reward.newAccessories.isNotEmpty) {
      SoundManager.instance.playMagicSound();
      _showRewardDialog('New Accessories!', 'You unlocked: ${reward.newAccessories.join(', ')}');
    } else if (reward.leveledUp) {
      SoundManager.instance.playVictorySound();
      _showRewardDialog('Level Up!', 'Congratulations on reaching a new level!');
    }

    _showCoinCelebration(reward.coins);
  }

  void _showRewardDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A0F3A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Text(title, style: AppTextStyles.dialogTitle.copyWith(color: const Color(0xFFFFD700))),
          content: Text(message, style: AppTextStyles.dialogContent.copyWith(color: const Color(0xFFE8E3FF))),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text('Awesome!', style: AppTextStyles.button.copyWith(color: const Color(0xFF1A0F3A))),
            ),
          ],
        );
      },
    );
  }

  void _petDragon() async {
    if (!_showHeartEffect) {
      final result = await HappinessManager.instance.petDragon();

      setState(() {
        _showHeartEffect = true;
      });

      SoundManager.instance.playHappySound();

      _heartController.forward().then((_) {
        _heartController.reset();
        setState(() {
          _showHeartEffect = false;
        });
      });

      if (result.message.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    final isTablet = screenWidth > 600;
    final isLandscape = screenWidth > screenHeight;

    // Dynamic sizing based on screen dimensions
    final headerPadding = screenWidth < 400 ? 12.0 : 20.0;
    final cardSpacing = screenWidth < 400 ? 12.0 : 18.0;
    final sectionSpacing = screenWidth < 400 ? 20.0 : 25.0;

    // Calculate cross axis count dynamically
    final cardCrossAxisCount = _getOptimalCrossAxisCount(screenWidth, isLandscape);

    // Safe area padding
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    final safeBottomPadding = math.max(bottomPadding + 20, 30.0);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            _buildEnhancedBackground(),
            _buildGentleFloatingElements(screenSize),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildEnhancedHeader(screenWidth, headerPadding),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: screenHeight - 200, // Ensure minimum height
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth < 400 ? 12 : 16,
                          ),
                          child: Column(
                            children: [
                              SizedBox(height: sectionSpacing),
                              _buildEnhancedDragonSection(screenWidth),
                              SizedBox(height: sectionSpacing),
                              SlideTransition(
                                position: _statsSlideAnimation,
                                child: _buildEnhancedStatsSection(screenWidth),
                              ),
                              const SizedBox(height: 30),
                              _buildChildFriendlyGamesGrid(
                                  cardCrossAxisCount,
                                  cardSpacing,
                                  screenWidth,
                                  isLandscape
                              ),
                              SizedBox(height: sectionSpacing),
                              _buildEnhancedTipsSection(screenWidth),
                              SizedBox(height: safeBottomPadding),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showHeartEffect) _buildHeartEffect(),
            if (_showCoinEffect) _buildCoinEffect(),
          ],
        ),
      ),
    );
  }

  int _getOptimalCrossAxisCount(double screenWidth, bool isLandscape) {
    if (isLandscape) {
      return screenWidth > 1000 ? 4 : 3;
    }

    if (screenWidth < 350) return 1;
    if (screenWidth < 600) return 2;
    if (screenWidth < 900) return 3;
    return 4;
  }

  Widget _buildEnhancedBackground() {
    return AnimatedBuilder(
      animation: _backgroundAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0F0C29),
                const Color(0xFF24243e),
                const Color(0xFF2E1065),
                const Color(0xFF1A0F3A),
                const Color(0xFF4A1A5C),
                const Color(0xFF2D1B69),
              ],
              stops: [
                0.0 + (sin(_backgroundAnimation.value * 2 * pi) * 0.05),
                0.2 + (cos(_backgroundAnimation.value * pi) * 0.05),
                0.4 + (sin(_backgroundAnimation.value * 1.5 * pi) * 0.05),
                0.6 + (cos(_backgroundAnimation.value * 1.8 * pi) * 0.05),
                0.8 + (sin(_backgroundAnimation.value * 1.2 * pi) * 0.05),
                1.0,
              ],
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(
                  sin(_backgroundAnimation.value * 1.5 * pi) * 0.2,
                  cos(_backgroundAnimation.value * pi * 0.8) * 0.15,
                ),
                radius: 1.2,
                colors: [
                  const Color(0xFFFFD700).withOpacity(0.08),
                  Colors.transparent,
                  const Color(0xFF9370DB).withOpacity(0.03),
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGentleFloatingElements(Size screenSize) {
    return AnimatedBuilder(
      animation: _sparkleAnimation,
      builder: (context, child) {
        final elementCount = screenSize.width < 400 ? 6 : 8;
        final particleCount = screenSize.width < 400 ? 8 : 12;

        return Stack(
          children: [
            // Gentler floating emojis for children - responsive count
            ...List.generate(elementCount, (index) {
              final offset = (_sparkleAnimation.value + (index * 0.15)) % 1.0;
              final childFriendlyEmojis = ['⭐', '🌟', '💫', '✨', '🌈', '🎈', '🎀', '🦋'];
              final yOffset = sin(offset * 2 * pi + index) * 20;

              return Positioned(
                top: 80 + (index * 90) + yOffset,
                left: -60 + (offset * (screenSize.width + 120)),
                child: Transform.rotate(
                  angle: offset * pi,
                  child: Transform.scale(
                    scale: 0.8 + (index % 2) * 0.2 + (sin(offset * 4 * pi) * 0.1),
                    child: Opacity(
                      opacity: 0.7 + (sin(offset * 2 * pi) * 0.2),
                      child: Text(
                        childFriendlyEmojis[index % childFriendlyEmojis.length],
                        style: TextStyle(
                          fontSize: screenSize.width < 400 ? 24 : 32 + (index % 3) * 6,
                          shadows: [
                            Shadow(
                              color: const Color(0xFFFFD700).withOpacity(0.6),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Gentle particle system - responsive count
            ...List.generate(particleCount, (index) {
              final orbOffset = (_orbAnimation.value + (index * 0.2)) % 1.0;
              final particleColors = [
                const Color(0xFFFFD700),
                const Color(0xFF9370DB),
                const Color(0xFF50C878),
                const Color(0xFF00CED1),
              ];

              return Positioned(
                top: 120 + (index * 45) + (sin(orbOffset * 3 * pi) * 30),
                right: -30 + (cos(orbOffset * 2 * pi) * 60),
                child: Container(
                  width: screenSize.width < 400 ? 4.0 : 6 + (index % 2) * 4,
                  height: screenSize.width < 400 ? 4.0 : 6 + (index % 2) * 4,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        particleColors[index % particleColors.length],
                        particleColors[index % particleColors.length].withOpacity(0.2),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: particleColors[index % particleColors.length].withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildEnhancedHeader(double screenWidth, double padding) {
    final isSmallScreen = screenWidth < 400;
    final titleFontSize = isSmallScreen ? 20.0 : 26.0;
    final iconSize = isSmallScreen ? 20.0 : 26.0;
    final coinFontSize = isSmallScreen ? 16.0 : 20.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2D1B69).withOpacity(0.95),
            const Color(0xFF4A1A5C).withOpacity(0.9),
            const Color(0xFF1A0F3A).withOpacity(0.85),
            const Color(0xFF2E1065).withOpacity(0.9),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 25,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button - responsive size
          GestureDetector(
            onTap: () {
              SoundManager.instance.playButtonSound();
              Navigator.pop(context);
            },
            child: Container(
              padding: EdgeInsets.all(isSmallScreen ? 10 : 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFFD700),
                    const Color(0xFFB8860B),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: const Color(0xFF1A0F3A),
                size: iconSize,
              ),
            ),
          ),

          // Title - responsive and flexible
          Flexible(
            child: AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bounceAnimation.value,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: isSmallScreen ? 15 : 25,
                        vertical: isSmallScreen ? 8 : 12
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF1A0F3A).withOpacity(0.9),
                          const Color(0xFF2E1065).withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFFFD700), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Fun Games!',
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFFD700),
                          shadows: [
                            Shadow(
                              color: const Color(0xFFFFD700).withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Coins section - responsive
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 12 : 18,
                vertical: isSmallScreen ? 6 : 10
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFFD700),
                  const Color(0xFFB8860B),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withOpacity(0.5),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('💎', style: TextStyle(fontSize: isSmallScreen ? 18 : 22)),
                SizedBox(width: isSmallScreen ? 6 : 10),
                FittedBox(
                  child: Text(
                    totalCoinsEarned.toString(),
                    style: TextStyle(
                      color: const Color(0xFF1A0F3A),
                      fontSize: coinFontSize,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedDragonSection(double screenWidth) {
    final dragonSize = screenWidth < 400 ? 140.0 : 180.0;
    final innerDragonSize = screenWidth < 400 ? 110.0 : 140.0;

    return GestureDetector(
      onTap: _petDragon,
      child: AnimatedBuilder(
        animation: Listenable.merge([_dragonFloatAnimation, _bounceAnimation]),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _dragonFloatAnimation.value),
            child: Transform.scale(
              scale: _bounceAnimation.value,
              child: Container(
                width: dragonSize,
                height: dragonSize,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF2E1065).withOpacity(0.9),
                      const Color(0xFF4A1A5C).withOpacity(0.8),
                      const Color(0xFF1A0F3A).withOpacity(0.9),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: screenWidth < 400 ? 3 : 5,
                    color: const Color(0xFFFFD700),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.4),
                      blurRadius: 35,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: innerDragonSize,
                        height: innerDragonSize,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(innerDragonSize / 2),
                          child: Image.asset(
                            _getDragonImagePath(),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [
                                      const Color(0xFF50C878),
                                      const Color(0xFF228B22),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text('🐲', style: TextStyle(fontSize: screenWidth < 400 ? 50 : 70)),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: screenWidth < 400 ? 15 : 20,
                      right: screenWidth < 400 ? 15 : 20,
                      child: Container(
                        padding: EdgeInsets.all(screenWidth < 400 ? 8 : 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF2E1065),
                              const Color(0xFF1A0F3A),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFFFD700), width: screenWidth < 400 ? 2 : 3),
                        ),
                        child: Text(
                          HappinessManager.instance.moodEmoji,
                          style: TextStyle(fontSize: screenWidth < 400 ? 20 : 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _getDragonImagePath() {
    switch (dragonMood.toLowerCase()) {
      case 'happy':
        return 'assets/images/happy baby.jpg';
      case 'sad':
        return 'assets/images/sad_baby.jpg';
      case 'sleeping':
        return 'assets/images/sleeping_baby.jpg';
      default:
        return 'assets/images/idle baby.jpg';
    }
  }

  Widget _buildEnhancedStatsSection(double screenWidth) {
    final isSmallScreen = screenWidth < 400;
    final sectionPadding = isSmallScreen ? 20.0 : 25.0;

    return Container(
      padding: EdgeInsets.all(sectionPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2E1065).withOpacity(0.85),
            const Color(0xFF4A1A5C).withOpacity(0.9),
            const Color(0xFF1A0F3A).withOpacity(0.95),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFFFFD700).withOpacity(0.6),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Stats row with responsive layout
          isSmallScreen
              ? Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildEnhancedStatItem('Games', totalGamesPlayed.toString(), '🎯', const Color(0xFF50C878), screenWidth),
                  _buildEnhancedStatItem('Coins', totalCoinsEarned.toString(), '💎', const Color(0xFFFFD700), screenWidth),
                ],
              ),
              const SizedBox(height: 15),
              _buildEnhancedStatItem('Stars', totalStars.toString(), '⭐', const Color(0xFF9370DB), screenWidth),
            ],
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildEnhancedStatItem('Games', totalGamesPlayed.toString(), '🎯', const Color(0xFF50C878), screenWidth),
              _buildEnhancedStatItem('Coins', totalCoinsEarned.toString(), '💎', const Color(0xFFFFD700), screenWidth),
              _buildEnhancedStatItem('Stars', totalStars.toString(), '⭐', const Color(0xFF9370DB), screenWidth),
            ],
          ),
          SizedBox(height: isSmallScreen ? 20 : 25),
          _buildEnhancedHappinessBar(screenWidth),
        ],
      ),
    );
  }

  Widget _buildEnhancedStatItem(String label, String value, String emoji, Color color, double screenWidth) {
    final isSmallScreen = screenWidth < 400;
    final statSize = isSmallScreen ? 60.0 : 80.0;
    final emojiSize = isSmallScreen ? 24.0 : 34.0;
    final valueFontSize = isSmallScreen ? 18.0 : 22.0;
    final labelFontSize = isSmallScreen ? 11.0 : 13.0;

    return AnimatedBuilder(
      animation: _bounceAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _bounceAnimation.value * 0.95 + 0.05,
          child: Column(
            children: [
              Container(
                width: statSize,
                height: statSize,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF1A0F3A).withOpacity(0.9),
                      const Color(0xFF2E1065).withOpacity(0.8),
                      color.withOpacity(0.3),
                    ],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: emojiSize)),
                ),
              ),
              const SizedBox(height: 10),
              FittedBox(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.w900,
                    color: color,
                    shadows: [
                      Shadow(
                        color: color.withOpacity(0.5),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  color: const Color(0xFFE8E3FF),
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEnhancedHappinessBar(double screenWidth) {
    final isSmallScreen = screenWidth < 400;
    final barPadding = isSmallScreen ? 15.0 : 18.0;
    final titleFontSize = isSmallScreen ? 16.0 : 18.0;
    final barHeight = isSmallScreen ? 12.0 : 14.0;

    return Container(
      padding: EdgeInsets.all(barPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1A0F3A).withOpacity(0.8),
            const Color(0xFF2E1065).withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.5), width: 2),
      ),
      child: Column(
        children: [
          FittedBox(
            child: Text(
              'Dragon Mood: ${HappinessManager.instance.moodDescription} ${HappinessManager.instance.moodEmoji}',
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFFFD700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: barHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(barHeight / 2),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF2E1065),
                  const Color(0xFF4A1A5C),
                ],
              ),
              border: Border.all(color: const Color(0xFFFFD700).withOpacity(0.3), width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(barHeight / 2),
              child: LinearProgressIndicator(
                value: dragonHappiness / 100,
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(
                  dragonHappiness > 75
                      ? const Color(0xFF50C878)
                      : dragonHappiness > 50
                      ? const Color(0xFFFFD700)
                      : const Color(0xFFDC143C),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildFriendlyGamesGrid(int crossAxisCount, double spacing, double screenWidth, bool isLandscape) {
    final games = [
      GameData(
        'bubble',
        'Bubble Bath',
        'Pop bubbles!',
        const Color(0xFF50C878),
        'assets/images/bathroom.png',
        bestScores['bubble'] ?? 0,
        'Bath Time',
        '🛁',
      ),
      GameData(
        'feeding',
        'Yummy Treats',
        'Catch snacks!',
        const Color(0xFFDC143C),
        'assets/images/room.png',
        bestScores['feeding'] ?? 0,
        'Adventure',
        '🎁',
      ),
      GameData(
        'memory',
        'Memory Magic',
        'Match faces!',
        const Color(0xFF9370DB),
        'assets/images/room.png',
        bestScores['memory'] ?? 0,
        'Brain Game',
        '🧠',
      ),
      GameData(
        'dress',
        'Fashion Show',
        'Dress up!',
        const Color(0xFFFF1493),
        'assets/images/shop.png',
        bestScores['dress'] ?? 0,
        'Fashion',
        '👗',
      ),
    ];

    // Calculate responsive aspect ratio
    double aspectRatio = 0.9;
    if (screenWidth < 400) {
      aspectRatio = crossAxisCount == 1 ? 1.2 : 0.85;
    } else if (isLandscape) {
      aspectRatio = 0.8;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemCount: games.length,
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _gameCardControllers[index],
          builder: (context, child) {
            return Transform.scale(
              scale: _gameCardControllers[index].value,
              child: Transform.translate(
                offset: Offset(0, (1 - _gameCardControllers[index].value) * 50),
                child: Opacity(
                  opacity: _gameCardControllers[index].value,
                  child: _buildChildFriendlyGameCard(games[index], index, screenWidth),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildChildFriendlyGameCard(GameData game, int index, double screenWidth) {
    final isSmallScreen = screenWidth < 400;
    final cardRadius = isSmallScreen ? 20.0 : 25.0;
    final cardPadding = isSmallScreen ? 8.0 : 12.0;
    final titleFontSize = isSmallScreen ? 16.0 : 18.0;
    final playButtonSize = isSmallScreen ? 50.0 : 60.0;
    final playIconSize = isSmallScreen ? 28.0 : 36.0;
    final emojiOverlaySize = isSmallScreen ? 40.0 : 50.0;
    final emojiSize = isSmallScreen ? 22.0 : 28.0;

    return GestureDetector(
      onTap: () => _playGame(game.id),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cardRadius),
          boxShadow: [
            BoxShadow(
              color: game.color.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(cardRadius),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2E1065).withOpacity(0.95),
                  const Color(0xFF1A0F3A).withOpacity(0.9),
                  game.color.withOpacity(0.2),
                ],
              ),
              border: Border.all(color: game.color.withOpacity(0.6), width: 2),
            ),
            child: Column(
              children: [
                // Large image section - responsive flex
                Expanded(
                  flex: isSmallScreen ? 5 : 6,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(cardPadding),
                    child: Stack(
                      children: [
                        // Background image
                        Center(
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: game.color.withOpacity(0.4), width: 2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.asset(
                                game.backgroundImage,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        colors: [
                                          game.color.withOpacity(0.4),
                                          game.color.withOpacity(0.1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Center(
                                      child: Text(
                                        game.emoji,
                                        style: TextStyle(fontSize: isSmallScreen ? 40 : 60),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                        // Animated floating emoji overlay
                        AnimatedBuilder(
                          animation: _sparkleAnimation,
                          builder: (context, child) {
                            return Positioned(
                              top: 8 + (sin(_sparkleAnimation.value * 2 * pi + index) * 4),
                              right: 8,
                              child: Transform.scale(
                                scale: 1.0 + (sin(_sparkleAnimation.value * 3 * pi) * 0.1),
                                child: Container(
                                  width: emojiOverlaySize,
                                  height: emojiOverlaySize,
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      colors: [
                                        game.color.withOpacity(0.8),
                                        game.color.withOpacity(0.3),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFFFD700),
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: game.color.withOpacity(0.4),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      game.emoji,
                                      style: TextStyle(fontSize: emojiSize),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Bottom content section - responsive flex
                Expanded(
                  flex: isSmallScreen ? 3 : 4,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(cardPadding),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Title - responsive with flexible sizing
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              game.title,
                              style: TextStyle(
                                color: const Color(0xFFE8E3FF),
                                fontWeight: FontWeight.w900,
                                fontSize: titleFontSize,
                                shadows: [
                                  Shadow(
                                    color: const Color(0xFFFFD700),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: isSmallScreen ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),

                        // Bottom row with score and play button - responsive layout
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Best score - conditional rendering on small screens
                            if (game.bestScore > 0 && !isSmallScreen)
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFFFFD700),
                                        const Color(0xFFB8860B),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFFFD700).withOpacity(0.4),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('⭐', style: TextStyle(fontSize: 14)),
                                      const SizedBox(width: 4),
                                      FittedBox(
                                        child: Text(
                                          '${game.bestScore}',
                                          style: const TextStyle(
                                            color: Color(0xFF1A0F3A),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            if (isSmallScreen) const Spacer(),

                            // Play button - responsive size
                            Container(
                              width: playButtonSize,
                              height: playButtonSize,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    game.color,
                                    game.color.withOpacity(0.7),
                                  ],
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFFFD700), width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: game.color.withOpacity(0.5),
                                    blurRadius: 15,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: playIconSize,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedTipsSection(double screenWidth) {
    final isSmallScreen = screenWidth < 400;
    final sectionPadding = isSmallScreen ? 20.0 : 25.0;
    final titleFontSize = isSmallScreen ? 20.0 : 22.0;
    final contentFontSize = isSmallScreen ? 15.0 : 17.0;
    final iconSize = isSmallScreen ? 20.0 : 24.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sectionPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2E1065).withOpacity(0.9),
            const Color(0xFF4A1A5C).withOpacity(0.85),
            const Color(0xFF1A0F3A).withOpacity(0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF50C878).withOpacity(0.6), width: 2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFFD700),
                      const Color(0xFFB8860B),
                    ],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withOpacity(0.5),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Text('💡', style: TextStyle(fontSize: iconSize)),
              ),
              const SizedBox(width: 15),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Dragon Tips!',
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF50C878),
                      shadows: [
                        Shadow(
                          color: const Color(0xFF50C878),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 15 : 18),
          Text(
            'Play games to make your dragon happy and earn coins! Have fun!',
            style: TextStyle(
              fontSize: contentFontSize,
              color: const Color(0xFFE8E3FF),
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHeartEffect() {
    return AnimatedBuilder(
      animation: _heartAnimation,
      builder: (context, child) {
        return Stack(
          children: List.generate(8, (index) {
            final angle = (2 * pi * index) / 8;
            final radius = 60 + (30 * _heartAnimation.value);

            return Positioned(
              top: MediaQuery.of(context).size.height * 0.35 - (_heartAnimation.value * 50) + (sin(angle) * radius * 0.6),
              left: MediaQuery.of(context).size.width * 0.5 + (cos(angle) * radius * 0.8),
              child: Transform.scale(
                scale: 1.0 + (_heartAnimation.value * 0.5),
                child: Opacity(
                  opacity: (1.0 - _heartAnimation.value) * 0.9,
                  child: Text(
                    ['❤️', '💖', '💕', '💗', '💓', '💘', '💞', '💜'][index],
                    style: TextStyle(
                      fontSize: 28 + (index * 2),
                      shadows: [
                        Shadow(
                          color: const Color(0xFFFFD700).withOpacity(0.8),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildCoinEffect() {
    return AnimatedBuilder(
      animation: _coinAnimation,
      builder: (context, child) {
        return Stack(
          children: List.generate(10, (index) {
            final angle = (2 * pi * index) / 10;
            final radius = 100 * _coinAnimation.value;

            return Positioned(
              top: MediaQuery.of(context).size.height * 0.5 + (sin(angle) * radius) - (_coinAnimation.value * 70),
              left: MediaQuery.of(context).size.width * 0.5 + (cos(angle) * radius),
              child: Transform.scale(
                scale: (1.4 - _coinAnimation.value * 0.4),
                child: Transform.rotate(
                  angle: _coinAnimation.value * 4 * pi,
                  child: Opacity(
                    opacity: (1.0 - _coinAnimation.value) * 0.95,
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFD700),
                            const Color(0xFFB8860B),
                          ],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFD700), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFFD700).withOpacity(0.6),
                            blurRadius: 15,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('💎', style: TextStyle(fontSize: 24)),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  @override
  void dispose() {
    _statsUpdateTimer?.cancel();
    _backgroundController.dispose();
    _sparkleController.dispose();
    _dragonController.dispose();
    _heartController.dispose();
    _coinController.dispose();
    _statsController.dispose();
    _orbController.dispose();
    _bounceController.dispose();
    for (var controller in _gameCardControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}

// Enhanced GameData class
class GameData {
  final String id;
  final String title;
  final String description;
  final Color color;
  final String backgroundImage;
  final int bestScore;
  final String category;
  final String emoji;

  GameData(this.id,
      this.title,
      this.description,
      this.color,
      this.backgroundImage,
      this.bestScore,
      this.category,
      this.emoji,);

  String get difficultyLevel {
    if (bestScore == 0) return 'New';
    if (bestScore < 50) return 'Beginner';
    if (bestScore < 150) return 'Intermediate';
    if (bestScore < 300) return 'Advanced';
    return 'Master';
  }

  int get starRating {
    if (bestScore == 0) return 0;
    if (bestScore < 30) return 1;
    if (bestScore < 80) return 2;
    if (bestScore < 150) return 3;
    if (bestScore < 250) return 4;
    return 5;
  }

  bool get hasSpecialRewards => bestScore >= 100;
}