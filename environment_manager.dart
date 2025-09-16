// core/environment_manager.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

/// Enhanced Environment Manager that handles rooms, kitchen, shop, activities, and accessories
class EnvironmentManager extends ChangeNotifier {
  static final EnvironmentManager _instance = EnvironmentManager._internal();
  static EnvironmentManager get instance => _instance;
  EnvironmentManager._internal();

  // Current environment state
  EnvironmentType _currentEnvironment = EnvironmentType.bedroom;
  SeasonType _currentSeason = SeasonType.spring;
  TimeOfDay _currentTimeOfDay = TimeOfDay.morning;
  WeatherType _currentWeather = WeatherType.sunny;

  // Seasonal events
  SeasonalEvent? _activeSeasonalEvent;
  DateTime _lastSeasonCheck = DateTime.now();

  // Room decorations and unlocked environments
  Map<EnvironmentType, List<String>> _roomDecorations = {};
  Set<EnvironmentType> _unlockedEnvironments = {EnvironmentType.bedroom};
  Set<String> _unlockedDecorations = {'basic_bed', 'window'};

  // Dynamic environment effects
  bool _enableParticleEffects = true;
  bool _enableTimeProgression = true;
  bool _enableWeatherEffects = true;

  // Environment timers
  Timer? _timeProgressionTimer;
  Timer? _weatherTimer;
  Timer? _seasonalTimer;

  // Weather and particle effects
  List<EnvironmentParticle> _environmentParticles = [];
  Timer? _particleTimer;

  // NEW: Shop and Food System
  Map<FoodType, int> _foodInventory = {
    for (var food in FoodType.values) food: food == FoodType.apple ? 5 : (food == FoodType.fish ? 3 : (food == FoodType.meat ? 1 : 2))
  };

  Set<FoodType> _unlockedFoods = {FoodType.apple, FoodType.fish, FoodType.meat, FoodType.treat};
  int _totalCoins = 100;
  Map<FoodType, DateTime> _lastFeedTime = {};
  int _totalFeedingCount = 0;
  int _dailyFeedingCount = 0;
  DateTime _lastFeedingDay = DateTime.now();

  // NEW: Room Activities System
  Map<EnvironmentType, Set<ActivityType>> _availableActivities = {
    EnvironmentType.bedroom: {ActivityType.sleep, ActivityType.rest},
    EnvironmentType.bathroom: {ActivityType.bath, ActivityType.toilet},
    EnvironmentType.kitchen: {ActivityType.cook, ActivityType.eat},
    EnvironmentType.playroom: {ActivityType.play, ActivityType.accessorize},
    EnvironmentType.garden: {ActivityType.exercise, ActivityType.explore},
    EnvironmentType.forest: {ActivityType.explore, ActivityType.adventure},
  };

  DateTime? _lastSleep;
  DateTime? _lastBath;
  DateTime? _lastToilet;
  DateTime? _lastCook;
  bool _isPerformingActivity = false;
  ActivityType? _currentActivity;

  // NEW: Hygiene System
  double _hygiene = 80.0;
  double _bladder = 20.0;
  double _energy = 70.0;
  Timer? _hygieneTimer;

  // NEW: Furniture and Customization
  Map<EnvironmentType, Map<FurnitureType, FurnitureItem?>> _roomFurniture = {};
  Set<String> _unlockedFurniture = {'basic_bed', 'basic_toilet', 'basic_stove', 'basic_toy'};

  // NEW: Dragon Accessories
  Set<String> _unlockedAccessories = {'cool_sunglasses'};
  List<String> _equippedAccessories = [];

  // Getters - Original
  EnvironmentType get currentEnvironment => _currentEnvironment;
  SeasonType get currentSeason => _currentSeason;
  TimeOfDay get currentTimeOfDay => _currentTimeOfDay;
  WeatherType get currentWeather => _currentWeather;
  SeasonalEvent? get activeSeasonalEvent => _activeSeasonalEvent;
  Set<EnvironmentType> get unlockedEnvironments => Set.unmodifiable(_unlockedEnvironments);
  Set<String> get unlockedDecorations => Set.unmodifiable(_unlockedDecorations);
  List<EnvironmentParticle> get environmentParticles => List.unmodifiable(_environmentParticles);

  bool get enableParticleEffects => _enableParticleEffects;
  bool get enableTimeProgression => _enableTimeProgression;
  bool get enableWeatherEffects => _enableWeatherEffects;

  // NEW: Getters for expanded functionality
  Map<FoodType, int> get foodInventory => Map.unmodifiable(_foodInventory);
  int get totalCoins => _totalCoins;
  Set<FoodType> get unlockedFoods => Set.unmodifiable(_unlockedFoods);
  double get hygiene => _hygiene;
  double get bladder => _bladder;
  double get energy => _energy;
  bool get isPerformingActivity => _isPerformingActivity;
  ActivityType? get currentActivity => _currentActivity;
  Set<String> get unlockedAccessories => Set.unmodifiable(_unlockedAccessories);
  List<String> get equippedAccessories => List.unmodifiable(_equippedAccessories);
  Set<String> get unlockedFurniture => Set.unmodifiable(_unlockedFurniture);

  /// Initialize the environment manager
  Future<void> initialize() async {
    await _loadData();
    _startTimers();
    _updateSeason();
    _updateTimeOfDay();
    _generateWeatherEffects();
    _initializeDefaultRooms();
    print('Enhanced EnvironmentManager initialized');
  }

  /// Initialize default room furniture
  void _initializeDefaultRooms() {
    for (EnvironmentType env in EnvironmentType.values) {
      _roomFurniture[env] ??= {};

      switch (env) {
        case EnvironmentType.bedroom:
          _roomFurniture[env]![FurnitureType.bed] ??= FurnitureItem(
            id: 'basic_bed',
            name: 'Basic Bed',
            type: FurnitureType.bed,
            cost: 0,
            isUnlocked: true,
          );
          break;
        case EnvironmentType.bathroom:
          _roomFurniture[env]![FurnitureType.toilet] ??= FurnitureItem(
            id: 'basic_toilet',
            name: 'Basic Toilet',
            type: FurnitureType.toilet,
            cost: 0,
            isUnlocked: true,
          );
          _roomFurniture[env]![FurnitureType.bathtub] ??= FurnitureItem(
            id: 'basic_bathtub',
            name: 'Basic Bathtub',
            type: FurnitureType.bathtub,
            cost: 50,
            isUnlocked: false,
          );
          break;
        case EnvironmentType.kitchen:
          _roomFurniture[env]![FurnitureType.stove] ??= FurnitureItem(
            id: 'basic_stove',
            name: 'Basic Stove',
            type: FurnitureType.stove,
            cost: 0,
            isUnlocked: true,
          );
          break;
        case EnvironmentType.playroom:
          _roomFurniture[env]![FurnitureType.toybox] ??= FurnitureItem(
            id: 'basic_toy',
            name: 'Basic Toy Box',
            type: FurnitureType.toybox,
            cost: 0,
            isUnlocked: true,
          );
          break;
        default: // ✅ prevents compile error if more cases exist
          break;
      }
    }
  }

  // MARK: - Environment Management (Original + Enhanced)

  /// Change the current environment
  Future<void> changeEnvironment(EnvironmentType environment) async {
    if (_unlockedEnvironments.contains(environment)) {
      _currentEnvironment = environment;
      _clearEnvironmentParticles();
      _generateEnvironmentEffects();
      await _saveData();
      notifyListeners();
    }
  }

  /// Get the background image path for current environment
  String getBackgroundImagePath() {
    String basePath = _getBaseEnvironmentPath();
    String timeModifier = _getTimeModifier();
    String seasonModifier = _getSeasonModifier();
    return '${basePath}${seasonModifier}${timeModifier}.jpg';
  }

  // MARK: - Shop System

