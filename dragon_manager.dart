import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'happiness_manager.dart';
import 'progression_manager.dart';
import 'sound_manager.dart';
import 'feeding_manager.dart';
import 'animation_manager.dart';
class DragonManager extends ChangeNotifier {
  static final DragonManager _instance = DragonManager._internal();
  static DragonManager get instance => _instance;
  DragonManager._internal();
  // === DRAGON CORE PROPERTIES ===
  DragonStage _stage = DragonStage.egg;
  DragonMood _mood = DragonMood.idle;
  int _growthPoints = 0;
  int _happiness = 100;
  int _health = 100;
  int _energy = 100;
  List<String> _accessories = [];
  DateTime _birthDate = DateTime.now();
  int _ageInDays = 0;
  String _dragonName = 'Draco';
  // === CURRENCY & RESOURCES ===
  int _coins = 100;
  int _stars = 0;
  int _gems = 0;
  int _experience = 0;
  int _level = 1;
  // === ENGAGEMENT SYSTEMS ===
  // Daily engagement (healthy limits)
  Map<String, DateTime> _dailyActivities = {};
  Map<String, int> _dailyLimits = {
    'feeding': 8,  // Reasonable daily feeding limit
    'playing': 6,  // Play sessions per day
    'cleaning': 4, // Cleaning sessions per day
  };

  // Weekly challenges (variety)
  List<WeeklyChallenge> _activeWeeklyChallenges = [];
  DateTime _lastChallengeRefresh = DateTime.now();

  // Long-term milestones (month-long goals)
  List<Milestone> _activeMilestones = [];
  Map<String, bool> _unlockedFeatures = {};
  List<String> _unlockedItems = [];
  List<String> _achievements = [];

  // Seasonal events (keeps content fresh)
  SeasonalEvent? _currentSeasonalEvent;

  // Dragon personality (grows over time)
  DragonPersonality _personality = DragonPersonality();
  // Social features (optional, non-competitive)
  List<DragonMemory> _dragonMemories = [];
  // Game settings
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _volume = 0.8;
  bool _notificationsEnabled = true;
  // Time tracking
  DateTime? _lastPlayDate;
  DateTime _lastInteraction = DateTime.now();
  int _consecutiveDays = 0;
  Map<String, int> _highScores = {};
  Map<String, int> _gamePlays = {};
  // === TIMERS AND STATE ===
  Timer? _dailyResetTimer;
  Timer? _weeklyRefreshTimer;
  Timer? _seasonalTimer;
  Timer? _personalityUpdateTimer;
  // === GETTERS ===
  DragonStage get stage => _stage;
  DragonMood get mood => _mood;
  int get growthPoints => _growthPoints;
  int get happiness => _happiness;
  int get health => _health;
  int get energy => _energy;
  List<String> get accessories => List.unmodifiable(_accessories);
  int get ageInDays => _ageInDays;
  String get dragonName => _dragonName;
  DragonPersonality get personality => _personality;
  List<WeeklyChallenge> get activeWeeklyChallenges => List.unmodifiable(_activeWeeklyChallenges);
  List<Milestone> get activeMilestones => List.unmodifiable(_activeMilestones);
  SeasonalEvent? get currentSeasonalEvent => _currentSeasonalEvent;
  // Currency getters
  int get coins => _coins;
  int get stars => _stars;
  int get gems => _gems;
  int get experience => _experience;
  int get level => _level;
  // Settings getters
  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  double get volume => _volume;
  bool get notificationsEnabled => _notificationsEnabled;
  // Progress getters
  bool get needsAttention => _happiness < 30;
  bool get isFullyGrown => _stage == DragonStage.old;
  double get growthProgress {
    switch (_stage) {
      case DragonStage.egg:
        return (_growthPoints / 50).clamp(0.0, 1.0);
      case DragonStage.baby:
        return ((_growthPoints - 50) / 100).clamp(0.0, 1.0);
      case DragonStage.adult:
        return ((_growthPoints - 150) / 150).clamp(0.0, 1.0);
      case DragonStage.old:
        return 1.0;
    }
  }
  /// Get correct image path based on stage and mood
  String getImagePath() {
    switch (_stage) {
      case DragonStage.egg:
        if (_growthPoints >= 40) {
          return 'assets/images/cracked cartoon dragon egg.jpg';
        }
        return 'assets/images/cartoon egg.jpg';

      case DragonStage.baby:
        switch (_mood) {
          case DragonMood.idle:
            return 'assets/images/idle baby.jpg';
          case DragonMood.happy:
            return 'assets/images/happy baby.jpg';
          case DragonMood.sad:
            return 'assets/images/sad baby.jpg';
          case DragonMood.sleeping:
            return 'assets/images/sleeping baby.jpg';
        }
      case DragonStage.adult:
        switch (_mood) {
          case DragonMood.idle:
            return 'assets/images/idle adult.jpg';
          case DragonMood.happy:
            return 'assets/images/happy adult.jpg';
          case DragonMood.sad:
            return 'assets/images/sad adult.jpg';
          case DragonMood.sleeping:
            return 'assets/images/sleeping adult.jpg';
        }
      case DragonStage.old:
        switch (_mood) {
          case DragonMood.idle:
            return _growthPoints % 2 == 0
                ? 'assets/images/idle old.jpg'
                : 'assets/images/idle oldie.jpg';
          case DragonMood.happy:
            return 'assets/images/happy old.jpg';
          case DragonMood.sad:
            return 'assets/images/sad old.jpg';
          case DragonMood.sleeping:
            return 'assets/images/sleeping old.jpg';
        }
    }
  }
  /// Initialize the comprehensive dragon management system
  Future<void> initialize() async {
    await _loadData();
    _startTimers();
    _checkDailyReset();
    _checkWeeklyRefresh();
    _checkSeasonalEvents();
    _updateDragonAge();
    _generateInitialContent();
    _updateMoodFromHappiness();
    print('Comprehensive DragonManager initialized');
  }
  // === CORE DRAGON PROGRESSION ===
  /// Add growth points with natural progression curve
  Future<void> addGrowthPoints(int points) async {
    _growthPoints += points;

    // Check for stage evolution (spaced out over time)
    if (_shouldEvolveStage()) {
      await _evolveStage();
    }
    // Update personality based on care patterns
    _personality.updateFromCare(points);
    await _saveData();
    notifyListeners();
  }
  /// Check if dragon should evolve (realistic timing)
  bool _shouldEvolveStage() {
    switch (_stage) {
      case DragonStage.egg:
        return _growthPoints >= 50 && _ageInDays >= 3; // 3 days minimum
      case DragonStage.baby:
        return _growthPoints >= 150 && _ageInDays >= 14; // 2 weeks minimum
      case DragonStage.adult:
        return _growthPoints >= 300 && _ageInDays >= 45; // 1.5 months minimum
      case DragonStage.old:
        return false; // Final stage
    }
  }
  /// Evolve dragon to next stage
  Future<void> _evolveStage() async {
    DragonStage oldStage = _stage;
    switch (_stage) {
      case DragonStage.egg:
        _stage = DragonStage.baby;
        break;
      case DragonStage.baby:
        _stage = DragonStage.adult;
        break;
      case DragonStage.adult:
        _stage = DragonStage.old;
        break;
      case DragonStage.old:
        return;
    }

    // Celebration and rewards
    await _celebrateEvolution(oldStage, _stage);

    // Unlock new features/activities
    _unlockStageFeatures(_stage);

    // Create memory
    _dragonMemories.add(DragonMemory(
      type: MemoryType.evolution,
      description: "Evolved from ${oldStage.name} to ${_stage.name}!",
      date: DateTime.now(),
      importance: MemoryImportance.major,
    ));
    SoundManager.instance.playLevelUpSound();
    AnimationManager.instance.onStageUpgrade();
  }
  // === MOOD AND STATS MANAGEMENT ===
  /// Update dragon's mood
  void updateMood(DragonMood newMood) {
    _mood = newMood;
    notifyListeners();
  }
  /// Update happiness with bounds checking and mood impact
  Future<void> updateHappiness(int value) async {
    _happiness = (_happiness + value).clamp(0, 100);
    _updateMoodFromHappiness();
    await _saveData();
    notifyListeners();
  }
  /// Update health
  Future<void> updateHealth(int value) async {
    _health = (_health + value).clamp(0, 100);
    await _saveData();
    notifyListeners();
  }
  /// Update energy
  Future<void> updateEnergy(int value) async {
    _energy = (_energy + value).clamp(0, 100);
    await _saveData();
    notifyListeners();
  }

