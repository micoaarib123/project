// models/user_profile.dart
import 'dart:convert';

class UserProfile {
  final String userId;
  final String playerName;
  final String? avatarPath;
  final DateTime createdAt;
  final DateTime lastPlayedAt;

  // Player Statistics
  final int totalPlayTime; // in minutes
  final int daysPlayed;
  final int consecutiveDays;
  final PlayerLevel level;

  // Achievements and Progress
  final List<String> unlockedAchievements;
  final List<String> completedChallenges;
  final Map<String, int> gameStats; // game_id -> best_score

  // Preferences
  final GameSettings settings;
  final List<String> favoriteActivities;

  // Social/Optional Features
  final String? friendCode;
  final List<String> friendIds;
  final bool allowFriendRequests;

  // Progress Tracking
  final Map<String, DateTime> milestoneReached;
  final Map<String, int> counters; // Various game counters

  UserProfile({
    required this.userId,
    required this.playerName,
    this.avatarPath,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
    this.totalPlayTime = 0,
    this.daysPlayed = 0,
    this.consecutiveDays = 0,
    PlayerLevel? level,
    List<String>? unlockedAchievements,
    List<String>? completedChallenges,
    Map<String, int>? gameStats,
    GameSettings? settings,
    List<String>? favoriteActivities,
    this.friendCode,
    List<String>? friendIds,
    this.allowFriendRequests = true,
    Map<String, DateTime>? milestoneReached,
    Map<String, int>? counters,
  }) : createdAt = createdAt ?? DateTime.now(),
        lastPlayedAt = lastPlayedAt ?? DateTime.now(),
        level = level ?? PlayerLevel(level: 1, experience: 0),
        unlockedAchievements = unlockedAchievements ?? [],
        completedChallenges = completedChallenges ?? [],
        gameStats = gameStats ?? {},
        settings = settings ?? GameSettings(),
        favoriteActivities = favoriteActivities ?? [],
        friendIds = friendIds ?? [],
        milestoneReached = milestoneReached ?? {},
        counters = counters ?? {};

  // Calculate derived properties
  double get averagePlayTimePerDay => daysPlayed > 0 ? totalPlayTime / daysPlayed : 0;

  bool get isNewPlayer => daysPlayed <= 3;
  bool get isVeteranPlayer => daysPlayed >= 30;
  bool get isActivePlayer => DateTime.now().difference(lastPlayedAt).inDays <= 1;

  int get totalAchievements => unlockedAchievements.length;
  int get totalChallengesCompleted => completedChallenges.length;

  // Player title based on progress
  String get playerTitle {
    if (level.level >= 50) return 'Dragon Master';
    if (level.level >= 30) return 'Dragon Expert';
    if (level.level >= 15) return 'Dragon Trainer';
    if (level.level >= 5) return 'Dragon Caretaker';
    return 'Dragon Newbie';
  }

  // Get favorite activity
  String? get topActivity {
    if (favoriteActivities.isEmpty) return null;
    return favoriteActivities.first;
  }

