import 'package:flutter/material.dart';

enum BmiCategory {
  underweight,
  normal,
  overweight,
  obese,
}

class BmiResult {
  final double bmiValue;
  final BmiCategory category;
  final String categoryText;
  final String interpretation;
  final List<String> adviceList;
  final Color color;
  final String idealWeightRange;

  const BmiResult({
    required this.bmiValue,
    required this.category,
    required this.categoryText,
    required this.interpretation,
    required this.adviceList,
    required this.color,
    required this.idealWeightRange,
  });

  factory BmiResult.calculate({
    required double weightKg,
    required double heightCm,
  }) {
    if (heightCm <= 0 || weightKg <= 0) {
      return const BmiResult(
        bmiValue: 0,
        category: BmiCategory.normal,
        categoryText: 'Invalid Inputs',
        interpretation: 'Please check your height and weight values.',
        adviceList: [],
        color: Colors.grey,
        idealWeightRange: '0.0 - 0.0 kg',
      );
    }

    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);

    // Calculate ideal weight range (BMI 18.5 to 24.9)
    final minIdealWeight = 18.5 * (heightM * heightM);
    final maxIdealWeight = 24.9 * (heightM * heightM);
    final idealWeightStr = '${minIdealWeight.toStringAsFixed(1)} - ${maxIdealWeight.toStringAsFixed(1)} kg';

    BmiCategory category;
    String categoryText;
    String interpretation;
    List<String> adviceList;
    Color color;

    if (bmi < 18.5) {
      category = BmiCategory.underweight;
      categoryText = 'Underweight';
      interpretation = 'You have a lower body weight than typical.';
      adviceList = [
        'Focus on nutrient-dense foods (nuts, dried fruits, lean proteins).',
        'Include strength training exercises to build muscle mass safely.',
        'Consider consulting a healthcare provider or nutritionist.',
        'Eat smaller, more frequent meals throughout the day.'
      ];
      color = Colors.lightBlue;
    } else if (bmi < 25.0) {
      category = BmiCategory.normal;
      categoryText = 'Normal';
      interpretation = 'You have a healthy body weight. Great job!';
      adviceList = [
        'Maintain your active lifestyle and balanced diet.',
        'Aim for at least 150 minutes of moderate exercise weekly.',
        'Stay hydrated and prioritize quality sleep (7-9 hours).',
        'Incorporate a mix of cardio and resistance training.'
      ];
      color = Colors.green;
    } else if (bmi < 30.0) {
      category = BmiCategory.overweight;
      categoryText = 'Overweight';
      interpretation = 'You have a slightly higher body weight than typical.';
      adviceList = [
        'Aim for a balanced, portion-controlled whole foods diet.',
        'Increase daily physical activity (aim for 10,000 steps).',
        'Limit sugary drinks, processed snacks, and alcohol.',
        'Track your meals and activity to build awareness.'
      ];
      color = Colors.orange;
    } else {
      category = BmiCategory.obese;
      categoryText = 'Obese';
      interpretation = 'You have a significantly higher body weight than typical.';
      adviceList = [
        'Prioritize professional medical or nutritional advice.',
        'Begin with low-impact exercises (walking, swimming, cycling).',
        'Focus on permanent dietary changes over quick-fix diets.',
        'Monitor portion sizes and pay attention to hunger cues.'
      ];
      color = Colors.red;
    }

    return BmiResult(
      bmiValue: bmi,
      category: category,
      categoryText: categoryText,
      interpretation: interpretation,
      adviceList: adviceList,
      color: color,
      idealWeightRange: idealWeightStr,
    );
  }
}
