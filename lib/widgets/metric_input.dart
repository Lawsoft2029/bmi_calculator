import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MetricInput extends StatefulWidget {
  final String label;
  final String unit;
  final double min;
  final double max;
  final TextEditingController controller;
  final ValueChanged<double> onChanged;

  const MetricInput({
    super.key,
    required this.label,
    required this.unit,
    required this.min,
    required this.max,
    required this.controller,
    required this.onChanged,
  });

  @override
  State<MetricInput> createState() => _MetricInputState();
}

class _MetricInputState extends State<MetricInput> {
  late double _currentSliderValue;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _currentSliderValue = double.tryParse(widget.controller.text) ?? widget.min;
    widget.controller.addListener(_onTextChanged);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _onTextChanged() {
    final parsed = double.tryParse(widget.controller.text);
    if (parsed != null && parsed >= widget.min && parsed <= widget.max) {
      if ((parsed - _currentSliderValue).abs() > 0.01) {
        setState(() {
          _currentSliderValue = parsed;
        });
        widget.onChanged(parsed);
      }
    }
  }

  void _onSliderChanged(double value) {
    setState(() {
      _currentSliderValue = value;
    });
    // Format to 1 decimal place or whole number depending on unit
    final formattedValue = widget.unit == 'cm' ? value.toInt().toString() : value.toStringAsFixed(1);
    
    // Temporarily remove listener to avoid recursion
    widget.controller.removeListener(_onTextChanged);
    widget.controller.text = formattedValue;
    widget.controller.addListener(_onTextChanged);

    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withAlpha(80),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: _isFocused ? colorScheme.primary : Colors.transparent,
          width: 2.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  SizedBox(
                    width: 90,
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      textAlign: TextAlign.right,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4.0),
                  Text(
                    widget.unit,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant.withAlpha(180),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colorScheme.primary,
              inactiveTrackColor: colorScheme.primaryContainer.withAlpha(80),
              thumbColor: colorScheme.primary,
              overlayColor: colorScheme.primary.withAlpha(30),
              trackHeight: 6.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20.0),
            ),
            child: Slider(
              value: _currentSliderValue.clamp(widget.min, widget.max),
              min: widget.min,
              max: widget.max,
              onChanged: _onSliderChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.unit == 'cm' ? widget.min.toInt().toString() : widget.min.toStringAsFixed(0),
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withAlpha(120)),
              ),
              Text(
                widget.unit == 'cm' ? widget.max.toInt().toString() : widget.max.toStringAsFixed(0),
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant.withAlpha(120)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
