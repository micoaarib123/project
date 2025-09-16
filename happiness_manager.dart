// core/happiness_manager.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math' as math;
import 'sound_manager.dart';
import 'progression_manager.dart';

class HappinessManager extends ChangeNotifier {
  static final HappinessManager _instance = HappinessManager._internal();
  static HappinessManager get instance => _instance;

  HappinessManager._internal();

  // Dragon stats (0-100)
  double _happiness = 100.0;
  double _energy = 100.0;
  double _hunger = 50.0;
  double _health = 100.0;
  double _cleanliness = 100.0;
  double _love = 50.0;

  // Dragon state
  DragonMood _currentMood = DragonMood.happy;
  String _dragonName = "Drago";
  DateTime _lastInteraction = DateTime.now();
  DateTime _lastFeed = DateTime.now().subtract(Duration(hours: 2));
  DateTime _lastClean = DateTime.now().subtract(Duration(hours: 1));
  DateTime _lastPlay = DateTime.now().subtract(Duration(hours: 1));

  // Decay rates per hour
  static const double _happinessDecayRate = 2.0;
  static const double _energyDecayRate = 1.5;
  static const double _hungerIncreaseRate = 3.0;
  static const double _cleanlinessDecayRate = 1.0;

  // Timers
  Timer? _decayTimer;
  Timer? _moodUpdateTimer;

  // Getters
  double get happiness => _happiness;
  double get energy => _energy;
  double get hunger => _hunger;
  double get health => _health;
  double get cleanliness => _cleanliness;
  double get love => _love;
  DragonMood get currentMood => _currentMood;
  String get dragonName => _dragonName;
  DateTime get lastInteraction => _lastInteraction;

  // Calculated properties
  double get overallWellbeing => (_happiness + _energy + (100 - _hunger) + _health + _cleanliness + _love) / 6;

  bool get isHungry => _hunger > 70;
  bool get isTired => _energy < 30;
  bool get isDirty => _cleanliness < 40;
  bool get isSad => _happiness < 40;
  bool get needsAttention => overallWellbeing < 50;

  String get moodDescription {
    switch (_currentMood) {
      case DragonMood.happy:
        return "Feeling Happy";
      case DragonMood.sad:
        return "Feeling Sad";
      case DragonMood.excited:
        return "Very Excited!";
      case DragonMood.tired:
        return "Getting Sleepy";
      case DragonMood.hungry:
        return "Feeling Hungry";
      case DragonMood.playful:
        return "Want to Play!";
      case DragonMood.angry:
        return "A bit Grumpy";
      case DragonMood.sleeping:
        return "Sleeping Peacefully";
      case DragonMood.sick:
        return "Not Feeling Well";
      case DragonMood.loving:
        return "Feeling Loved";
    }
  }

  String get moodEmoji {
    switch (_currentMood) {
      case DragonMood.happy:
        return "😊";
      case DragonMood.sad:
        return "😢";
      case DragonMood.excited:
        return "🤩";
      case DragonMood.tired:
        return "😴";
      case DragonMood.hungry:
        return "🍽️";
      case DragonMood.playful:
        return "😄";
      case DragonMood.angry:
        return "😠";
      case DragonMood.sleeping:
        return "💤";
      case DragonMood.sick:
        return "🤒";
      case DragonMood.loving:
        return "🥰";
    }
  }

  // Initialize the happiness system
  Future<void> initialize() async {
    await _loadData();
    _startDecayTimers();
    _updateMood();
    print('HappinessManager initialized');
  }

  // Load data from SharedPreferences
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _happiness = prefs.getDouble('dragon_happiness') ?? 100.0;
      _energy = prefs.getDouble('dragon_energy') ?? 100.0;
      _hunger = prefs.getDouble('dragon_hunger') ?? 50.0;
      _health = prefs.getDouble('dragon_health') ?? 100.0;
      _cleanliness = prefs.getDouble('dragon_cleanliness') ?? 100.0;
      _love = prefs.getDouble('dragon_love') ?? 50.0;