  // Copy with method for updates
  UserProfile copyWith({
    String? playerName,
    String? avatarPath,
    DateTime? lastPlayedAt,
    int? totalPlayTime,
    int? daysPlayed,
    int? consecutiveDays,
    PlayerLevel? level,
    List<String>? unlockedAchievements,
    List<String>? completedChallenges,
    Map<String, int>? gameStats,
    GameSettings? settings,
    List<String>? favoriteActivities,
    String? friendCode,
    List<String>? friendIds,
    bool? allowFriendRequests,
    Map<String, DateTime>? milestoneReached,
    Map<String, int>? counters,
  }) {
    return UserProfile(
      userId: userId,
      playerName: playerName ?? this.playerName,
      avatarPath: avatarPath ?? this.avatarPath,
      createdAt: createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      totalPlayTime: totalPlayTime ?? this.totalPlayTime,
      daysPlayed: daysPlayed ?? this.daysPlayed,
      consecutiveDays: consecutiveDays ?? this.consecutiveDays,
      level: level ?? this.level,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      completedChallenges: completedChallenges ?? this.completedChallenges,
      gameStats: gameStats ?? this.gameStats,
      settings: settings ?? this.settings,
      favoriteActivities: favoriteActivities ?? this.favoriteActivities,
      friendCode: friendCode ?? this.friendCode,
      friendIds: friendIds ?? this.friendIds,
      allowFriendRequests: allowFriendRequests ?? this.allowFriendRequests,
      milestoneReached: milestoneReached ?? this.milestoneReached,
      counters: counters ?? this.counters,
    );
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'playerName': playerName,
      'avatarPath': avatarPath,
      'createdAt': createdAt.toIso8601String(),
      'lastPlayedAt': lastPlayedAt.toIso8601String(),
      'totalPlayTime': totalPlayTime,
      'daysPlayed': daysPlayed,
      'consecutiveDays': consecutiveDays,
      'level': level.toJson(),
      'unlockedAchievements': unlockedAchievements,
      'completedChallenges': completedChallenges,
      'gameStats': gameStats,
      'settings': settings.toJson(),
      'favoriteActivities': favoriteActivities,
      'friendCode': friendCode,
      'friendIds': friendIds,
      'allowFriendRequests': allowFriendRequests,
      'milestoneReached': milestoneReached.map(
            (key, value) => MapEntry(key, value.toIso8601String()),
      ),
      'counters': counters,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      userId: json['userId'],
      playerName: json['playerName'],
      avatarPath: json['avatarPath'],
      createdAt: DateTime.parse(json['createdAt']),
      lastPlayedAt: DateTime.parse(json['lastPlayedAt']),
      totalPlayTime: json['totalPlayTime'] ?? 0,
      daysPlayed: json['daysPlayed'] ?? 0,
      consecutiveDays: json['consecutiveDays'] ?? 0,
      level: PlayerLevel.fromJson(json['level'] ?? {}),
      unlockedAchievements: List<String>.from(json['unlockedAchievements'] ?? []),
      completedChallenges: List<String>.from(json['completedChallenges'] ?? []),
      gameStats: Map<String, int>.from(json['gameStats'] ?? {}),
      settings: GameSettings.fromJson(json['settings'] ?? {}),
      favoriteActivities: List<String>.from(json['favoriteActivities'] ?? []),
      friendCode: json['friendCode'],
      friendIds: List<String>.from(json['friendIds'] ?? []),
      allowFriendRequests: json['allowFriendRequests'] ?? true,
      milestoneReached: (json['milestoneReached'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, DateTime.parse(value)),
      ) ?? {},
      counters: Map<String, int>.from(json['counters'] ?? {}),
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserProfile.fromJsonString(String jsonStr) {
    return UserProfile.fromJson(jsonDecode(jsonStr));
  }
}

class PlayerLevel {
  final int level;
  final int experience;
  final int experienceToNext;

  PlayerLevel({
    required this.level,
    required this.experience,
    int? experienceToNext,
  }) : experienceToNext = experienceToNext ?? _calculateExpToNext(level);

  static int _calculateExpToNext(int level) {
    return (level * 100) + (level * 50); // Increasing XP requirement
  }

  double get progressToNext {
    if (experienceToNext <= 0) return 1.0;
    return (experience % experienceToNext) / experienceToNext;
  }

  bool get canLevelUp => experience >= experienceToNext;

  PlayerLevel levelUp() {
    if (!canLevelUp) return this;

    return PlayerLevel(
      level: level + 1,
      experience: experience - experienceToNext,
    );
  }

  PlayerLevel addExperience(int exp) {
    return PlayerLevel(
      level: level,
      experience: experience + exp,
      experienceToNext: experienceToNext,
    );
  }

  Map<String, dynamic> toJson() => {
    'level': level,
    'experience': experience,
    'experienceToNext': experienceToNext,
  };

  factory PlayerLevel.fromJson(Map<String, dynamic> json) {
    return PlayerLevel(
      level: json['level'] ?? 1,
      experience: json['experience'] ?? 0,
      experienceToNext: json['experienceToNext'],
    );
  }
}

class GameSettings {
  final bool soundEnabled;
  final bool musicEnabled;
  final bool notificationsEnabled;
  final bool hapticFeedbackEnabled;
  final double masterVolume;
  final double sfxVolume;
  final double musicVolume;
  final String language;
  final bool darkModeEnabled;
  final bool reducedAnimations;
  final bool showHints;
  final int autoSaveInterval; // in minutes

  const GameSettings({
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.notificationsEnabled = true,
    this.hapticFeedbackEnabled = true,
    this.masterVolume = 0.8,
    this.sfxVolume = 0.8,
    this.musicVolume = 0.6,
    this.language = 'en',
    this.darkModeEnabled = false,
    this.reducedAnimations = false,
    this.showHints = true,
    this.autoSaveInterval = 5,
  });

