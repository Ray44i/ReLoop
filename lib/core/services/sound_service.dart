import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> play(String fileName) async {
    try {
      await _player.stop();
      await _player.play(
        AssetSource('sounds/$fileName'),
      );
    } catch (_) {
      // Prevent crashes if sound fails. basically handling error if happen
    }
  }
}