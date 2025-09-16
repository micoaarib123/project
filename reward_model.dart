// models/reward_model.dart
class Reward {
  final String id;
  final RewardType type;
  final int amount;
  final String? itemId;
  final String description;
  final DateTime earnedAt;

  Reward({
    required this.id,
    required this.type,
    required this.amount,
    this.itemId,
    required this.description,
    DateTime? earnedAt,
  }) : earnedAt = earnedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'amount': amount,
    'itemId': itemId,
    'description': description,
    'earnedAt': earnedAt.toIso8601String(),
  };

  factory Reward.fromJson(Map<String, dynamic> json) => Reward(
    id: json['id'],
    type: RewardType.values.firstWhere((e) => e.name == json['type']),
    amount: json['amount'],
    itemId: json['itemId'],
    description: json['description'],
    earnedAt: DateTime.parse(json['earnedAt']),
  );
}

enum RewardType {
  coins,
  stars,
  gems,
  item,
  accessory,
  food,
  experience,
  achievement,
}

class DailyReward {
  final int day;
  final List<Reward> rewards;
  final bool isCollected;
  final bool isAvailable;

  DailyReward({
    required this.day,
    required this.rewards,
    this.isCollected = false,
    this.isAvailable = false,
  });

  Map<String, dynamic> toJson() => {
    'day': day,
    'rewards': rewards.map((r) => r.toJson()).toList(),
    'isCollected': isCollected,
    'isAvailable': isAvailable,
  };

  factory DailyReward.fromJson(Map<String, dynamic> json) => DailyReward(
    day: json['day'],
    rewards: (json['rewards'] as List).map((r) => Reward.fromJson(r)).toList(),
    isCollected: json['isCollected'] ?? false,
    isAvailable: json['isAvailable'] ?? false,
  );
}

class LevelReward {
  final int level;
  final List<Reward> rewards;
  final bool isUnlocked;

  LevelReward({
    required this.level,
    required this.rewards,
    this.isUnlocked = false,
  });

  Map<String, dynamic> toJson() => {
    'level': level,
    'rewards': rewards.map((r) => r.toJson()).toList(),
    'isUnlocked': isUnlocked,
  };

  factory LevelReward.fromJson(Map<String, dynamic> json) => LevelReward(
    level: json['level'],
    rewards: (json['rewards'] as List).map((r) => Reward.fromJson(r)).toList(),
    isUnlocked: json['isUnlocked'] ?? false,
  );
}

class AchievementReward {
  final String achievementId;
  final String title;
  final String description;
  final List<Reward> rewards;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  AchievementReward({
    required this.achievementId,
    required this.title,
    required this.description,
    required this.rewards,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
    'achievementId': achievementId,
    'title': title,
    'description': description,
    'rewards': rewards.map((r) => r.toJson()).toList(),
    'isUnlocked': isUnlocked,
    'unlockedAt': unlockedAt?.toIso8601String(),
  };

  factory AchievementReward.fromJson(Map<String, dynamic> json) => AchievementReward(
    achievementId: json['achievementId'],
    title: json['title'],
    description: json['description'],
    rewards: (json['rewards'] as List).map((r) => Reward.fromJson(r)).toList(),
    isUnlocked: json['isUnlocked'] ?? false,
    unlockedAt: json['unlockedAt'] != null ? DateTime.parse(json['unlockedAt']) : null,
  );
}