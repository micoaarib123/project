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

class DragonModel {
  DragonStage stage;
  DragonMood mood;
  int growthPoints;
  int happiness;
  List<String> accessories;

  DragonModel({
    this.stage = DragonStage.egg,
    this.mood = DragonMood.idle,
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
          return 'assets/images/cracked cartoon dragon egg.jpg';
        }
        return 'assets/images/cartoon egg.jpg';

      case DragonStage.baby:
        switch (mood) {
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
        switch (mood) {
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
        switch (mood) {
          case DragonMood.idle:
          // Use alternate idle old image for variety
            return growthPoints % 2 == 0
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
    if (happiness >= 80) {
      updateMood(DragonMood.happy);
    } else if (happiness <= 20) {
      updateMood(DragonMood.sad);
    } else {
      updateMood(DragonMood.idle);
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
      ),
      mood: DragonMood.values.firstWhere(
            (mood) => mood.name == json['mood'],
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