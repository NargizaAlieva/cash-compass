import 'package:equatable/equatable.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.name,
    this.stipendDay,
    this.stipendAmount,
  });

  final int id;
  final String email;
  final String name;
  final int? stipendDay;
  final double? stipendAmount;

  @override
  List<Object?> get props => [id, email, name, stipendDay, stipendAmount];
}
