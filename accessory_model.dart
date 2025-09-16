import 'package:flutter/material.dart';

/// Enum defining different types of dragon accessories
enum AccessoryType {
  hat,
  glasses,
  wings,
  scarf,
  shoes,
  misc,
}

/// Model class representing a dragon accessory that can be overlaid on dragon images
class AccessoryModel {
  /// Unique identifier for the accessory
  final String id;

  /// Display name shown to players (e.g., "Red Party Hat")
  final String name;

  /// Type category of the accessory
  final AccessoryType type;

  /// Position offset relative to dragon image center
  final Offset position;

  /// Size of the accessory relative to dragon (1.0 = same size as dragon)
  final double size;

  /// Optional color for creating variations of the same accessory
  final Color? color;

  /// Path to asset image file (null if using widgetOverlay)
  final String? assetPath;

  /// Flutter widget for code-based accessories (null if using assetPath)
  final Widget? widgetOverlay;

  /// Description for accessibility and tooltips
  final String description;

  /// Whether this accessory is unlocked by default
  final bool isUnlocked;

  /// Cost in game currency (0 if free)
  final int cost;

  const AccessoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
    this.size = 1.0,
    this.color,
    this.assetPath,
    this.widgetOverlay,
    required this.description,
    this.isUnlocked = true,
    this.cost = 0,
  }) : assert(
  (assetPath != null) != (widgetOverlay != null),
  'Either assetPath or widgetOverlay must be provided, but not both',
  );

  /// Creates a copy of this accessory with modified properties
  AccessoryModel copyWith({
    String? id,
    String? name,
    AccessoryType? type,
    Offset? position,
    double? size,
    Color? color,
    String? assetPath,
    Widget? widgetOverlay,
    String? description,
    bool? isUnlocked,
    int? cost,
  }) {
    return AccessoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      position: position ?? this.position,
      size: size ?? this.size,
      color: color ?? this.color,
      assetPath: assetPath ?? this.assetPath,
      widgetOverlay: widgetOverlay ?? this.widgetOverlay,
      description: description ?? this.description,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      cost: cost ?? this.cost,
    );
  }

  /// Creates a colored variation of this accessory
  AccessoryModel withColor(Color newColor, String colorName) {
    return copyWith(
      id: '${id}_${colorName.toLowerCase()}',
      name: '$colorName $name',
      color: newColor,
    );
  }

  /// Whether this accessory uses an asset image
  bool get isAssetBased => assetPath != null;

  /// Whether this accessory uses a Flutter widget
  bool get isWidgetBased => widgetOverlay != null;

  @override
  String toString() {
    return 'AccessoryModel(id: $id, name: $name, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccessoryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Extension to get display names for AccessoryType enum
extension AccessoryTypeExtension on AccessoryType {
  String get displayName {
    switch (this) {
      case AccessoryType.hat:
        return 'Hats';
      case AccessoryType.glasses:
        return 'Glasses';
      case AccessoryType.wings:
        return 'Wings';
      case AccessoryType.scarf:
        return 'Scarves';
      case AccessoryType.shoes:
        return 'Shoes';
      case AccessoryType.misc:
        return 'Miscellaneous';
    }
  }

  String get emoji {
    switch (this) {
      case AccessoryType.hat:
        return '🎩';
      case AccessoryType.glasses:
        return '🕶️';
      case AccessoryType.wings:
        return '🦋';
      case AccessoryType.scarf:
        return '🧣';
      case AccessoryType.shoes:
        return '👟';
      case AccessoryType.misc:
        return '✨';
    }
  }
}

/// Collection of predefined kid-friendly accessories
class DragonAccessories {
  /// Expanded widget-based accessories perfect for ages 4-12
  static List<AccessoryModel> get widgetAccessories => [
    // GLASSES COLLECTION (12 items)
    AccessoryModel(
      id: 'cool_sunglasses',
      name: 'Cool Sunglasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Super cool sunglasses for sunny dragon adventures!',
      widgetOverlay: Container(
        width: 80,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'rainbow_glasses',
      name: 'Rainbow Glasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Magical rainbow glasses that make everything colorful!',
      widgetOverlay: Container(
        width: 80,
        height: 30,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.purple],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'heart_glasses',
      name: 'Love Heart Glasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Adorable heart-shaped glasses full of love!',
      cost: 25,
      widgetOverlay: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.7),
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: CustomPaint(
              painter: HeartPainter(Colors.pink.withOpacity(0.7)),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 30,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.pink.withOpacity(0.7),
              border: Border.all(color: Colors.red, width: 2),
            ),
            child: CustomPaint(
              painter: HeartPainter(Colors.pink.withOpacity(0.7)),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'star_glasses',
      name: 'Star Glasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Sparkly star-shaped glasses for magical adventures!',
      cost: 30,
      widgetOverlay: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            child: const Icon(Icons.star, color: Colors.yellow, size: 30),
          ),
          const SizedBox(width: 10),
          Container(
            width: 30,
            height: 30,
            child: const Icon(Icons.star, color: Colors.yellow, size: 30),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'round_glasses',
      name: 'Smart Round Glasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Classic round glasses for the smartest dragons!',
      widgetOverlay: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 3),
            ),
          ),
          Container(
            width: 8,
            height: 3,
            color: Colors.black,
          ),
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 3),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'gaming_glasses',
      name: 'Gaming Glasses',
      type: AccessoryType.glasses,
      position: const Offset(0, -20),
      size: 0.8,
      description: 'Special glasses for dragon gamers!',
      cost: 35,
      widgetOverlay: Container(
        width: 80,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.cyan, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    // HAT COLLECTION (15 items)
    AccessoryModel(
      id: 'birthday_hat',
      name: 'Birthday Party Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -60),
      size: 0.9,
      description: 'Perfect for dragon birthday celebrations!',
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 60,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.pink, Colors.purple],
              ),
            ),
            child: CustomPaint(
              painter: TrianglePainter(Colors.transparent),
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.yellow,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'wizard_hat',
      name: 'Magical Wizard Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -70),
      size: 0.9,
      description: 'A mystical hat for casting dragon spells!',
      cost: 60,
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 50,
            height: 90,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.indigo],
              ),
            ),
            child: CustomPaint(
              painter: TrianglePainter(Colors.transparent),
            ),
          ),
          Positioned(
            top: 10,
            left: 15,
            child: Row(
              children: List.generate(3, (i) => Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 2),
                decoration: const BoxDecoration(
                  color: Colors.yellow,
                  shape: BoxShape.circle,
                ),
              )),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'chef_hat',
      name: 'Master Chef Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -65),
      size: 0.8,
      description: 'For dragons who love to cook!',
      cost: 40,
      widgetOverlay: Container(
        width: 70,
        height: 80,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
          border: Border.fromBorderSide(BorderSide(color: Colors.grey, width: 2)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(3, (i) => Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.grey,
                  shape: BoxShape.circle,
                ),
              )),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'cowboy_hat',
      name: 'Wild West Cowboy Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -55),
      size: 0.9,
      description: 'Yeehaw! Perfect for dragon cowboys!',
      cost: 45,
      widgetOverlay: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 90,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.brown,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.brown[800]!, width: 2),
            ),
          ),
          Container(
            width: 60,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.brown,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.brown[800]!, width: 2),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'baseball_cap',
      name: 'Cool Baseball Cap',
      type: AccessoryType.hat,
      position: const Offset(0, -50),
      size: 0.8,
      description: 'Sporty cap for athletic dragons!',
      widgetOverlay: Stack(
        children: [
          Container(
            width: 70,
            height: 35,
            decoration: const BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
            ),
          ),
          Positioned(
            bottom: 5,
            left: -15,
            child: Container(
              width: 40,
              height: 15,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'santa_hat',
      name: 'Santa Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -60),
      size: 0.9,
      description: 'Ho ho ho! Perfect for Christmas dragons!',
      cost: 50,
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 60,
            height: 80,
            decoration: const BoxDecoration(
              color: Colors.red,
            ),
            child: CustomPaint(
              painter: TrianglePainter(Colors.red),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 70,
              height: 15,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(7)),
              ),
            ),
          ),
          Positioned(
            top: 5,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'graduation_cap',
      name: 'Graduation Cap',
      type: AccessoryType.hat,
      position: const Offset(0, -55),
      size: 0.8,
      description: 'For the smartest dragons who graduated!',
      cost: 70,
      widgetOverlay: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 80,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
          Container(
            width: 60,
            height: 25,
            decoration: const BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
          ),
          Positioned(
            top: -5,
            right: 10,
            child: Container(
              width: 20,
              height: 2,
              color: Colors.yellow,
            ),
          ),
        ],
      ),
    ),

    // WINGS COLLECTION (8 items)
    AccessoryModel(
      id: 'fairy_wings',
      name: 'Fairy Wings',
      type: AccessoryType.wings,
      position: const Offset(0, 10),
      size: 1.2,
      description: 'Beautiful fairy wings for magical dragon flights!',
      widgetOverlay: Stack(
        children: [
          Positioned(
            left: -20,
            child: Container(
              width: 40,
              height: 60,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Colors.pink.withOpacity(0.8), Colors.purple.withOpacity(0.6)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                border: Border.all(color: Colors.white, width: 1),
              ),
            ),
          ),
          Positioned(
            right: -20,
            child: Container(
              width: 40,
              height: 60,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Colors.pink.withOpacity(0.8), Colors.purple.withOpacity(0.6)],
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                border: Border.all(color: Colors.white, width: 1),
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'angel_wings',
      name: 'Angel Wings',
      type: AccessoryType.wings,
      position: const Offset(0, 5),
      size: 1.3,
      description: 'Divine angel wings with heavenly glow!',
      cost: 80,
      widgetOverlay: Stack(
        children: [
          Positioned(
            left: -25,
            child: Container(
              width: 50,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  bottomLeft: Radius.circular(40),
                  topRight: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                border: Border.all(color: Colors.yellow, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: -25,
            child: Container(
              width: 50,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                  topLeft: Radius.circular(25),
                  bottomLeft: Radius.circular(25),
                ),
                border: Border.all(color: Colors.yellow, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withOpacity(0.5),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'dragon_wings',
      name: 'Dragon Wings',
      type: AccessoryType.wings,
      position: const Offset(0, 8),
      size: 1.4,
      description: 'Powerful dragon wings for epic flights!',
      cost: 90,
      widgetOverlay: Stack(
        children: [
          Positioned(
            left: -30,
            child: Container(
              width: 60,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.red, Colors.orange],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(50),
                  bottomLeft: Radius.circular(30),
                ),
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
          ),
          Positioned(
            right: -30,
            child: Container(
              width: 60,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.red, Colors.orange],
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(50),
                  bottomRight: Radius.circular(30),
                ),
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
          ),
        ],
      ),
    ),

    // SCARF COLLECTION (6 items)
    AccessoryModel(
      id: 'cozy_scarf',
      name: 'Cozy Winter Scarf',
      type: AccessoryType.scarf,
      position: const Offset(0, 20),
      size: 0.7,
      description: 'A warm and cozy scarf for chilly dragon adventures!',
      widgetOverlay: Container(
        width: 100,
        height: 20,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.red, Colors.orange],
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) => Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          )),
        ),
      ),
    ),

    AccessoryModel(
      id: 'striped_scarf',
      name: 'Striped School Scarf',
      type: AccessoryType.scarf,
      position: const Offset(0, 20),
      size: 0.7,
      description: 'Classic striped scarf like from wizard school!',
      cost: 35,
      widgetOverlay: Container(
        width: 100,
        height: 20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: List.generate(8, (index) => Expanded(
            child: Container(
              color: index.isEven ? Colors.red : Colors.yellow,
            ),
          )),
        ),
      ),
    ),

    // SHOES COLLECTION (8 items)
    AccessoryModel(
      id: 'sparkly_shoes',
      name: 'Sparkly Magic Shoes',
      type: AccessoryType.shoes,
      position: const Offset(0, 80),
      size: 0.6,
      description: 'Magical sparkly shoes that help dragons run faster!',
      widgetOverlay: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 25,
            height: 15,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.lightGreenAccent, Colors.amber],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.yellow.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.star,
                size: 8,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            width: 25,
            height: 15,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.lightGreenAccent, Colors.amber],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.yellow.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.star,
                size: 8,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'running_shoes',
      name: 'Super Speed Sneakers',
      type: AccessoryType.shoes,
      position: const Offset(0, 80),
      size: 0.6,
      description: 'Lightning-fast sneakers for racing dragons!',
      cost: 40,
      widgetOverlay: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 16,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.yellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 28,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 4,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: Colors.yellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),

    // MISCELLANEOUS COLLECTION (15+ items)
    AccessoryModel(
      id: 'royal_crown',
      name: 'Royal Dragon Crown',
      type: AccessoryType.misc,
      position: const Offset(0, -70),
      size: 0.8,
      description: 'A magnificent crown fit for a dragon king or queen!',
      cost: 100,
      isUnlocked: false,
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 70,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.amber, Colors.orange],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
              border: Border.all(color: Colors.yellow, width: 2),
            ),
          ),
          Positioned(
            top: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) => Container(
                width: 12,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                  ),
                  border: Border.all(color: Colors.yellow, width: 1),
                ),
                child: const Center(
                  child: Icon(
                    Icons.diamond,
                    size: 6,
                    color: Colors.red,
                  ),
                ),
              )),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'magic_wand',
      name: 'Magic Wand',
      type: AccessoryType.misc,
      position: const Offset(30, 0),
      size: 0.6,
      description: 'A sparkly magic wand for casting spells!',
      cost: 60,
      widgetOverlay: Stack(
        children: [
          Container(
            width: 3,
            height: 40,
            color: Colors.brown,
          ),
          Positioned(
            top: 0,
            left: -5,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  colors: [Colors.yellow, Colors.orange],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withOpacity(0.8),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.star, size: 8, color: Colors.white),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'bow_tie',
      name: 'Fancy Bow Tie',
      type: AccessoryType.misc,
      position: const Offset(0, 15),
      size: 0.5,
      description: 'A dapper bow tie for formal dragon occasions!',
      cost: 25,
      widgetOverlay: Container(
        width: 40,
        height: 15,
        child: Row(
          children: [
            Container(
              width: 12,
              height: 15,
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(6)),
              ),
            ),
            Container(
              width: 16,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Container(
              width: 12,
              height: 15,
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.horizontal(right: Radius.circular(6)),
              ),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'flower_crown',
      name: 'Pretty Flower Crown',
      type: AccessoryType.misc,
      position: const Offset(0, -55),
      size: 0.9,
      description: 'Beautiful flower crown for nature-loving dragons!',
      cost: 45,
      widgetOverlay: Container(
        width: 80,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.pink, shape: BoxShape.circle),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.yellow, shape: BoxShape.circle),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.purple, shape: BoxShape.circle),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.lightBlue, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'superhero_mask',
      name: 'Superhero Mask',
      type: AccessoryType.misc,
      position: const Offset(0, -15),
      size: 0.7,
      description: 'A heroic mask for superhero dragons!',
      cost: 55,
      widgetOverlay: Container(
        width: 60,
        height: 25,
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'monocle',
      name: 'Fancy Monocle',
      type: AccessoryType.misc,
      position: const Offset(-15, -20),
      size: 0.4,
      description: 'A distinguished monocle for refined dragons!',
      cost: 65,
      widgetOverlay: Stack(
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.amber, width: 3),
            ),
          ),
          Positioned(
            bottom: -5,
            left: 20,
            child: Container(
              width: 2,
              height: 15,
              color: Colors.amber,
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'peace_sign',
      name: 'Peace Sign Necklace',
      type: AccessoryType.misc,
      position: const Offset(0, 25),
      size: 0.5,
      description: 'Groovy peace sign for peaceful dragons!',
      cost: 30,
      widgetOverlay: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: Colors.yellow,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.orange, width: 2),
        ),
        child: CustomPaint(
          painter: PeaceSignPainter(),
        ),
      ),
    ),

    AccessoryModel(
      id: 'viking_helmet',
      name: 'Viking Helmet',
      type: AccessoryType.misc,
      position: const Offset(0, -60),
      size: 0.9,
      description: 'A mighty helmet for warrior dragons!',
      cost: 75,
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 70,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
              border: Border.all(color: Colors.grey[800]!, width: 2),
            ),
          ),
          Positioned(
            top: 5,
            left: -5,
            child: Container(
              width: 20,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Positioned(
            top: 5,
            right: -5,
            child: Container(
              width: 20,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'space_helmet',
      name: 'Space Helmet',
      type: AccessoryType.misc,
      position: const Offset(0, -40),
      size: 1.0,
      description: 'Perfect for dragons exploring space!',
      cost: 85,
      widgetOverlay: Container(
        width: 90,
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue.withOpacity(0.5), width: 2),
            ),
          ),
        ),
      ),
    ),

    AccessoryModel(
      id: 'detective_pipe',
      name: 'Detective Pipe',
      type: AccessoryType.misc,
      position: const Offset(20, -5),
      size: 0.4,
      description: 'For mystery-solving detective dragons!',
      cost: 40,
      widgetOverlay: Stack(
        children: [
          Container(
            width: 25,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.brown,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Positioned(
            right: 0,
            top: -6,
            child: Container(
              width: 12,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.brown[800],
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'headphones',
      name: 'Music Headphones',
      type: AccessoryType.misc,
      position: const Offset(0, -25),
      size: 0.8,
      description: 'Cool headphones for music-loving dragons!',
      cost: 50,
      widgetOverlay: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 80,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Positioned(
            left: 0,
            child: Container(
              width: 20,
              height: 25,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              width: 20,
              height: 25,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black, width: 2),
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'ninja_mask',
      name: 'Ninja Mask',
      type: AccessoryType.misc,
      position: const Offset(0, -10),
      size: 0.8,
      description: 'Stealthy mask for ninja dragons!',
      cost: 60,
      widgetOverlay: Container(
        width: 70,
        height: 40,
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(
              width: 12,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
            Container(
              width: 12,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ],
        ),
      ),
    ),

    AccessoryModel(
      id: 'bandana',
      name: 'Cool Bandana',
      type: AccessoryType.misc,
      position: const Offset(0, -45),
      size: 0.7,
      description: 'A cool bandana for adventurous dragons!',
      cost: 20,
      widgetOverlay: Stack(
        children: [
          Container(
            width: 60,
            height: 30,
            decoration: const BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
          ),
          Positioned(
            top: 5,
            left: 10,
            child: Row(
              children: List.generate(4, (i) => Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(right: 4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              )),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'collar',
      name: 'Spiked Collar',
      type: AccessoryType.misc,
      position: const Offset(0, 30),
      size: 0.6,
      description: 'A tough-looking spiked collar!',
      cost: 45,
      widgetOverlay: Container(
        width: 80,
        height: 15,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(6, (i) => Container(
            width: 6,
            height: 10,
            decoration: const BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
            ),
          )),
        ),
      ),
    ),

    // Additional color variations for popular items
    AccessoryModel(
      id: 'blue_birthday_hat',
      name: 'Blue Birthday Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -60),
      size: 0.9,
      description: 'Blue party hat for ocean-themed celebrations!',
      cost: 15,
      widgetOverlay: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 60,
            height: 80,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue, Colors.lightBlue],
              ),
            ),
            child: CustomPaint(
              painter: TrianglePainter(Colors.transparent),
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ),

    AccessoryModel(
      id: 'green_scarf',
      name: 'Forest Green Scarf',
      type: AccessoryType.scarf,
      position: const Offset(0, 20),
      size: 0.7,
      description: 'A nature-loving green scarf!',
      cost: 20,
      widgetOverlay: Container(
        width: 100,
        height: 20,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.green, Colors.lightGreen],
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(5, (index) => Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.yellow,
              shape: BoxShape.circle,
            ),
          )),
        ),
      ),
    ),

    AccessoryModel(
      id: 'purple_wings',
      name: 'Purple Mystical Wings',
      type: AccessoryType.wings,
      position: const Offset(0, 10),
      size: 1.2,
      description: 'Mystical purple wings with magical energy!',
      cost: 70,
      widgetOverlay: Stack(
        children: [
          Positioned(
            left: -20,
            child: Container(
              width: 40,
              height: 60,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Colors.purple.withOpacity(0.8), Colors.deepPurple.withOpacity(0.6)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                border: Border.all(color: Colors.white, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: -20,
            child: Container(
              width: 40,
              height: 60,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Colors.purple.withOpacity(0.8), Colors.deepPurple.withOpacity(0.6)],
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                border: Border.all(color: Colors.white, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  ];

  /// Sample asset-based accessories (these would require actual image files)
  static List<AccessoryModel> get assetAccessories => [
    AccessoryModel(
      id: 'pirate_hat',
      name: 'Pirate Hat',
      type: AccessoryType.hat,
      position: const Offset(0, -50),
      size: 0.9,
      assetPath: 'assets/accessories/pirate_hat.png',
      description: 'Ahoy! A classic pirate hat for adventurous dragons!',
      cost: 50,
    ),
    AccessoryModel(
      id: 'butterfly_wings',
      name: 'Butterfly Wings',
      type: AccessoryType.wings,
      position: const Offset(0, 5),
      size: 1.1,
      assetPath: 'assets/accessories/butterfly_wings.png',
      description: 'Beautiful butterfly wings in vibrant colors!',
      cost: 75,
    ),
    AccessoryModel(
      id: 'superhero_cape',
      name: 'Superhero Cape',
      type: AccessoryType.misc,
      position: const Offset(0, 15),
      size: 1.0,
      assetPath: 'assets/accessories/superhero_cape.png',
      description: 'A flowing cape for superhero dragons!',
      cost: 80,
      isUnlocked: false,
    ),
  ];

  /// Get all accessories (both widget and asset-based)
  static List<AccessoryModel> get allAccessories => [
    ...widgetAccessories,
    ...assetAccessories,
  ];

  /// Get accessories by type
  static List<AccessoryModel> getByType(AccessoryType type) {
    return allAccessories.where((accessory) => accessory.type == type).toList();
  }

  /// Get unlocked accessories
  static List<AccessoryModel> get unlockedAccessories {
    return allAccessories.where((accessory) => accessory.isUnlocked).toList();
  }
}

/// Custom painter for triangle shape (used in party hats and wizard hats)
class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, 0); // Top point
    path.lineTo(0, size.height); // Bottom left
    path.lineTo(size.width, size.height); // Bottom right
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for heart shape (used in heart glasses)
class HeartPainter extends CustomPainter {
  final Color color;

  HeartPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, size.height * 0.8);

    // Left curve
    path.cubicTo(
      size.width * 0.2, size.height * 0.6,
      size.width * 0.1, size.height * 0.2,
      size.width * 0.3, size.height * 0.1,
    );

    // Top left curve
    path.cubicTo(
      size.width * 0.4, 0,
      size.width * 0.6, 0,
      size.width * 0.7, size.height * 0.1,
    );

    // Right curve
    path.cubicTo(
      size.width * 0.9, size.height * 0.2,
      size.width * 0.8, size.height * 0.6,
      size.width / 2, size.height * 0.8,
    );

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for peace sign
class PeaceSignPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Vertical line
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      paint,
    );

    // Left diagonal line
    canvas.drawLine(
      center,
      Offset(center.dx - radius * 0.7, center.dy + radius * 0.7),
      paint,
    );

    // Right diagonal line
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.7, center.dy + radius * 0.7),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}