  /// Get all available foods in shop (45+ items as requested)
  List<ShopItem> getShopItems() {
    return [
      // Basic Foods (10 items)
      ShopItem(foodType: FoodType.apple, quantity: 1, price: 5, name: "Fresh Apple"),
      ShopItem(foodType: FoodType.apple, quantity: 5, price: 20, name: "Apple Bundle"),
      ShopItem(foodType: FoodType.fish, quantity: 1, price: 12, name: "Delicious Fish"),
      ShopItem(foodType: FoodType.fish, quantity: 3, price: 30, name: "Fish Pack"),
      ShopItem(foodType: FoodType.meat, quantity: 1, price: 25, name: "Premium Meat"),
      ShopItem(foodType: FoodType.meat, quantity: 2, price: 45, name: "Meat Combo"),
      ShopItem(foodType: FoodType.treat, quantity: 1, price: 40, name: "Special Treat"),
      ShopItem(foodType: FoodType.treat, quantity: 3, price: 100, name: "Treat Bonanza"),
      ShopItem(foodType: FoodType.berry, quantity: 1, price: 8, name: "Sweet Berry"),
      ShopItem(foodType: FoodType.berry, quantity: 10, price: 70, name: "Berry Basket"),

      // Premium Foods (15 items)
      ShopItem(foodType: FoodType.golden_apple, quantity: 1, price: 50, name: "Golden Apple"),
      ShopItem(foodType: FoodType.dragon_fruit, quantity: 1, price: 60, name: "Dragon Fruit"),
      ShopItem(foodType: FoodType.magic_mushroom, quantity: 1, price: 80, name: "Magic Mushroom"),
      ShopItem(foodType: FoodType.crystal_water, quantity: 1, price: 30, name: "Crystal Water"),
      ShopItem(foodType: FoodType.fire_pepper, quantity: 1, price: 45, name: "Fire Pepper"),
      ShopItem(foodType: FoodType.ice_cream, quantity: 1, price: 35, name: "Dragon Ice Cream"),
      ShopItem(foodType: FoodType.honey_cake, quantity: 1, price: 55, name: "Honey Cake"),
      ShopItem(foodType: FoodType.star_fruit, quantity: 1, price: 70, name: "Star Fruit"),
      ShopItem(foodType: FoodType.rainbow_candy, quantity: 1, price: 40, name: "Rainbow Candy"),
      ShopItem(foodType: FoodType.power_potion, quantity: 1, price: 90, name: "Power Potion"),
      ShopItem(foodType: FoodType.wisdom_scroll, quantity: 1, price: 100, name: "Wisdom Scroll"),
      ShopItem(foodType: FoodType.healing_herb, quantity: 1, price: 65, name: "Healing Herb"),
      ShopItem(foodType: FoodType.energy_drink, quantity: 1, price: 75, name: "Energy Drink"),
      ShopItem(foodType: FoodType.love_potion, quantity: 1, price: 85, name: "Love Potion"),
      ShopItem(foodType: FoodType.time_crystal, quantity: 1, price: 120, name: "Time Crystal"),

      // Bulk Deals (10 items)
      ShopItem(foodType: FoodType.apple, quantity: 20, price: 80, name: "Apple Orchard"),
      ShopItem(foodType: FoodType.fish, quantity: 15, price: 150, name: "Fish Market"),
      ShopItem(foodType: FoodType.meat, quantity: 10, price: 200, name: "Butcher's Best"),
      ShopItem(foodType: FoodType.berry, quantity: 50, price: 300, name: "Berry Farm"),
      ShopItem(foodType: FoodType.treat, quantity: 12, price: 400, name: "Treat Palace"),
      ShopItem(foodType: FoodType.crystal_water, quantity: 20, price: 500, name: "Crystal Spring"),
      ShopItem(foodType: FoodType.ice_cream, quantity: 15, price: 450, name: "Ice Cream Parlor"),
      ShopItem(foodType: FoodType.honey_cake, quantity: 8, price: 350, name: "Bakery Special"),
      ShopItem(foodType: FoodType.rainbow_candy, quantity: 25, price: 800, name: "Candy Kingdom"),
      ShopItem(foodType: FoodType.healing_herb, quantity: 12, price: 600, name: "Herbalist Bundle"),

      // Seasonal Specials (10 items)
      ShopItem(foodType: FoodType.pumpkin_pie, quantity: 1, price: 45, name: "Autumn Pumpkin Pie"),
      ShopItem(foodType: FoodType.winter_soup, quantity: 1, price: 50, name: "Warming Winter Soup"),
      ShopItem(foodType: FoodType.spring_salad, quantity: 1, price: 35, name: "Fresh Spring Salad"),
      ShopItem(foodType: FoodType.summer_smoothie, quantity: 1, price: 40, name: "Cool Summer Smoothie"),
      ShopItem(foodType: FoodType.holiday_cookie, quantity: 1, price: 30, name: "Holiday Cookie"),
      ShopItem(foodType: FoodType.birthday_cake, quantity: 1, price: 80, name: "Birthday Celebration Cake"),
      ShopItem(foodType: FoodType.valentine_chocolate, quantity: 1, price: 60, name: "Valentine's Chocolate"),
      ShopItem(foodType: FoodType.easter_egg, quantity: 1, price: 25, name: "Colorful Easter Egg"),
      ShopItem(foodType: FoodType.halloween_candy, quantity: 1, price: 35, name: "Spooky Halloween Candy"),
      ShopItem(foodType: FoodType.christmas_pudding, quantity: 1, price: 70, name: "Christmas Pudding"),

      // Exotic Foods (10 items)
      ShopItem(foodType: FoodType.void_berry, quantity: 1, price: 150, name: "Mysterious Void Berry"),
      ShopItem(foodType: FoodType.phoenix_feather, quantity: 1, price: 200, name: "Phoenix Feather Tea"),
      ShopItem(foodType: FoodType.unicorn_tears, quantity: 1, price: 180, name: "Unicorn Tears Elixir"),
      ShopItem(foodType: FoodType.dragon_scale, quantity: 1, price: 250, name: "Ancient Dragon Scale"),
      ShopItem(foodType: FoodType.mermaid_pearl, quantity: 1, price: 170, name: "Mermaid's Pearl"),
      ShopItem(foodType: FoodType.fairy_dust, quantity: 1, price: 160, name: "Sparkling Fairy Dust"),
      ShopItem(foodType: FoodType.giant_acorn, quantity: 1, price: 140, name: "Giant Forest Acorn"),
      ShopItem(foodType: FoodType.cosmic_honey, quantity: 1, price: 190, name: "Cosmic Space Honey"),
      ShopItem(foodType: FoodType.thunder_egg, quantity: 1, price: 220, name: "Thunder Bird Egg"),
      ShopItem(foodType: FoodType.shadow_fruit, quantity: 1, price: 210, name: "Shadow Realm Fruit"),
    ];
  }

