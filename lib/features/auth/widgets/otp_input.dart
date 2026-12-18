import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Code input drawn as [length] boxes (six by default).
///
/// The boxes are only drawn: one real text field lies over all of them and
/// holds the whole code. The keyboard therefore opens once and stays open from
/// the first digit to the last, and pasting or SMS autofill fills every box.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.onCompleted,
    this.hasError = false,
    this.isVerified = false,
    this.length = 6,
    this.onChanged,
    this.initialOtp,
  });

  final int length;
  final bool hasError;
  final bool isVerified;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final String? initialOtp;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  static const _height = 56.0;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_keepCaretAtEnd);

    final initialOtp = widget.initialOtp;
    if (_isValidOtp(initialOtp)) {
      _controller.text = initialOtp!;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onChanged?.call(initialOtp);
        widget.onCompleted(initialOtp);
      });
    }
  }

  @override
  void didUpdateWidget(covariant OtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialOtp == oldWidget.initialOtp) return;
    if (_isValidOtp(widget.initialOtp)) {
      // The parent hands back what was just typed; only a new code is set.
      if (_controller.text != widget.initialOtp) {
        _controller.text = widget.initialOtp!;
      }
    } else if (widget.initialOtp?.isEmpty == true) {
      if (_controller.text.isNotEmpty) _controller.clear();
      if (!_focusNode.hasFocus) _focusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _isValidOtp(String? value) =>
      value != null &&
      value.length == widget.length &&
      RegExp(r'^\d+$').hasMatch(value);

  /// The field's own caret is hidden, so typing always goes on at the end,
  /// whichever box was tapped.
  void _keepCaretAtEnd() {
    final end = TextSelection.collapsed(offset: _controller.text.length);
    if (_controller.selection != end) _controller.selection = end;
  }

  void _onChanged(String otp) {
    widget.onChanged?.call(otp);
    if (otp.length == widget.length) widget.onCompleted(otp);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([_controller, _focusNode]),
              builder: (context, _) => _buildBoxes(context),
            ),
          ),
          TextSelectionTheme(
            data: const TextSelectionThemeData(
              selectionColor: Colors.transparent,
              selectionHandleColor: Colors.transparent,
            ),
            child: TextField(
              key: const Key('otp-field'),
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.initialOtp?.isEmpty ?? true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              enableSuggestions: false,
              autocorrect: false,
              showCursor: false,
              onChanged: _onChanged,
              inputFormatters: [_OtpFormatter(widget.length)],
              // The boxes below draw the digits.
              style: const TextStyle(fontSize: 18, color: Colors.transparent),
              decoration: const InputDecoration(
                filled: false,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoxes(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final palette = context.palette;
      final otp = _controller.text;
      final isComplete = otp.length == widget.length;
      final activeIndex = isComplete ? widget.length - 1 : otp.length;
      final spacing = constraints.maxWidth < 340 ? 6.0 : 10.0;

      final textColor = widget.isVerified
          ? palette.success
          : widget.hasError
          ? palette.error
          : palette.textPrimary;

      return Row(
        spacing: spacing,
        children: List.generate(widget.length, (index) {
          final isActive = _focusNode.hasFocus && index == activeIndex;
          final digit = index < otp.length ? otp[index] : null;

          final Color borderColor;
          if (widget.hasError) {
            borderColor = palette.error;
          } else if (widget.isVerified || isComplete) {
            borderColor = palette.success;
          } else if (isActive) {
            borderColor = palette.primary;
          } else {
            borderColor = palette.border;
          }

          return Expanded(
            child: SizedBox(
              key: Key('otp-digit-container-$index'),
              height: _height,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: (widget.isVerified || widget.hasError || isActive)
                        ? 1.3
                        : 1,
                  ),
                ),
                child: digit != null
                    ? Text(
                        digit,
                        key: Key('otp-digit-$index'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      )
                    : isActive
                    ? Container(
                        key: const Key('otp-caret'),
                        width: 2,
                        height: 22,
                        color: palette.primary,
                      )
                    : null,
              ),
            ),
          );
        }),
      );
    },
  );
}

/// Digits only, at most [length]. A whole code pasted over an old one
/// replaces it.
class _OtpFormatter extends TextInputFormatter {
  const _OtpFormatter(this.length);

  final int length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > length && digits.startsWith(oldValue.text)) {
      final added = digits.substring(oldValue.text.length);
      if (added.length >= length) digits = added;
    }
    if (digits.length > length) digits = digits.substring(0, length);
    if (digits == newValue.text) return newValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
