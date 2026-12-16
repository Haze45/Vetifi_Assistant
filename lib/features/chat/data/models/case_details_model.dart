class CaseDetailsModel {
  final String species;
  final String age;
  final List<String> signs;
  final String duration;
  final List<String> missing;

  const CaseDetailsModel({
    required this.species,
    required this.age,
    required this.signs,
    required this.duration,
    required this.missing,
  });

  // Convert Dart object into JSON-compatible Map.
  Map<String, dynamic> toJson() {
    return {
      'species': species,
      'age': age,
      'signs': signs,
      'duration': duration,
      'missing': missing,
    };
  }

  // Convert JSON Map into Dart object.
  factory CaseDetailsModel.fromJson(Map<String, dynamic> json) {
    return CaseDetailsModel(
      species: json['species'] as String,
      age: json['age'] as String,
      signs: List<String>.from(json['signs'] as List),
      duration: json['duration'] as String,
      missing: List<String>.from(json['missing'] as List),
    );
  }
}
