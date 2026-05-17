import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class SoundManager {
  bool enabled = true;
  final Map<String, Uint8List> _wavCache = {};
  final AudioPlayer _player = AudioPlayer();

  SoundManager() {
    _generateAll();
  }

  void _generateAll() {
    _wavCache['paddle_hit'] = _genBlip(440, 0.1);
    _wavCache['brick_hit'] = _genBlip(660, 0.06);
    _wavCache['brick_break'] = _genBrickBreak();
    _wavCache['powerup'] = _genPowerup();
    _wavCache['powerup_spawn'] = _genBlip(1200, 0.15);
    _wavCache['laser'] = _genLaser();
    _wavCache['ball_lost'] = _genBallLost();
    _wavCache['level_up'] = _genLevelUp();
    _wavCache['game_over'] = _genGameOver();
    _wavCache['menu_move'] = _genClick();
    _wavCache['menu_select'] = _genMenuSelect();
    _wavCache['combo'] = _genCombo();
  }

  Uint8List _genWav(List<double> samples, int sampleRate) {
    final buffer = ByteData(44 + samples.length * 2);
    int offset = 0;
    void writeStr(String s) {
      for (var i = 0; i < s.length; i++) buffer.setUint8(offset++, s.codeUnitAt(i));
    }
    void writeI32(int v) { buffer.setInt32(offset, v, Endian.little); offset += 4; }
    void writeI16(int v) { buffer.setInt16(offset, v, Endian.little); offset += 2; }

    writeStr('RIFF');
    writeI32(36 + samples.length * 2);
    writeStr('WAVE');
    writeStr('fmt ');
    writeI32(16);
    writeI16(1);
    writeI16(1);
    writeI32(sampleRate);
    writeI32(sampleRate * 2);
    writeI16(2);
    writeI16(16);
    writeStr('data');
    writeI32(samples.length * 2);

    for (final s in samples) {
      writeI16((s * 0.7 * 32767).clamp(-32767, 32767).toInt());
    }
    return buffer.buffer.asUint8List();
  }

  Uint8List _genBlip(int freq, double duration) {
    final sr = 44100;
    final n = (sr * duration).toInt();
    final samples = List<double>.generate(n, (i) {
      final t = i / sr;
      return sin(2 * pi * freq * t) * exp(-t * 30);
    });
    return _genWav(samples, sr);
  }

  Uint8List _genClick() {
    final sr = 44100;
    final n = (sr * 0.02).toInt();
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      return sin(2 * pi * 800 * t) * (1 - t / 0.02);
    }), sr);
  }

  Uint8List _genBrickBreak() {
    final sr = 44100;
    final n = (sr * 0.15).toInt();
    final rng = Random(12345);
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final noise = (rng.nextDouble() - 0.5) * 2;
      final tone = sin(2 * pi * 300 * t);
      return (noise * 0.5 + tone * 0.5) * exp(-t * 25);
    }), sr);
  }

  Uint8List _genPowerup() {
    final sr = 44100;
    final n = (sr * 0.3).toInt();
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final freq = 400 + 1200 * (t / 0.3);
      return sin(2 * pi * freq * t) * exp(-t * 8);
    }), sr);
  }

  Uint8List _genLaser() {
    final sr = 44100;
    final n = (sr * 0.12).toInt();
    final rng = Random(54321);
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final freq = 2000 - 1500 * (t / 0.12);
      var s = sin(2 * pi * freq * t) * (1 - t / 0.12);
      s += (rng.nextDouble() - 0.5) * 0.6 * (1 - t / 0.12);
      return s;
    }), sr);
  }

  Uint8List _genBallLost() {
    final sr = 44100;
    final n = (sr * 0.4).toInt();
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final freq = 500 - 400 * (t / 0.4);
      return sin(2 * pi * freq * t) * exp(-t * 5);
    }), sr);
  }

  Uint8List _genLevelUp() {
    final sr = 44100;
    final n = (sr * 0.6).toInt();
    final notes = [523.0, 659.0, 784.0, 1047.0];
    final seg = n ~/ 4;
    final samples = List<double>.filled(n, 0);
    for (var ni = 0; ni < 4; ni++) {
      final f = notes[ni];
      for (var j = 0; j < seg && ni * seg + j < n; j++) {
        final t = j / sr;
        samples[ni * seg + j] = sin(2 * pi * f * t) * exp(-t * 5);
      }
    }
    return _genWav(samples, sr);
  }

  Uint8List _genGameOver() {
    final sr = 44100;
    final n = (sr * 0.8).toInt();
    final rng = Random(98765);
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final freq = 400 - 300 * (t / 0.8);
      var s = sin(2 * pi * freq * t) * exp(-t * 3);
      s += (rng.nextDouble() - 0.5) * 0.4 * exp(-t * 3);
      return s;
    }), sr);
  }

  Uint8List _genMenuSelect() {
    final sr = 44100;
    final n = (sr * 0.2).toInt();
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      var s = sin(2 * pi * 800 * t) * exp(-t * 15);
      s += sin(2 * pi * 1200 * t) * exp(-t * 12) * 0.5;
      return s;
    }), sr);
  }

  Uint8List _genCombo() {
    final sr = 44100;
    final n = (sr * 0.3).toInt();
    return _genWav(List<double>.generate(n, (i) {
      final t = i / sr;
      final freq = 800 + 600 * (t / 0.3);
      var s = sin(2 * pi * freq * t) * exp(-t * 6);
      s += sin(2 * pi * freq * 1.5 * t) * exp(-t * 8) * 0.4;
      return s;
    }), sr);
  }

  Future<void> play(String name) async {
    if (!enabled || !_wavCache.containsKey(name)) return;
    try {
      await _player.stop();
      await _player.play(BytesSource(_wavCache[name]!));
    } catch (_) {
      enabled = false;
    }
  }

  void dispose() {
    _player.dispose();
  }
}
