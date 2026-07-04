import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bmi_calculator/models/bmi_model.dart';

void main() {
  group('BMI Calculation Tests', () {
    test('Should calculate correct BMI and category for Normal weight', () {
      // Height 180cm, Weight 75kg
      // BMI = 75 / (1.8 * 1.8) = 75 / 3.24 = 23.15
      final result = BmiResult.calculate(weightKg: 75.0, heightCm: 180.0);

      expect(result.bmiValue, closeTo(23.15, 0.05));
      expect(result.category, BmiCategory.normal);
      expect(result.categoryText, 'Normal');
      expect(result.color, Colors.green);
      expect(result.adviceList.isNotEmpty, true);
    });

    test('Should calculate correct BMI and category for Underweight', () {
      // Height 180cm, Weight 55kg
      // BMI = 55 / 3.24 = 16.97
      final result = BmiResult.calculate(weightKg: 55.0, heightCm: 180.0);

      expect(result.bmiValue, closeTo(16.97, 0.05));
      expect(result.category, BmiCategory.underweight);
      expect(result.categoryText, 'Underweight');
      expect(result.color, Colors.lightBlue);
    });

    test('Should calculate correct BMI and category for Overweight', () {
      // Height 180cm, Weight 90kg
      // BMI = 90 / 3.24 = 27.78
      final result = BmiResult.calculate(weightKg: 90.0, heightCm: 180.0);

      expect(result.bmiValue, closeTo(27.78, 0.05));
      expect(result.category, BmiCategory.overweight);
      expect(result.categoryText, 'Overweight');
      expect(result.color, Colors.orange);
    });

    test('Should calculate correct BMI and category for Obese', () {
      // Height 180cm, Weight 110kg
      // BMI = 110 / 3.24 = 33.95
      final result = BmiResult.calculate(weightKg: 110.0, heightCm: 180.0);

      expect(result.bmiValue, closeTo(33.95, 0.05));
      expect(result.category, BmiCategory.obese);
      expect(result.categoryText, 'Obese');
      expect(result.color, Colors.red);
    });

    test('Should return invalid range message for zero or negative values', () {
      final resultZeroHeight = BmiResult.calculate(weightKg: 70, heightCm: 0);
      expect(resultZeroHeight.bmiValue, 0.0);
      expect(resultZeroHeight.categoryText, 'Invalid Inputs');

      final resultNegWeight = BmiResult.calculate(weightKg: -5, heightCm: 150);
      expect(resultNegWeight.bmiValue, 0.0);
      expect(resultNegWeight.categoryText, 'Invalid Inputs');
    });

    test('Should calculate correct ideal weight range', () {
      // For height 180cm (1.8m):
      // Min ideal weight = 18.5 * 3.24 = 59.94
      // Max ideal weight = 24.9 * 3.24 = 80.676
      final result = BmiResult.calculate(weightKg: 70, heightCm: 180);
      expect(result.idealWeightRange, '59.9 - 80.7 kg');
    });
  });
}
