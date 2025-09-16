// monetization_manager.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../monetization/ad_service.dart';
import '../monetization/purchase_service.dart';
import '../monetization/coin_manager.dart';
import '../monetization/daily_bonus_manager.dart';
import '../monetization/reward_system.dart';

/// Central monetization manager that coordinates all monetization features
class MonetizationManager {
  static final MonetizationManager _instance = MonetizationManager._internal();
  static MonetizationManager get instance => _instance;
  MonetizationManager._internal();

  // Service instances
  late final AdService _adService;
  late final PurchaseService _purchaseService;
  late final CoinManager _coinManager;
  late final DailyBonusManager _dailyBonusManager;
  late final RewardSystem _rewardSystem;

  // State
  bool _isInitialized = false;
  DateTime? _sessionStartTime;
  int _gamesPlayedThisSession = 0;
  int _levelupsThisSession = 0;

  // Getters for services
  AdService get adService => _adService;
  PurchaseService get purchaseService => _purchaseService;
  CoinManager get coinManager => _coinManager;
  DailyBonusManager get dailyBonusManager => _dailyBonusManager;
  RewardSystem get rewardSystem => _rewardSystem;

  /// Initialize all monetization services
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      debugPrint('MonetizationManager: Starting initialization...');

      // Initialize services in dependency order
      _coinManager = CoinManager.instance;
      await _coinManager.initialize();

      _purchaseService = PurchaseService.instance;
      await _purchaseService.initialize();

      _dailyBonusManager = DailyBonusManager.instance;
      await _dailyBonusManager.initialize();

      _rewardSystem = RewardSystem.instance;
      await _rewardSystem.initialize();

      _adService = AdService.instance;
      await _adService.initialize();

      _sessionStartTime = DateTime.now();
      _isInitialized = true;

