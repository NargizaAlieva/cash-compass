import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';
import 'package:equatable/equatable.dart';

enum AnalyticsStatus { initial, loading, success, failure }

class AnalyticsState extends Equatable {
  const AnalyticsState({
    required this.month,
    this.status = AnalyticsStatus.initial,
    this.data,
    this.errorMessage,
  });

  final DateTime month;
  final AnalyticsStatus status;

  final MonthAnalytics? data;

  final String? errorMessage;

  bool isCurrentMonth(DateTime now) =>
      month.year == now.year && month.month == now.month;

  AnalyticsState copyWith({
    DateTime? month,
    AnalyticsStatus? status,
    MonthAnalytics? data,
    String? errorMessage,
  }) {
    return AnalyticsState(
      month: month ?? this.month,
      status: status ?? this.status,
      data: data ?? this.data,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [month, status, data, errorMessage];
}