  void _updateMoodFromHappiness() {
    if (_happiness >= 80) {
      updateMood(DragonMood.happy);
    } else if (_happiness <= 20) {
      updateMood(DragonMood.sad);
    } else {
      updateMood(DragonMood.idle);
    }
  }
  // === DRAGON CUSTOMIZATION ===
  /// Add accessory to dragon
  Future<void> addAccessory(String accessory) async {
    if (!_accessories.contains(accessory)) {
      _accessories.add(accessory);
      await _saveData();
      notifyListeners();
    }
  }
  /// Remove accessory from dragon
  Future<void> removeAccessory(String accessory) async {
    _accessories.remove(accessory);
    await _saveData();
    notifyListeners();
  }
  /// Set dragon name
  Future<void> setDragonName(String name) async {
    _dragonName = name;
    await _saveData();
    notifyListeners();
  }
  // === CURRENCY MANAGEMENT ===
  /// Add coins
  Future<void> addCoins(int amount) async {
    _coins += amount;
    await _saveData();
    notifyListeners();
  }
  /// Spend coins (returns true if successful)
  Future<bool> spendCoins(int amount) async {
    if (_coins >= amount) {
      _coins -= amount;
      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }
  /// Add stars
  Future<void> addStars(int amount) async {
    _stars += amount;
    await _saveData();
    notifyListeners();
  }
  /// Add gems
  Future<void> addGems(int amount) async {
    _gems += amount;
    await _saveData();
    notifyListeners();
  }
  /// Add experience and check for level up
  Future<void> addExperience(int amount) async {
    _experience += amount;
    // Simple level up calculation
    int newLevel = (_experience / 100).floor() + 1;
    if (newLevel > _level) {
      _level = newLevel;
      await addCoins(50 * _level); // Reward for leveling up
      SoundManager.instance.playLevelUpSound();
    }
    await _saveData();
    notifyListeners();
  }
  // === DAILY ENGAGEMENT SYSTEM ===
  /// Check if daily activity is within healthy limits
  bool canPerformDailyActivity(String activity) {
    DateTime today = DateTime.now();
    String todayKey = '${activity}_${today.year}_${today.month}_${today.day}';
    DateTime? lastActivity = _dailyActivities[todayKey];
    if (lastActivity == null) return true;
    // Count activities for today
    int todayCount = _dailyActivities.entries
        .where((e) => e.key.startsWith(activity) && _isSameDay(e.value, today))
        .length;
    return todayCount < (_dailyLimits[activity] ?? 10);
  }
  /// Record daily activity
  void _recordDailyActivity(String activity) {
    DateTime now = DateTime.now();
    String key = '${activity}_${now.millisecondsSinceEpoch}';
    _dailyActivities[key] = now;
  }
  // === WEEKLY CHALLENGES SYSTEM ===
  /// Generate weekly challenges for variety
  void _generateWeeklyChallenges() {
    _activeWeeklyChallenges.clear();
    List<WeeklyChallenge> possibleChallenges = [
      WeeklyChallenge(
        id: 'happy_dragon',
        title: 'Keep Dragon Happy',
        description: 'Maintain happiness above 70% for 5 days',
        progress: 0,
        target: 5,
        reward: ChallengeReward(coins: 100, accessory: 'smile_hat'),
        type: ChallengeType.care,
      ),
      WeeklyChallenge(
        id: 'variety_feeder',
        title: 'Variety Feeder',
        description: 'Feed dragon 4 different food types',
        progress: 0,
        target: 4,
        reward: ChallengeReward(coins: 150, feature: 'gourmet_foods'),
        type: ChallengeType.feeding,
      ),
      WeeklyChallenge(
        id: 'memory_maker',
        title: 'Memory Maker',
        description: 'Create 10 special moments with your dragon',
        progress: 0,
        target: 10,
        reward: ChallengeReward(coins: 200, accessory: 'photo_album'),
        type: ChallengeType.bonding,
      ),
      WeeklyChallenge(
        id: 'growth_spurt',
        title: 'Growth Spurt',
        description: 'Earn 200 growth points this week',
        progress: 0,
        target: 200,
        reward: ChallengeReward(coins: 250, growthBoost: 1.2),
        type: ChallengeType.progression,
      ),
    ];
    // Select 3 random challenges
    possibleChallenges.shuffle();
    _activeWeeklyChallenges = possibleChallenges.take(3).toList();
  }
  /// Update challenge progress
  void _updateChallengeProgress(ChallengeType type, {int amount = 1, Map<String, dynamic>? data}) {
    for (var challenge in _activeWeeklyChallenges) {
      if (challenge.type == type && !challenge.isCompleted) {
        challenge.updateProgress(amount, data);

        if (challenge.isCompleted) {
          _completedChallenge(challenge);
        }
      }
    }
  }

  /// Handle completed challenge
  void _completedChallenge(WeeklyChallenge challenge) {
    // Award rewards
    if (challenge.reward.coins > 0) {
      addCoins(challenge.reward.coins);
    }
    if (challenge.reward.accessory != null) {
      _accessories.add(challenge.reward.accessory!);
    }
    if (challenge.reward.feature != null) {
      _unlockedFeatures[challenge.reward.feature!] = true;
    }
    // Create memory
    _dragonMemories.add(DragonMemory(
      type: MemoryType.achievement,
      description: "Completed challenge: ${challenge.title}",
      date: DateTime.now(),
      importance: MemoryImportance.medium,
    ));
    SoundManager.instance.playCelebrateSound();
  }
  // === LONG-TERM MILESTONES ===
  /// Generate long-term milestones (month+ goals)
  void _generateMilestones() {
    List<Milestone> possibleMilestones = [
      Milestone(
        id: 'month_companion',
        title: 'Month-Long Companion',
        description: 'Care for your dragon for 30 consecutive days',
        progress: _ageInDays,
        target: 30,
        reward: MilestoneReward(
          coins: 1000,
          title: 'Devoted Caretaker',
          specialFeature: 'dragon_diary',
        ),
        category: MilestoneCategory.dedication,
      ),
      Milestone(
        id: 'growth_master',
        title: 'Growth Master',
        description: 'Help dragon reach 2000 growth points',
        progress: _growthPoints,
        target: 2000,
        reward: MilestoneReward(
          coins: 1500,
          accessory: 'master_crown',
          permanentBoost: 'growth_multiplier_1.5',
        ),
        category: MilestoneCategory.progression,
      ),
      Milestone(
        id: 'memory_collector',
        title: 'Memory Collector',
        description: 'Create 100 special memories with your dragon',
        progress: _dragonMemories.length,
        target: 100,
        reward: MilestoneReward(
          coins: 2000,
          specialFeature: 'memory_gallery',
          title: 'Memory Keeper',
        ),
        category: MilestoneCategory.bonding,
      ),
    ];
    _activeMilestones = possibleMilestones;
  }
  // === SEASONAL EVENTS ===
  /// Check and update seasonal events
  void _checkSeasonalEvents() {
    DateTime now = DateTime.now();
    // Simple seasonal rotation (3 months each)
    SeasonalEvent? newEvent;
    if (now.month >= 3 && now.month <= 5) {
      newEvent = _createSpringEvent();
    } else if (now.month >= 6 && now.month <= 8) {
      newEvent = _createSummerEvent();
    } else if (now.month >= 9 && now.month <= 11) {
      newEvent = _createAutumnEvent();
    } else {
      newEvent = _createWinterEvent();
    }
    if (_currentSeasonalEvent?.id != newEvent?.id) {
      _currentSeasonalEvent = newEvent;
      notifyListeners();
    }
  }

  /// Create spring seasonal event
  SeasonalEvent _createSpringEvent() {
    return SeasonalEvent(
      id: 'spring_bloom',
      title: 'Spring Bloom Festival',
      description: 'Flowers are blooming! Help your dragon explore nature.',
      startDate: DateTime(DateTime.now().year, 3, 1),
      endDate: DateTime(DateTime.now().year, 5, 31),
      activities: [
        SeasonalActivity(
          name: 'Flower Collecting',
          description: 'Find special spring flowers',
          reward: 'spring_crown',
        ),
        SeasonalActivity(
          name: 'Nature Walk',
          description: 'Take your dragon on nature adventures',
          reward: 'nature_badge',
        ),
      ],
      specialFoods: ['honey_treats', 'flower_nectar'],
      backgroundTheme: 'spring_garden',
    );
  }
  /// Create summer seasonal event
  SeasonalEvent _createSummerEvent() {
    return SeasonalEvent(
      id: 'summer_adventure',
      title: 'Summer Adventure',
      description: 'Time for beach fun and sunny days!',
      startDate: DateTime(DateTime.now().year, 6, 1),
      endDate: DateTime(DateTime.now().year, 8, 31),
      activities: [
        SeasonalActivity(
          name: 'Beach Exploration',
          description: 'Build sandcastles and find seashells',
          reward: 'seashell_necklace',
        ),
        SeasonalActivity(
          name: 'Sun Bathing',
          description: 'Relax in the warm sunshine',
          reward: 'sun_hat',
        ),
      ],
      specialFoods: ['ice_cream', 'tropical_fruits'],
      backgroundTheme: 'sunny_beach',
    );
  }
  /// Create autumn seasonal event
  SeasonalEvent _createAutumnEvent() {
    return SeasonalEvent(
      id: 'autumn_harvest',
      title: 'Autumn Harvest',
      description: 'Harvest season brings cozy moments and warm colors.',
      startDate: DateTime(DateTime.now().year, 9, 1),
      endDate: DateTime(DateTime.now().year, 11, 30),
      activities: [
        SeasonalActivity(
          name: 'Leaf Collecting',
          description: 'Gather colorful autumn leaves',
          reward: 'leaf_crown',
        ),
        SeasonalActivity(
          name: 'Cozy Time',
          description: 'Spend warm moments together',
          reward: 'autumn_scarf',
        ),
      ],
      specialFoods: ['pumpkin_pie', 'apple_cider'],
      backgroundTheme: 'autumn_forest',
    );
  }
  /// Create winter seasonal event
  SeasonalEvent _createWinterEvent() {
    return SeasonalEvent(
      id: 'winter_wonder',
      title: 'Winter Wonderland',
      description: 'Snow and magic fill the air!',
      startDate: DateTime(DateTime.now().year, 12, 1),
      endDate: DateTime(DateTime.now().year + 1, 2, 28),
      activities: [
        SeasonalActivity(
          name: 'Snow Play',
          description: 'Build snowmen and have snowball fights',
          reward: 'winter_hat',
        ),
        SeasonalActivity(
          name: 'Cozy Fireplace',
          description: 'Warm up by the fire together',
          reward: 'warm_blanket',
        ),
      ],
      specialFoods: ['hot_cocoa', 'gingerbread'],
      backgroundTheme: 'snowy_landscape',
    );
  }
  // === DRAGON PERSONALITY SYSTEM ===
  /// Update dragon personality over time
  void _updateDragonPersonality() {
    _personality.ageInDays = _ageInDays;
    _personality.updateFromHappinessManager(HappinessManager.instance);
    _personality.updateFromCarePatterns(_dailyActivities);
  }
  // === CARE INTEGRATION WITH OTHER MANAGERS ===
  /// Enhanced feeding with all managers
  Future<CareResult> feedDragon(FoodType foodType) async {
    // Check daily limits first
    if (!canPerformDailyActivity('feeding')) {
      return CareResult(
        success: false,
        message: "Dragon has had enough food for today! Try again tomorrow.",
        statChange: {},
      );
    }
    // Direct feeding implementation (since we're integrating everything here)
    int growthGained = 0;
    int happinessGained = 0;
    int healthGained = 0;
    String message = "";
    // Different food types give different benefits
    switch (foodType) {
      case FoodType.apple:
        growthGained = 5;
        happinessGained = 10;
        healthGained = 5;
        message = "Dragon enjoyed the fresh apple!";
        break;
      case FoodType.fish:
        growthGained = 8;
        happinessGained = 8;
        healthGained = 12;
        message = "Dragon loved the delicious fish!";
        break;
      case FoodType.meat:
        growthGained = 12;
        happinessGained = 6;
        healthGained = 8;
        message = "Dragon devoured the premium meat!";
        break;
      case FoodType.treat:
        growthGained = 3;
        happinessGained = 20;
        healthGained = 2;
        message = "Dragon is thrilled with the special treat!";
        break;
    }
    // Apply the benefits
    _recordDailyActivity('feeding');
    await addGrowthPoints(growthGained);
    await updateHappiness(happinessGained);
    await updateHealth(healthGained);
    await addExperience(growthGained);
    // Update challenges
    _updateChallengeProgress(ChallengeType.feeding, data: {'foodType': foodType.toString()});
    // Create memory occasionally
    if (math.Random().nextDouble() < 0.1) {
      String foodName = '';
      switch (foodType) {
        case FoodType.apple:
          foodName = 'Fresh Apple';
          break;
        case FoodType.fish:
          foodName = 'Delicious Fish';
          break;
        case FoodType.meat:
          foodName = 'Premium Meat';
          break;
        case FoodType.treat:
          foodName = 'Special Treat';
          break;
      }
      _dragonMemories.add(DragonMemory(
        type: MemoryType.feeding,
        description: "Enjoyed a delicious $foodName!",
        date: DateTime.now(),
        importance: MemoryImportance.low,
      ));
    }

    return CareResult(
      success: true,
      message: message,
      statChange: {
        'growth': growthGained.toDouble(),
        'happiness': happinessGained.toDouble(),
        'health': healthGained.toDouble(),
      },
    );
  }
  /// Enhanced playing with limits and variety - FIXED VERSION
  Future<CareResult> playWithDragon(PlayType playType) async {
    if (!canPerformDailyActivity('playing')) {
      return CareResult(
        success: false,
        message: "Dragon is tired from playing! Let them rest.",
        statChange: {},
      );
    }
    // Check energy requirement
    if (_energy < 20) {
      return CareResult(
        success: false,
        message: "$_dragonName is too tired to play right now!",
        statChange: {},
      );
    }
    _recordDailyActivity('playing');
    _lastInteraction = DateTime.now();
    // Play benefits based on type
    double happinessIncrease = 0;
    double energyDecrease = 0;
    double loveIncrease = 0;
    int coinsEarned = 0;
    int growthGained = 5;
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

    // Apply the benefits
    await updateHappiness(happinessIncrease.toInt());
    await updateEnergy(-energyDecrease.toInt());
    await addGrowthPoints(growthGained);
    await addCoins(coinsEarned);
    await addExperience(growthGained);
    // Update challenges
    _updateChallengeProgress(ChallengeType.bonding);
    // Create memory for play sessions
    _dragonMemories.add(DragonMemory(
      type: MemoryType.playing,
      description: "Had fun ${playType.name}!",
      date: DateTime.now(),
      importance: MemoryImportance.medium,
    ));
    // Play sounds and trigger animations
    SoundManager.instance.playHappySound();
    AnimationManager.instance.playPlayfulEffect();
    await _saveData();
    notifyListeners();
    return CareResult(
      success: true,
      message: "$_dragonName had fun ${playType.name}! +$coinsEarned coins",
      statChange: {
        'happiness': happinessIncrease,
        'energy': -energyDecrease,
        'love': loveIncrease,
        'growth': growthGained.toDouble(),
      },
    );
  }
  // === ACHIEVEMENT SYSTEM ===
  /// Unlock achievement
  Future<void> unlockAchievement(String achievementId) async {
    if (!_achievements.contains(achievementId)) {
      _achievements.add(achievementId);
      await _saveData();
      notifyListeners();
    }
  }
  /// Check if achievement is unlocked
  bool isAchievementUnlocked(String achievementId) {
    return _achievements.contains(achievementId);
  }
  /// Unlock new item
  Future<void> unlockItem(String itemId) async {
    if (!_unlockedItems.contains(itemId)) {
      _unlockedItems.add(itemId);
      await _saveData();
      notifyListeners();
    }
  }
  /// Check if item is unlocked
  bool isItemUnlocked(String itemId) {
    return _unlockedItems.contains(itemId);
  }
  // === GAME SETTINGS ===
  /// Update sound setting
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    await _saveData();
    notifyListeners();
  }

