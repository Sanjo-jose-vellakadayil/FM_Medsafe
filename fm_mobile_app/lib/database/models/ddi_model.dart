class DdiModel {
  int? id;

  final String drug1;

  final String drug2;

  final String recommendation;

  final String rationale;

  final String qe;

  final String sr;

  DdiModel(
      {required this.drug1,
      required this.drug2,
      required this.recommendation,
      required this.rationale,
      required this.qe,
      required this.sr,
      this.id});

  static DdiModel fromMap(Map<String, Object?> map) {
    final id = map['id'] as int;
    final drug1 = map['drug1'] as String;
    final drug2 = map['drug2'] as String;
    final recommendation = map['recommendation'] as String;
    final rationale = map['rationale'] as String;
    final qe = map['qe'] as String;
    final sr = map['sr'] as String;

    return DdiModel(
        id: id,
        drug1: drug1,
        drug2: drug2,
        recommendation: recommendation,
        rationale: rationale,
        qe: qe,
        sr: sr);
  }
}