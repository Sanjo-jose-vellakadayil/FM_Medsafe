class PoadsModel {
  int? id;

  final String organ;

  final String syndrome;

  final String drug;

  final String recommendation;

  final String rationale;

  final String qe;

  final String sr;

  PoadsModel(
      {required this.organ,
      required this.syndrome,
      required this.drug,
      required this.recommendation,
      required this.rationale,
      required this.qe,
      required this.sr,
      this.id});

  static PoadsModel fromMap(Map<String, Object?> map) {
    final id = map['id'] as int;
    final organ = map['organ'] as String;
    final syndrome = map['syndrome'] as String;
    final drug = map['drug'] as String;
    final recommendation = map['recommendation'] as String;
    final rationale = map['rationale'] as String;
    final qe = map['qe'] as String;
    final sr = map['sr'] as String;

    return PoadsModel(
        id: id,
        organ: organ,
        syndrome: syndrome,
        drug: drug,
        recommendation: recommendation,
        rationale: rationale,
        qe: qe,
        sr: sr);
  }
}
