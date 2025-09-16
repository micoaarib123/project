// core/feeding_manager.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:math' as math;
import '../models/dragon_model.dart';
import 'happiness_manager.dart';
import 'progression_manager.dart';
import 'sound_manager.dart';
import 'animation_manager.dart';

class FeedingManager extends ChangeNotifier {
  static final FeedingManager _instance = FeedingManager._internal();
  static FeedingManager get instance => _instance;

  FeedingManager._internal();

  // Feeding state
  Map<FoodType, int> _foodInventory = {
    FoodType.apple: 5,
    FoodType.fish: 3,
    FoodType.meat: 1,
    FoodType.treat: 2,
  };

  Map<FoodType, DateTime> _lastFeedTime = {};
  int _totalFeedingCount = 0;
  int _dailyFeedingCount = 0;
  DateTime _lastFeedingDay = DateTime.now();

  // Feeding preferences and statistics
  Map<FoodType, int> _foodPreferences = {
    FoodType.apple: 50,
    FoodType.fish: 60,
    FoodType.meat: 70,
    FoodType.treat: 90,
  };

  Map<FoodType, int> _timesEaten = {
    FoodType.apple: 0,
    FoodType.fish: 0,
    FoodType.meat: 0,
    FoodType.treat: 0,
  };

  // Special feeding events
  bool _isHungryMood = false;
  Timer? _hungerTimer;
  Timer? _dailyResetTimer;

  // Feeding multipliers and bonuses
  double _happinessMultiplier = 1.0;
  double _growthMultiplier = 1.0;
  bool _hasFeedingBonus = false;
  DateTime? _bonusExpiry;

  // Getters
  Map<FoodType, int> get foodInventory => Map.unmodifiable(_foodInventory);
  int get totalFeedingCount => _totalFeedingCount;
  int get dailyFeedingCount => _dailyFeedingCount;
  bool get isHungryMood => _isHungryMood;
  Map<FoodType, int> get foodPreferences => Map.unmodifiable(_foodPreferences);
  Map<FoodType, int> get timesEaten => Map.unmodifiable(_timesEaten);
  bool get hasFeedingBonus => _hasFeedingBonus;
  DateTime? get bonusExpiry => _bonusExpiry;

  /// Initialize the feeding manager
  Future<void> initialize() async {
    await _loadData();
    _startTimers();
    print('FeedingManager initialized');
  }

  /// Load data from SharedPreferences
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load food inventory
      for (FoodType food in FoodType.values) {
        _foodInventory[food] = prefs.getInt('food_${food.name}') ?? _getDefaultFoodAmount(food);
      }

      // Load feeding statistics
      _totalFeedingCount = prefs.getInt('total_feeding_count') ?? 0;
      _dailyFeedingCount = prefs.getInt('daily_feeding_count') ?? 0;

      // Load last feeding day
      String? lastDayStr = prefs.getString('last_feeding_day');
      if (lastDayStr != null) {
        _lastFeedingDay = DateTime.parse(lastDayStr);
        _checkDailyReset();
      }

      // Load food preferences (learned from dragon's reactions)
      for (FoodType food in FoodType.values) {
        _foodPreferences[food] = prefs.getInt('food_pref_${food.name}') ?? _getDefaultPreference(food);
        _timesEaten[food] = prefs.getInt('times_eaten_${food.name}') ?? 0;
      }

      // Load multipliers and bonuses
      _happinessMultiplier = prefs.getDouble('happiness_multiplier') ?? 1.0;
      _growthMultiplier = prefs.getDouble('growth_multiplier') ?? 1.0;
      _hasFeedingBonus = prefs.getBool('has_feeding_bonus') ?? false;

      String? bonusExpiryStr = prefs.getString('bonus_expiry');
      if (bonusExpiryStr != null) {
        _bonusExpiry = DateTime.parse(bonusExpiryStr);
        if (_bonusExpiry!.isBefore(DateTime.now())) {
          _hasFeedingBonus = false;
          _bonusExpiry = null;
        }
      }