  /// Purchase food from shop
  Future<bool> purchaseFood(FoodType foodType, int quantity, int cost) async {
    if (_totalCoins >= cost) {
      _totalCoins -= cost;
      _foodInventory[foodType] = (_foodInventory[foodType] ?? 0) + quantity;

      // Unlock food type if not already unlocked
      _unlockedFoods.add(foodType);

      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Add coins to player's wallet
  void addCoins(int amount) {
    _totalCoins += amount;
    notifyListeners();
  }

  // MARK: - Activity System

  /// Get available activities for current environment
  Set<ActivityType> getCurrentEnvironmentActivities() {
    return _availableActivities[_currentEnvironment] ?? {};
  }

  /// Perform activity in current environment
  Future<ActivityResult> performActivity(ActivityType activity) async {
    if (_isPerformingActivity) {
      return ActivityResult(
        success: false,
        message: "Already performing an activity!",
        activity: activity,
      );
    }

    if (!getCurrentEnvironmentActivities().contains(activity)) {
      return ActivityResult(
        success: false,
        message: "This activity is not available in ${_currentEnvironment.displayName}!",
        activity: activity,
      );
    }

    // Check activity-specific requirements
    switch (activity) {
      case ActivityType.sleep:
        if (!_canSleep()) {
          return ActivityResult(
            success: false,
            message: "Dragon is not tired enough to sleep yet!",
            activity: activity,
          );
        }
        break;
      case ActivityType.bath:
        if (_hygiene > 90) {
          return ActivityResult(
            success: false,
            message: "Dragon is already very clean!",
            activity: activity,
          );
        }
        break;
      case ActivityType.toilet:
        if (_bladder < 60) {
          return ActivityResult(
            success: false,
            message: "Dragon doesn't need to use the toilet right now!",
            activity: activity,
          );
        }
        break;
      case ActivityType.cook:
        if (_foodInventory.values.fold(0, (sum, count) => sum + count) == 0) {
          return ActivityResult(
            success: false,
            message: "No ingredients available to cook!",
            activity: activity,
          );
        }
        break;
      default:
        break;
    }

    // Start performing activity
    _isPerformingActivity = true;
    _currentActivity = activity;
    notifyListeners();

    // Simulate activity duration
    await Future.delayed(Duration(seconds: _getActivityDuration(activity)));

    // Apply activity effects
    ActivityResult result = await _applyActivityEffects(activity);

    // Finish activity
    _isPerformingActivity = false;
    _currentActivity = null;

    await _saveData();
    notifyListeners();

    return result;
  }

  /// Check if dragon can sleep
  bool _canSleep() {
    if (_lastSleep == null) return true;
    return DateTime.now().difference(_lastSleep!).inHours >= 6;
  }

  /// Get activity duration in seconds
  int _getActivityDuration(ActivityType activity) {
    switch (activity) {
      case ActivityType.sleep:
        return 8;
      case ActivityType.bath:
        return 5;
      case ActivityType.toilet:
        return 3;
      case ActivityType.cook:
        return 6;
      case ActivityType.eat:
        return 4;
      case ActivityType.play:
        return 7;
      case ActivityType.accessorize:
        return 3;
      case ActivityType.exercise:
        return 8;
      case ActivityType.explore:
        return 10;
      case ActivityType.adventure:
        return 12;
      case ActivityType.rest:
        return 5;
    }
  }

  /// Apply effects of completed activity
  Future<ActivityResult> _applyActivityEffects(ActivityType activity) async {
    String message = "";
    Map<String, double> statChanges = {};

    switch (activity) {
      case ActivityType.sleep:
        _lastSleep = DateTime.now();
        _energy = (_energy + 40).clamp(0, 100);
        _hygiene = (_hygiene - 5).clamp(0, 100);
        statChanges['energy'] = 40;
        statChanges['hygiene'] = -5;
        message = "Dragon had a refreshing sleep and feels energized!";
        addCoins(10);
        break;

      case ActivityType.bath:
        _lastBath = DateTime.now();
        _hygiene = 100;
        _energy = (_energy - 10).clamp(0, 100);
        statChanges['hygiene'] = 100 - _hygiene;
        statChanges['energy'] = -10;
        message = "Dragon is squeaky clean and smells wonderful!";
        addCoins(5);
        break;

      case ActivityType.toilet:
        _lastToilet = DateTime.now();
        _bladder = 0;
        _hygiene = (_hygiene - 2).clamp(0, 100);
        statChanges['bladder'] = -_bladder;
        statChanges['hygiene'] = -2;
        message = "Dragon feels much more comfortable now!";
        addCoins(3);
        break;

      case ActivityType.cook:
        _lastCook = DateTime.now();
        // Use random ingredients
        List<FoodType> availableFoods = _foodInventory.entries
            .where((entry) => entry.value > 0)
            .map((entry) => entry.key)
            .toList();

        if (availableFoods.isNotEmpty) {
          FoodType usedFood = availableFoods[math.Random().nextInt(availableFoods.length)];
          _foodInventory[usedFood] = _foodInventory[usedFood]! - 1;

          // Create cooked meal (better stats than raw food)
          _foodInventory[FoodType.cooked_meal] = (_foodInventory[FoodType.cooked_meal] ?? 0) + 1;
          _unlockedFoods.add(FoodType.cooked_meal);

          message = "Dragon cooked a delicious meal using ${usedFood.displayName}!";
          addCoins(15);
        }
        break;

      case ActivityType.eat:
      // This would integrate with feeding system
        message = "Dragon enjoyed a meal in the kitchen!";
        addCoins(8);
        break;

      case ActivityType.play:
        _energy = (_energy - 15).clamp(0, 100);
        statChanges['energy'] = -15;
        message = "Dragon had fun playing with toys!";
        addCoins(12);
        break;

      case ActivityType.accessorize:
        message = "Dragon tried on some new accessories!";
        addCoins(5);
        break;

      case ActivityType.exercise:
        _energy = (_energy - 20).clamp(0, 100);
        _hygiene = (_hygiene - 15).clamp(0, 100);
        statChanges['energy'] = -20;
        statChanges['hygiene'] = -15;
        message = "Dragon got a great workout and feels stronger!";
        addCoins(20);
        break;

      case ActivityType.explore:
        _energy = (_energy - 25).clamp(0, 100);
        statChanges['energy'] = -25;
        message = "Dragon discovered something interesting while exploring!";
        addCoins(25);
        // Random chance to find items
        if (math.Random().nextDouble() < 0.3) {
          FoodType foundFood = FoodType.values[math.Random().nextInt(FoodType.values.length)];
          _foodInventory[foundFood] = (_foodInventory[foundFood] ?? 0) + 1;
          message += " Found a ${foundFood.displayName}!";
        }
        break;

      case ActivityType.adventure:
        _energy = (_energy - 30).clamp(0, 100);
        _hygiene = (_hygiene - 20).clamp(0, 100);
        statChanges['energy'] = -30;
        statChanges['hygiene'] = -20;
        message = "Dragon went on an epic adventure!";
        addCoins(40);
        // Higher chance to find rare items
        if (math.Random().nextDouble() < 0.5) {
          List<FoodType> rareItems = [FoodType.dragon_fruit, FoodType.magic_mushroom, FoodType.golden_apple];
          FoodType foundItem = rareItems[math.Random().nextInt(rareItems.length)];
          _foodInventory[foundItem] = (_foodInventory[foundItem] ?? 0) + 1;
          _unlockedFoods.add(foundItem);
          message += " Discovered a rare ${foundItem.displayName}!";
        }
        break;

      case ActivityType.rest:
        _energy = (_energy + 20).clamp(0, 100);
        statChanges['energy'] = 20;
        message = "Dragon had a peaceful rest and feels refreshed!";
        addCoins(7);
        break;
    }

    return ActivityResult(
      success: true,
      message: message,
      activity: activity,
      statChanges: statChanges,
      coinsEarned: 0, // Coins are added directly above
    );
  }

  // MARK: - Furniture and Customization

  /// Get furniture in current room
  Map<FurnitureType, FurnitureItem?> getCurrentRoomFurniture() {
    return _roomFurniture[_currentEnvironment] ?? {};
  }

  /// Purchase and place furniture
  Future<bool> purchaseFurniture(FurnitureItem furniture) async {
    if (_totalCoins >= furniture.cost && !_unlockedFurniture.contains(furniture.id)) {
      _totalCoins -= furniture.cost;
      _unlockedFurniture.add(furniture.id);

      // Place furniture in appropriate room
      EnvironmentType targetRoom = _getFurnitureRoom(furniture.type);
      _roomFurniture[targetRoom] ??= {};
      _roomFurniture[targetRoom]![furniture.type] = furniture.copyWith(isUnlocked: true);

      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Get room where furniture type belongs
  EnvironmentType _getFurnitureRoom(FurnitureType type) {
    switch (type) {
      case FurnitureType.bed:
      case FurnitureType.dresser:
      case FurnitureType.nightstand:
        return EnvironmentType.bedroom;
      case FurnitureType.toilet:
      case FurnitureType.bathtub:
      case FurnitureType.sink:
        return EnvironmentType.bathroom;
      case FurnitureType.stove:
      case FurnitureType.refrigerator:
      case FurnitureType.table:
        return EnvironmentType.kitchen;
      case FurnitureType.toybox:
      case FurnitureType.playmat:
      case FurnitureType.accessory_stand:
        return EnvironmentType.playroom;
    }
  }

  // MARK: - Dragon Accessories

  /// Equip accessory on dragon
  bool equipAccessory(String accessoryId) {
    if (_unlockedAccessories.contains(accessoryId) && !_equippedAccessories.contains(accessoryId)) {
      _equippedAccessories.add(accessoryId);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Remove accessory from dragon
  bool unequipAccessory(String accessoryId) {
    if (_equippedAccessories.remove(accessoryId)) {
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Purchase accessory
  Future<bool> purchaseAccessory(String accessoryId, int cost) async {
    if (_totalCoins >= cost && !_unlockedAccessories.contains(accessoryId)) {
      _totalCoins -= cost;
      _unlockedAccessories.add(accessoryId);
      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  // MARK: - Hygiene and Stat Management

  void _startTimers() {
    // Original timers
    _timeProgressionTimer = Timer.periodic(Duration(minutes: 15), (timer) {
      _updateTimeOfDay();
    });

    _weatherTimer = Timer.periodic(Duration(minutes: 30), (timer) {
      if (math.Random().nextDouble() < 0.3) {
        _generateWeatherChange();
      }
    });

    _seasonalTimer = Timer.periodic(Duration(hours: 24), (timer) {
      _updateSeason();
      _checkSeasonalEvents();
    });

    // NEW: Hygiene and stat decay timer
    _hygieneTimer = Timer.periodic(Duration(minutes: 10), (timer) {
      _updateHygieneStats();
    });
  }

  /// Update hygiene and related stats over time
  void _updateHygieneStats() {
    // Hygiene decreases over time
    _hygiene = (_hygiene - 1).clamp(0, 100);

    // Bladder fills over time
    _bladder = (_bladder + 2).clamp(0, 100);

    // Energy decreases over time
    _energy = (_energy - 1).clamp(0, 100);

    notifyListeners();
  }

  // MARK: - Environment Unlocking (Enhanced)

  /// Unlock new environment with enhanced requirements
  Future<bool> unlockEnvironment(EnvironmentType environment) async {
    Map<String, int> requirements = environment.unlockRequirements;

    // Check coin requirement
    if (requirements.containsKey('coins')) {
      if (_totalCoins < requirements['coins']!) {
        return false;
      }
    }

    // Check other requirements would go here (dragon age, etc.)

    if (!_unlockedEnvironments.contains(environment)) {
      // Spend coins if required
      if (requirements.containsKey('coins')) {
        _totalCoins -= requirements['coins']!;
      }

      _unlockedEnvironments.add(environment);

      // Initialize activities for new environment
      _availableActivities[environment] ??= {};

      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  // MARK: - Original Environment Methods (kept for compatibility)

  /// Get environment-specific decorations
  List<String> getCurrentEnvironmentDecorations() {
    return _roomDecorations[_currentEnvironment] ?? [];
  }

  /// Add decoration to current environment
  Future<bool> addDecoration(String decorationId) async {
    if (_unlockedDecorations.contains(decorationId)) {
      List<String> decorations = _roomDecorations[_currentEnvironment] ?? [];
      if (!decorations.contains(decorationId)) {
        decorations.add(decorationId);
        _roomDecorations[_currentEnvironment] = decorations;
        await _saveData();
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  /// Remove decoration from current environment
  Future<bool> removeDecoration(String decorationId) async {
    List<String> decorations = _roomDecorations[_currentEnvironment] ?? [];
    if (decorations.remove(decorationId)) {
      _roomDecorations[_currentEnvironment] = decorations;
      await _saveData();
      notifyListeners();
      return true;
    }
    return false;
  }

  // MARK: - Time and Weather System (Original)

  void _updateTimeOfDay() {
    if (!_enableTimeProgression) return;

    DateTime now = DateTime.now();
    int hour = now.hour;

    TimeOfDay newTimeOfDay;
    if (hour >= 6 && hour < 12) {
      newTimeOfDay = TimeOfDay.morning;
    } else if (hour >= 12 && hour < 18) {
      newTimeOfDay = TimeOfDay.afternoon;
    } else if (hour >= 18 && hour < 22) {
      newTimeOfDay = TimeOfDay.evening;
    } else {
      newTimeOfDay = TimeOfDay.night;
    }

    if (newTimeOfDay != _currentTimeOfDay) {
      _currentTimeOfDay = newTimeOfDay;
      _generateEnvironmentEffects();
      notifyListeners();
    }
  }

  void _updateSeason() {
    DateTime now = DateTime.now();
    int month = now.month;

    SeasonType newSeason;
    if (month >= 3 && month <= 5) {
      newSeason = SeasonType.spring;
    } else if (month >= 6 && month <= 8) {
      newSeason = SeasonType.summer;
    } else if (month >= 9 && month <= 11) {
      newSeason = SeasonType.autumn;
    } else {
      newSeason = SeasonType.winter;
    }

    if (newSeason != _currentSeason) {
      _currentSeason = newSeason;
      _checkSeasonalEvents();
      _generateEnvironmentEffects();
      notifyListeners();
    }
  }

  void _generateWeatherChange() {
    if (!_enableWeatherEffects) return;

    List<WeatherType> possibleWeather = [
      WeatherType.sunny,
      WeatherType.cloudy,
      WeatherType.rainy,
      WeatherType.snowy,
    ];

    switch (_currentSeason) {
      case SeasonType.winter:
        possibleWeather = [WeatherType.snowy, WeatherType.cloudy, WeatherType.sunny];
        break;
      case SeasonType.spring:
        possibleWeather = [WeatherType.rainy, WeatherType.sunny, WeatherType.cloudy];
        break;
      case SeasonType.summer:
        possibleWeather = [WeatherType.sunny, WeatherType.sunny, WeatherType.cloudy];
        break;
      case SeasonType.autumn:
        possibleWeather = [WeatherType.cloudy, WeatherType.rainy, WeatherType.sunny];
        break;
    }

    WeatherType newWeather = possibleWeather[math.Random().nextInt(possibleWeather.length)];

    if (newWeather != _currentWeather) {
      _currentWeather = newWeather;
      _generateWeatherEffects();
      notifyListeners();
    }
  }

  // MARK: - Seasonal Events (Original)

  void _checkSeasonalEvents() {
    DateTime now = DateTime.now();
    if (now.difference(_lastSeasonCheck).inHours < 24) return;

    SeasonalEvent? newEvent = _getCurrentSeasonalEvent();

    if (newEvent?.id != _activeSeasonalEvent?.id) {
      _activeSeasonalEvent = newEvent;
      if (_activeSeasonalEvent != null) {
        _onSeasonalEventStarted(_activeSeasonalEvent!);
      }
    }

    _lastSeasonCheck = now;
  }

  SeasonalEvent? _getCurrentSeasonalEvent() {
    DateTime now = DateTime.now();

    switch (_currentSeason) {
      case SeasonType.spring:
        return SeasonalEvent(
          id: 'spring_bloom',
          title: 'Spring Bloom Festival',
          description: 'Flowers are blooming everywhere! Your dragon loves the fresh spring air.',
          startDate: DateTime(now.year, 3, 1),
          endDate: DateTime(now.year, 5, 31),
          backgroundModifier: 'spring_bloom',
          particleEffect: 'flower_petals',
          specialDecorations: ['spring_flowers', 'blooming_tree'],
          moodBonus: {'happiness': 5},
        );

      case SeasonType.summer:
        return SeasonalEvent(
          id: 'summer_festival',
          title: 'Summer Sun Festival',
          description: 'The warm summer sun makes everything bright and cheerful!',
          startDate: DateTime(now.year, 6, 1),
          endDate: DateTime(now.year, 8, 31),
          backgroundModifier: 'summer_bright',
          particleEffect: 'sun_rays',
          specialDecorations: ['summer_flowers', 'beach_ball'],
          moodBonus: {'energy': 5},
        );

      case SeasonType.autumn:
        return SeasonalEvent(
          id: 'autumn_harvest',
          title: 'Autumn Harvest',
          description: 'Colorful leaves are falling, creating a cozy atmosphere.',
          startDate: DateTime(now.year, 9, 1),
          endDate: DateTime(now.year, 11, 30),
          backgroundModifier: 'autumn_leaves',
          particleEffect: 'falling_leaves',
          specialDecorations: ['autumn_leaves', 'harvest_basket'],
          moodBonus: {'comfort': 5},
        );

      case SeasonType.winter:
        return SeasonalEvent(
          id: 'winter_wonder',
          title: 'Winter Wonderland',
          description: 'Gentle snowflakes create a magical winter scene.',
          startDate: DateTime(now.year, 12, 1),
          endDate: DateTime(now.year + 1, 2, 28),
          backgroundModifier: 'winter_snow',
          particleEffect: 'snowflakes',
          specialDecorations: ['snow_pile', 'winter_tree'],
          moodBonus: {'wonder': 5},
        );
    }
  }

  void _onSeasonalEventStarted(SeasonalEvent event) {
    _unlockedDecorations.addAll(event.specialDecorations);
    if (_enableParticleEffects) {
      _generateSeasonalParticles(event.particleEffect);
    }
    print('Seasonal event started: ${event.title}');
  }

  // MARK: - Particle Effects (Original methods kept)

  void _generateEnvironmentEffects() {
    _clearEnvironmentParticles();

    if (!_enableParticleEffects) return;

    switch (_currentTimeOfDay) {
      case TimeOfDay.morning:
        if (_currentWeather == WeatherType.sunny) {
          _generateSunRayParticles();
        }
        break;
      case TimeOfDay.evening:
        _generateFireflyParticles();
        break;
      case TimeOfDay.night:
        _generateStarParticles();
        break;
      default:
        break;
    }

    _generateWeatherEffects();
  }

  void _generateWeatherEffects() {
    switch (_currentWeather) {
      case WeatherType.rainy:
        _generateRainParticles();
        break;
      case WeatherType.snowy:
        _generateSnowParticles();
        break;
      case WeatherType.cloudy:
        break;
      case WeatherType.sunny:
        if (_currentTimeOfDay != TimeOfDay.night) {
          _generateSunRayParticles();
        }
        break;
    }
  }

  void _generateSeasonalParticles(String effectType) {
    switch (effectType) {
      case 'flower_petals':
        _generateFlowerPetalParticles();
        break;
      case 'falling_leaves':
        _generateFallingLeafParticles();
        break;
      case 'snowflakes':
        _generateSnowflakeParticles();
        break;
      case 'sun_rays':
        _generateSunRayParticles();
        break;
    }
  }

  // All the original particle generation methods
  void _generateRainParticles() {
    final random = math.Random();
    for (int i = 0; i < 15; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, -10),
        velocity: Offset(random.nextDouble() * 2 - 1, random.nextDouble() * 8 + 5),
        color: Colors.lightBlue.withOpacity(0.6),
        size: random.nextDouble() * 2 + 1,
        type: EnvironmentParticleType.rain,
        lifetime: Duration(seconds: 3),
      ));
    }
    _startParticleTimer();
  }

  void _generateSnowParticles() {
    final random = math.Random();
    for (int i = 0; i < 12; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, -10),
        velocity: Offset(random.nextDouble() * 1 - 0.5, random.nextDouble() * 3 + 1),
        color: Colors.white.withOpacity(0.8),
        size: random.nextDouble() * 4 + 2,
        type: EnvironmentParticleType.snow,
        lifetime: Duration(seconds: 5),
      ));
    }
    _startParticleTimer();
  }

  void _generateFlowerPetalParticles() {
    final random = math.Random();
    final colors = [Colors.pink, Colors.yellow, Colors.white, Colors.purple];

    for (int i = 0; i < 8; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, -10),
        velocity: Offset(random.nextDouble() * 2 - 1, random.nextDouble() * 2 + 1),
        color: colors[random.nextInt(colors.length)].withOpacity(0.7),
        size: random.nextDouble() * 6 + 3,
        type: EnvironmentParticleType.petal,
        lifetime: Duration(seconds: 4),
      ));
    }
    _startParticleTimer();
  }

  void _generateFallingLeafParticles() {
    final random = math.Random();
    final colors = [Colors.orange, Colors.red, Colors.yellow, Colors.brown];

    for (int i = 0; i < 6; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, -10),
        velocity: Offset(random.nextDouble() * 1 - 0.5, random.nextDouble() * 2 + 0.5),
        color: colors[random.nextInt(colors.length)].withOpacity(0.8),
        size: random.nextDouble() * 8 + 4,
        type: EnvironmentParticleType.leaf,
        lifetime: Duration(seconds: 6),
      ));
    }
    _startParticleTimer();
  }

  void _generateSunRayParticles() {
    final random = math.Random();
    for (int i = 0; i < 5; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, random.nextDouble() * 200),
        velocity: Offset(0, 0),
        color: Colors.yellow.withOpacity(0.3),
        size: random.nextDouble() * 20 + 10,
        type: EnvironmentParticleType.sunray,
        lifetime: Duration(seconds: 8),
      ));
    }
    _startParticleTimer();
  }

