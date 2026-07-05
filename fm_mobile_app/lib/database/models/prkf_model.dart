class PrkfModel {
  int? id;

  final String drug;

  final String medication;

  final String medicationClass;

  final String creatine;

  final String recommendation;

  final String rationale;

  final String qe;

  final String sr;

  PrkfModel(
      {required this.drug,
      required this.medication,
      required this.medicationClass,
      required this.creatine,
      required this.recommendation,
      required this.rationale,
      required this.qe,
      required this.sr,
      this.id});

  static PrkfModel fromMap(Map<String, Object?> map) {
    final id = map['id'] as int;
    final drug = map['drug'] as String;
    final medication = map['medication'] as String;
    final medicationClass = map['medicationClass'] as String;
    final creatine = map['creatine'] as String;
    final recommendation = map['recommendation'] as String;
    final rationale = map['rationale'] as String;
    final qe = map['qe'] as String;
    final sr = map['sr'] as String;

    return PrkfModel(
        id: id,
        drug: drug,
        medication: medication,
        medicationClass: medicationClass,
        creatine: creatine,
        recommendation: recommendation,
        rationale: rationale,
        qe: qe,
        sr: sr);
  }
}
