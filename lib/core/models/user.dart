// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'user.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value, unique: true)
  late String phone;

  late String name;
  late String gender;  // 'Male' | 'Female' | 'Other'
  late int age;

  // Stored OTP for verification (cleared after use)
  String? pendingOtp;
  DateTime? otpGeneratedAt;

  bool isVerified = false;
  DateTime createdAt = DateTime.now();

  User();
}