  /// Update music setting
  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    await _saveData();
    notifyListeners();
  }
  /// Update volume
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _saveData();
    notifyListeners();
  }
  /// Update notifications setting
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _saveData();
    notifyListeners();
  }
  // === TIME TRACKING ===
  /// Update last play date and consecutive days
  Future<void> updateLastPlayDate() async {
    DateTime now = DateTime.now();
    if (_lastPlayDate != null) {
      DateTime lastMidnight = DateTime(_lastPlayDate!.year, _lastPlayDate!.month, _lastPlayDate!.day);
      DateTime todayMidnight = DateTime(now.year, now.month, now.day);
      DateTime yesterdayMidnight = todayMidnight.subtract(Duration(days: 1));
      if (lastMidnight == yesterdayMidnight) {
        _consecutiveDays += 1;
      } else if (lastMidnight != todayMidnight) {
        _consecutiveDays = 1;
      }
    } else {
      _consecutiveDays = 1;
    }
    _lastPlayDate = now;
    await _saveData();
    notifyListeners();
  }
  /// Check if daily bonus is available
  bool isDailyBonusAvailable() {
    if (_lastPlayDate == null) return true;
    DateTime now = DateTime.now();
    DateTime lastMidnight = DateTime(_lastPlayDate!.year, _lastPlayDate!.month, _lastPlayDate!.day);
    DateTime todayMidnight = DateTime(now.year, now.month, now.day);
    return todayMidnight.isAfter(lastMidnight);
  }
  // === MINI-GAME SCORES ===
  /// Save high score for a mini-game
  Future<void> saveHighScore(String gameId, int score) async {
    if (score > (_highScores[gameId] ?? 0)) {
      _highScores[gameId] = score;
      await _saveData();
      notifyListeners();
    }
  }
  /// Get high score for a mini-game
  int getHighScore(String gameId) {
    return _highScores[gameId] ?? 0;
  }

  /// Increment game play count
  Future<void> incrementGamePlays(String gameId) async {
    _gamePlays[gameId] = (_gamePlays[gameId] ?? 0) + 1;
    await _saveData();
    notifyListeners();
  }
  /// Get total mini-game plays
  int getGamePlays(String gameId) {
    return _gamePlays[gameId] ?? 0;
  }
  // === MEMORY SYSTEM ===
  /// Get recent memories
  List<DragonMemory> getRecentMemories({int count = 10}) {
    var sortedMemories = List<DragonMemory>.from(_dragonMemories);
    sortedMemories.sort((a, b) => b.date.compareTo(a.date));
    return sortedMemories.take(count).toList();
  }
  /// Get memories by type
  List<DragonMemory> getMemoriesByType(MemoryType type) {
    return _dragonMemories.where((m) => m.type == type).toList();
  }
  // === TIMERS AND BACKGROUND PROCESSING ===
  void _startTimers() {
    // Daily reset timer
    _dailyResetTimer = Timer.periodic(Duration(hours: 1), (timer) {
      _checkDailyReset();
    });
    // Weekly refresh timer
    _weeklyRefreshTimer = Timer.periodic(Duration(hours: 6), (timer) {
      _checkWeeklyRefresh();
    });
    // Seasonal timer
    _seasonalTimer = Timer.periodic(Duration(hours: 24), (timer) {
      _checkSeasonalEvents();
    });

    // Personality update timer
    _personalityUpdateTimer = Timer.periodic(Duration(hours: 2), (timer) {
      _updateDragonPersonality();
    });
  }

  void _checkDailyReset() {
    DateTime now = DateTime.now();
    DateTime yesterday = now.subtract(Duration(days: 1));

    // Clean old daily activities
    _dailyActivities.removeWhere((key, date) => date.isBefore(yesterday));
    // Update dragon age
    _updateDragonAge();
  }
  void _checkWeeklyRefresh() {
    DateTime now = DateTime.now();
    if (now.difference(_lastChallengeRefresh).inDays >= 7) {
      _generateWeeklyChallenges();
      _lastChallengeRefresh = now;
    }
  }
  void _updateDragonAge() {
    _ageInDays = DateTime.now().difference(_birthDate).inDays;
  }
  // === UTILITY METHODS ===
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
  void _generateInitialContent() {
    if (_activeWeeklyChallenges.isEmpty) {
      _generateWeeklyChallenges();
    }
    if (_activeMilestones.isEmpty) {
      _generateMilestones();
    }
  }
  Future<void> _celebrateEvolution(DragonStage from, DragonStage to) async {
    // Major celebration with rewards
    await addCoins(100 * (to.index + 1));
    SoundManager.instance.playLevelUpSound();
    // Unlock stage-specific accessories
    _unlockStageFeatures(to);
  }
  void _unlockStageFeatures(DragonStage stage) {
    switch (stage) {
      case DragonStage.baby:
        _accessories.addAll(['baby_bib', 'toy_rattle']);
        _unlockedFeatures['mini_games'] = true;
        break;
      case DragonStage.adult:
        _accessories.addAll(['adult_crown', 'wisdom_glasses']);
        _unlockedFeatures['advanced_care'] = true;
        break;
      case DragonStage.old:
        _accessories.addAll(['elder_staff', 'ancient_necklace']);
        _unlockedFeatures['dragon_wisdom'] = true;
        break;
      default:
        break;
    }
  }
  // === DATA PERSISTENCE ===
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Load basic dragon data
      _growthPoints = prefs.getInt('dragon_growth_points') ?? 0;
      _happiness = prefs.getInt('dragon_happiness') ?? 100;
      _health = prefs.getInt('dragon_health') ?? 100;
      _energy = prefs.getInt('dragon_energy') ?? 100;
      _accessories = prefs.getStringList('dragon_accessories') ?? [];
      _dragonName = prefs.getString('dragon_name') ?? 'Draco';

      String? birthDateStr = prefs.getString('dragon_birth_date');
      if (birthDateStr != null) {
        _birthDate = DateTime.parse(birthDateStr);
      }

      // Load stage and mood
      String stageStr = prefs.getString('dragon_stage') ?? 'egg';
      _stage = DragonStage.values.firstWhere(
            (s) => s.name == stageStr,
        orElse: () => DragonStage.egg,
      );

      String moodStr = prefs.getString('dragon_mood') ?? 'idle';
      _mood = DragonMood.values.firstWhere(
            (m) => m.name == moodStr,
        orElse: () => DragonMood.idle,
      );
      // Load currency
      _coins = prefs.getInt('player_coins') ?? 100;
      _stars = prefs.getInt('player_stars') ?? 0;
      _gems = prefs.getInt('player_gems') ?? 0;
      _experience = prefs.getInt('dragon_experience') ?? 0;
      _level = prefs.getInt('dragon_level') ?? 1;
      // Load unlocked items and achievements
      _unlockedItems = prefs.getStringList('unlocked_items') ?? [];
      _achievements = prefs.getStringList('achievements') ?? [];
      // Load personality
      String? personalityStr = prefs.getString('dragon_personality');
      if (personalityStr != null) {
        Map<String, dynamic> personalityData = jsonDecode(personalityStr);
        _personality = DragonPersonality.fromJson(personalityData);
      }
      // Load unlocked features
      List<String>? features = prefs.getStringList('unlocked_features');
      if (features != null) {
        for (String feature in features) {
          _unlockedFeatures[feature] = true;
        }
      }
      // Load settings
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _musicEnabled = prefs.getBool('music_enabled') ?? true;
      _volume = prefs.getDouble('volume') ?? 0.8;
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;

      // Load time tracking
      String? lastPlayDateStr = prefs.getString('last_play_date');
      if (lastPlayDateStr != null) {
        _lastPlayDate = DateTime.tryParse(lastPlayDateStr);
      }
      _consecutiveDays = prefs.getInt('consecutive_days') ?? 0;
      // Load high scores and game plays
      String? highScoresStr = prefs.getString('high_scores');
      if (highScoresStr != null) {
        Map<String, dynamic> highScoresData = jsonDecode(highScoresStr);
        _highScores = Map<String, int>.from(highScoresData);
      }
      String? gamePlaysStr = prefs.getString('game_plays');
      if (gamePlaysStr != null) {
        Map<String, dynamic> gamePlaysData = jsonDecode(gamePlaysStr);
        _gamePlays = Map<String, int>.from(gamePlaysData);
      }
      // Load daily activities
      String? dailyActivitiesStr = prefs.getString('daily_activities');
      if (dailyActivitiesStr != null) {
        Map<String, dynamic> dailyActivitiesData = jsonDecode(dailyActivitiesStr);
        _dailyActivities = dailyActivitiesData.map(
              (key, value) => MapEntry(key, DateTime.parse(value)),
        );
      }
      // Load memories
      String? memoriesStr = prefs.getString('dragon_memories');
      if (memoriesStr != null) {
        List<dynamic> memoriesData = jsonDecode(memoriesStr);
        _dragonMemories = memoriesData
            .map((data) => DragonMemory.fromJson(data))
            .toList();
      }
    } catch (e) {
      print('Error loading dragon data: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Save basic dragon data
      await prefs.setInt('dragon_growth_points', _growthPoints);
      await prefs.setInt('dragon_happiness', _happiness);
      await prefs.setInt('dragon_health', _health);
      await prefs.setInt('dragon_energy', _energy);
      await prefs.setStringList('dragon_accessories', _accessories);
      await prefs.setString('dragon_name', _dragonName);
      await prefs.setString('dragon_birth_date', _birthDate.toIso8601String());
      await prefs.setString('dragon_stage', _stage.name);
      await prefs.setString('dragon_mood', _mood.name);

      // Save currency
      await prefs.setInt('player_coins', _coins);
      await prefs.setInt('player_stars', _stars);
      await prefs.setInt('player_gems', _gems);
      await prefs.setInt('dragon_experience', _experience);
      await prefs.setInt('dragon_level', _level);

      // Save unlocked items and achievements
      await prefs.setStringList('unlocked_items', _unlockedItems);
      await prefs.setStringList('achievements', _achievements);
      // Save personality
      await prefs.setString('dragon_personality', _personality.toJson());
      // Save unlocked features
      await prefs.setStringList('unlocked_features', _unlockedFeatures.keys.toList());
      // Save settings
      await prefs.setBool('sound_enabled', _soundEnabled);
      await prefs.setBool('music_enabled', _musicEnabled);
      await prefs.setDouble('volume', _volume);
      await prefs.setBool('notifications_enabled', _notificationsEnabled);
      // Save time tracking
      if (_lastPlayDate != null) {
        await prefs.setString('last_play_date', _lastPlayDate!.toIso8601String());
      }
      await prefs.setInt('consecutive_days', _consecutiveDays);
      // Save high scores and game plays
      await prefs.setString('high_scores', jsonEncode(_highScores));
      await prefs.setString('game_plays', jsonEncode(_gamePlays));

      // Save daily activities
      Map<String, String> dailyActivitiesData = _dailyActivities.map(
            (key, value) => MapEntry(key, value.toIso8601String()),
      );
      await prefs.setString('daily_activities', jsonEncode(dailyActivitiesData));
      // Save memories
      List<Map<String, dynamic>> memoriesData = _dragonMemories
          .map((memory) => memory.toJson())
          .toList();
      await prefs.setString('dragon_memories', jsonEncode(memoriesData));
    } catch (e) {
      print('Error saving dragon data: $e');
    }
  }
  // === DATA MANAGEMENT ===
  /// Clear all game data (for reset functionality)
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    // Reset to default values
    _stage = DragonStage.egg;
    _mood = DragonMood.idle;
    _growthPoints = 0;
    _happiness = 100;
    _health = 100;
    _energy = 100;
    _accessories.clear();
    _birthDate = DateTime.now();
    _ageInDays = 0;
    _dragonName = 'Draco';
    _coins = 100;
    _stars = 0;
    _gems = 0;
    _experience = 0;
    _level = 1;
    _dailyActivities.clear();
    _activeWeeklyChallenges.clear();
    _activeMilestones.clear();
    _unlockedFeatures.clear();
    _unlockedItems.clear();
    _achievements.clear();
    _dragonMemories.clear();
    _personality = DragonPersonality();
    _soundEnabled = true;
    _musicEnabled = true;
    _volume = 0.8;
    _notificationsEnabled = true;
    _lastPlayDate = null;
    _consecutiveDays = 0;
    _highScores.clear();
    _gamePlays.clear();

    notifyListeners();
  }
  /// Export all data as JSON (for backup)
  Map<String, dynamic> exportAllData() {
    return {
      'dragon_stage': _stage.name,
      'dragon_mood': _mood.name,
      'dragon_growth_points': _growthPoints,
      'dragon_happiness': _happiness,
      'dragon_health': _health,
      'dragon_energy': _energy,
      'dragon_accessories': _accessories,
      'dragon_name': _dragonName,
      'dragon_birth_date': _birthDate.toIso8601String(),
      'player_coins': _coins,
      'player_stars': _stars,
      'player_gems': _gems,
      'dragon_experience': _experience,
      'dragon_level': _level,
      'unlocked_items': _unlockedItems,
      'achievements': _achievements,
      'dragon_personality': _personality.toJson(),
      'unlocked_features': _unlockedFeatures.keys.toList(),
      'sound_enabled': _soundEnabled,
      'music_enabled': _musicEnabled,
      'volume': _volume,
      'notifications_enabled': _notificationsEnabled,
      'last_play_date': _lastPlayDate?.toIso8601String(),
      'consecutive_days': _consecutiveDays,
      'high_scores': _highScores,
      'game_plays': _gamePlays,
    };
  }

  /// Convert to JSON (for saving)
  Map<String, dynamic> toJson() {
    return {
      'stage': _stage.name,
      'mood': _mood.name,
      'growthPoints': _growthPoints,
      'happiness': _happiness,
      'health': _health,
      'energy': _energy,
      'accessories': _accessories,
      'name': _dragonName,
    };
  }
  /// Create from JSON (for loading)
  void fromJson(Map<String, dynamic> json) {
    _stage = DragonStage.values.firstWhere(
          (stage) => stage.name == json['stage'],
      orElse: () => DragonStage.egg,
    );
    _mood = DragonMood.values.firstWhere(
          (mood) => mood.name == json['mood'],
      orElse: () => DragonMood.idle,
    );
    _growthPoints = json['growthPoints'] ?? 0;
    _happiness = json['happiness'] ?? 100;
    _health = json['health'] ?? 100;
    _energy = json['energy'] ?? 100;
    _accessories = List<String>.from(json['accessories'] ?? []);
    _dragonName = json['name'] ?? 'Draco';
  }
  @override
  void dispose() {
    _dailyResetTimer?.cancel();
    _weeklyRefreshTimer?.cancel();
    _seasonalTimer?.cancel();
    _personalityUpdateTimer?.cancel();
    super.dispose();
  }

  @override
  String toString() {
    return 'DragonManager(stage: $_stage, mood: $_mood, growth: $_growthPoints, happiness: $_happiness, name: $_dragonName)';
  }
}
// === SUPPORTING CLASSES ===
enum DragonStage {
  egg,
  baby,
  adult,
  old,
}
enum DragonMood {
  idle,
  happy,
  sad,
  sleeping,
}
class DragonPersonality {
  double curiosity = 50.0;
  double playfulness = 50.0;
  double independence = 50.0;
  double loyalty = 50.0;
  int ageInDays = 0;

