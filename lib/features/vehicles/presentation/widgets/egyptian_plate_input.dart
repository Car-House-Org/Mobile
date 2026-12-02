import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EgyptianPlateInputCard extends StatefulWidget {
  const EgyptianPlateInputCard({
    super.key,
    required this.plateLetters,
    required this.plateNumbers,
    required this.onLettersChanged,
    required this.onNumbersChanged,
    this.errorText,
  });

  final String plateLetters;
  final String plateNumbers;
  final ValueChanged<String> onLettersChanged;
  final ValueChanged<String> onNumbersChanged;
  final String? errorText;

  @override
  State<EgyptianPlateInputCard> createState() => _EgyptianPlateInputCardState();
}

class _EgyptianPlateInputCardState extends State<EgyptianPlateInputCard> {
  static const int _letterCount = 3;
  static const int _numberCount = 4;
  static const int _totalCount = _letterCount + _numberCount;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_totalCount, (_) => TextEditingController());
    _focusNodes = List.generate(_totalCount, (_) => FocusNode());

    final initialLetters = widget.plateLetters.toUpperCase();
    for (var i = 0; i < initialLetters.length && i < _letterCount; i++) {
      _controllers[i].text = initialLetters[i];
    }

    final initialNumbers = widget.plateNumbers;
    for (var i = 0; i < initialNumbers.length && i < _numberCount; i++) {
      _controllers[_letterCount + i].text = initialNumbers[i];
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _emitUpdates() {
    final letters = _controllers
        .sublist(0, _letterCount)
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .join();
    final numbers = _controllers
        .sublist(_letterCount)
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .join();
    widget.onLettersChanged(letters);
    widget.onNumbersChanged(numbers);
  }

  void _onBoxChanged(int index, String value) {
    _emitUpdates();
    if (value.isNotEmpty) {
      if (index < _totalCount - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
  }

  KeyEventResult _onKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _emitUpdates();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: AppSpacing.cardBorderRadius,
        border: Border.all(
          color: widget.errorText != null
              ? palette.accentDanger
              : palette.borderSubtle,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: _EgyptianPlatePreview(
              letters: widget.plateLetters,
              numbers: widget.plateNumbers,
            ),
          ),
          SizedBox(height: AppSpacing.largeGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: _letterCount,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Letters (1-3)',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(_letterCount, (i) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: i < _letterCount - 1 ? 6.w : 0,
                            ),
                            child: _SingleCharPlateBox(
                              controller: _controllers[i],
                              focusNode: _focusNodes[i],
                              isLetter: true,
                              onChanged: (value) => _onBoxChanged(i, value),
                              onKeyEvent: (event) => _onKeyEvent(i, event),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 10.h),
                child: Text(
                  '-',
                  style: textTheme.titleLarge?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Expanded(
                flex: _numberCount,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Numbers (1-4)',
                      style: textTheme.labelSmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(_numberCount, (j) {
                        final globalIndex = _letterCount + j;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: j < _numberCount - 1 ? 6.w : 0,
                            ),
                            child: _SingleCharPlateBox(
                              controller: _controllers[globalIndex],
                              focusNode: _focusNodes[globalIndex],
                              isLetter: false,
                              onChanged: (value) =>
                                  _onBoxChanged(globalIndex, value),
                              onKeyEvent: (event) =>
                                  _onKeyEvent(globalIndex, event),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.errorText != null) ...[
            SizedBox(height: 10.h),
            Text(
              widget.errorText!,
              style: textTheme.bodySmall?.copyWith(
                color: palette.accentDanger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EgyptianPlatePreview extends StatelessWidget {
  const _EgyptianPlatePreview({
    required this.letters,
    required this.numbers,
  });

  final String letters;
  final String numbers;

  @override
  Widget build(BuildContext context) {
    final hasLetters = letters.isNotEmpty;
    final hasNumbers = numbers.isNotEmpty;
    final displayLetters = hasLetters ? letters.split('').join(' ') : 'A B C';
    final displayNumbers = hasNumbers ? numbers : '1234';

    return Container(
      width: 236.w,
      decoration: BoxDecoration(
        color: AppColors.plateBackground,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.plateBorder, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.plateHeaderBlue,
              borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EGYPT',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.onBrandPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                Text(
                  'مصر',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.onBrandPrimary,
                    fontFamily: AppTextStyles.arabicFontFamily,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Expanded(
                  child: Center(
                    child: Text(
                      displayLetters,
                      maxLines: 1,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: hasLetters
                            ? AppColors.plateCharacters
                            : AppColors.plateCharacters.withValues(alpha: 0.25),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 1.5.w,
                  height: 28.h,
                  color: AppColors.plateBorder,
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      displayNumbers,
                      maxLines: 1,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: hasNumbers
                            ? AppColors.plateCharacters
                            : AppColors.plateCharacters.withValues(alpha: 0.25),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SingleCharPlateBox extends StatelessWidget {
  const _SingleCharPlateBox({
    required this.controller,
    required this.focusNode,
    required this.isLetter,
    required this.onChanged,
    required this.onKeyEvent,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLetter;
  final ValueChanged<String> onChanged;
  final KeyEventResult Function(KeyEvent) onKeyEvent;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(10.r);

    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: palette.borderSubtle, width: 1),
    );

    return SizedBox(
      height: 44.h,
      child: Focus(
        onKeyEvent: (node, event) => onKeyEvent(event),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textAlign: TextAlign.center,
          keyboardType: isLetter ? TextInputType.text : TextInputType.number,
          textCapitalization: isLetter
              ? TextCapitalization.characters
              : TextCapitalization.none,
          inputFormatters: [
            _SingleCharReplacementFormatter(isLetter: isLetter),
          ],
          onChanged: onChanged,
          style: textTheme.titleMedium?.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w700,
          ),
          cursorColor: palette.brandPrimary,
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.bgPrimary,
            contentPadding: EdgeInsets.zero,
            border: border,
            enabledBorder: border,
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: palette.brandPrimary, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _SingleCharReplacementFormatter extends TextInputFormatter {
  const _SingleCharReplacementFormatter({required this.isLetter});

  final bool isLetter;

  static final RegExp _letterFilter = RegExp(r'[A-Za-z]');
  static final RegExp _digitFilter = RegExp(r'[0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return const TextEditingValue();
    }

    final pattern = isLetter ? _letterFilter : _digitFilter;
    final matches = pattern
        .allMatches(newValue.text)
        .map((m) => m.group(0)!)
        .toList();

    if (matches.isEmpty) {
      return oldValue;
    }

    final rawChar = matches.last;
    final formatted = isLetter ? rawChar.toUpperCase() : rawChar;

    return TextEditingValue(
      text: formatted,
      selection: const TextSelection.collapsed(offset: 1),
    );
  }
}
