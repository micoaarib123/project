// core/progression_manager.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class ProgressionManager extends ChangeNotifier {
  static final ProgressionManager _instance = ProgressionManager._internal();
  static ProgressionManager get instance => _instance;

  ProgressionManager._internal();

  // Core progression data
  int _totalStars = 0;
  int _totalCoins = 0;
  int _totalGamesPlayed = 0;
  int _totalScore = 0;
  int _currentLevel = 1;
  int _experiencePoints = 0;

  // Game-specific statistics
  Map<String, int> _gameStats = {
    'bubble_pop_best': 0,
    'feeding_frenzy_best': 0,
    'memory_match_best': 0,
    'dress_up_best': 0,
    'bubble_pop_plays': 0,
    'feeding_frenzy_plays': 0,
    'memory_match_plays': 0,
    'dress_up_plays': 0,
  };

  // Dragon progression
  DragonEvolutionStage _dragonStage = DragonEvolutionStage.egg;
  List<String> _unlockedAccessories = ['basic_hat', 'basic_wings'];

  // Getters
  int get totalStars => _totalStars;
  int get totalCoins => _totalCoins;
  int get totalGamesPlayed => _totalGamesPlayed;
  int get totalScore => _totalScore;
  int get currentLevel => _currentLevel;
  int get experiencePoints => _experiencePoints;
  DragonEvolutionStage get dragonStage => _dragonStage;
  List<String> get unlockedAccessories => List.unmodifiable(_unlockedAccessories);

  // Game statistics
  int getBestScore(String gameType) => _gameStats['${gameType}_best'] ?? 0;
  int getPlayCount(String gameType) => _gameStats['${gameType}_plays'] ?? 0;

  // Initialize from SharedPreferences
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      _totalStars = prefs.getInt('total_stars') ?? 0;
      _totalCoins = prefs.getInt('total_coins') ?? 0;
      _totalGamesPlayed = prefs.getInt('total_games_played') ?? 0;
      _totalScore = prefs.getInt('total_score') ?? 0;
      _currentLevel = prefs.getInt('current_level') ?? 1;
      _experiencePoints = prefs.getInt('experience_points') ?? 0;

      // Load dragon stage
      String dragonStageStr = prefs.getString('dragon_stage') ?? 'egg';
      _dragonStage = DragonEvolutionStage.values.firstWhere(
            (stage) => stage.toString().split('.').last == dragonStageStr,
        orElse: () => DragonEvolutionStage.egg,
      );

      // Load unlocked accessories
      _unlockedAccessories = prefs.getStringList('unlocked_accessories') ??
          ['basic_hat', 'basic_wings'];

      // Load game statistics
      for (String key in _gameStats.keys) {
        _gameStats[key] = prefs.getInt(key) ?? 0;
      }

      notifyListeners();
    } catch (e) {
      print('Error initializing ProgressionManager: $e');
    }
  }

  // Save all data to SharedPreferences
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('total_stars', _totalStars);
      await prefs.setInt('total_coins', _totalCoins);
      await prefs.setInt('total_games_played', _totalGamesPlayed);
      await prefs.setInt('total_score', _totalScore);
      await prefs.setInt('current_level', _currentLevel);
      await prefs.setInt('experience_points', _experiencePoints);

      await prefs.setString('dragon_stage', _dragonStage.toString().split('.').last);
      await prefs.setStringList('unlocked_accessories', _unlockedAccessories);

      // Save game statistics
      for (String key in _gameStats.keys) {
        await prefs.setInt(key, _gameStats[key]!);
      }
    } catch (e) {
      print('Error saving progression data: $e');
    }
  }

  // Add stars from game completion
  Future<void> addStars(int stars) async {
    if (stars <= 0) return;

    _totalStars += stars;
    _experiencePoints += stars;
    _checkLevelUp();
    await _saveData();
    notifyListeners();
  }

  // Add coins from game completion
  Future<void> addCoins(int coins) async {
    if (coins <= 0) return;

    _totalCoins += coins;
    await _saveData();
    notifyListeners();
  }

  // Record game completion
  Future<GameReward> completeGame({
    required String gameType,
    required int score,
    required int coinsEarned,
    int starsEarned = 0,
  }) async {
    // Update game statistics
    _totalGamesPlayed++;
    _totalScore += score;
    _gameStats['${gameType}_plays'] = (_gameStats['${gameType}_plays'] ?? 0) + 1;

    bool isNewBest = false;
    int currentBest = _gameStats['${gameType}_best'] ?? 0;
    if (score > currentBest) {
      _gameStats['${gameType}_best'] = score;
      isNewBest = true;
    }

    // Calculate star reward based on score
    int calculatedStars = starsEarned > 0 ? starsEarned : _calculateStarReward(score, gameType);

    // Add rewards
    await addStars(calculatedStars);
    await addCoins(coinsEarned);

    // Check for dragon evolution
    bool dragonEvolved = _checkDragonEvolution();

    // Check for new accessories
    List<String> newAccessories = _checkNewAccessories();

    await _saveData();
    notifyListeners();

    return GameReward(
      stars: calculatedStars,
      coins: coinsEarned,
      isNewBest: isNewBest,
      dragonEvolved: dragonEvolved,
      newAccessories: newAccessories,
      leveledUp: false, // Will be set by _checkLevelUp if applicable
    );
  }

  // Calculate star reward based on score and game type
  int _calculateStarReward(int score, String gameType) {
    switch (gameType) {
      case 'bubble_pop':
        return (score ~/ 50).clamp(1, 20); // 1-20 stars based on score
      case 'feeding_frenzy':
        return (score ~/ 40).clamp(1, 15);
      case 'memory_match':
        return (score ~/ 60).clamp(1, 25);
      case 'dress_up':
        return (score ~/ 30).clamp(1, 18);
      default:
        return (score ~/ 100).clamp(1, 10);
    }
  }

  // Check if player should level up
  void _checkLevelUp() {
    int requiredXP = _currentLevel * 100; // Each level requires more XP
    if (_experiencePoints >= requiredXP) {
      _currentLevel++;
      // Could add level-up rewards here
    }
  }

  // Check if dragon should evolve
  bool _checkDragonEvolution() {
    DragonEvolutionStage newStage = _dragonStage;

    if (_totalStars >= 500 && _dragonStage == DragonEvolutionStage.egg) {
      newStage = DragonEvolutionStage.baby;
    } else if (_totalStars >= 1500 && _dragonStage == DragonEvolutionStage.baby) {
      newStage = DragonEvolutionStage.adult;
    } else if (_totalStars >= 3000 && _dragonStage == DragonEvolutionStage.adult) {
      newStage = DragonEvolutionStage.elder;
    }

    if (newStage != _dragonStage) {
      _dragonStage = newStage;
      return true;
    }
    return false;
  }

  // Check for newly unlocked accessories
  List<String> _checkNewAccessories() {
    List<String> newAccessories = [];

    // Unlock accessories based on total stars
    Map<int, String> starUnlocks = {
      100: 'crown_hat',
      250: 'rainbow_wings',
      400: 'magic_necklace',
      700: 'fire_tail',
      1000: 'crystal_glasses',
      1500: 'golden_crown',
      2000: 'dragon_wings',
      2500: 'star_necklace',
    };

    for (var entry in starUnlocks.entries) {
      if (_totalStars >= entry.key && !_unlockedAccessories.contains(entry.value)) {
        _unlockedAccessories.add(entry.value);
        newAccessories.add(entry.value);
      }
    }

    return newAccessories;
  }

  // Spend coins on accessories or upgrades
  Future<bool> spendCoins(int amount) async {
    if (_totalCoins >= amount) {
      _totalCoins -= amount;
      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  // Reset progression (for testing or new game)
  Future<void> resetProgression() async {
    _totalStars = 0;
    _totalCoins = 0;
    _totalGamesPlayed = 0;
    _totalScore = 0;
    _currentLevel = 1;
    _experiencePoints = 0;
    _dragonStage = DragonEvolutionStage.egg;
    _unlockedAccessories = ['basic_hat', 'basic_wings'];

    for (String key in _gameStats.keys) {
      _gameStats[key] = 0;
    }

    await _saveData();
    notifyListeners();
  }

  // Get formatted display strings
  String getFormattedStars() {
    if (_totalStars < 1000) return _totalStars.toString();
    if (_totalStars < 1000000) return '${(_totalStars / 1000).toStringAsFixed(1)}K';
    return '${(_totalStars / 1000000).toStringAsFixed(1)}M';
  }

  String getFormattedCoins() {
    if (_totalCoins < 1000) return _totalCoins.toString();
    if (_totalCoins < 1000000) return '${(_totalCoins / 1000).toStringAsFixed(1)}K';
    return '${(_totalCoins / 1000000).toStringAsFixed(1)}M';
  }
}

// Dragon evolution stages
enum DragonEvolutionStage {
  egg,
  baby,
  adult,
  elder,
}

// Game completion reward data
class GameReward {
  final int stars;
  final int coins;
  final bool isNewBest;
  final bool dragonEvolved;
  final List<String> newAccessories;
  final bool leveledUp;

  GameReward({
    required this.stars,
    required this.coins,
    required this.isNewBest,
    required this.dragonEvolved,
    required this.newAccessories,
    required this.leveledUp,
  });

  bool get hasSpecialRewards => dragonEvolved || newAccessories.isNotEmpty || leveledUp;
}