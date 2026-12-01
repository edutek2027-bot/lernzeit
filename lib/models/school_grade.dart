import 'localized_text.dart';
import 'profile.dart';

/// Austrian school grades: Volksschule (VS 1–4 = 1.–4. Schulstufe) and
/// Mittelschule (NMS 1–4 = 5.–8. Schulstufe).
///
/// The older two-step [AgeLevel] (primary / secondary) is derived from the
/// grade, so everything built on it keeps working.
enum SchoolGrade {
  vs1(1),
  vs2(2),
  vs3(3),
  vs4(4),
  nms1(5),
  nms2(6),
  nms3(7),
  nms4(8);

  const SchoolGrade(this.schulstufe);

  /// 1–8, the official "Schulstufe".
  final int schulstufe;

  bool get isVolksschule => schulstufe <= 4;

  /// Year within the school type: VS 1–4 or NMS 1–4.
  int get yearInSchool => isVolksschule ? schulstufe : schulstufe - 4;

  AgeLevel get stage => isVolksschule ? AgeLevel.primary : AgeLevel.secondary;

  /// Short code as used in Austria, e.g. "VS 2", "NMS 1".
  String get code => '${isVolksschule ? 'VS' : 'NMS'} $yearInSchool';

  /// Full label, e.g. "VS 2 · 2. Schulstufe" / "İlkokul 2. sınıf".
  LocalizedText get label => LocalizedText(
    de: '$code · $schulstufe. Schulstufe',
    tr: isVolksschule
        ? 'İlkokul $yearInSchool. sınıf ($code)'
        : 'Ortaokul $yearInSchool. sınıf ($code)',
    en: '$code · Year $schulstufe',
  );

  static SchoolGrade? byName(Object? name) =>
      SchoolGrade.values.where((g) => g.name == name).firstOrNull;

  static SchoolGrade? bySchulstufe(int stufe) =>
      SchoolGrade.values.where((g) => g.schulstufe == stufe).firstOrNull;
}