      debugPrint('MonetizationManager: Initialization complete');
    } catch (e) {
      debugPrint('MonetizationManager: Failed to initialize - $e');
      rethrow;
    }
  }

  /// Handle game completed event
  void onGameCompleted({
    required int baseCoins,
    required int score,
    required String gameType,
  }) {
    _gamesPlayedThisSession++;

    // Award base coins
    _coinManager.addCoins(baseCoins, 'game_completion');

    // Check for interstitial ad opportunity
    if (_shouldShowInterstitialAd()) {
      _showInterstitialAd(context: 'game_completion');
    }

    // Check daily bonus eligibility
    _dailyBonusManager.checkDailyBonus();
  }

  /// Handle level up event
  void onLevelUp(int newLevel) {
    _levelupsThisSession++;

    // Award level up bonus
    final bonus = _rewardSystem.getLevelUpReward(newLevel);
    if (bonus > 0) {
      _coinManager.addCoins(bonus, 'level_up');
    }

    // Check for interstitial ad opportunity
    if (_shouldShowInterstitialAdForLevelUp()) {
      _showInterstitialAd(context: 'level_up');
    }
  }

  /// Show rewarded ad for double coins
  Future<bool> showDoubleCoinsAd({
    required int baseCoins,
    required VoidCallback onSuccess,
  }) async {
    final success = await _adService.showRewardedAd(
      onRewardEarned: () {
        final bonusCoins = baseCoins; // Double the coins
        _coinManager.addCoins(bonusCoins, 'rewarded_ad_double_coins');
        onSuccess();
      },
    );

    return success;
  }

  /// Show rewarded ad for free food
  Future<bool> showFreeFoodAd({
    required String foodType,
    required VoidCallback onSuccess,
  }) async {
    final success = await _adService.showRewardedAd(
      onRewardEarned: () {
        // Award the food (implement based on your food system)
        _rewardSystem.awardFreeFood(foodType);
        onSuccess();
      },
    );

    return success;
  }

  /// Show rewarded ad for coins
  Future<bool> showCoinRewardAd({
    required VoidCallback onSuccess,
  }) async {
    final success = await _adService.showRewardedAd(
      onRewardEarned: () {
        _coinManager.awardAdReward(); // Uses the predefined ad reward amount
        _rewardSystem.awardAdReward();
        onSuccess();
      },
    );

    return success;
  }

  /// Handle in-app purchase completion
  void onPurchaseCompleted({
    required String productId,
    required double price,
    required String currency,
  }) {
    debugPrint('MonetizationManager: Purchase completed - $productId');

    // Handle specific purchase types
    if (productId == 'remove_ads') {
      _purchaseService.setAdFreeStatus(true);
    }
  }

  /// Check if should show interstitial ad after game
  bool _shouldShowInterstitialAd() {
    // Don't show if user has ad-free purchase
    if (_purchaseService.isAdFree) return false;

    // Check game count threshold (every 3 games)
    return _gamesPlayedThisSession >= 3;
  }

  /// Check if should show interstitial ad after level up
  bool _shouldShowInterstitialAdForLevelUp() {
    if (_purchaseService.isAdFree) return false;

    // Show ad every 2 level ups
    return _levelupsThisSession >= 2;
  }

  /// Show interstitial ad
  Future<void> _showInterstitialAd({required String context}) async {
    debugPrint('MonetizationManager: Showing interstitial ad - $context');

    // Reset counters when showing ad
    if (context == 'game_completion') {
      _gamesPlayedThisSession = 0;
    } else if (context == 'level_up') {
      _levelupsThisSession = 0;
    }

    // Note: You'll need to implement interstitial ads in AdService
    // For now, just reset the counters
  }

  /// Get current monetization status
  Map<String, dynamic> getStatus() {
    return {
      'initialized': _isInitialized,
      'coins': _coinManager.coins,
      'is_ad_free': _purchaseService.isAdFree,
      'daily_bonus_available': _dailyBonusManager.isBonusAvailable,
      'session_duration_minutes': _sessionStartTime != null
          ? DateTime.now().difference(_sessionStartTime!).inMinutes
          : 0,
      'games_this_session': _gamesPlayedThisSession,
      'ads_ready': {
        'rewarded': _adService.isRewardedAdReady,
        'banner': _adService.isBannerAdReady,
      },
    };
  }

  /// Handle app lifecycle changes
  void onAppResumed() {
    _dailyBonusManager.checkDailyBonus();
    debugPrint('MonetizationManager: App resumed');
  }

  void onAppPaused() {
    final sessionDuration = _sessionStartTime != null
        ? DateTime.now().difference(_sessionStartTime!).inMinutes
        : 0;
    debugPrint('MonetizationManager: App paused - Session: ${sessionDuration}min, Games: $_gamesPlayedThisSession');
  }

  /// Reset session counters (useful for testing)
  void resetSessionCounters() {
    _gamesPlayedThisSession = 0;
    _levelupsThisSession = 0;
    _sessionStartTime = DateTime.now();
    debugPrint('MonetizationManager: Session counters reset');
  }

  /// Get session stats
  Map<String, dynamic> getSessionStats() {
    return {
      'games_played': _gamesPlayedThisSession,
      'levelups': _levelupsThisSession,
      'session_duration_minutes': _sessionStartTime != null
          ? DateTime.now().difference(_sessionStartTime!).inMinutes
          : 0,
      'session_start': _sessionStartTime?.toIso8601String(),
    };
  }

  /// Dispose all services
  void dispose() {
    _adService.dispose();
    _purchaseService.dispose();
    _coinManager.dispose();

    debugPrint('MonetizationManager: Disposed');
  }
}

/// Simple ad configuration
class AdConfig {
  static const int gamesBeforeInterstitial = 3;
  static const int levelsBeforeInterstitial = 2;
  static const bool showBannerAds = true;
  static const bool showRewardedAds = true;
}

/// Extension for easy access to monetization from widgets
extension MonetizationContext on BuildContext {
  MonetizationManager get monetization => MonetizationManager.instance;
}