  void _generateFireflyParticles() {
    final random = math.Random();
    for (int i = 0; i < 4; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, random.nextDouble() * 300),
        velocity: Offset(random.nextDouble() * 0.5 - 0.25, random.nextDouble() * 0.5 - 0.25),
        color: Colors.greenAccent.withOpacity(0.8),
        size: 3,
        type: EnvironmentParticleType.firefly,
        lifetime: Duration(seconds: 10),
      ));
    }
    _startParticleTimer();
  }

  void _generateStarParticles() {
    final random = math.Random();
    for (int i = 0; i < 8; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, random.nextDouble() * 100),
        velocity: Offset(0, 0),
        color: Colors.white.withOpacity(0.9),
        size: random.nextDouble() * 3 + 1,
        type: EnvironmentParticleType.star,
        lifetime: Duration(seconds: 15),
      ));
    }
    _startParticleTimer();
  }

  void _generateSnowflakeParticles() {
    final random = math.Random();
    for (int i = 0; i < 10; i++) {
      _environmentParticles.add(EnvironmentParticle(
        position: Offset(random.nextDouble() * 400, -10),
        velocity: Offset(random.nextDouble() * 1 - 0.5, random.nextDouble() * 2 + 0.5),
        color: Colors.white.withOpacity(0.9),
        size: random.nextDouble() * 6 + 3,
        type: EnvironmentParticleType.snowflake,
        lifetime: Duration(seconds: 8),
      ));
    }
    _startParticleTimer();
  }

  // MARK: - Particle System Management (Original)

  void _startParticleTimer() {
    _particleTimer?.cancel();
    _particleTimer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      _updateEnvironmentParticles();
      if (_environmentParticles.isEmpty) {
        timer.cancel();
      }
    });
  }

  void _updateEnvironmentParticles() {
    _environmentParticles.removeWhere((particle) => particle.isExpired);

    for (var particle in _environmentParticles) {
      particle.update();
    }

    notifyListeners();
  }

  void _clearEnvironmentParticles() {
    _environmentParticles.clear();
    _particleTimer?.cancel();
  }

  // MARK: - Settings

  Future<void> setParticleEffectsEnabled(bool enabled) async {
    _enableParticleEffects = enabled;
    if (!enabled) {
      _clearEnvironmentParticles();
    }
    await _saveData();
    notifyListeners();
  }

  Future<void> setTimeProgressionEnabled(bool enabled) async {
    _enableTimeProgression = enabled;
    await _saveData();
    notifyListeners();
  }

  Future<void> setWeatherEffectsEnabled(bool enabled) async {
    _enableWeatherEffects = enabled;
    if (!enabled) {
      _currentWeather = WeatherType.sunny;
    }
    await _saveData();
    notifyListeners();
  }

  // MARK: - Helper Methods

  String _getBaseEnvironmentPath() {
    switch (_currentEnvironment) {
      case EnvironmentType.bedroom:
        return 'assets/images/bedroom_';
      case EnvironmentType.bathroom:
        return 'assets/images/bathroom_';
      case EnvironmentType.kitchen:
        return 'assets/images/kitchen_';
      case EnvironmentType.playroom:
        return 'assets/images/playroom_';
      case EnvironmentType.garden:
        return 'assets/images/garden_';
      case EnvironmentType.forest:
        return 'assets/images/forest_';
      case EnvironmentType.beach:
        return 'assets/images/beach_';
      case EnvironmentType.mountain:
        return 'assets/images/mountain_';
      case EnvironmentType.cave:
        return 'assets/images/cave_';
    }
  }

  String _getTimeModifier() {
    switch (_currentTimeOfDay) {
      case TimeOfDay.morning:
        return '_morning';
      case TimeOfDay.afternoon:
        return '_day';
      case TimeOfDay.evening:
        return '_evening';
      case TimeOfDay.night:
        return '_night';
    }
  }

  String _getSeasonModifier() {
    switch (_currentSeason) {
      case SeasonType.spring:
        return '_spring';
      case SeasonType.summer:
        return '_summer';
      case SeasonType.autumn:
        return '_autumn';
      case SeasonType.winter:
        return '_winter';
    }
  }

  // MARK: - Data Persistence (Enhanced)

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load original environment state
      String? envStr = prefs.getString('current_environment');
      if (envStr != null) {
        _currentEnvironment = EnvironmentType.values.firstWhere(
              (e) => e.name == envStr,
          orElse: () => EnvironmentType.bedroom,
        );
      }

      String? seasonStr = prefs.getString('current_season');
      if (seasonStr != null) {
        _currentSeason = SeasonType.values.firstWhere(
              (s) => s.name == seasonStr,
          orElse: () => SeasonType.spring,
        );
      }

      String? timeStr = prefs.getString('current_time_of_day');
      if (timeStr != null) {
        _currentTimeOfDay = TimeOfDay.values.firstWhere(
              (t) => t.name == timeStr,
          orElse: () => TimeOfDay.morning,
        );
      }

      String? weatherStr = prefs.getString('current_weather');
      if (weatherStr != null) {
        _currentWeather = WeatherType.values.firstWhere(
              (w) => w.name == weatherStr,
          orElse: () => WeatherType.sunny,
        );
      }

      // Load unlocked content
      List<String>? envs = prefs.getStringList('unlocked_environments');
      if (envs != null) {
        _unlockedEnvironments = envs.map((e) => EnvironmentType.values.firstWhere(
              (env) => env.name == e,
          orElse: () => EnvironmentType.bedroom,
        )).toSet();
      }

      List<String>? decorations = prefs.getStringList('unlocked_decorations');
      if (decorations != null) {
        _unlockedDecorations = decorations.toSet();
      }

      // Load room decorations
      String? roomDecorationsStr = prefs.getString('room_decorations');
      if (roomDecorationsStr != null) {
        Map<String, dynamic> data = jsonDecode(roomDecorationsStr);
        _roomDecorations = data.map((key, value) {
          EnvironmentType env = EnvironmentType.values.firstWhere(
                (e) => e.name == key,
            orElse: () => EnvironmentType.bedroom,
          );
          return MapEntry(env, List<String>.from(value));
        });
      }

      // Load settings
      _enableParticleEffects = prefs.getBool('enable_particle_effects') ?? true;
      _enableTimeProgression = prefs.getBool('enable_time_progression') ?? true;
      _enableWeatherEffects = prefs.getBool('enable_weather_effects') ?? true;

      // Load timestamps
      String? lastSeasonStr = prefs.getString('last_season_check');
      if (lastSeasonStr != null) {
        _lastSeasonCheck = DateTime.parse(lastSeasonStr);
      }

      // NEW: Load food inventory
      for (FoodType food in FoodType.values) {
        _foodInventory[food] = prefs.getInt('food_${food.name}') ??
            (food == FoodType.apple ? 5 : (food == FoodType.fish ? 3 : (food == FoodType.meat ? 1 : 2)));
      }

      List<String>? unlockedFoodsStr = prefs.getStringList('unlocked_foods');
      if (unlockedFoodsStr != null) {
        _unlockedFoods = unlockedFoodsStr.map((f) => FoodType.values.firstWhere(
              (food) => food.name == f,
          orElse: () => FoodType.apple,
        )).toSet();
      }

      // Load coins and activity data
      _totalCoins = prefs.getInt('total_coins') ?? 100;
      _totalFeedingCount = prefs.getInt('total_feeding_count') ?? 0;
      _dailyFeedingCount = prefs.getInt('daily_feeding_count') ?? 0;

      String? lastFeedingDayStr = prefs.getString('last_feeding_day');
      if (lastFeedingDayStr != null) {
        _lastFeedingDay = DateTime.parse(lastFeedingDayStr);
      }

      // Load hygiene stats
      _hygiene = prefs.getDouble('hygiene') ?? 80.0;
      _bladder = prefs.getDouble('bladder') ?? 20.0;
      _energy = prefs.getDouble('energy') ?? 70.0;

      // Load activity timestamps
      String? lastSleepStr = prefs.getString('last_sleep');
      if (lastSleepStr != null) {
        _lastSleep = DateTime.parse(lastSleepStr);
      }

      String? lastBathStr = prefs.getString('last_bath');
      if (lastBathStr != null) {
        _lastBath = DateTime.parse(lastBathStr);
      }

      String? lastToiletStr = prefs.getString('last_toilet');
      if (lastToiletStr != null) {
        _lastToilet = DateTime.parse(lastToiletStr);
      }

      String? lastCookStr = prefs.getString('last_cook');
      if (lastCookStr != null) {
        _lastCook = DateTime.parse(lastCookStr);
      }

      // Load furniture and accessories
      List<String>? unlockedFurnitureList = prefs.getStringList('unlocked_furniture');
      if (unlockedFurnitureList != null) {
        _unlockedFurniture = unlockedFurnitureList.toSet();
      }

      List<String>? unlockedAccessoriesList = prefs.getStringList('unlocked_accessories');
      if (unlockedAccessoriesList != null) {
        _unlockedAccessories = unlockedAccessoriesList.toSet();
      }

      List<String>? equippedAccessoriesList = prefs.getStringList('equipped_accessories');
      if (equippedAccessoriesList != null) {
        _equippedAccessories = equippedAccessoriesList;
      }

    } catch (e) {
      print('Error loading enhanced environment data: $e');
    }
  }

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save original environment state
      await prefs.setString('current_environment', _currentEnvironment.name);
      await prefs.setString('current_season', _currentSeason.name);
      await prefs.setString('current_time_of_day', _currentTimeOfDay.name);
      await prefs.setString('current_weather', _currentWeather.name);

      // Save unlocked content
      await prefs.setStringList('unlocked_environments',
          _unlockedEnvironments.map((e) => e.name).toList());
      await prefs.setStringList('unlocked_decorations',
          _unlockedDecorations.toList());

      // Save room decorations
      Map<String, dynamic> roomDecorationsData = _roomDecorations.map(
            (key, value) => MapEntry(key.name, value),
      );
      await prefs.setString('room_decorations', jsonEncode(roomDecorationsData));

      // Save settings
      await prefs.setBool('enable_particle_effects', _enableParticleEffects);
      await prefs.setBool('enable_time_progression', _enableTimeProgression);
      await prefs.setBool('enable_weather_effects', _enableWeatherEffects);

      // Save timestamps
      await prefs.setString('last_season_check', _lastSeasonCheck.toIso8601String());

      // NEW: Save food inventory
      for (FoodType food in FoodType.values) {
        await prefs.setInt('food_${food.name}', _foodInventory[food]!);
      }

      await prefs.setStringList('unlocked_foods',
          _unlockedFoods.map((f) => f.name).toList());

      // Save coins and activity data
      await prefs.setInt('total_coins', _totalCoins);
      await prefs.setInt('total_feeding_count', _totalFeedingCount);
      await prefs.setInt('daily_feeding_count', _dailyFeedingCount);
      await prefs.setString('last_feeding_day', _lastFeedingDay.toIso8601String());

      // Save hygiene stats
      await prefs.setDouble('hygiene', _hygiene);
      await prefs.setDouble('bladder', _bladder);
      await prefs.setDouble('energy', _energy);

      // Save activity timestamps
      if (_lastSleep != null) {
        await prefs.setString('last_sleep', _lastSleep!.toIso8601String());
      }
      if (_lastBath != null) {
        await prefs.setString('last_bath', _lastBath!.toIso8601String());
      }
      if (_lastToilet != null) {
        await prefs.setString('last_toilet', _lastToilet!.toIso8601String());
      }
      if (_lastCook != null) {
        await prefs.setString('last_cook', _lastCook!.toIso8601String());
      }

      // Save furniture and accessories
      await prefs.setStringList('unlocked_furniture', _unlockedFurniture.toList());
      await prefs.setStringList('unlocked_accessories', _unlockedAccessories.toList());
      await prefs.setStringList('equipped_accessories', _equippedAccessories);

    } catch (e) {
      print('Error saving enhanced environment data: $e');
    }
  }

  // MARK: - Cleanup

  @override
  void dispose() {
    _timeProgressionTimer?.cancel();
    _weatherTimer?.cancel();
    _seasonalTimer?.cancel();
    _particleTimer?.cancel();
    _hygieneTimer?.cancel();
    super.dispose();
  }
}

