import 'animal_group_model.dart';

class AnimalClass {
  final int id;
  final int animalGroupId;
  final AnimalGroup animalGroup;
  final String className;
  final int price;
  final double weightMin;
  final double weightMax;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int total;
  final int available;
  final int sold;

  AnimalClass({
    required this.id,
    required this.animalGroupId,
    required this.animalGroup,
    required this.className,
    required this.price,
    required this.weightMin,
    required this.weightMax,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.total,
    required this.available,
    required this.sold,
  });

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.toInt() ?? 0;
    }
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  factory AnimalClass.fromJson(Map<String, dynamic> json) {
    final groupJson = json['animal_group'];
    final animalGroup = groupJson is Map<String, dynamic>
        ? AnimalGroup.fromJson(groupJson)
        : AnimalGroup(id: _parseInt(json['animal_group_id']), name: '-');

    return AnimalClass(
      id: _parseInt(json['id']),
      animalGroupId: _parseInt(json['animal_group_id']),
      animalGroup: animalGroup,
      className: json['class_name']?.toString() ?? '',
      price: _parseInt(json['price']),
      weightMin: _parseDouble(json['weight_min']),
      weightMax: _parseDouble(json['weight_max']),
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
      deletedAt: json['deleted_at'] is String
          ? DateTime.tryParse(json['deleted_at'])
          : null,
      total: _parseInt(json['total']),
      available: _parseInt(json['available']),
      sold: _parseInt(json['sold']),
    );
  }
}
