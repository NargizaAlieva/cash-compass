import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/stipend/domain/entities/stipend_allowance.dart';
import 'package:fpdart/fpdart.dart';

abstract class StipendRepository {
  Future<Either<Failure, StipendAllowance>> getAllowance();
}