// MARK: - Supporting Classes and Enums (Enhanced)

enum EnvironmentType {
  bedroom,
  bathroom,    // NEW
  kitchen,     // NEW
  playroom,    // NEW
  garden,
  forest,
  beach,
  mountain,
  cave,
}

enum SeasonType {
  spring,
  summer,
  autumn,
  winter,
}

enum TimeOfDay {
  morning,
  afternoon,
  evening,
  night,
}

enum WeatherType {
  sunny,
  cloudy,
  rainy,
  snowy,
}

enum EnvironmentParticleType {
  rain,
  snow,
  petal,
  leaf,
  sunray,
  firefly,
  star,
  snowflake,
}

// NEW: Activity System
enum ActivityType {
  sleep,
  bath,
  toilet,
  cook,
  eat,
  play,
  accessorize,
  exercise,
  explore,
  adventure,
  rest,
}

// NEW: Furniture System
enum FurnitureType {
  bed,
  dresser,
  nightstand,
  toilet,
  bathtub,
  sink,
  stove,
  refrigerator,
  table,
  toybox,
  playmat,
  accessory_stand,
}

// NEW: Enhanced Food Types (45+ items as requested)
enum FoodType {
  // Basic Foods
  apple, fish, meat, treat, berry,

  // Premium Foods
  golden_apple, dragon_fruit, magic_mushroom, crystal_water, fire_pepper,
  ice_cream, honey_cake, star_fruit, rainbow_candy, power_potion,
  wisdom_scroll, healing_herb, energy_drink, love_potion, time_crystal,

