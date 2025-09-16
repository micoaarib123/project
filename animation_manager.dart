// core/animation_manager.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/dragon_model.dart';

class AnimationManager extends ChangeNotifier {
  static final AnimationManager _instance = AnimationManager._internal();
  static AnimationManager get instance => _instance;

  AnimationManager._internal();

  // Animation controllers (will be initialized when needed)
  AnimationController? _mouthController;
  AnimationController? _blinkController;
  AnimationController? _tailWagController;
  AnimationController? _breathingController;
  AnimationController? _particleController;

  // Animation states
  bool _isBlinking = false;
  bool _isMouthOpen = false;
  bool _isTailWagging = false;
  bool _isBreathing = false;
  bool _showParticles = false;

  // Particle system state
  List<Particle> _particles = [];
  Timer? _particleTimer;
  Timer? _blinkTimer;

  // Animation values
  double _mouthScale = 1.0;
  double _blinkOpacity = 1.0;
  double _tailRotation = 0.0;
  double _breathingScale = 1.0;

  // Getters for animation values
  double get mouthScale => _mouthScale;
  double get blinkOpacity => _blinkOpacity;
  double get tailRotation => _tailRotation;
  double get breathingScale => _breathingScale;
  bool get showParticles => _showParticles;
  List<Particle> get particles => List.unmodifiable(_particles);

  /// Initialize the animation manager
  void initialize(TickerProvider vsync) {
    _initializeAnimationControllers(vsync);
    _startBlinkTimer();
    print('AnimationManager initialized');
  }

  /// Initialize all animation controllers
  void _initializeAnimationControllers(TickerProvider vsync) {
    // Mouth animation (for eating)
    _mouthController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: vsync,
    );
    _mouthController!.addListener(() {
      _mouthScale = 1.0 + (_mouthController!.value * 0.2);
      notifyListeners();
    });

    // Blink animation
    _blinkController = AnimationController(
      duration: Duration(milliseconds: 150),
      vsync: vsync,
    );
    _blinkController!.addListener(() {
      _blinkOpacity = 1.0 - _blinkController!.value;
      notifyListeners();
    });

