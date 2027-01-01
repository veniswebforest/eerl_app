import 'package:flutter/material.dart';

/// Holds back what is wrong with a text field while it is being typed: the
/// error shows once the person leaves the field or taps elsewhere, then stays
/// while they correct it and goes as soon as it is right.
class IecErrorOnLeave extends StatefulWidget {
  const IecErrorOnLeave({
    super.key,
    required this.error,
    required this.builder,
    this.atFirst = true,
  });

  /// What is wrong now; null when nothing is.
  final String? error;

  /// Whether an error there before the field was touched shows at once, e.g.
  /// in a registration opened to be corrected. False for an empty field.
  final bool atFirst;

  /// Builds the field with the error to show.
  final Widget Function(String? error) builder;

  @override
  State<IecErrorOnLeave> createState() => _IecErrorOnLeaveState();
}

class _IecErrorOnLeaveState extends State<IecErrorOnLeave> {
  late var _show = widget.atFirst;
  var _focused = false;

  @override
  void didUpdateWidget(IecErrorOnLeave oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Corrected: typing on starts afresh.
    if (_focused && widget.error == null) _show = false;
  }

  void _onFocus(bool focused) => setState(() {
    _focused = focused;
    _show = !focused || (_show && widget.error != null);
  });

  @override
  Widget build(BuildContext context) => TapRegion(
    // The field's own menu and handles are not "elsewhere".
    groupId: EditableText,
    enabled: _focused,
    onTapUpOutside: (_) {
      if (!_show) setState(() => _show = true);
    },
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _onFocus,
      child: widget.builder(_show ? widget.error : null),
    ),
  );
}
