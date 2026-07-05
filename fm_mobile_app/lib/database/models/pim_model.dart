class PimModel {
  int? id;

  final String organ;

  final String drug;

  final String recommendation;

  final String rationale;

  final String qe;

  final String sr;

  PimModel(
      {required this.organ,
      required this.drug,
      required this.recommendation,
      required this.rationale,
      required this.qe,
      required this.sr,
      this.id});

  static PimModel fromMap(Map<String, Object?> map) {
    final id = map['id'] as int;
    final organ = map['organ'] as String;
    final drug = map['drug'] as String;
    final recommendation = map['recommendation'] as String;
    final rationale = map['rationale'] as String;
    final qe = map['qe'] as String;
    final sr = map['sr'] as String;

    return PimModel(
        id: id,
        organ: organ,
        drug: drug,
        recommendation: recommendation,
        rationale: rationale,
        qe: qe,
        sr: sr);
  }
}