  GameSettings copyWith({
    bool? soundEnabled,
    bool? musicEnabled,
    bool? notificationsEnabled,
    bool? hapticFeedbackEnabled,
    double? masterVolume,
    double? sfxVolume,
    double? musicVolume,
    String? language,
    bool? darkModeEnabled,
    bool? reducedAnimations,
    bool? showHints,
    int? autoSaveInterval,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      hapticFeedbackEnabled: hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
      masterVolume: masterVolume ?? this.masterVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      language: language ?? this.language,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      reducedAnimations: reducedAnimations ?? this.reducedAnimations,
      showHints: showHints ?? this.showHints,
      autoSaveInterval: autoSaveInterval ?? this.autoSaveInterval,
    );
  }

  Map<String, dynamic> toJson() => {
    'soundEnabled': soundEnabled,
    'musicEnabled': musicEnabled,
    'notificationsEnabled': notificationsEnabled,
    'hapticFeedbackEnabled': hapticFeedbackEnabled,
    'masterVolume': masterVolume,
    'sfxVolume': sfxVolume,
    'musicVolume': musicVolume,
    'language': language,
    'darkModeEnabled': darkModeEnabled,
    'reducedAnimations': reducedAnimations,
    'showHints': showHints,
    'autoSaveInterval': autoSaveInterval,
  };

  factory GameSettings.fromJson(Map<String, dynamic> json) {
    return GameSettings(
      soundEnabled: json['soundEnabled'] ?? true,
      musicEnabled: json['musicEnabled'] ?? true,
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] ?? true,
      masterVolume: (json['masterVolume'] as num?)?.toDouble() ?? 0.8,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.8,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.6,
      language: json['language'] ?? 'en',
      darkModeEnabled: json['darkModeEnabled'] ?? false,
      reducedAnimations: json['reducedAnimations'] ?? false,
      showHints: json['showHints'] ?? true,
      autoSaveInterval: json['autoSaveInterval'] ?? 5,
    );
  }
}

// Player statistics for detailed tracking
class PlayerStatistics {
  final Map<String, int> activityCounts;
  final Map<String, int> itemsUsed;
  final Map<String, Duration> timeSpentInActivities;
  final DateTime firstLaunch;
  final int totalSessions;
  final Duration longestSession;
  final List<String> favoriteFeatures;

  PlayerStatistics({
    Map<String, int>? activityCounts,
    Map<String, int>? itemsUsed,
    Map<String, Duration>? timeSpentInActivities,
    DateTime? firstLaunch,
    this.totalSessions = 0,
    Duration? longestSession,
    List<String>? favoriteFeatures,
  }) : activityCounts = activityCounts ?? {},
        itemsUsed = itemsUsed ?? {},
        timeSpentInActivities = timeSpentInActivities ?? {},
        firstLaunch = firstLaunch ?? DateTime.now(),
        longestSession = longestSession ?? Duration.zero,
        favoriteFeatures = favoriteFeatures ?? [];

  Map<String, dynamic> toJson() => {
    'activityCounts': activityCounts,
    'itemsUsed': itemsUsed,
    'timeSpentInActivities': timeSpentInActivities.map(
          (key, duration) => MapEntry(key, duration.inSeconds),
    ),
    'firstLaunch': firstLaunch.toIso8601String(),
    'totalSessions': totalSessions,
    'longestSession': longestSession.inSeconds,
    'favoriteFeatures': favoriteFeatures,
  };

  factory PlayerStatistics.fromJson(Map<String, dynamic> json) {
    return PlayerStatistics(
      activityCounts: Map<String, int>.from(json['activityCounts'] ?? {}),
      itemsUsed: Map<String, int>.from(json['itemsUsed'] ?? {}),
      timeSpentInActivities: (json['timeSpentInActivities'] as Map<String, dynamic>?)?.map(
            (key, seconds) => MapEntry(key, Duration(seconds: seconds)),
      ) ?? {},
      firstLaunch: json['firstLaunch'] != null ? DateTime.parse(json['firstLaunch']) : DateTime.now(),
      totalSessions: json['totalSessions'] ?? 0,
      longestSession: Duration(seconds: json['longestSession'] ?? 0),
      favoriteFeatures: List<String>.from(json['favoriteFeatures'] ?? []),
    );
  }
}