import 'package:flutter/material.dart';
import '../core/sound_manager.dart';
import '../core/progression_manager.dart';
import '../core/happiness_manager.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  bool _musicEnabled = true;
  bool _soundEnabled = true;
  double _volume = 0.8;
  bool _hapticFeedback = true;
  bool _notifications = true;
  String _dragonName = "Drago";

  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadSettings();
  }

  void _initAnimations() {
    _slideController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _slideController.forward();
    _fadeController.forward();
  }

  void _loadSettings() async {
    // Load settings from managers
    setState(() {
      _musicEnabled = SoundManager.instance.isMusicEnabled;
      _soundEnabled = SoundManager.instance.isSfxEnabled;
      _volume = SoundManager.instance.volume;
      _dragonName = HappinessManager.instance.dragonName;
      _nameController.text = _dragonName;
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _onMusicToggle(bool value) async {
    await SoundManager.instance.setMusicEnabled(value);
    await SoundManager.instance.playButtonSound();
    setState(() {
      _musicEnabled = value;
    });

    if (value) {
      await SoundManager.instance.playContextualMusic('home');
    }
  }

  Future<void> _onSoundToggle(bool value) async {
    await SoundManager.instance.setSfxEnabled(value);
    setState(() {
      _soundEnabled = value;
    });

    if (value) {
      await SoundManager.instance.playButtonSound();
    }
  }

  Future<void> _onVolumeChange(double value) async {
    await SoundManager.instance.setVolume(value);
    setState(() {
      _volume = value;
    });
  }

  void _onDragonNameChange() async {
    if (_nameController.text.trim().isNotEmpty &&
        _nameController.text.trim() != _dragonName) {
      // Use the correct method name from HappinessManager
      await HappinessManager.instance.setDragonName(_nameController.text.trim());
      await SoundManager.instance.playSuccessSound();

      setState(() {
        _dragonName = _nameController.text.trim();
      });

      _showSuccessMessage("Dragon name updated to $_dragonName!");
    }
  }

  void _resetProgress() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          title: Row(
            children: [
              Icon(Icons.warning, color: AppColors.buttonDanger, size: 28),
              SizedBox(width: 10),
              Text('Reset Progress', style: AppTextStyles.dialogTitle),
            ],
          ),
          content: Text(
            'This will reset all your dragon\'s progress, coins, and stats. Are you sure?',
            style: AppTextStyles.dialogContent,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              )),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performReset();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonDanger,
              ),
              child: Text('Reset', style: AppTextStyles.button),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performReset() async {
    // Reset all managers using the correct method names
    await ProgressionManager.instance.resetProgression();
    await HappinessManager.instance.reset();
    await SoundManager.instance.playErrorSound();

    _showSuccessMessage("Game progress has been reset!");

    // Refresh the settings
    _loadSettings();
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.body.copyWith(color: Colors.white),
        ),
        backgroundColor: AppColors.buttonSuccess,
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.background,
              AppColors.backgroundDark,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Audio Settings', Icons.volume_up),
                          _buildAudioSettings(),

                          SizedBox(height: 24),

                          _buildSectionTitle('Dragon Settings', Icons.pets),
                          _buildDragonSettings(),

                          SizedBox(height: 24),

                          _buildSectionTitle('Game Settings', Icons.settings),
                          _buildGameSettings(),

                          SizedBox(height: 24),

                          _buildSectionTitle('Statistics', Icons.bar_chart),
                          _buildStatistics(),

                          SizedBox(height: 24),

                          _buildSectionTitle('About', Icons.info),
                          _buildAbout(),

                          SizedBox(height: 100), // Bottom padding
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground.withOpacity(0.95),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              SoundManager.instance.playButtonSound();
              Navigator.of(context).pop();
            },
            child: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Settings',
                  style: AppTextStyles.headline.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Customize your dragon experience',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.settings,
              color: AppColors.accent,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          SizedBox(width: 12),
          Text(
            title,
            style: AppTextStyles.title.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioSettings() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildToggleOption(
            'Background Music',
            'Play cheerful music while playing',
            Icons.music_note,
            _musicEnabled,
            _onMusicToggle,
            AppColors.happy,
          ),
          SizedBox(height: 16),
          _buildToggleOption(
            'Sound Effects',
            'Play fun sounds for actions',
            Icons.volume_up,
            _soundEnabled,
            _onSoundToggle,
            AppColors.excited,
          ),
          SizedBox(height: 20),
          _buildVolumeSlider(),
        ],
      ),
    );
  }

  Widget _buildDragonSettings() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dragon Name',
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          TextField(
            controller: _nameController,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: 'Enter dragon name',
              prefixIcon: Icon(Icons.pets, color: AppColors.primary),
              suffixIcon: GestureDetector(
                onTap: _onDragonNameChange,
                child: Container(
                  margin: EdgeInsets.all(4),
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
            onSubmitted: (_) => _onDragonNameChange(),
          ),
        ],
      ),
    );
  }

  Widget _buildGameSettings() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildToggleOption(
            'Haptic Feedback',
            'Vibrate on button presses',
            Icons.vibration,
            _hapticFeedback,
                (value) {
              setState(() {
                _hapticFeedback = value;
              });
              SoundManager.instance.playButtonSound();
            },
            AppColors.playful,
          ),
          SizedBox(height: 16),
          _buildToggleOption(
            'Notifications',
            'Remind me to care for my dragon',
            Icons.notifications,
            _notifications,
                (value) {
              setState(() {
                _notifications = value;
              });
              SoundManager.instance.playButtonSound();
            },
            AppColors.accent,
          ),
          SizedBox(height: 20),
          _buildActionButton(
            'Reset All Progress',
            'Start fresh with a new dragon',
            Icons.refresh,
            AppColors.buttonDanger,
            _resetProgress,
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Level',
                  '${ProgressionManager.instance.currentLevel}',
                  Icons.trending_up,
                  AppColors.primary,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Coins',
                  '${ProgressionManager.instance.totalCoins}',
                  Icons.monetization_on,
                  AppColors.coins,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Stars',
                  '${ProgressionManager.instance.totalStars}',
                  Icons.star,
                  AppColors.stars,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Happiness',
                  '${HappinessManager.instance.happiness.toInt()}%',
                  Icons.sentiment_very_satisfied,
                  AppColors.happy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAbout() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '🐲',
                  style: TextStyle(fontSize: 24),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dragon Care Game',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Version 1.0.0',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Take care of your virtual dragon! Feed, play, and watch it grow happy and healthy. Perfect for kids who love magical creatures!',
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleOption(
      String title,
      String subtitle,
      IconData icon,
      bool value,
      Function(bool) onChanged,
      Color accentColor,
      ) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 20),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Transform.scale(
          scale: 1.2,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeColor: accentColor,
            activeTrackColor: accentColor.withOpacity(0.3),
          ),
        ),
      ],
    );
  }

  Widget _buildVolumeSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.volume_down, color: AppColors.textSecondary),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.primary,
                  inactiveTrackColor: AppColors.progressEmpty,
                  thumbColor: AppColors.primary,
                  overlayColor: AppColors.primaryLight.withOpacity(0.3),
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
                  trackHeight: 6,
                ),
                child: Slider(
                  value: _volume,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  onChanged: _onVolumeChange,
                ),
              ),
            ),
            Icon(Icons.volume_up, color: AppColors.textSecondary),
          ],
        ),
        Text(
          'Volume: ${(_volume * 100).toInt()}%',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
      String title,
      String subtitle,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: () {
        SoundManager.instance.playButtonSound();
        onTap();
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color.withOpacity(0.7),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.title.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}