import 'package:cash_compass/app.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initDependencies();
  runApp(const CashCompassApp());
}
