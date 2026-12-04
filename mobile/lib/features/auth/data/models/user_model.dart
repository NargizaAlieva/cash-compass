import 'package:cash_compass/features/auth/domain/entities/user.dart';

User userFromJson(Map<String, dynamic> json) => User(
  id: json['id'] as int,
  email: json['email'] as String,
  name: json['name'] as String,
  stipendDay: json['stipend_day'] as int?,
  stipendAmount: (json['stipend_amount'] as num?)?.toDouble(),
);
