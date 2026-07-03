import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../app_manager/local_data.dart';
import '../../utilities/text_style.dart';
import '../../utilities/app_functions.dart';

class OtpInput extends StatefulWidget {
  final int length;
  final List<String> value;
  final ValueChanged<List<String>> onChange;

  const OtpInput({
    super.key,
    this.length = 6,
    required this.value,
    required this.onChange,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  late List<FocusNode> _focusNodes;
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _controllers = List.generate(
      widget.length,
      (i) => TextEditingController(text: widget.value.length > i ? widget.value[i] : ''),
    );
  }

  @override
  void didUpdateWidget(OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (var i = 0; i < widget.length; i++) {
      final v = widget.value.length > i ? widget.value[i] : '';
      if (_controllers[i].text != v) {
        _controllers[i].text = v;
      }
    }
  }

  @override
  void dispose() {
    for (final n in _focusNodes) n.dispose();
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChange(_controllers.map((c) => c.text).toList());
  }

  int _firstEmptyIndex() {
    for (var i = 0; i < widget.length; i++) {
      if (_controllers[i].text.isEmpty) return i;
    }
    return widget.length - 1;
  }

  void _enforceLeftToRightFocus(int idx) {
    final firstEmpty = _firstEmptyIndex();
    final maxAllowed = _controllers.every((c) => c.text.isNotEmpty) ? widget.length - 1 : firstEmpty;
    if (idx > maxAllowed) {
      _focusNodes[maxAllowed].requestFocus();
    }
  }

  void _handleChange(int idx, String val) {
    if (val.length > 1) {
      final digits = val.replaceAll(RegExp(r'\D'), '').split('').take(widget.length).toList();
      for (var i = 0; i < digits.length && idx + i < widget.length; i++) {
        _controllers[idx + i].text = digits[i];
        if (idx + i + 1 < widget.length) {
          _controllers[idx + i + 1].text = '';
        }
      }
      if (idx + digits.length < widget.length) {
        _focusNodes[idx + digits.length].requestFocus();
      }
      _notify();
      return;
    }
    final digit = val.replaceAll(RegExp(r'\D'), '');
    _controllers[idx].text = digit;
    if (digit.isNotEmpty && idx < widget.length - 1) {
      _focusNodes[idx + 1].requestFocus();
    }
    _notify();
  }

  void _handleKey(int idx, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[idx].text.isEmpty && idx > 0) {
        _controllers[idx - 1].text = '';
        _focusNodes[idx - 1].requestFocus();
        _notify();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          textDirection: TextDirection.ltr,
          children: List.generate(widget.length, (i) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: _OtpCell(
                index: i,
                controller: _controllers[i],
                focusNode: _focusNodes[i],
                onChanged: (v) => _handleChange(i, v),
                onKey: (e) => _handleKey(i, e),
                onTap: () => _enforceLeftToRightFocus(i),
              ),
            );
          }),
        ),
        SizedBox(height: 8.h),
        Text(
          'auth_otpTypeLeftToRight'.tr,
          style: spaceStyle(10.sp, mutedForeground),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _OtpCell extends StatelessWidget {
  final int index;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<KeyEvent> onKey;
  final VoidCallback onTap;

  const _OtpCell({
    required this.index,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: onKey,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) {
          final filled = value.text.isNotEmpty;
          return SizedBox(
            width: 35.w,
            height: 35.h,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              onTap: onTap,
              maxLength: 1,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: spaceStyle(16.sp, foreground, w: FontWeight.w400),
              onChanged: onChanged,
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: secondary,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: filled ? mainColor : borderColor,
                    width: filled ? 1.5 : 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(
                    color: filled ? mainColor : borderColor,
                    width: filled ? 1.5 : 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: mainColor, width: 1),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