  void updateFromCare(int growthPoints) {
    // Personality grows with care
    curiosity = (curiosity + 0.1).clamp(0, 100);
    loyalty = (loyalty + 0.2).clamp(0, 100);
  }

  void updateFromHappinessManager(HappinessManager hm) {
    if (hm.happiness > 70) {
      playfulness = (playfulness + 0.1).clamp(0, 100);
    }
  }

  void updateFromCarePatterns(Map<String, DateTime> activities) {
    // Regular care increases loyalty
    if (activities.isNotEmpty) {
      loyalty = (loyalty + 0.05).clamp(0, 100);
    }
  }
  String toJson() {
    return jsonEncode({
      'curiosity': curiosity,
      'playfulness': playfulness,
      'independence': independence,
      'loyalty': loyalty,
      'ageInDays': ageInDays,
    });
  }
  DragonPersonality.fromJson(Map<String, dynamic> json) {
    curiosity = json['curiosity']?.toDouble() ?? 50.0;
    playfulness = json['playfulness']?.toDouble() ?? 50.0;
    independence = json['independence']?.toDouble() ?? 50.0;
    loyalty = json['loyalty']?.toDouble() ?? 50.0;
    ageInDays = json['ageInDays'] ?? 0;
  }

  DragonPersonality();
}
class WeeklyChallenge {
  final String id;
  final String title;
  final String description;
  int progress;
  final int target;
  final ChallengeReward reward;
  final ChallengeType type;
  WeeklyChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.target,
    required this.reward,
    required this.type,
  });
  bool get isCompleted => progress >= target;
  double get progressPercentage => (progress / target).clamp(0.0, 1.0);
  void updateProgress(int amount, Map<String, dynamic>? data) {
    progress = math.min(progress + amount, target);
  }
}
enum ChallengeType { care, feeding, bonding, progression }
class ChallengeReward {
  final int coins;
  final String? accessory;
  final String? feature;
  final double? growthBoost;
  ChallengeReward({
    required this.coins,
    this.accessory,
    this.feature,
    this.growthBoost,
  });
}
class Milestone {
  final String id;
  final String title;
  final String description;
  int progress;
  final int target;
  final MilestoneReward reward;
  final MilestoneCategory category;

  Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.target,
    required this.reward,
    required this.category,
  });
  bool get isCompleted => progress >= target;
  double get progressPercentage => (progress / target).clamp(0.0, 1.0);
}
enum MilestoneCategory { dedication, progression, bonding }
class MilestoneReward {
  final int coins;
  final String? title;
  final String? accessory;
  final String? specialFeature;
  final String? permanentBoost;

