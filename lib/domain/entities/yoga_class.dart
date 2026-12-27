class YogaClass {
  final String id;
  final String name;
  final String day;
  final String time;
  final double fee;
  final int mats;

  const YogaClass({
    required this.id,
    required this.name,
    required this.day,
    required this.time,
    required this.fee,
    required this.mats,
  });

  factory YogaClass.fromJson(Map<String, dynamic> json) {
    return YogaClass(
      id: json['id'].toString(),
      name: json['name'],
      day: json['day'],
      time: json['time'],
      fee: (json['fee'] as num).toDouble(),
      mats: json['mats'],
    );
  }
}