  // Seasonal Foods
  pumpkin_pie, winter_soup, spring_salad, summer_smoothie, holiday_cookie,
  birthday_cake, valentine_chocolate, easter_egg, halloween_candy, christmas_pudding,

  // Exotic Foods
  void_berry, phoenix_feather, unicorn_tears, dragon_scale, mermaid_pearl,
  fairy_dust, giant_acorn, cosmic_honey, thunder_egg, shadow_fruit,

  // Cooked Foods
  cooked_meal, dragon_stew, magic_pie, enchanted_soup, royal_feast,
}

// NEW: Classes for enhanced functionality
class ShopItem {
  final FoodType foodType;
  final int quantity;
  final int price;
  final String name;

  ShopItem({
    required this.foodType,
    required this.quantity,
    required this.price,
    required this.name,
  });
}

class ActivityResult {
  final bool success;
  final String message;
  final ActivityType activity;
  final Map<String, double> statChanges;
  final int coinsEarned;

  ActivityResult({
    required this.success,
    required this.message,
    required this.activity,
    this.statChanges = const {},
    this.coinsEarned = 0,
  });
}

class FurnitureItem {
  final String id;
  final String name;
  final FurnitureType type;
  final int cost;
  final bool isUnlocked;
  final String? description;

  FurnitureItem({
    required this.id,
    required this.name,
    required this.type,
    required this.cost,
    required this.isUnlocked,
    this.description,
  });