  MilestoneReward({
    required this.coins,
    this.title,
    this.accessory,
    this.specialFeature,
    this.permanentBoost,
  });
}
class SeasonalEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final List<SeasonalActivity> activities;
  final List<String> specialFoods;
  final String backgroundTheme;
  SeasonalEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.activities,
    required this.specialFoods,
    required this.backgroundTheme,
  });
  bool get isActive {
    DateTime now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }
}
class SeasonalActivity {
  final String name;
  final String description;
  final String reward;

  SeasonalActivity({
    required this.name,
    required this.description,
    required this.reward,
  });
}

class DragonMemory {
  final MemoryType type;
  final String description;
  final DateTime date;
  final MemoryImportance importance;
  DragonMemory({
    required this.type,
    required this.description,
    required this.date,
    required this.importance,
  });
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'description': description,
      'date': date.toIso8601String(),
      'importance': importance.name,
    };
  }
  DragonMemory.fromJson(Map<String, dynamic> json)
      : type = MemoryType.values.firstWhere((e) => e.name == json['type']),
        description = json['description'],
        date = DateTime.parse(json['date']),
        importance = MemoryImportance.values.firstWhere((e) => e.name == json['importance']);
}
enum MemoryType { feeding, playing, evolution, achievement, seasonal, special }
enum MemoryImportance { low, medium, high, major }
// Reuse existing enums and classes from other managers
enum FoodType { apple, fish, meat, treat }
enum PlayType { ball, flyAround, treasure, cuddle }
extension FoodTypeExtension on FoodType {
  String get displayName {
    switch (this) {
      case FoodType.apple: return 'Fresh Apple';
      case FoodType.fish: return 'Delicious Fish';
      case FoodType.meat: return 'Premium Meat';
      case FoodType.treat: return 'Special Treat';
    }
  }
}
extension PlayTypeExtension on PlayType {
  String get name {
    switch (this) {
      case PlayType.ball: return 'playing with ball';
      case PlayType.flyAround: return 'flying around';
      case PlayType.treasure: return 'treasure hunting';
      case PlayType.cuddle: return 'cuddling';
    }
  }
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