import 'package:flutter/foundation.dart';

/// Audio preferences.
///
/// [readAloud] drives text-to-speech today. [music] (background music) and
/// [effects] (reward / feedback sounds) are part of the data model from the
/// start; the audio engine that plays them arrives with the story module.
@immutable
class SoundSettings {
  const SoundSettings({this.readAloud = true, this.music = true, this.effects = true});

  final bool readAloud;
  final bool music;
  final bool effects;

  SoundSettings copyWith({bool? readAloud, bool? music, bool? effects}) => SoundSettings(
    readAloud: readAloud ?? this.readAloud,
    music: music ?? this.music,
    effects: effects ?? this.effects,
  );

  Map<String, bool> toJson() => {'readAloud': readAloud, 'music': music, 'effects': effects};

  factory SoundSettings.fromJson(Map<String, dynamic>? json) {
    bool read(String key) => json?[key] is bool ? json![key] as bool : true;
    return SoundSettings(
      readAloud: read('readAloud'),
      music: read('music'),
      effects: read('effects'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SoundSettings &&
      other.readAloud == readAloud &&
      other.music == music &&
      other.effects == effects;

  @override
  int get hashCode => Object.hash(readAloud, music, effects);
}