      // Load last feed times
      for (FoodType food in FoodType.values) {
        String? lastFeedStr = prefs.getString('last_feed_${food.name}');
        if (lastFeedStr != null) {
          _lastFeedTime[food] = DateTime.parse(lastFeedStr);
        }
      }

    } catch (e) {
      print('Error loading feeding data: $e');
    }
  }

  /// Save data to SharedPreferences
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save food inventory
      for (FoodType food in FoodType.values) {
        await prefs.setInt('food_${food.name}', _foodInventory[food]!);
      }

      // Save feeding statistics
      await prefs.setInt('total_feeding_count', _totalFeedingCount);
      await prefs.setInt('daily_feeding_count', _dailyFeedingCount);
      await prefs.setString('last_feeding_day', _lastFeedingDay.toIso8601String());

      // Save food preferences and times eaten
      for (FoodType food in FoodType.values) {
        await prefs.setInt('food_pref_${food.name}', _foodPreferences[food]!);
        await prefs.setInt('times_eaten_${food.name}', _timesEaten[food]!);
      }

      // Save multipliers and bonuses
      await prefs.setDouble('happiness_multiplier', _happinessMultiplier);
      await prefs.setDouble('growth_multiplier', _growthMultiplier);
      await prefs.setBool('has_feeding_bonus', _hasFeedingBonus);

      if (_bonusExpiry != null) {
        await prefs.setString('bonus_expiry', _bonusExpiry!.toIso8601String());
      }

      // Save last feed times
      for (FoodType food in FoodType.values) {
        if (_lastFeedTime[food] != null) {
          await prefs.setString('last_feed_${food.name}', _lastFeedTime[food]!.toIso8601String());
        }
      }

    } catch (e) {
      print('Error saving feeding data: $e');
    }
  }

  /// Start background timers
  void _startTimers() {
    // Hunger timer - check every 30 seconds if dragon is getting hungry
    _hungerTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      _checkHungerState();
    });

    // Daily reset timer - check every hour for day reset
    _dailyResetTimer = Timer.periodic(Duration(hours: 1), (timer) {
      _checkDailyReset();
    });
  }

  /// Check if daily feeding count should reset
  void _checkDailyReset() {
    final now = DateTime.now();
    if (now.day != _lastFeedingDay.day ||
        now.month != _lastFeedingDay.month ||
        now.year != _lastFeedingDay.year) {
      _dailyFeedingCount = 0;
      _lastFeedingDay = now;
      _saveData();
      notifyListeners();
    }
  }

  /// Check dragon hunger state and update mood
  void _checkHungerState() {
    final happiness = HappinessManager.instance.happiness;
    final hunger = HappinessManager.instance.hunger;
    final timeSinceLastFeed = DateTime.now().difference(
        HappinessManager.instance.lastInteraction
    ).inHours;

    bool shouldBeHungry = hunger > 60 || timeSinceLastFeed > 4 || happiness < 40;

    if (shouldBeHungry != _isHungryMood) {
      _isHungryMood = shouldBeHungry;
      notifyListeners();

      if (_isHungryMood) {
        // Play hungry sound occasionally
        if (math.Random().nextDouble() < 0.3) {
          SoundManager.instance.playCreatureSound();
        }
      }
    }
  }

  // MARK: - Core Feeding Logic

  /// Feed the dragon with specified food type
  Future<FeedingResult> feedDragon(FoodType foodType) async {
    // Check if we have the food
    if (!hasFoodAvailable(foodType)) {
      return FeedingResult(
        success: false,
        message: "You don't have any ${foodType.displayName} left!",
        foodUsed: foodType,
        statsChanged: {},
      );
    }

    // Check if dragon is too full (recently fed same food)
    if (_isTooRecentlyFed(foodType)) {
      return FeedingResult(
        success: false,
        message: "Dragon is still digesting the last ${foodType.displayName}!",
        foodUsed: foodType,
        statsChanged: {},
      );
    }

    // Use the food from inventory
    _foodInventory[foodType] = _foodInventory[foodType]! - 1;
    _lastFeedTime[foodType] = DateTime.now();
    _totalFeedingCount++;
    _dailyFeedingCount++;
    _timesEaten[foodType] = _timesEaten[foodType]! + 1;

    // Calculate feeding effects
    FeedingEffects effects = _calculateFeedingEffects(foodType);

    // Apply effects to dragon
    final careResult = await HappinessManager.instance.feedDragon(foodType);

    // Apply additional feeding bonuses
    if (careResult.success) {
      _applyFeedingBonuses(effects);

      // Update food preferences based on dragon's reaction
      _updateFoodPreferences(foodType, effects);

      // Trigger animations
      AnimationManager.instance.onFed();

      // Play appropriate sound
      SoundManager.instance.playEatSound();

      // Check for special events
      _checkSpecialFeedingEvents(foodType, effects);
    }

    await _saveData();
    notifyListeners();

    return FeedingResult(
      success: careResult.success,
      message: _generateFeedingMessage(foodType, effects),
      foodUsed: foodType,
      statsChanged: careResult.statChange,
      specialEffects: effects.specialEffects,
      coinsEarned: effects.coinsEarned,
      growthPoints: effects.growthPoints,
    );
  }

  /// Check if dragon was fed this food type too recently
  bool _isTooRecentlyFed(FoodType foodType) {
    DateTime? lastFeed = _lastFeedTime[foodType];
    if (lastFeed == null) return false;

    Duration cooldownTime = _getFoodCooldown(foodType);
    return DateTime.now().difference(lastFeed) < cooldownTime;
  }

  /// Get cooldown time for food type
  Duration _getFoodCooldown(FoodType foodType) {
    switch (foodType) {
      case FoodType.apple:
        return Duration(minutes: 5);  // Light snack
      case FoodType.fish:
        return Duration(minutes: 15); // Regular meal
      case FoodType.meat:
        return Duration(minutes: 30); // Heavy meal
      case FoodType.treat:
        return Duration(minutes: 45); // Special treat
    }
  }

  /// Calculate the effects of feeding specific food
  FeedingEffects _calculateFeedingEffects(FoodType foodType) {
    // Base effects for each food type
    Map<String, double> baseEffects = _getBaseFoodEffects(foodType);

    // Apply multipliers
    Map<String, double> finalEffects = {};
    for (String stat in baseEffects.keys) {
      double multiplier = stat == 'happiness' ? _happinessMultiplier : 1.0;
      if (stat == 'growth') multiplier *= _growthMultiplier;
      if (_hasFeedingBonus) multiplier *= 1.5;

      finalEffects[stat] = baseEffects[stat]! * multiplier;
    }

    // Calculate coins and growth points
    int coinsEarned = _calculateCoinsEarned(foodType);
    int growthPoints = _calculateGrowthPoints(foodType);

    // Special effects
    List<String> specialEffects = _getSpecialEffects(foodType);

    return FeedingEffects(
      statChanges: finalEffects,
      coinsEarned: coinsEarned,
      growthPoints: growthPoints,
      specialEffects: specialEffects,
    );
  }

  /// Get base stat effects for food type
  Map<String, double> _getBaseFoodEffects(FoodType foodType) {
    switch (foodType) {
      case FoodType.apple:
        return {
          'hunger': -20.0,
          'happiness': 8.0,
          'health': 5.0,
          'energy': 10.0,
        };
      case FoodType.fish:
        return {
          'hunger': -35.0,
          'happiness': 15.0,
          'health': 8.0,
          'energy': 12.0,
        };
      case FoodType.meat:
        return {
          'hunger': -50.0,
          'happiness': 20.0,
          'health': 10.0,
          'energy': 20.0,
        };
      case FoodType.treat:
        return {
          'hunger': -15.0,
          'happiness': 25.0,
          'health': 3.0,
          'energy': 15.0,
          'love': 10.0,
        };
    }
  }

  /// Calculate coins earned from feeding
  int _calculateCoinsEarned(FoodType foodType) {
    int baseCoins = switch (foodType) {
      FoodType.apple => 3,
      FoodType.fish => 7,
      FoodType.meat => 12,
      FoodType.treat => 15,
    };

    // Apply bonuses
    if (_hasFeedingBonus) baseCoins = (baseCoins * 1.5).round();
    if (_dailyFeedingCount <= 3) baseCoins += 2; // Daily feeding bonus

    return baseCoins;
  }

  /// Calculate growth points from feeding
  int _calculateGrowthPoints(FoodType foodType) {
    int baseGrowth = switch (foodType) {
      FoodType.apple => 2,
      FoodType.fish => 5,
      FoodType.meat => 8,
      FoodType.treat => 3,
    };

    return (baseGrowth * _growthMultiplier).round();
  }

  /// Get special effects for food type
  List<String> _getSpecialEffects(FoodType foodType) {
    List<String> effects = [];

    // Food-specific effects
    switch (foodType) {
      case FoodType.apple:
        if (math.Random().nextDouble() < 0.2) {
          effects.add('health_boost');
        }
        break;
      case FoodType.fish:
        if (math.Random().nextDouble() < 0.3) {
          effects.add('energy_surge');
        }
        break;
      case FoodType.meat:
        if (math.Random().nextDouble() < 0.25) {
          effects.add('strength_boost');
        }
        break;
      case FoodType.treat:
        if (math.Random().nextDouble() < 0.4) {
          effects.add('happiness_burst');
        }
        if (math.Random().nextDouble() < 0.1) {
          effects.add('extra_coins');
        }
        break;
    }

    // Bonus effects
    if (_hasFeedingBonus) {
      effects.add('feeding_bonus_active');
    }

    return effects;
  }

  /// Apply feeding bonuses
  void _applyFeedingBonuses(FeedingEffects effects) {
    // Award coins and growth to progression manager
    if (effects.coinsEarned > 0) {
      ProgressionManager.instance.addCoins(effects.coinsEarned);
    }

    // Apply growth points to dragon model (if you have one)
    // DragonModel.instance.addGrowth(effects.growthPoints);
  }

  /// Update food preferences based on feeding results
  void _updateFoodPreferences(FoodType foodType, FeedingEffects effects) {
    // Increase preference slightly each time food is eaten
    _foodPreferences[foodType] = (_foodPreferences[foodType]! + 1).clamp(0, 100);

    // If special effects occurred, increase preference more
    if (effects.specialEffects.isNotEmpty) {
      _foodPreferences[foodType] = (_foodPreferences[foodType]! + 5).clamp(0, 100);
    }
  }

  /// Check for special feeding events
  void _checkSpecialFeedingEvents(FoodType foodType, FeedingEffects effects) {
    // First time eating a food type
    if (_timesEaten[foodType]! == 1) {
      // First time bonus
      ProgressionManager.instance.addCoins(5);
    }

    // Milestone feeding counts
    if (_totalFeedingCount % 25 == 0) {
      _activateFeedingBonus(Duration(hours: 2));
    }

    // Daily feeding milestones
    if (_dailyFeedingCount == 5) {
      ProgressionManager.instance.addCoins(20);
    } else if (_dailyFeedingCount == 10) {
      ProgressionManager.instance.addCoins(50);
    }
  }

  /// Generate feeding message based on effects
  String _generateFeedingMessage(FoodType foodType, FeedingEffects effects) {
    List<String> messages = [];

    // Base message
    String dragonName = HappinessManager.instance.dragonName;
    messages.add("$dragonName enjoyed the ${foodType.displayName}!");

    // Coins earned
    if (effects.coinsEarned > 0) {
      messages.add("Earned ${effects.coinsEarned} coins!");
    }

    // Special effects
    for (String effect in effects.specialEffects) {
      String effectMessage = switch (effect) {
        'health_boost' => "Health boost activated!",
        'energy_surge' => "Energy surge!",
        'strength_boost' => "Feeling stronger!",
        'happiness_burst' => "Happiness overload!",
        'extra_coins' => "Bonus coins found!",
        'feeding_bonus_active' => "Feeding bonus multiplier active!",
        _ => "Special effect: $effect",
      };
      messages.add(effectMessage);
    }

    return messages.join(' ');
  }

  // MARK: - Food Management

  /// Check if we have food available
  bool hasFoodAvailable(FoodType foodType) {
    return (_foodInventory[foodType] ?? 0) > 0;
  }

  /// Get total food count
  int getTotalFoodCount() {
    return _foodInventory.values.fold(0, (sum, count) => sum + count);
  }

  /// Add food to inventory (from shop, rewards, etc.)
  void addFood(FoodType foodType, int amount) {
    _foodInventory[foodType] = (_foodInventory[foodType] ?? 0) + amount;
    _saveData();
    notifyListeners();
  }

  /// Get food count for specific type
  int getFoodCount(FoodType foodType) {
    return _foodInventory[foodType] ?? 0;
  }

  /// Purchase food with coins
  Future<bool> purchaseFood(FoodType foodType, int quantity) async {
    int totalCost = getFoodCost(foodType) * quantity;

    if (ProgressionManager.instance.totalCoins >= totalCost) {
      bool success = await ProgressionManager.instance.spendCoins(totalCost);
      if (success) {
        addFood(foodType, quantity);
        SoundManager.instance.playCoinSound();
        return true;
      }
    }

    SoundManager.instance.playErrorSound();
    return false;
  }

  /// Get cost of food type
  int getFoodCost(FoodType foodType) {
    switch (foodType) {
      case FoodType.apple:
        return 5;
      case FoodType.fish:
        return 12;
      case FoodType.meat:
        return 25;
      case FoodType.treat:
        return 40;
    }
  }

  // MARK: - Bonuses and Special Features

  /// Activate feeding bonus multiplier
  void _activateFeedingBonus(Duration duration) {
    _hasFeedingBonus = true;
    _bonusExpiry = DateTime.now().add(duration);
    _happinessMultiplier = 1.5;
    _growthMultiplier = 1.3;

    _saveData();
    notifyListeners();

    // Play special sound
    SoundManager.instance.playMagicSound();
  }

  /// Check if feeding bonus has expired
  void _checkBonusExpiry() {
    if (_hasFeedingBonus && _bonusExpiry != null && _bonusExpiry!.isBefore(DateTime.now())) {
      _hasFeedingBonus = false;
      _bonusExpiry = null;
      _happinessMultiplier = 1.0;
      _growthMultiplier = 1.0;
      _saveData();
      notifyListeners();
    }
  }

  /// Get dragon's favorite food based on preferences
  FoodType getDragonsFavoriteFood() {
    FoodType favorite = FoodType.apple;
    int highestPref = 0;

    for (FoodType food in FoodType.values) {
      if (_foodPreferences[food]! > highestPref) {
        highestPref = _foodPreferences[food]!;
        favorite = food;
      }
    }

    return favorite;
  }

  /// Get feeding recommendations
  List<FeedingRecommendation> getFeedingRecommendations() {
    List<FeedingRecommendation> recommendations = [];

    final happiness = HappinessManager.instance.happiness;
    final hunger = HappinessManager.instance.hunger;
    final health = HappinessManager.instance.health;

    if (hunger > 70) {
      // Very hungry - recommend filling foods
      if (hasFoodAvailable(FoodType.meat)) {
        recommendations.add(FeedingRecommendation(
          foodType: FoodType.meat,
          reason: "Dragon is very hungry - meat will satisfy them best",
          priority: RecommendationPriority.high,
        ));
      } else if (hasFoodAvailable(FoodType.fish)) {
        recommendations.add(FeedingRecommendation(
          foodType: FoodType.fish,
          reason: "Fish is a good filling meal for hungry dragons",
          priority: RecommendationPriority.medium,
        ));
      }
    }

    if (happiness < 50) {
      // Low happiness - recommend treats
      if (hasFoodAvailable(FoodType.treat)) {
        recommendations.add(FeedingRecommendation(
          foodType: FoodType.treat,
          reason: "Treats will boost dragon's happiness",
          priority: RecommendationPriority.high,
        ));
      }
    }

    if (health < 60) {
      // Low health - recommend healthy foods
      if (hasFoodAvailable(FoodType.apple)) {
        recommendations.add(FeedingRecommendation(
          foodType: FoodType.apple,
          reason: "Apples are healthy and will restore vitality",
          priority: RecommendationPriority.medium,
        ));
      }
    }

    // Always recommend favorite food if available
    FoodType favorite = getDragonsFavoriteFood();
    if (hasFoodAvailable(favorite)) {
      recommendations.add(FeedingRecommendation(
        foodType: favorite,
        reason: "This is dragon's favorite food!",
        priority: RecommendationPriority.low,
      ));
    }

    return recommendations;
  }

  // MARK: - Utility Methods

  /// Get default food amount for new players
  int _getDefaultFoodAmount(FoodType foodType) {
    switch (foodType) {
      case FoodType.apple:
        return 5;
      case FoodType.fish:
        return 3;
      case FoodType.meat:
        return 1;
      case FoodType.treat:
        return 2;
    }
  }

  /// Get default food preference
  int _getDefaultPreference(FoodType foodType) {
    switch (foodType) {
      case FoodType.apple:
        return 40;
      case FoodType.fish:
        return 55;
      case FoodType.meat:
        return 65;
      case FoodType.treat:
        return 85;
    }
  }

  /// Get feeding statistics
  Map<String, dynamic> getFeedingStats() {
    return {
      'total_feedings': _totalFeedingCount,
      'daily_feedings': _dailyFeedingCount,
      'favorite_food': getDragonsFavoriteFood().name,
      'times_eaten': Map.from(_timesEaten),
      'food_preferences': Map.from(_foodPreferences),
      'has_bonus': _hasFeedingBonus,
      'total_food_items': getTotalFoodCount(),
    };
  }

  /// Reset feeding data (for testing)
  Future<void> reset() async {
    _foodInventory = {
      FoodType.apple: 5,
      FoodType.fish: 3,
      FoodType.meat: 1,
      FoodType.treat: 2,
    };
    _lastFeedTime.clear();
    _totalFeedingCount = 0;
    _dailyFeedingCount = 0;
    _lastFeedingDay = DateTime.now();
    _foodPreferences = {
      FoodType.apple: 40,
      FoodType.fish: 55,
      FoodType.meat: 65,
      FoodType.treat: 85,
    };
    _timesEaten = {
      FoodType.apple: 0,
      FoodType.fish: 0,
      FoodType.meat: 0,
      FoodType.treat: 0,
    };
    _isHungryMood = false;
    _happinessMultiplier = 1.0;
    _growthMultiplier = 1.0;
    _hasFeedingBonus = false;
    _bonusExpiry = null;

    await _saveData();
    notifyListeners();
  }

  // MARK: - Cleanup

  @override
  void dispose() {
    _hungerTimer?.cancel();
    _dailyResetTimer?.cancel();
    super.dispose();
  }
}