    // Tail wag animation
    _tailWagController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: vsync,
    );
    _tailWagController!.addListener(() {
      _tailRotation = math.sin(_tailWagController!.value * 2 * math.pi) * 0.3;
      notifyListeners();
    });

    // Breathing animation (for sleeping)
    _breathingController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: vsync,
    );
    _breathingController!.addListener(() {
      _breathingScale = 1.0 + (math.sin(_breathingController!.value * 2 * math.pi) * 0.05);
      notifyListeners();
    });

    // Particle animation
    _particleController = AnimationController(
      duration: Duration(milliseconds: 3000),
      vsync: vsync,
    );
  }

  // MARK: - Dragon Animations

  /// Animate mouth opening and closing (when eating)
  Future<void> animateMouthOpenClose() async {
    if (_mouthController == null || _isMouthOpen) return;

    _isMouthOpen = true;

    // Open mouth
    await _mouthController!.forward();
    await Future.delayed(Duration(milliseconds: 200));

    // Close mouth
    await _mouthController!.reverse();

    _isMouthOpen = false;
    print('Mouth animation completed');
  }

  /// Animate blinking
  Future<void> animateBlink() async {
    if (_blinkController == null || _isBlinking) return;

    _isBlinking = true;
    await _blinkController!.forward();
    await _blinkController!.reverse();
    _isBlinking = false;
  }

  /// Start automatic blinking timer
  void _startBlinkTimer() {
    _blinkTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (math.Random().nextBool()) {
        animateBlink();
      }
    });
  }

  /// Animate tail wagging
  void animateTailWag() {
    if (_tailWagController == null) return;

    if (!_isTailWagging) {
      _isTailWagging = true;
      _tailWagController!.repeat();

      // Stop after 3 seconds
      Timer(Duration(seconds: 3), () {
        stopTailWag();
      });
    }
  }

  /// Stop tail wagging
  void stopTailWag() {
    if (_tailWagController == null || !_isTailWagging) return;

    _isTailWagging = false;
    _tailWagController!.reset();
    _tailRotation = 0.0;
    notifyListeners();
  }

  /// Animate sleep breathing
  void animateSleepBreathing() {
    if (_breathingController == null) return;

    if (!_isBreathing) {
      _isBreathing = true;
      _breathingController!.repeat();
    }
  }

  /// Stop sleep breathing
  void stopSleepBreathing() {
    if (_breathingController == null || !_isBreathing) return;

    _isBreathing = false;
    _breathingController!.reset();
    _breathingScale = 1.0;
    notifyListeners();
  }

  // MARK: - Mood-based Effects

  /// Play happy effect with hearts and sparkles
  void playHappyEffect() {
    _showParticleEffect(
      particles: _generateHeartParticles(5),
    );

    // Start tail wagging
    animateTailWag();

    print('Happy effect played');
  }

  /// Play sad effect with rain drops
  void playSadEffect() {
    _showParticleEffect(
      particles: _generateTearParticles(3),
    );

    print('Sad effect played');
  }

  /// Play magic effect with sparkles (for stage upgrades)
  void playMagicEffect() {
    _showParticleEffect(
      particles: _generateSparkleParticles(8),
    );

    print('Magic effect played');
  }

  /// Play excited effect with stars and sparkles
  void playExcitedEffect() {
    _showParticleEffect(
      particles: _generateStarParticles(6),
    );

    // Enthusiastic tail wagging
    animateTailWag();

    print('Excited effect played');
  }

  /// Play playful effect with bouncing hearts
  void playPlayfulEffect() {
    _showParticleEffect(
      particles: _generateHeartParticles(3),
    );

    // Quick tail wag
    animateTailWag();

    print('Playful effect played');
  }

  // MARK: - Particle Effects

  /// Show particle effect with given particles
  void _showParticleEffect({required List<Particle> particles}) {
    _particles.clear();
    _particles.addAll(particles);
    _showParticles = true;

    // Start particle animation
    _particleController?.forward(from: 0);

    // Clean up particles after animation
    Timer(Duration(milliseconds: 3000), () {
      _showParticles = false;
      _particles.clear();
      notifyListeners();
    });

    // Start particle update timer
    _startParticleTimer();

    notifyListeners();
  }

  /// Show specific particle effect at position
  void showParticleEffect({
    required Offset position,
    required String type,
    int count = 5,
  }) {
    List<Particle> particles;

    switch (type.toLowerCase()) {
      case 'heart':
        particles = _generateHeartParticles(count, position);
        break;
      case 'star':
        particles = _generateStarParticles(count, position);
        break;
      case 'sparkle':
        particles = _generateSparkleParticles(count, position);
        break;
      case 'tear':
        particles = _generateTearParticles(count, position);
        break;
      default:
        particles = _generateSparkleParticles(count, position);
    }

    _showParticleEffect(particles: particles);
  }

  /// Start particle update timer
  void _startParticleTimer() {
    _particleTimer?.cancel();
    _particleTimer = Timer.periodic(Duration(milliseconds: 16), (timer) {
      if (_showParticles) {
        _updateParticles();
      } else {
        timer.cancel();
      }
    });
  }

  /// Update particle positions and properties
  void _updateParticles() {
    for (var particle in _particles) {
      particle.update();
    }
    notifyListeners();
  }

  // MARK: - Particle Generators

  List<Particle> _generateHeartParticles(int count, [Offset? center]) {
    final particles = <Particle>[];
    final random = math.Random();
    final basePosition = center ?? Offset(150, 150);

    for (int i = 0; i < count; i++) {
      particles.add(Particle(
        position: basePosition + Offset(
          random.nextDouble() * 100 - 50,
          random.nextDouble() * 100 - 50,
        ),
        velocity: Offset(
          random.nextDouble() * 2 - 1,
          -random.nextDouble() * 3 - 1,
        ),
        color: Colors.pink,
        size: random.nextDouble() * 10 + 15,
        type: ParticleType.heart,
        lifetime: Duration(milliseconds: 2000 + random.nextInt(1000)),
      ));
    }

    return particles;
  }

  List<Particle> _generateStarParticles(int count, [Offset? center]) {
    final particles = <Particle>[];
    final random = math.Random();
    final basePosition = center ?? Offset(150, 150);

    for (int i = 0; i < count; i++) {
      particles.add(Particle(
        position: basePosition + Offset(
          random.nextDouble() * 80 - 40,
          random.nextDouble() * 80 - 40,
        ),
        velocity: Offset(
          random.nextDouble() * 3 - 1.5,
          -random.nextDouble() * 2 - 0.5,
        ),
        color: Colors.yellow,
        size: random.nextDouble() * 8 + 12,
        type: ParticleType.star,
        lifetime: Duration(milliseconds: 1800 + random.nextInt(800)),
      ));
    }

    return particles;
  }

  List<Particle> _generateSparkleParticles(int count, [Offset? center]) {
    final particles = <Particle>[];
    final random = math.Random();
    final basePosition = center ?? Offset(150, 150);

    for (int i = 0; i < count; i++) {
      particles.add(Particle(
        position: basePosition + Offset(
          random.nextDouble() * 120 - 60,
          random.nextDouble() * 120 - 60,
        ),
        velocity: Offset(
          random.nextDouble() * 4 - 2,
          -random.nextDouble() * 4 - 1,
        ),
        color: Color.lerp(Colors.white, Colors.cyan, random.nextDouble())!,
        size: random.nextDouble() * 6 + 8,
        type: ParticleType.sparkle,
        lifetime: Duration(milliseconds: 2500 + random.nextInt(1000)),
      ));
    }

    return particles;
  }

  List<Particle> _generateTearParticles(int count, [Offset? center]) {
    final particles = <Particle>[];
    final random = math.Random();
    final basePosition = center ?? Offset(150, 120);

    for (int i = 0; i < count; i++) {
      particles.add(Particle(
        position: basePosition + Offset(
          random.nextDouble() * 40 - 20,
          0,
        ),
        velocity: Offset(
          0,
          random.nextDouble() * 2 + 1,
        ),
        color: Colors.lightBlue,
        size: random.nextDouble() * 4 + 6,
        type: ParticleType.tear,
        lifetime: Duration(milliseconds: 1500 + random.nextInt(500)),
      ));
    }

    return particles;
  }

  // MARK: - Integration Hooks

  /// Called when dragon is fed
  void onFed() {
    animateMouthOpenClose();

    // Small sparkle effect
    Timer(Duration(milliseconds: 200), () {
      showParticleEffect(
        position: Offset(150, 150),
        type: 'sparkle',
        count: 3,
      );
    });
  }

  /// Called when dragon stage upgrades
  void onStageUpgrade() {
    playMagicEffect();

    // Extended celebration
    Timer(Duration(milliseconds: 500), () {
      playHappyEffect();
    });
  }

  /// Called when dragon mood changes
  void onMoodChange(DragonMood mood) {
    // Stop previous mood animations
    stopTailWag();
    stopSleepBreathing();

    switch (mood) {
      case DragonMood.happy:
        playHappyEffect();
        break;
      case DragonMood.sad:
        playSadEffect();
        break;
      case DragonMood.excited:
        playExcitedEffect();
        break;
      case DragonMood.tired:
      // Slow breathing animation
        animateSleepBreathing();
        break;
      case DragonMood.hungry:
      // Subtle mouth animation to show hunger
        if (math.Random().nextBool()) {
          Timer(Duration(seconds: 1), () => animateMouthOpenClose());
        }
        break;
      case DragonMood.playful:
        playPlayfulEffect();
        break;
      case DragonMood.angry:
      // Aggressive tail movement
        animateTailWag();
        break;
      case DragonMood.sleeping:
        animateSleepBreathing();
        break;
      case DragonMood.sick:
      // Slow, weak breathing
        animateSleepBreathing();
        break;
      case DragonMood.loving:
        playHappyEffect();
        // Extra heart particles
        Timer(Duration(milliseconds: 500), () {
          showParticleEffect(
            position: Offset(150, 150),
            type: 'heart',
            count: 3,
          );
        });
        break;
    }
  }

  // MARK: - Widget Helpers

  /// Animated wrapper for dragon widget
  Widget buildAnimatedDragonWidget({
    required Widget child,
    required DragonMood mood,
  }) {
    return AnimatedBuilder(
      animation: this,
      builder: (context, _) {
        return Transform.scale(
          scale: _breathingScale * _mouthScale,
          child: Transform.rotate(
            angle: _tailRotation,
            child: AnimatedOpacity(
              duration: Duration(milliseconds: 150),
              opacity: _blinkOpacity,
              child: child,
            ),
          ),
        );
      },
    );
  }

  /// Particle overlay widget
  Widget buildParticleOverlay({required Size screenSize}) {
    if (!_showParticles || _particles.isEmpty) {
      return SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: this,
      builder: (context, _) {
        return Stack(
          children: _particles.map((particle) {
            return Positioned(
              left: particle.position.dx,
              top: particle.position.dy,
              child: _buildParticleWidget(particle),
            );
          }).toList(),
        );
      },
    );
  }

  /// Build individual particle widget
  Widget _buildParticleWidget(Particle particle) {
    return AnimatedOpacity(
      duration: Duration(milliseconds: 100),
      opacity: particle.opacity,
      child: Container(
        width: particle.size,
        height: particle.size,
        decoration: BoxDecoration(
          color: particle.color.withOpacity(particle.opacity),
          shape: particle.type == ParticleType.heart
              ? BoxShape.rectangle
              : BoxShape.circle,
        ),
        child: particle.type == ParticleType.heart
            ? Icon(Icons.favorite, color: particle.color, size: particle.size)
            : particle.type == ParticleType.star
            ? Icon(Icons.star, color: particle.color, size: particle.size)
            : null,
      ),
    );
  }

  // MARK: - Cleanup

  /// Dispose of resources
  void dispose() {
    _mouthController?.dispose();
    _blinkController?.dispose();
    _tailWagController?.dispose();
    _breathingController?.dispose();
    _particleController?.dispose();

    _particleTimer?.cancel();
    _blinkTimer?.cancel();

    super.dispose();
  }
}

// MARK: - Particle System

enum ParticleType {
  heart,
  star,
  sparkle,
  tear,
}

class Particle {
  Offset position;
  Offset velocity;
  Color color;
  double size;
  ParticleType type;
  Duration lifetime;

  late DateTime _startTime;
  double opacity = 1.0;

  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.type,
    required this.lifetime,
  }) {
    _startTime = DateTime.now();
  }

  void update() {
    // Update position
    position += velocity;

    // Apply gravity for some particle types
    if (type == ParticleType.tear) {
      velocity += Offset(0, 0.1); // Gravity
    } else if (type == ParticleType.sparkle) {
      velocity *= 0.99; // Slow down sparkles over time
    }

    // Update opacity based on lifetime
    final elapsed = DateTime.now().difference(_startTime);
    final progress = elapsed.inMilliseconds / lifetime.inMilliseconds;
    opacity = (1.0 - progress).clamp(0.0, 1.0);
  }

  bool get isExpired {
    final elapsed = DateTime.now().difference(_startTime);
    return elapsed >= lifetime;
  }
}