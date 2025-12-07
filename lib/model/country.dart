part of 'model.dart';

class Country extends Equatable {
  final int? id;
  final String? name;

  const Country({this.id, this.name});

  factory Country.fromJson(Map<String, dynamic> json) {
    // 1. Handle ID (Supports 'id' OR 'country_id' OR String/Int formats)
    var idData = json['id'] ?? json['country_id'];
    int? parsedId;
    if (idData is int) {
      parsedId = idData;
    } else if (idData is String) {
      parsedId = int.tryParse(idData);
    }

    // 2. Handle Name (Supports 'name' OR 'country_name')
    String? parsedName = json['name'] as String?;
    if (parsedName == null) {
      parsedName = json['country_name'] as String?;
    }

    return Country(
      id: parsedId,
      name: parsedName,
    );
  }

  @override
  List<Object?> get props => [id, name];
}