// MARK: - Supporting Classes and Enums

/// Extended FoodType enum with additional properties
extension FoodTypeExtension on FoodType {
  String get displayName {
    switch (this) {
      case FoodType.apple:
        return 'Fresh Apple';
      case FoodType.fish:
        return 'Delicious Fish';
      case FoodType.meat:
        return 'Premium Meat';
      case FoodType.treat:
        return 'Special Treat';
    }
  }

  String get description {
    switch (this) {
      case FoodType.apple:
        return 'A healthy snack that boosts vitality';
      case FoodType.fish:
        return 'Nutritious meal that satisfies hunger';
      case FoodType.meat:
        return 'Hearty meal that provides lots of energy';
      case FoodType.treat:
        return 'Special delicacy that makes dragons very happy';
    }
  }

  Color get color {
    switch (this) {
      case FoodType.apple:
        return Colors.red;
      case FoodType.fish:
        return Colors.blue;
      case FoodType.meat:
        return Colors.brown;
      case FoodType.treat:
        return Colors.purple;
    }
  }

  IconData get icon {
    switch (this) {
      case FoodType.apple:
        return Icons.apple;
      case FoodType.fish:
        return Icons.set_meal;
      case FoodType.meat:
        return Icons.restaurant;
      case FoodType.treat:
        return Icons.cake;
    }
  }
}

/// Result of feeding operation
class FeedingResult {
  final bool success;
  final String message;
  final FoodType foodUsed;
  final Map<String, double> statsChanged;
  final List<String> specialEffects;
  final int coinsEarned;
  final int growthPoints;

  FeedingResult({
    required this.success,
    required this.message,
    required this.foodUsed,
    required this.statsChanged,
    this.specialEffects = const [],
    this.coinsEarned = 0,
    this.growthPoints = 0,
  });
}

/// Effects of feeding
class FeedingEffects {
  final Map<String, double> statChanges;
  final int coinsEarned;
  final int growthPoints;
  final List<String> specialEffects;

  FeedingEffects({
    required this.statChanges,
    required this.coinsEarned,
    required this.growthPoints,
    required this.specialEffects,
  });
}

/// Feeding recommendation
class FeedingRecommendation {
  final FoodType foodType;
  final String reason;
  final RecommendationPriority priority;

  FeedingRecommendation({
    required this.foodType,
    required this.reason,
    required this.priority,
  });
}

enum RecommendationPriority {
  low,
  medium,
  high,
}