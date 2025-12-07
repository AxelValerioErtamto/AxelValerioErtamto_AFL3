part of 'model.dart';

class InternationalCost extends Equatable {
  final String? name;
  final String? code;
  final String? service;
  final String? description;
  final String? currency;
  final double? cost;
  final String? etd;

  const InternationalCost({
    this.name,
    this.code,
    this.service,
    this.description,
    this.currency,
    this.cost,
    this.etd,
  });

  factory InternationalCost.fromJson(Map<String, dynamic> json) {
    return InternationalCost(
      name: json['name'] as String?,
      code: json['code'] as String?,
      service: json['service'] as String?,
      description: json['description'] as String?,
      currency: json['currency'] as String?,
      // Pastikan cost dikonversi ke double dengan aman
      cost: (json['cost'] as num?)?.toDouble(),
      etd: json['etd'] as String?,
    );
  }

  @override
  List<Object?> get props => [name, code, service, description, currency, cost, etd];
}