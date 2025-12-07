import 'package:equatable/equatable.dart';

part 'province.dart';
part 'city.dart';
part 'costs.dart';

part 'country.dart'; // Add this
part 'international_cost.dart';

// class Country {
//   final int? id;
//   final String? name;

//   Country({this.id, this.name});

//   factory Country.fromJson(Map<String, dynamic> json) {
//     // Robust handling: accepts both string "1" and int 1 from API
//     var idData = json['id'];
//     int? parsedId;
//     if (idData is int) {
//       parsedId = idData;
//     } else if (idData is String) {
//       parsedId = int.tryParse(idData);
//     }

//     return Country(
//       id: parsedId,
//       name: json['name'] as String?,
//     );
//   }
// }

// class InternationalCost {
//   final String? name;
//   final String? service;
//   final String? description;
//   final String? currency;
//   final double? cost;
//   final String? etd;

//   InternationalCost({
//     this.name,
//     this.service,
//     this.description,
//     this.currency,
//     this.cost,
//     this.etd,
//   });

//   factory InternationalCost.fromJson(Map<String, dynamic> json) {
//     return InternationalCost(
//       name: json['name'] as String?,
//       service: json['service'] as String?,
//       description: json['description'] as String?,
//       currency: json['currency'] as String?,
//       // Handle cost being int or double
//       cost: (json['cost'] as num?)?.toDouble(),
//       etd: json['etd'] as String?,
//     );
//   }
// }