  FurnitureItem copyWith({
    String? id,
    String? name,
    FurnitureType? type,
    int? cost,
    bool? isUnlocked,
    String? description,
  }) {
    return FurnitureItem(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      cost: cost ?? this.cost,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      description: description ?? this.description,
    );
  }
}

// Original classes (kept for compatibility)
class SeasonalEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String backgroundModifier;
  final String particleEffect;
  final List<String> specialDecorations;
  final Map<String, int> moodBonus;

  SeasonalEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.backgroundModifier,
    required this.particleEffect,
    required this.specialDecorations,
    required this.moodBonus,
  });

  bool get isActive {
    DateTime now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }
}

class EnvironmentParticle {
  Offset position;
  Offset velocity;
  Color color;
  double size;
  EnvironmentParticleType type;
  Duration lifetime;

  late DateTime _startTime;
  double opacity = 1.0;
  double rotation = 0.0;

  EnvironmentParticle({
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

    // Apply type-specific behavior
    switch (type) {
      case EnvironmentParticleType.rain:
        velocity += Offset(0, 0.2); // Gravity
        break;
      case EnvironmentParticleType.snow:
        velocity += Offset(math.sin(_startTime.millisecondsSinceEpoch / 1000) * 0.1, 0.1);
        break;
      case EnvironmentParticleType.snowflake:
        rotation += 0.05;
        velocity += Offset(math.sin(rotation) * 0.05, 0.05);
        break;
      case EnvironmentParticleType.petal:
        rotation += 0.03;
        velocity += Offset(math.sin(rotation) * 0.1, 0.1);
        break;
      case EnvironmentParticleType.leaf:
        velocity += Offset(math.sin(_startTime.millisecondsSinceEpoch / 800) * 0.05, 0.1);
        break;
      case EnvironmentParticleType.firefly:
        if (math.Random().nextDouble() < 0.1) {
          velocity = Offset(
            math.Random().nextDouble() * 1 - 0.5,
            math.Random().nextDouble() * 1 - 0.5,
          );
        }
        break;
      case EnvironmentParticleType.sunray:
      case EnvironmentParticleType.star:
        break;
    }

    // Update opacity based on lifetime
    final elapsed = DateTime.now().difference(_startTime);
    final progress = elapsed.inMilliseconds / lifetime.inMilliseconds;

    if (progress < 0.2) {
      opacity = (progress / 0.2).clamp(0.0, 1.0);
    } else if (progress > 0.8) {
      opacity = ((1.0 - progress) / 0.2).clamp(0.0, 1.0);
    } else {
      opacity = 1.0;
    }

    if (position.dy > 600 || position.dx < -50 || position.dx > 450) {
      opacity = 0.0;
    }
  }

  bool get isExpired {
    final elapsed = DateTime.now().difference(_startTime);
    return elapsed >= lifetime || opacity <= 0.0;
  }
}

// MARK: - Extensions (Enhanced)

extension EnvironmentTypeExtension on EnvironmentType {
  String get displayName {
    switch (this) {
      case EnvironmentType.bedroom:
        return 'Cozy Bedroom';
      case EnvironmentType.bathroom:
        return 'Clean Bathroom';
      case EnvironmentType.kitchen:
        return 'Cooking Kitchen';
      case EnvironmentType.playroom:
        return 'Fun Playroom';
      case EnvironmentType.garden:
        return 'Beautiful Garden';
      case EnvironmentType.forest:
        return 'Magical Forest';
      case EnvironmentType.beach:
        return 'Sandy Beach';
      case EnvironmentType.mountain:
        return 'Mountain Peak';
      case EnvironmentType.cave:
        return 'Mysterious Cave';
    }
  }

  String get description {
    switch (this) {
      case EnvironmentType.bedroom:
        return 'A comfortable indoor space perfect for rest and relaxation.';
      case EnvironmentType.bathroom:
        return 'A clean space for bathing and personal hygiene.';
      case EnvironmentType.kitchen:
        return 'A fully equipped kitchen for cooking delicious meals.';
      case EnvironmentType.playroom:
        return 'A fun room filled with toys and accessories for your dragon.';
      case EnvironmentType.garden:
        return 'A vibrant outdoor space filled with flowers and fresh air.';
      case EnvironmentType.forest:
        return 'A mystical woodland environment with ancient trees.';
      case EnvironmentType.beach:
        return 'A sunny seaside location with sand and ocean waves.';
      case EnvironmentType.mountain:
        return 'A high-altitude environment with stunning views.';
      case EnvironmentType.cave:
        return 'A mysterious underground space with hidden treasures.';
    }
  }

  Map<String, int> get unlockRequirements {
    switch (this) {
      case EnvironmentType.bedroom:
        return {}; // Always unlocked
      case EnvironmentType.bathroom:
        return {'coins': 200}; // NEW
      case EnvironmentType.kitchen:
        return {'coins': 400}; // NEW
      case EnvironmentType.playroom:
        return {'coins': 600}; // NEW
      case EnvironmentType.garden:
        return {'coins': 800};
      case EnvironmentType.forest:
        return {'coins': 1200};
      case EnvironmentType.beach:
        return {'coins': 1600};
      case EnvironmentType.mountain:
        return {'coins': 2500};
      case EnvironmentType.cave:
        return {'coins': 4000};
    }
  }
}

extension SeasonTypeExtension on SeasonType {
  String get displayName {
    switch (this) {
      case SeasonType.spring:
        return 'Spring';
      case SeasonType.summer:
        return 'Summer';
      case SeasonType.autumn:
        return 'Autumn';
      case SeasonType.winter:
        return 'Winter';
    }
  }

  Color get themeColor {
    switch (this) {
      case SeasonType.spring:
        return Colors.lightGreen;
      case SeasonType.summer:
        return Colors.orange;
      case SeasonType.autumn:
        return Colors.deepOrange;
      case SeasonType.winter:
        return Colors.lightBlue;
    }
  }
}

extension TimeOfDayExtension on TimeOfDay {
  String get displayName {
    switch (this) {
      case TimeOfDay.morning:
        return 'Morning';
      case TimeOfDay.afternoon:
        return 'Afternoon';
      case TimeOfDay.evening:
        return 'Evening';
      case TimeOfDay.night:
        return 'Night';
    }
  }

