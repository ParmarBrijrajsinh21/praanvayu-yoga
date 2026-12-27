import '../../domain/entities/yoga_class.dart';

class YogaClassModel extends YogaClass {
  const YogaClassModel({
    required super.id,
    required super.name,
    required super.day,
    required super.time,
    required super.fee,
    required super.mats,
  });

  factory YogaClassModel.fromJson(Map<String, dynamic> json) {
    return YogaClassModel(
      id: json['id'].toString(),
      name: json['name'] as String,
      day: json['day'] as String,
      time: json['time'] as String,
      fee: (json['fee'] as num).toDouble(),
      mats: (json['mats'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'day': day,
      'time': time,
      'fee': fee,
      'mats': mats,
    };
  }
}
