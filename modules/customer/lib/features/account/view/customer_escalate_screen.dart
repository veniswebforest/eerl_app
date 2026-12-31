import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_info_note.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// CS-M04 Escalate: take a request nobody answered after three follow-ups
/// to the Collection Head, saying what is still wrong.
class CustomerEscalateScreen extends StatefulWidget {
  const CustomerEscalateScreen({
    super.key,
    required this.request,
    this.collectionHeadName,
    required this.onSubmit,
    this.onSent,
  });

  final CustomerRequest request;
  final String? collectionHeadName;
  final Future<void> Function(String stillWrong) onSubmit;
  final void Function(BuildContext context)? onSent;

  @override
  State<CustomerEscalateScreen> createState() => _CustomerEscalateScreenState();
}

class _CustomerEscalateScreenState extends State<CustomerEscalateScreen> {
  final _text = TextEditingController();
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // The docs: `details` is optional on an escalation (1 to 500).
    final text = _text.text.trim();
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSubmit(text);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted) widget.onSent?.call(context);
  }

  /// "18, 19 and 21 Oct".
  String _dates(CustomerLocalizations l10n, List<DateTime> dates) {
    if (dates.isEmpty) return '';
    final locale = Localizations.localeOf(context).toString();
    final sameMonth = dates.every((d) => d.month == dates.last.month);
    final parts = [
      for (final d in dates)
        sameMonth && d != dates.last
            ? '${d.day}'
            : DateFormat('d MMM', locale).format(d),
    ];
    return parts.length == 1
        ? parts.single
        : l10n.listAnd(
            parts.sublist(0, parts.length - 1).join(', '),
            parts.last,
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final request = widget.request;
    final head = widget.collectionHeadName?.trim() ?? '';
    final name = request.withName ?? '';
    return CustomerFormPage(
      // The docs: a request or a complaint can be escalated.
      title: request.isComplaint
          ? l10n.escalateTitle
          : l10n.escalateTitleRequest,
      subtitle: l10n.escalateSubtitle(request.subject),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-escalate-submit'),
        label: l10n.sendToHead,
        enabled: true,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        if (name.isNotEmpty) ...[
          CustomerInfoNote(
            key: const Key('customer-escalate-why'),
            // The phone keeps only the last follow-up's day: without the
            // days the line ends at the count.
            text: request.followUpDates.isEmpty
                ? l10n.notAnsweredPlain(
                    name,
                    request.withRole ?? '',
                    request.followUps,
                  )
                : l10n.notAnswered(
                    name,
                    request.withRole ?? '',
                    request.followUps,
                    _dates(l10n, request.followUpDates),
                  ),
          ),
          const SizedBox(height: 16),
        ],
        DashboardFieldLabel(l10n.stillWrong, required: false),
        const SizedBox(height: 8),
        DashboardTextArea(
          key: const Key('customer-escalate-text'),
          controller: _text,
          hint: l10n.stillWrongHint,
          height: 88,
          maxLength: 500,
        ),
        const SizedBox(height: 16),
        CustomerInfoNote(
          text: head.isEmpty ? l10n.goesToHeadNoName : l10n.goesToHead(head),
        ),
      ],
    );
  }
}