  Color get ambientColor {
    switch (this) {
      case TimeOfDay.morning:
        return Colors.yellow.withOpacity(0.2);
      case TimeOfDay.afternoon:
        return Colors.white.withOpacity(0.1);
      case TimeOfDay.evening:
        return Colors.orange.withOpacity(0.3);
      case TimeOfDay.night:
        return Colors.indigo.withOpacity(0.4);
    }
  }
}

extension WeatherTypeExtension on WeatherType {
  String get displayName {
    switch (this) {
      case WeatherType.sunny:
        return 'Sunny';
      case WeatherType.cloudy:
        return 'Cloudy';
      case WeatherType.rainy:
        return 'Rainy';
      case WeatherType.snowy:
        return 'Snowy';
    }
  }

  String get emoji {
    switch (this) {
      case WeatherType.sunny:
        return '☀️';
      case WeatherType.cloudy:
        return '☁️';
      case WeatherType.rainy:
        return '🌧️';
      case WeatherType.snowy:
        return '❄️';
    }
  }

  Map<String, int> get moodEffects {
    switch (this) {
      case WeatherType.sunny:
        return {'happiness': 2, 'energy': 1};
      case WeatherType.cloudy:
        return {};
      case WeatherType.rainy:
        return {'comfort': 1};
      case WeatherType.snowy:
        return {'wonder': 2};
    }
  }
}

// NEW: Food Type Extensions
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
      case FoodType.berry:
        return 'Sweet Berry';
      case FoodType.golden_apple:
        return 'Golden Apple';
      case FoodType.dragon_fruit:
        return 'Dragon Fruit';
      case FoodType.magic_mushroom:
        return 'Magic Mushroom';
      case FoodType.crystal_water:
        return 'Crystal Water';
      case FoodType.fire_pepper:
        return 'Fire Pepper';
      case FoodType.ice_cream:
        return 'Dragon Ice Cream';
      case FoodType.honey_cake:
        return 'Honey Cake';
      case FoodType.star_fruit:
        return 'Star Fruit';
      case FoodType.rainbow_candy:
        return 'Rainbow Candy';
      case FoodType.power_potion:
        return 'Power Potion';
      case FoodType.wisdom_scroll:
        return 'Wisdom Scroll';
      case FoodType.healing_herb:
        return 'Healing Herb';
      case FoodType.energy_drink:
        return 'Energy Drink';
      case FoodType.love_potion:
        return 'Love Potion';
      case FoodType.time_crystal:
        return 'Time Crystal';
      case FoodType.pumpkin_pie:
        return 'Pumpkin Pie';
      case FoodType.winter_soup:
        return 'Winter Soup';
      case FoodType.spring_salad:
        return 'Spring Salad';
      case FoodType.summer_smoothie:
        return 'Summer Smoothie';
      case FoodType.holiday_cookie:
        return 'Holiday Cookie';
      case FoodType.birthday_cake:
        return 'Birthday Cake';
      case FoodType.valentine_chocolate:
        return 'Valentine Chocolate';
      case FoodType.easter_egg:
        return 'Easter Egg';
      case FoodType.halloween_candy:
        return 'Halloween Candy';
      case FoodType.christmas_pudding:
        return 'Christmas Pudding';
      case FoodType.void_berry:
        return 'Void Berry';
      case FoodType.phoenix_feather:
        return 'Phoenix Feather';
      case FoodType.unicorn_tears:
        return 'Unicorn Tears';
      case FoodType.dragon_scale:
        return 'Dragon Scale';
      case FoodType.mermaid_pearl:
        return 'Mermaid Pearl';
      case FoodType.fairy_dust:
        return 'Fairy Dust';
      case FoodType.giant_acorn:
        return 'Giant Acorn';
      case FoodType.cosmic_honey:
        return 'Cosmic Honey';
      case FoodType.thunder_egg:
        return 'Thunder Egg';
      case FoodType.shadow_fruit:
        return 'Shadow Fruit';
      case FoodType.cooked_meal:
        return 'Cooked Meal';
      case FoodType.dragon_stew:
        return 'Dragon Stew';
      case FoodType.magic_pie:
        return 'Magic Pie';
      case FoodType.enchanted_soup:
        return 'Enchanted Soup';
      case FoodType.royal_feast:
        return 'Royal Feast';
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
      case FoodType.berry:
        return 'Sweet and juicy, perfect for snacking';
      case FoodType.golden_apple:
        return 'A magical apple that glows with golden light';
      case FoodType.dragon_fruit:
        return 'Exotic fruit beloved by all dragons';
      case FoodType.magic_mushroom:
        return 'Mysterious mushroom with magical properties';
      case FoodType.crystal_water:
        return 'Pure crystalline water from mountain springs';
      case FoodType.cooked_meal:
        return 'A delicious home-cooked meal';
      default:
        return 'A special food item for your dragon';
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
      case FoodType.berry:
        return Colors.pink;
      case FoodType.golden_apple:
        return Colors.amber;
      case FoodType.dragon_fruit:
        return Colors.deepPurple;
      case FoodType.magic_mushroom:
        return Colors.teal;
      case FoodType.crystal_water:
        return Colors.lightBlue;
      default:
        return Colors.orange;
    }
  }
}

// NEW: Activity Type Extensions
extension ActivityTypeExtension on ActivityType {
  String get displayName {
    switch (this) {
      case ActivityType.sleep:
        return 'Sleep';
      case ActivityType.bath:
        return 'Take Bath';
      case ActivityType.toilet:
        return 'Use Toilet';
      case ActivityType.cook:
        return 'Cook Food';
      case ActivityType.eat:
        return 'Eat Meal';
      case ActivityType.play:
        return 'Play with Toys';
      case ActivityType.accessorize:
        return 'Try Accessories';
      case ActivityType.exercise:
        return 'Exercise';
      case ActivityType.explore:
        return 'Explore Area';
      case ActivityType.adventure:
        return 'Go on Adventure';
      case ActivityType.rest:
        return 'Rest and Relax';
    }
  }

  String get description {
    switch (this) {
      case ActivityType.sleep:
        return 'Restore energy with a good night\'s sleep';
      case ActivityType.bath:
        return 'Get clean and fresh with a relaxing bath';
      case ActivityType.toilet:
        return 'Take care of bathroom needs';
      case ActivityType.cook:
        return 'Prepare delicious meals from ingredients';
      case ActivityType.eat:
        return 'Enjoy a meal in the kitchen';
      case ActivityType.play:
        return 'Have fun playing with various toys';
      case ActivityType.accessorize:
        return 'Try on different accessories and outfits';
      case ActivityType.exercise:
        return 'Stay fit with physical activities';
      case ActivityType.explore:
        return 'Discover new things in the environment';
      case ActivityType.adventure:
        return 'Embark on exciting adventures for rare rewards';
      case ActivityType.rest:
        return 'Take a peaceful break to recover energy';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityType.sleep:
        return Icons.bed;
      case ActivityType.bath:
        return Icons.bathtub;
      case ActivityType.toilet:
        return Icons.wc;
      case ActivityType.cook:
        return Icons.restaurant;
      case ActivityType.eat:
        return Icons.restaurant_menu;
      case ActivityType.play:
        return Icons.toys;
      case ActivityType.accessorize:
        return Icons.style;
      case ActivityType.exercise:
        return Icons.fitness_center;
      case ActivityType.explore:
        return Icons.explore;
      case ActivityType.adventure:
        return Icons.hiking;
      case ActivityType.rest:
        return Icons.chair;
    }
  }
}

// NEW: Furniture Type Extensions
extension FurnitureTypeExtension on FurnitureType {
  String get displayName {
    switch (this) {
      case FurnitureType.bed:
        return 'Bed';
      case FurnitureType.dresser:
        return 'Dresser';
      case FurnitureType.nightstand:
        return 'Nightstand';
      case FurnitureType.toilet:
        return 'Toilet';
      case FurnitureType.bathtub:
        return 'Bathtub';
      case FurnitureType.sink:
        return 'Sink';
      case FurnitureType.stove:
        return 'Stove';
      case FurnitureType.refrigerator:
        return 'Refrigerator';
      case FurnitureType.table:
        return 'Table';
      case FurnitureType.toybox:
        return 'Toy Box';
      case FurnitureType.playmat:
        return 'Play Mat';
      case FurnitureType.accessory_stand:
        return 'Accessory Stand';
    }
  }
}