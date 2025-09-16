import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../utils/storage_util.dart';
/// Sound manager for the Dragon Game - handles all audio playbook
class SoundManager {
  static SoundManager? _instance;
  static AudioPlayer? _musicPlayer;
  static AudioPlayer? _sfxPlayer;
  static SoundManager get instance {
    _instance ??= SoundManager._internal();
    return _instance!;
  }
  SoundManager._internal() {
    _musicPlayer = AudioPlayer();
    _sfxPlayer = AudioPlayer();
  }
  bool _isMusicEnabled = true;
  bool _isSfxEnabled = true;
  double _volume = 0.8;
  // Current playing music track
  String? _currentMusicTrack;
  /// Initialize the sound manager
  Future<void> initialize() async {
    // Load settings from storage
    _isMusicEnabled = StorageUtil.instance.isMusicEnabled();
    _isSfxEnabled = StorageUtil.instance.isSoundEnabled();
    _volume = StorageUtil.instance.getVolume();
    // Set initial volume
    await _musicPlayer?.setVolume(_volume);
    await _sfxPlayer?.setVolume(_volume);
    // Configure music player for looping
    await _musicPlayer?.setReleaseMode(ReleaseMode.loop);
    await _sfxPlayer?.setReleaseMode(ReleaseMode.release);
  }
  // MARK: - Music Control
  /// Play background music
  Future<void> playMusic(String musicFile) async {
    if (!_isMusicEnabled) return;
    // Don't restart the same track
    if (_currentMusicTrack == musicFile) return;
    try {
      await _musicPlayer?.stop();
      await _musicPlayer?.play(AssetSource('sounds/$musicFile'));
      _currentMusicTrack = musicFile;
    } catch (e) {
      print('Error playing music: $e');
    }
  }
  /// Stop background music
  Future<void> stopMusic() async {
    await _musicPlayer?.stop();
    _currentMusicTrack = null;
  }
  /// Pause background music
  Future<void> pauseMusic() async {
    await _musicPlayer?.pause();
  }
  /// Resume background music
  Future<void> resumeMusic() async {
    if (_isMusicEnabled) {
      await _musicPlayer?.resume();
    }
  }
  // MARK: - Sound Effects
  /// Play sound effect
  Future<void> playSfx(String sfxFile) async {
    if (!_isSfxEnabled) return;

    try {
      await _sfxPlayer?.play(AssetSource('sounds/$sfxFile'));
    } catch (e) {
      print('Error playing SFX: $e');
    }
  }
  // MARK: - Game-specific Sound Effects
  /// Dragon eating sound
  Future<void> playEatSound() async {
    await playSfx('sfx_bump.ogg');
  }
  /// Dragon happy sound
  Future<void> playHappySound() async {
    await playSfx('sfx_jump.ogg');
  }
  /// Dragon sad sound
  Future<void> playSadSound() async {
    await playSfx('sfx_hurt.ogg');
  }
  /// Coin collection sound
  Future<void> playCoinSound() async {
    await playSfx('sfx_coin.ogg');
  }
  /// Star collection sound
  Future<void> playStarSound() async {
    await playSfx('sfx_magic.ogg');
  }
  /// Button tap sound
  Future<void> playButtonSound() async {
    await playSfx('sfx_select.ogg');
    // Add haptic feedback for better user experience
    await HapticFeedback.lightImpact();
  }
  /// Dragon sleeping sound
  Future<void> playSleepSound() async {
    await playSfx('sfx_disappear.ogg');
  }
  /// Level up / achievement sound
  Future<void> playLevelUpSound() async {
    await playSfx('sfx_jump-high.ogg');
  }
  /// Error or negative action sound
  Future<void> playErrorSound() async {
    await playSfx('sfx_hurt.ogg');
  }
  /// Magic or special effect sound
  Future<void> playMagicSound() async {
    await playSfx('sfx_magic.ogg');
  }
  /// Gem collection sound (premium)
  Future<void> playGemSound() async {
    await playSfx('sfx_gem.ogg');
  }
  /// Object throw sound (for toys)
  Future<void> playThrowSound() async {
    await playSfx('sfx_throw.ogg');
  }
  /// Success sound
  Future<void> playSuccessSound() async {
    await playSfx('success.wav');
  }
  /// Click sound
  Future<void> playClickSound() async {
    await playSfx('click.wav');
  }
  /// Celebrate sound
  Future<void> playCelebrateSound() async {
    await playSfx('celebrate.wav');
  }
  /// Error sound (alternative)
  Future<void> playErrorSoundAlt() async {
    await playSfx('error.wav');
  }
  /// Creature sound
  Future<void> playCreatureSound() async {
    await playSfx('creature_sound.wav');
  }
  /// Level start sound
  Future<void> playLevelStartSound() async {
    await playSfx('level_start.wav');
  }
  // MARK: - Mini-game Sounds
  /// Bubble pop sound - for bump effects
  Future<void> playPopSound() async {
    await playSfx('sfx_bump.ogg');
  }
  /// Bubble pop sound (using actual bubble_pop file)
  Future<void> playBubblePopSound() async {
    await playSfx('bubble_pop.wav');
  }
  /// Game start sound
  Future<void> playGameStartSound() async {
    await playSfx('level_start.wav');
  }
  /// Game over sound
  Future<void> playGameOverSound() async {
    await playSfx('error.wav');
  }
  /// Victory sound
  Future<void> playVictorySound() async {
    await playSfx('celebrate.wav');
  }
  // MARK: - Settings Control
  /// Toggle music on/off
  Future<void> toggleMusic() async {
    _isMusicEnabled = !_isMusicEnabled;
    await StorageUtil.instance.saveMusicEnabled(_isMusicEnabled);
    if (_isMusicEnabled && _currentMusicTrack != null) {
      await resumeMusic();
    } else {
      await pauseMusic();
    }
  }
  /// Toggle sound effects on/off
  Future<void> toggleSfx() async {
    _isSfxEnabled = !_isSfxEnabled;
    await StorageUtil.instance.saveSoundEnabled(_isSfxEnabled);
  }
  /// Set volume level (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await StorageUtil.instance.saveVolume(_volume);
    await _musicPlayer?.setVolume(_volume);
    await _sfxPlayer?.setVolume(_volume);
  }
  /// Set music enabled state
  Future<void> setMusicEnabled(bool enabled) async {
    _isMusicEnabled = enabled;
    await StorageUtil.instance.saveMusicEnabled(enabled);
    if (enabled && _currentMusicTrack != null) {
      await resumeMusic();
    } else {
      await pauseMusic();
    }
  }
  /// Set sound effects enabled state
  Future<void> setSfxEnabled(bool enabled) async {
    _isSfxEnabled = enabled;
    await StorageUtil.instance.saveSoundEnabled(enabled);
  }
  // MARK: - Getters
  bool get isMusicEnabled => _isMusicEnabled;
  bool get isSfxEnabled => _isSfxEnabled;
  double get volume => _volume;
  String? get currentMusicTrack => _currentMusicTrack;
  // MARK: - Context-aware Music
  /// Play music based on dragon's mood or game state
  Future<void> playContextualMusic(String context) async {
    String musicFile = 'bg_music.wav'; // Using the actual background music file
    await playMusic(musicFile);
  }
  /// Play random ambient sound for immersion
  Future<void> playAmbientSound() async {
    if (!_isSfxEnabled) return;
    // List of ambient sounds that can play randomly
    List<String> ambientSounds = [
      'sfx_magic.ogg',
      'sfx_gem.ogg',
      'creature_sound.wav',
    ];
    // Play ambient sound with low probability to avoid spam
    if (DateTime.now().millisecond % 100 < 5) {
      ambientSounds.shuffle();
      await playSfx(ambientSounds.first);
    }
  }
  // MARK: - Advanced Features
  /// Play sound with custom volume
  Future<void> playSfxWithVolume(String sfxFile, double volume) async {
    if (!_isSfxEnabled) return;
    try {
      // Create temporary player for custom volume
      AudioPlayer tempPlayer = AudioPlayer();
      await tempPlayer.setVolume(volume.clamp(0.0, 1.0));
      await tempPlayer.play(AssetSource('sounds/$sfxFile'));
      // Clean up after playing
      tempPlayer.onPlayerComplete.listen((_) {
        tempPlayer.dispose();
      });
    } catch (e) {
      print('Error playing SFX with custom volume: $e');
    }
  }
  /// Fade out current music
  Future<void> fadeOutMusic([Duration duration = const Duration(seconds: 2)]) async {
    if (_musicPlayer == null) return;
    double currentVolume = _volume;
    int steps = 20;
    int stepDuration = duration.inMilliseconds ~/ steps;
    for (int i = steps; i > 0; i--) {
      double stepVolume = (currentVolume * i) / steps;
      await _musicPlayer?.setVolume(stepVolume);
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
    await stopMusic();
    await _musicPlayer?.setVolume(currentVolume);
  }
  /// Fade in music
  Future<void> fadeInMusic(String musicFile, [Duration duration = const Duration(seconds: 2)]) async {
    if (!_isMusicEnabled) return;
    await _musicPlayer?.setVolume(0);
    await playMusic(musicFile);
    int steps = 20;
    int stepDuration = duration.inMilliseconds ~/ steps;
    for (int i = 1; i <= steps; i++) {
      double stepVolume = (_volume * i) / steps;
      await _musicPlayer?.setVolume(stepVolume);
      await Future.delayed(Duration(milliseconds: stepDuration));
    }
  }
  // MARK: - Cleanup
  /// Dispose of audio players
  Future<void> dispose() async {
    await _musicPlayer?.dispose();
    await _sfxPlayer?.dispose();
    _currentMusicTrack = null;
  }
  /// Preload sounds for better performance
  Future<void> preloadSounds() async {
    // Preload commonly used sound effects
    List<String> commonSounds = [
      'sfx_select.ogg',
      'sfx_coin.ogg',
      'sfx_jump.ogg',
      'sfx_magic.ogg',
      'click.wav',
      'success.wav',
      'bubble_pop.wav',
      'celebrate.wav',
    ];
    for (String sound in commonSounds) {
      try {
        // Preload by creating a very quiet temporary play
        AudioPlayer tempPlayer = AudioPlayer();
        await tempPlayer.setVolume(0.01);
        await tempPlayer.play(AssetSource('sounds/$sound'));
        await tempPlayer.stop();
        await tempPlayer.dispose();
      } catch (e) {
        print('Error preloading sound $sound: $e');
      }
    }
  }
}