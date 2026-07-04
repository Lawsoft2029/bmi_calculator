import 'package:flutter/material.dart';
import 'package:bmi_calculator/models/bmi_model.dart';
import 'package:bmi_calculator/widgets/gender_card.dart';
import 'package:bmi_calculator/widgets/metric_input.dart';
import 'package:bmi_calculator/widgets/bmi_gauge.dart';

enum Gender { male, female }

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key});

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  Gender _selectedGender = Gender.male;
  
  final TextEditingController _heightController = TextEditingController(text: '170');
  final TextEditingController _weightController = TextEditingController(text: '70.0');
  
  int _age = 25;
  
  BmiResult? _result;
  bool _showResult = false;

  double _height = 170.0;
  double _weight = 70.0;

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _calculateBmi() {
    final height = double.tryParse(_heightController.text) ?? _height;
    final weight = double.tryParse(_weightController.text) ?? _weight;

    setState(() {
      _result = BmiResult.calculate(weightKg: weight, heightCm: height);
      _showResult = true;
    });
  }

  void _recalculate() {
    setState(() {
      _showResult = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final isDesktop = mediaQuery.size.width > 600;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 500 : double.infinity,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              switchInCurve: Curves.easeOutBack,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.15),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _showResult && _result != null
                  ? _buildResultView(colorScheme, theme)
                  : _buildInputView(colorScheme, theme),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputView(ColorScheme colorScheme, ThemeData theme) {
    return SingleChildScrollView(
      key: const ValueKey('input_view'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12.0),
          Text(
            'BMI CALCULATOR',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            'Calculate your Body Mass Index in seconds',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant.withAlpha(180),
            ),
          ),
          const SizedBox(height: 28.0),
          
          // Gender Selector
          Row(
            children: [
              GenderCard(
                label: 'Male',
                icon: Icons.male,
                isSelected: _selectedGender == Gender.male,
                activeColor: Colors.blue.shade400,
                onTap: () => setState(() => _selectedGender = Gender.male),
              ),
              const SizedBox(width: 16.0),
              GenderCard(
                label: 'Female',
                icon: Icons.female,
                isSelected: _selectedGender == Gender.female,
                activeColor: Colors.pink.shade400,
                onTap: () => setState(() => _selectedGender = Gender.female),
              ),
            ],
          ),
          const SizedBox(height: 18.0),

          // Height Input
          MetricInput(
            label: 'Height',
            unit: 'cm',
            min: 100.0,
            max: 220.0,
            controller: _heightController,
            onChanged: (val) => _height = val,
          ),
          const SizedBox(height: 18.0),

          // Weight Input
          MetricInput(
            label: 'Weight',
            unit: 'kg',
            min: 30.0,
            max: 180.0,
            controller: _weightController,
            onChanged: (val) => _weight = val,
          ),
          const SizedBox(height: 18.0),

          // Age Stepper Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withAlpha(80),
              borderRadius: BorderRadius.circular(24.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Age',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: _age > 1 ? () => setState(() => _age--) : null,
                      icon: const Icon(Icons.remove),
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    Text(
                      _age.toString(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    IconButton.filledTonal(
                      onPressed: _age < 120 ? () => setState(() => _age++) : null,
                      icon: const Icon(Icons.add),
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24.0),

          // Calculate Button
          ElevatedButton(
            onPressed: _calculateBmi,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
              ),
              elevation: 2.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'CALCULATE',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 8.0),
                const Icon(Icons.arrow_forward_rounded),
              ],
            ),
          ),
          const SizedBox(height: 12.0),
        ],
      ),
    );
  }

  Widget _buildResultView(ColorScheme colorScheme, ThemeData theme) {
    final result = _result!;

    return SingleChildScrollView(
      key: const ValueKey('result_view'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _recalculate,
                icon: const Icon(Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Text(
                'YOUR RESULT',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24.0),

          // Central gauge
          Center(
            child: BmiGauge(
              bmiValue: result.bmiValue,
              categoryColor: result.color,
              categoryText: result.categoryText,
            ),
          ),
          const SizedBox(height: 16.0),

          // Interpretation details
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: result.color.withAlpha(15),
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(
                color: result.color.withAlpha(40),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  result.interpretation,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16.0),
                Divider(color: colorScheme.onSurface.withAlpha(20)),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Ideal Weight Range:',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      result.idealWeightRange,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          // Recommendations title
          Text(
            'HEALTH TIPS & ADVICE',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10.0),

          // Recommendation list
          ...result.adviceList.map((advice) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withAlpha(60),
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20.0,
                      color: result.color,
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        advice,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24.0),

          // Recalculate Button
          ElevatedButton(
            onPressed: _recalculate,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.secondaryContainer,
              foregroundColor: colorScheme.onSecondaryContainer,
              padding: const EdgeInsets.symmetric(vertical: 18.0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.refresh_rounded),
                const SizedBox(width: 8.0),
                Text(
                  'RE-CALCULATE',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),
        ],
      ),
    );
  }
}
