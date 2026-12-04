import 'package:cash_compass/core/ui/category_style.dart';
import 'package:cash_compass/core/ui/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatMoney adds spaces and the som sign', () {
    expect(formatMoney(0), '0 som');
    expect(formatMoney(1500), '1 500 som');
    expect(formatMoney(1234567.5), '1 234 567.5 som');
  });

  test('colorFromHex reads #RRGGBB', () {
    expect(colorFromHex('#1E88E5'), const Color(0xFF1E88E5));
  });

  test('iconFromName falls back to the default icon', () {
    expect(iconFromName('restaurant'), Icons.restaurant);
    expect(iconFromName('unknown'), Icons.category);
  });

  test('formatDay shows Today, Yesterday or the date', () {
    final now = DateTime(2026, 11, 12, 15, 30);
    expect(formatDay(DateTime(2026, 11, 12), now: now), 'Today');
    expect(formatDay(DateTime(2026, 11, 11), now: now), 'Yesterday');
    expect(formatDay(DateTime(2026, 11, 1), now: now), '1 Nov');
    expect(formatDay(DateTime(2025, 12, 31), now: now), '31 Dec 2025');
  });

  test('parseAmount accepts spaces and commas', () {
    expect(parseAmount('15 000'), 15000);
    expect(parseAmount('99,5'), 99.5);
    expect(parseAmount('abc'), isNull);
  });
}