      _dragonName = prefs.getString('dragon_name') ?? "Drago";

      // Load timestamps
      String? lastInteractionStr = prefs.getString('last_interaction');
      if (lastInteractionStr != null) {
        _lastInteraction = DateTime.parse(lastInteractionStr);
      }

      String? lastFeedStr = prefs.getString('last_feed');
      if (lastFeedStr != null) {
        _lastFeed = DateTime.parse(lastFeedStr);
      }

      String? lastCleanStr = prefs.getString('last_clean');
      if (lastCleanStr != null) {
        _lastClean = DateTime.parse(lastCleanStr);
      }

      String? lastPlayStr = prefs.getString('last_play');
      if (lastPlayStr != null) {
        _lastPlay = DateTime.parse(lastPlayStr);
      }

      // Apply time-based decay if the app was closed
      _applyTimeBasedDecay();
      _updateMood();

    } catch (e) {
      print('Error loading happiness data: $e');
    }
  }

  // Save data to SharedPreferences
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setDouble('dragon_happiness', _happiness);
      await prefs.setDouble('dragon_energy', _energy);
      await prefs.setDouble('dragon_hunger', _hunger);
      await prefs.setDouble('dragon_health', _health);
      await prefs.setDouble('dragon_cleanliness', _cleanliness);
      await prefs.setDouble('dragon_love', _love);

      await prefs.setString('dragon_name', _dragonName);
      await prefs.setString('last_interaction', _lastInteraction.toIso8601String());
      await prefs.setString('last_feed', _lastFeed.toIso8601String());
      await prefs.setString('last_clean', _lastClean.toIso8601String());
      await prefs.setString('last_play', _lastPlay.toIso8601String());

    } catch (e) {
      print('Error saving happiness data: $e');
    }
  }

  // Apply decay based on time passed since last interaction
  void _applyTimeBasedDecay() {
    final now = DateTime.now();
    final hoursSinceLastInteraction = now.difference(_lastInteraction).inHours;

    if (hoursSinceLastInteraction > 0) {
      _happiness = (_happiness - (hoursSinceLastInteraction * _happinessDecayRate)).clamp(0, 100);
      _energy = (_energy - (hoursSinceLastInteraction * _energyDecayRate)).clamp(0, 100);
      _hunger = (_hunger + (hoursSinceLastInteraction * _hungerIncreaseRate)).clamp(0, 100);
      _cleanliness = (_cleanliness - (hoursSinceLastInteraction * _cleanlinessDecayRate)).clamp(0, 100);

      // Health decreases if other stats are very low
      if (_happiness < 20 || _hunger > 90 || _cleanliness < 20) {
        _health = (_health - (hoursSinceLastInteraction * 0.5)).clamp(0, 100);
      }
    }
  }

  // Start decay timers
  void _startDecayTimers() {
    // Gradual decay every minute
    _decayTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _applyGradualDecay();
      _updateMood();
      _saveData();
      notifyListeners();
    });

    // Mood updates every 30 seconds
    _moodUpdateTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      _updateMood();
    });
  }

  // Apply gradual decay
  void _applyGradualDecay() {
    const decayAmount = 0.5; // Small amount per minute

    _happiness = (_happiness - decayAmount * 0.5).clamp(0, 100);
    _energy = (_energy - decayAmount * 0.3).clamp(0, 100);
    _hunger = (_hunger + decayAmount * 0.8).clamp(0, 100);
    _cleanliness = (_cleanliness - decayAmount * 0.2).clamp(0, 100);

    // Health is affected by other stats
    if (_happiness < 30 || _hunger > 80 || _cleanliness < 30) {
      _health = (_health - decayAmount * 0.1).clamp(0, 100);
    } else if (_happiness > 70 && _hunger < 50 && _cleanliness > 70) {
      _health = (_health + decayAmount * 0.05).clamp(0, 100);
    }
  }

  // Update dragon mood based on stats
  void _updateMood() {
    DragonMood newMood;

    if (_health < 30) {
      newMood = DragonMood.sick;
    } else if (_energy < 20) {
      newMood = DragonMood.sleeping;
    } else if (_hunger > 80) {
      newMood = DragonMood.hungry;
    } else if (_happiness < 30) {
      newMood = DragonMood.sad;
    } else if (_happiness < 50 && _cleanliness < 40) {
      newMood = DragonMood.angry;
    } else if (_love > 80 && _happiness > 70) {
      newMood = DragonMood.loving;
    } else if (_happiness > 90 && _energy > 70) {
      newMood = DragonMood.excited;
    } else if (_energy > 80 && _happiness > 60) {
      newMood = DragonMood.playful;
    } else if (_energy < 40) {
      newMood = DragonMood.tired;
    } else {
      newMood = DragonMood.happy;
    }

    if (newMood != _currentMood) {
      _currentMood = newMood;
      _playMoodSound();
      notifyListeners();
    }
  }

  // Play sound based on mood change
  void _playMoodSound() {
    switch (_currentMood) {
      case DragonMood.happy:
      case DragonMood.excited:
      case DragonMood.playful:
        SoundManager.instance.playHappySound();
        break;
      case DragonMood.sad:
        SoundManager.instance.playSadSound();
        break;
      case DragonMood.hungry:
        SoundManager.instance.playCreatureSound();
        break;
      case DragonMood.tired:
      case DragonMood.sleeping:
        SoundManager.instance.playSleepSound();
        break;
      case DragonMood.sick:
        SoundManager.instance.playErrorSound();
        break;
      case DragonMood.loving:
        SoundManager.instance.playMagicSound();
        break;
      default:
        break;
    }
  }

  // Dragon Care Actions

  Future<CareResult> feedDragon(FoodType foodType) async {
    if (_hunger <= 0) {
      return CareResult(
        success: false,
        message: "${_dragonName} is not hungry right now!",
        statChange: {},
      );
    }

    _lastFeed = DateTime.now();
    _lastInteraction = DateTime.now();

    double hungerReduction = 0;
    double happinessIncrease = 0;
    double energyIncrease = 0;
    int coinsEarned = 0;

    switch (foodType) {
      case FoodType.apple:
        hungerReduction = 15;
        happinessIncrease = 5;
        energyIncrease = 3;
        coinsEarned = 2;
        break;
      case FoodType.fish:
        hungerReduction = 25;
        happinessIncrease = 10;
        energyIncrease = 5;
        coinsEarned = 5;
        break;
      case FoodType.meat:
        hungerReduction = 35;
        happinessIncrease = 15;
        energyIncrease = 10;
        coinsEarned = 8;
        break;
      case FoodType.treat:
        hungerReduction = 10;
        happinessIncrease = 20;
        energyIncrease = 15;
        coinsEarned = 10;
        break;
    }

    _hunger = (_hunger - hungerReduction).clamp(0, 100);
    _happiness = (_happiness + happinessIncrease).clamp(0, 100);
    _energy = (_energy + energyIncrease).clamp(0, 100);
    _love = (_love + 2).clamp(0, 100);

    // Award progression
    await ProgressionManager.instance.addCoins(coinsEarned);

    _updateMood();
    await _saveData();

    SoundManager.instance.playEatSound();
    notifyListeners();

    return CareResult(
      success: true,
      message: "${_dragonName} enjoyed the ${foodType.name}! +$coinsEarned coins",
      statChange: {
        'hunger': -hungerReduction,
        'happiness': happinessIncrease,
        'energy': energyIncrease,
      },
    );
  }

  Future<CareResult> playWithDragon(PlayType playType) async {
    if (_energy < 20) {
      return CareResult(
        success: false,
        message: "${_dragonName} is too tired to play right now!",
        statChange: {},
      );
    }

    _lastPlay = DateTime.now();
    _lastInteraction = DateTime.now();

    double happinessIncrease = 0;
    double energyDecrease = 0;
    double loveIncrease = 0;
    int coinsEarned = 0;

    switch (playType) {
      case PlayType.ball:
        happinessIncrease = 15;
        energyDecrease = 10;
        loveIncrease = 5;
        coinsEarned = 5;
        break;
      case PlayType.flyAround:
        happinessIncrease = 20;
        energyDecrease = 15;
        loveIncrease = 8;
        coinsEarned = 8;
        break;
      case PlayType.treasure:
        happinessIncrease = 25;
        energyDecrease = 12;
        loveIncrease = 10;
        coinsEarned = 12;
        break;
      case PlayType.cuddle:
        happinessIncrease = 10;
        energyDecrease = 5;
        loveIncrease = 15;
        coinsEarned = 3;
        break;
    }

    _happiness = (_happiness + happinessIncrease).clamp(0, 100);
    _energy = (_energy - energyDecrease).clamp(0, 100);
    _love = (_love + loveIncrease).clamp(0, 100);

    // Award progression
    await ProgressionManager.instance.addCoins(coinsEarned);

    _updateMood();
    await _saveData();

    SoundManager.instance.playHappySound();
    notifyListeners();

    return CareResult(
      success: true,
      message: "${_dragonName} had fun ${playType.name}! +$coinsEarned coins",
      statChange: {
        'happiness': happinessIncrease,
        'energy': -energyDecrease,
        'love': loveIncrease,
      },
    );
  }

  Future<CareResult> cleanDragon() async {
    if (_cleanliness > 90) {
      return CareResult(
        success: false,
        message: "${_dragonName} is already very clean!",
        statChange: {},
      );
    }

    _lastClean = DateTime.now();
    _lastInteraction = DateTime.now();

    _cleanliness = (_cleanliness + 40).clamp(0, 100);
    _happiness = (_happiness + 10).clamp(0, 100);
    _health = (_health + 5).clamp(0, 100);
    _love = (_love + 3).clamp(0, 100);

    // Award progression
    await ProgressionManager.instance.addCoins(5);

    _updateMood();
    await _saveData();

    SoundManager.instance.playMagicSound();
    notifyListeners();

    return CareResult(
      success: true,
      message: "${_dragonName} feels fresh and clean! +5 coins",
      statChange: {
        'cleanliness': 40,
        'happiness': 10,
        'health': 5,
      },
    );
  }

  Future<CareResult> letDragonRest() async {
    _lastInteraction = DateTime.now();

    _energy = (_energy + 50).clamp(0, 100);
    _happiness = (_happiness + 5).clamp(0, 100);
    _health = (_health + 10).clamp(0, 100);

    // Award progression
    await ProgressionManager.instance.addCoins(3);

    _updateMood();
    await _saveData();

    SoundManager.instance.playSleepSound();
    notifyListeners();

    return CareResult(
      success: true,
      message: "${_dragonName} had a nice rest! +3 coins",
      statChange: {
        'energy': 50,
        'happiness': 5,
        'health': 10,
      },
    );
  }

  // Pet the dragon (simple interaction)
  Future<CareResult> petDragon() async {
    _lastInteraction = DateTime.now();

    _happiness = (_happiness + 5).clamp(0, 100);
    _love = (_love + 8).clamp(0, 100);

    // Award progression
    await ProgressionManager.instance.addCoins(2);

    _updateMood();
    await _saveData();

    SoundManager.instance.playHappySound();
    notifyListeners();

    return CareResult(
      success: true,
      message: "${_dragonName} loves your attention! +2 coins",
      statChange: {
        'happiness': 5,
        'love': 8,
      },
    );
  }

  // Set dragon name
  Future<void> setDragonName(String name) async {
    if (name.trim().isNotEmpty && name.length <= 20) {
      _dragonName = name.trim();
      await _saveData();
      notifyListeners();
    }
  }

  // Get care recommendations
  List<String> getCareRecommendations() {
    List<String> recommendations = [];

    if (_hunger > 70) {
      recommendations.add("${_dragonName} is getting hungry! Give them some food.");
    }
    if (_energy < 30) {
      recommendations.add("${_dragonName} looks tired. Let them rest for a while.");
    }
    if (_cleanliness < 40) {
      recommendations.add("${_dragonName} needs a bath! Time for some cleaning.");
    }
    if (_happiness < 50) {
      recommendations.add("${_dragonName} seems sad. Try playing with them!");
    }
    if (_love < 30) {
      recommendations.add("${_dragonName} wants more attention. Give them some pets!");
    }
    if (_health < 50) {
      recommendations.add("${_dragonName} isn't feeling well. Take better care of them!");
    }

    if (recommendations.isEmpty) {
      recommendations.add("${_dragonName} is doing great! Keep up the good care!");
    }

    return recommendations;
  }

  // Get random positive message
  String getRandomPositiveMessage() {
    final messages = [
      "You're such a great dragon parent!",
      "${_dragonName} is so lucky to have you!",
      "Your dragon loves spending time with you!",
      "Keep up the amazing care!",
      "You and ${_dragonName} make a perfect team!",
      "Your dragon is growing stronger every day!",
      "${_dragonName} trusts you completely!",
      "You're doing an incredible job caring for ${_dragonName}!",
    ];

    return messages[math.Random().nextInt(messages.length)];
  }

  // Reset happiness system (for testing)
  Future<void> reset() async {
    _happiness = 100.0;
    _energy = 100.0;
    _hunger = 50.0;
    _health = 100.0;
    _cleanliness = 100.0;
    _love = 50.0;
    _dragonName = "Drago";
    _currentMood = DragonMood.happy;
    _lastInteraction = DateTime.now();
    _lastFeed = DateTime.now();
    _lastClean = DateTime.now();
    _lastPlay = DateTime.now();

    await _saveData();
    notifyListeners();
  }

  // Dispose
  void dispose() {
    _decayTimer?.cancel();
    _moodUpdateTimer?.cancel();
    super.dispose();
  }
}

