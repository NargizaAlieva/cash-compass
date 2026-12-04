import 'package:equatable/equatable.dart';

sealed class StipendEvent extends Equatable {
  const StipendEvent();

  @override
  List<Object?> get props => [];
}

final class StipendRequested extends StipendEvent {
  const StipendRequested();
}