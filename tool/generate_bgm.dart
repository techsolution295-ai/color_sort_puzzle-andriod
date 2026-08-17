import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Soft looping puzzle BGM: C – Am – F – G, gentle bells + pad.
void main() {
  const sampleRate = 22050;
  const bpm = 92.0;
  const beatsPerBar = 4;
  const bars = 8;
  final beat = 60.0 / bpm;
  final totalBeats = bars * beatsPerBar;
  final duration = totalBeats * beat;
  final n = (duration * sampleRate).round();
  final mix = Float64List(n);

  double note(String name) {
    const a4 = 440.0;
    const names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
    final octave = int.parse(name.substring(name.length - 1));
    final pitch = name.substring(0, name.length - 1);
    final semitone = names.indexOf(pitch);
    final midi = (octave + 1) * 12 + semitone;
    return a4 * pow(2, (midi - 69) / 12);
  }

  void addTone({
    required double startBeat,
    required double lengthBeats,
    required double freq,
    required double amp,
    double attack = 0.04,
    double release = 0.18,
  }) {
    final start = (startBeat * beat * sampleRate).round();
    final len = (lengthBeats * beat * sampleRate).round();
    final attackN = max(1, (attack * sampleRate).round());
    final releaseN = max(1, (release * sampleRate).round());
    for (var i = 0; i < len && start + i < n; i++) {
      final t = i / sampleRate;
      var env = 1.0;
      if (i < attackN) env = i / attackN;
      final remain = len - i;
      if (remain < releaseN) env *= remain / releaseN;
      final sine = sin(2 * pi * freq * t);
      final warm = 0.18 * sin(4 * pi * freq * t);
      mix[start + i] += (sine + warm) * amp * env;
    }
  }

  // Harmony: two loops of C – Am – F – G
  const roots = ['C3', 'A2', 'F3', 'G2'];
  const thirds = ['E4', 'C4', 'A3', 'B3'];
  const fifths = ['G4', 'E4', 'C4', 'D4'];
  for (var bar = 0; bar < bars; bar++) {
    final chord = bar % 4;
    final start = bar * 4.0;
    addTone(startBeat: start, lengthBeats: 4, freq: note(roots[chord]), amp: 0.11, attack: 0.08, release: 0.4);
    addTone(startBeat: start, lengthBeats: 4, freq: note(thirds[chord]), amp: 0.07, attack: 0.1, release: 0.4);
    addTone(startBeat: start, lengthBeats: 4, freq: note(fifths[chord]), amp: 0.05, attack: 0.1, release: 0.4);
  }

  // Floating melody
  const melody = [
    (0.0, 'E5', 1.5),
    (1.5, 'G5', 0.5),
    (2.0, 'A5', 1.0),
    (3.0, 'G5', 1.0),
    (4.0, 'E5', 1.5),
    (5.5, 'D5', 0.5),
    (6.0, 'C5', 2.0),
    (8.0, 'A4', 1.0),
    (9.0, 'C5', 1.0),
    (10.0, 'D5', 1.0),
    (11.0, 'E5', 1.0),
    (12.0, 'G5', 1.5),
    (13.5, 'E5', 0.5),
    (14.0, 'D5', 2.0),
    (16.0, 'E5', 1.5),
    (17.5, 'G5', 0.5),
    (18.0, 'C6', 1.0),
    (19.0, 'A5', 1.0),
    (20.0, 'G5', 2.0),
    (22.0, 'E5', 1.0),
    (23.0, 'D5', 1.0),
    (24.0, 'C5', 1.5),
    (25.5, 'E5', 0.5),
    (26.0, 'G5', 1.0),
    (27.0, 'A5', 1.0),
    (28.0, 'G5', 1.5),
    (29.5, 'E5', 0.5),
    (30.0, 'C5', 2.0),
  ];
  for (final m in melody) {
    addTone(startBeat: m.$1, lengthBeats: m.$3, freq: note(m.$2), amp: 0.16, attack: 0.02, release: 0.22);
  }

  // Soft sparkle arpeggio
  const sparkle = ['C6', 'E6', 'G6', 'E6'];
  for (var b = 0; b < totalBeats; b++) {
    if (b % 2 == 0) {
      addTone(
        startBeat: b.toDouble(),
        lengthBeats: 0.45,
        freq: note(sparkle[(b ~/ 2) % sparkle.length]),
        amp: 0.035,
        attack: 0.01,
        release: 0.3,
      );
    }
  }

  // Normalize + gentle fade at loop edges
  var peak = 0.0001;
  for (final s in mix) {
    peak = max(peak, s.abs());
  }
  final fade = (0.12 * sampleRate).round();
  final pcm = Int16List(n);
  for (var i = 0; i < n; i++) {
    var g = 0.78 / peak;
    if (i < fade) g *= i / fade;
    if (i > n - fade) g *= (n - i) / fade;
    pcm[i] = (mix[i] * g * 32767).round().clamp(-32767, 32767);
  }

  final bytes = BytesBuilder();
  void ascii(String s) => bytes.add(s.codeUnits);
  void u32(int v) {
    bytes.add([v & 255, (v >> 8) & 255, (v >> 16) & 255, (v >> 24) & 255]);
  }

  void u16(int v) => bytes.add([v & 255, (v >> 8) & 255]);

  const dataBytes = 2; // filled after
  ascii('RIFF');
  u32(36 + n * 2);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1);
  u16(1);
  u32(sampleRate);
  u32(sampleRate * 2);
  u16(2);
  u16(16);
  ascii('data');
  u32(n * 2);
  bytes.add(Uint8List.view(pcm.buffer));
  File('assets/audio/bgm.wav').writeAsBytesSync(bytes.takeBytes());
  stdout.writeln('Wrote assets/audio/bgm.wav  ${(n / sampleRate).toStringAsFixed(1)}s  unused=$dataBytes');
}
