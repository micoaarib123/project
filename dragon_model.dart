enum DragonStage {
  egg,
  baby,
  adult,
  old,
}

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

class DragonModel {
  DragonStage stage;
  DragonMood mood;
  int growthPoints;
  int happiness;
  List<String> accessories;

  DragonModel({
    this.stage = DragonStage.egg,
    this.mood = DragonMood.happy,
    this.growthPoints = 0,
    this.happiness = 50,
    List<String>? accessories,
  }) : accessories = accessories ?? [];

  // Update dragon's mood
  void updateMood(DragonMood newMood) {
    mood = newMood;
  }

  // Add growth points and check for stage upgrade
  void addGrowth(int value) {
    growthPoints += value;

    // Check if dragon should upgrade to next stage
    if (_shouldUpgradeStage()) {
      upgradeStage();
    }
  }

  // Check if dragon has enough growth points to upgrade
  bool _shouldUpgradeStage() {
    switch (stage) {
      case DragonStage.egg:
        return growthPoints >= 50; // Egg to baby
      case DragonStage.baby:
        return growthPoints >= 150; // Baby to adult
      case DragonStage.adult:
        return growthPoints >= 300; // Adult to old
      case DragonStage.old:
        return false; // Old is final stage
    }
  }

  // Upgrade dragon to next stage
  void upgradeStage() {
    switch (stage) {
      case DragonStage.egg:
        stage = DragonStage.baby;
        break;
      case DragonStage.baby:
        stage = DragonStage.adult;
        break;
      case DragonStage.adult:
        stage = DragonStage.old;
        break;
      case DragonStage.old:
      // Already at final stage
        break;
    }
  }

  // Get correct image path based on stage and mood
  String getImagePath() {
    switch (stage) {
      case DragonStage.egg:
      // Special case: if growth points are close to hatching, show cracked egg
        if (growthPoints >= 40) {
          return 'assets/images/cracked_cartoon_dragon_egg.png';
        }
        return 'assets/images/cartoon_egg.png';

      case DragonStage.baby:
        return _getBabyImagePath();

      case DragonStage.adult:
        return _getAdultImagePath();

      case DragonStage.old:
        return _getOldImagePath();
    }
  }

  // Get baby dragon image based on mood
  String _getBabyImagePath() {
    switch (mood) {
      case DragonMood.happy:
      case DragonMood.excited:
      case DragonMood.playful:
      case DragonMood.loving:
        return 'assets/images/happy_baby.png';

      case DragonMood.sad:
      case DragonMood.angry:
      case DragonMood.sick:
        return 'assets/images/sad_baby.png';

      case DragonMood.sleeping:
      case DragonMood.tired:
        return 'assets/images/sleeping_baby.png';

      case DragonMood.hungry:
      default:
        return 'assets/images/idle_baby.png';
    }
  }

  // Get adult dragon image based on mood
  String _getAdultImagePath() {
    switch (mood) {
      case DragonMood.happy:
      case DragonMood.excited:
      case DragonMood.playful:
      case DragonMood.loving:
        return 'assets/images/happy_adult.png';

      case DragonMood.sad:
      case DragonMood.angry:
      case DragonMood.sick:
        return 'assets/images/sad_adult.png';

      case DragonMood.sleeping:
      case DragonMood.tired:
        return 'assets/images/sleeping_adult.png';

      case DragonMood.hungry:
      default:
        return 'assets/images/idle_adult.png';
    }
  }

  // Get old dragon image based on mood
  String _getOldImagePath() {
    switch (mood) {
      case DragonMood.happy:
      case DragonMood.excited:
      case DragonMood.playful:
      case DragonMood.loving:
        return 'assets/images/happy_old.png';

      case DragonMood.sad:
      case DragonMood.angry:
      case DragonMood.sick:
        return 'assets/images/sad_old.png';

      case DragonMood.sleeping:
      case DragonMood.tired:
        return 'assets/images/sleeping_old.png';

      case DragonMood.hungry:
      // Use alternate idle old image for variety when hungry
        return growthPoints % 2 == 0
            ? 'assets/images/idle_old.png'
            : 'assets/images/idle_oldie.png';

      default:
      // Use alternate idle old image for variety
        return growthPoints % 2 == 0
            ? 'assets/images/idle_old.png'
            : 'assets/images/idle_oldie.png';
    }
  }

  // Add accessory to dragon
  void addAccessory(String accessory) {
    if (!accessories.contains(accessory)) {
      accessories.add(accessory);
    }
  }

  // Remove accessory from dragon
  void removeAccessory(String accessory) {
    accessories.remove(accessory);
  }

  // Update happiness with bounds checking
  void updateHappiness(int value) {
    happiness = (happiness + value).clamp(0, 100);

    // Update mood based on happiness level
    if (happiness >= 90) {
      updateMood(DragonMood.excited);
    } else if (happiness >= 70) {
      updateMood(DragonMood.happy);
    } else if (happiness >= 50) {
      updateMood(DragonMood.playful);
    } else if (happiness >= 30) {
      updateMood(DragonMood.tired);
    } else if (happiness >= 15) {
      updateMood(DragonMood.sad);
    } else {
      updateMood(DragonMood.angry);
    }
  }

  // Check if dragon needs attention
  bool get needsAttention => happiness < 30;

  // Check if dragon is fully grown
  bool get isFullyGrown => stage == DragonStage.old;

  // Get growth progress as percentage for current stage
  double get growthProgress {
    switch (stage) {
      case DragonStage.egg:
        return (growthPoints / 50).clamp(0.0, 1.0);
      case DragonStage.baby:
        return ((growthPoints - 50) / 100).clamp(0.0, 1.0);
      case DragonStage.adult:
        return ((growthPoints - 150) / 150).clamp(0.0, 1.0);
      case DragonStage.old:
        return 1.0; // Fully grown
    }
  }

  // Get mood description
  String get moodDescription {
    switch (mood) {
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

  // Get mood emoji
  String get moodEmoji {
    switch (mood) {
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

  // Convert DragonModel to JSON for saving
  Map<String, dynamic> toJson() {
    return {
      'stage': stage.name,
      'mood': mood.name,
      'growthPoints': growthPoints,
      'happiness': happiness,
      'accessories': accessories,
    };
  }

  // Create DragonModel from JSON for loading
  factory DragonModel.fromJson(Map<String, dynamic> json) {
    return DragonModel(
      stage: DragonStage.values.firstWhere(
            (stage) => stage.name == json['stage'],
        orElse: () => DragonStage.egg,
      ),
      mood: DragonMood.values.firstWhere(
            (mood) => mood.name == json['mood'],
        orElse: () => DragonMood.happy,
      ),
      growthPoints: json['growthPoints'] ?? 0,
      happiness: json['happiness'] ?? 50,
      accessories: List<String>.from(json['accessories'] ?? []),
    );
  }

  @override
  String toString() {
    return 'DragonModel(stage: $stage, mood: $mood, growth: $growthPoints, happiness: $happiness, accessories: $accessories)';
  }
}