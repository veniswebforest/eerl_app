import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver_labour/model/alt_phone.dart';
import 'package:pickup_supervisor/features/driver_labour/widgets/driver_labour_form_widgets.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/view/pickup_supervisor_add_route_flow.dart'
    show RouteRadioOptions, RouteSelectionField;
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// Under a labourer's mobile: an alternative number (optional) and, once one
/// is typed, whose it is (required). The same on the labour form and in the
/// route form's Add labour popup.
class AltPhoneFields extends StatefulWidget {
  const AltPhoneFields({
    super.key,
    required this.draft,
    this.numberError,
    this.relationError,
  });

  final AltPhoneDraft draft;
  final String? numberError;
  final String? relationError;

  @override
  State<AltPhoneFields> createState() => _AltPhoneFieldsState();
}

class _AltPhoneFieldsState extends State<AltPhoneFields> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final draft = widget.draft;
    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) {
        final relation = draft.relation;
        // A code this app does not know stays choosable, shown as it is.
        final codes = [
          ...altPhoneRelations,
          if (relation != null && !altPhoneRelations.contains(relation))
            relation,
        ];
        final labels = [for (final c in codes) altPhoneRelationLabel(l10n, c)];
        final error = widget.relationError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DriverLabourTextField(
              label: l10n.dlAltNumber,
              hint: l10n.dlAltNumberHint,
              controller: draft.number,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9+ ]')),
                LengthLimitingTextInputFormatter(20),
              ],
              fieldKey: const Key('labour-alt-number'),
              errorText: widget.numberError,
            ),
            if (!draft.isEmpty) ...[
              const SizedBox(height: 16),
              ModuleFieldLabel(l10n.dlWhoseNumber, required: true),
              const SizedBox(height: 8),
              RouteSelectionField(
                key: const Key('labour-alt-relation'),
                value: relation == null
                    ? null
                    : altPhoneRelationLabel(l10n, relation),
                hint: l10n.dlWhoseNumberHint,
                expanded: _open,
                error: error != null,
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _open = !_open);
                },
              ),
              if (_open)
                RouteRadioOptions(
                  keyPrefix: 'labour-alt-relation-option',
                  items: labels,
                  selected: relation == null
                      ? null
                      : altPhoneRelationLabel(l10n, relation),
                  onSelected: (label) {
                    setState(() => _open = false);
                    draft.relation = codes[labels.indexOf(label)];
                  },
                ),
              if (error != null) ...[
                const SizedBox(height: 6),
                Text(
                  error,
                  key: const Key('labour-alt-relation-error'),
                  style: DriverTextStyles.medium12.copyWith(
                    color: DriverColors.red600,
                  ),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}