// Enums and Classes

enum DragonMood {
  happy,
  sad,
  excited,
  tired,
  hungry,
  playful,
  angry,
  sleeping,
  sick,
  loving,
}

enum FoodType {
  apple,
  fish,
  meat,
  treat,
}

enum PlayType {
  ball,
  flyAround,
  treasure,
  cuddle,
}

class CareResult {
  final bool success;
  final String message;
  final Map<String, double> statChange;

  CareResult({
    required this.success,
    required this.message,
    required this.statChange,
  });
}

// Extension methods for enums
extension FoodTypeExtension on FoodType {
  String get name {
    switch (this) {
      case FoodType.apple:
        return 'apple';
      case FoodType.fish:
        return 'fish';
      case FoodType.meat:
        return 'meat';
      case FoodType.treat:
        return 'treat';
    }
  }

  String get emoji {
    switch (this) {
      case FoodType.apple:
        return '🍎';
      case FoodType.fish:
        return '🐟';
      case FoodType.meat:
        return '🥩';
      case FoodType.treat:
        return '🍭';
    }
  }
}

extension PlayTypeExtension on PlayType {
  String get name {
    switch (this) {
      case PlayType.ball:
        return 'playing with ball';
      case PlayType.flyAround:
        return 'flying around';
      case PlayType.treasure:
        return 'treasure hunting';
      case PlayType.cuddle:
        return 'cuddling';
    }
  }

  String get emoji {
    switch (this) {
      case PlayType.ball:
        return '⚽';
      case PlayType.flyAround:
        return '✈️';
      case PlayType.treasure:
        return '💎';
      case PlayType.cuddle:
        return '🤗';
    }
  }
}