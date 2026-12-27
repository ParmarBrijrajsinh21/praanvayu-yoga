class YogaBooking {
  final String id;
  final String userId;
  final String classId;
  final String className;
  final String day;
  final String time;
  final int mats;
  final bool hireMat;
  final double fee;
  final double total;
  final String mobile;
  final String status;
  final String referenceId;
  final DateTime createdAt;

  const YogaBooking({
    required this.id,
    required this.userId,
    required this.classId,
    required this.className,
    required this.day,
    required this.time,
    required this.mats,
    required this.hireMat,
    required this.fee,
    required this.total,
    required this.mobile,
    required this.status,
    required this.referenceId,
    required this.createdAt,
  });

  factory YogaBooking.fromMap(Map<String, dynamic> map, String id) {
    return YogaBooking(
      id: id,
      userId: map['userId'] ?? '',
      classId: map['classId'] ?? '',
      className: map['className'] ?? '',
      day: map['day'] ?? '',
      time: map['time'] ?? '',
      mats: (map['mats'] ?? 1) as int,
      hireMat: map['hireMat'] ?? false,
      fee: (map['fee'] ?? 0).toDouble(),
      total: (map['total'] ?? 0).toDouble(),
      mobile: map['mobile'] ?? '',
      status: map['status'] ?? 'Confirmed',
      referenceId: map['referenceId'] ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'classId': classId,
    'className': className,
    'day': day,
    'time': time,
    'mats': mats,
    'hireMat': hireMat,
    'fee': fee,
    'total': total,
    'mobile': mobile,
    'status': status,
    'referenceId': referenceId,
    'createdAt': createdAt.toIso8601String(),
  };
}
