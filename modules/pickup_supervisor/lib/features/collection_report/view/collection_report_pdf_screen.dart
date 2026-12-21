import 'package:eerl_app/core/utils/file_sharer.dart';
import 'package:eerl_app/features/outbound/data/collection_report_service.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/utils/module_date_format.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/data/collection_report_live_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_pdf_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

/// PS-M01 Collection report · PDF preview, opened from Share on the report.
///
/// The preview is drawn on the phone from the report's figures. Share PDF gets
/// the real one-page PDF of the same days from the server (online only) and
/// opens the phone's share dialog (WhatsApp, Save to Files).
class CollectionReportPdfScreen extends StatefulWidget {
  const CollectionReportPdfScreen({
    super.key,
    required this.period,
    required this.data,
  });

  final ReportPeriod period;
  final CollectionReportData data;

  @override
  State<CollectionReportPdfScreen> createState() =>
      _CollectionReportPdfScreenState();
}

class _CollectionReportPdfScreenState extends State<CollectionReportPdfScreen> {
  bool _loading = false;

  /// [button] is the Share button: an iPad's dialog points at it.
  Future<void> _share(BuildContext button) async {
    if (_loading) return;
    final l10n = DriverLocalizations.of(button);
    final range = widget.data.range;
    final from = CollectionReportLive.day(range.start);
    final to = CollectionReportLive.day(range.end);

    void notShared(String message) => ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
      title: l10n.rpNotSharedTitle,
      message: message,
    );

    // No synced data: the preview is the design sample, never share that.
    if (OutboundLiveSession.of(button) == null) {
      notShared(l10n.rpNotSharedOffline);
      return;
    }
    setState(() => _loading = true);
    try {
      final bytes = await CollectionReportService.instance.fetchPdf(
        from: from,
        to: to,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      await FileSharer.share(
        bytes: bytes,
        fileName: from == to
            ? 'Collection-report_$from.pdf'
            : 'Collection-report_${from}_to_$to.pdf',
        mimeType: 'application/pdf',
        title: l10n.rpPdfSubtitle(l10n.rangeLabel(range)),
        origin: button.mounted ? FileSharer.originOf(button) : null,
      );
    } on CollectionReportException catch (error) {
      if (!mounted) return;
      notShared(switch (error.reason) {
        CollectionReportFailure.offline => l10n.rpNotSharedOffline,
        CollectionReportFailure.invalidPeriod => l10n.rpNotSharedPeriod,
        CollectionReportFailure.failed => l10n.rpNotSharedFailed,
      });
    } catch (_) {
      if (mounted) notShared(l10n.rpNotSharedFailed);
    } finally {
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = DriverLocalizations.of(context);
        final data = widget.data;
        return Scaffold(
          key: const Key('collection-report-pdf-screen'),
          backgroundColor: DriverColors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: DriverLayout.pageMaxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ModuleHeader(
                        title: l10n.rpPdfTitle,
                        subtitle: l10n.rpPdfSubtitle(
                          l10n.rangeLabel(data.range),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: _PdfViewer(
                            hint: l10n.rpPdfPageHint,
                            page: ReportPdfPage(
                              data: data,
                              period: widget.period,
                              supervisorName:
                                  data.madeBy ??
                                  CollectionReportMockData.supervisorName,
                              madeAt:
                                  data.madeAt ??
                                  CollectionReportMockData.madeAt,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Builder(
                        builder: (button) => ModuleButton(
                          key: const Key('report-share-pdf'),
                          label: l10n.rpSharePdf,
                          height: 52,
                          loading: _loading,
                          onPressed: () => _share(button),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Grey viewer holding the page, scaled to the available width, with
/// pinch-to-zoom and a page hint underneath.
class _PdfViewer extends StatelessWidget {
  const _PdfViewer({required this.page, required this.hint});

  final Widget page;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: DriverColors.pdfViewer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ClipRect(
              child: InteractiveViewer(
                key: const Key('report-pdf-viewer'),
                maxScale: 4,
                child: SingleChildScrollView(
                  child: LayoutBuilder(
                    builder: (context, constraints) => Center(
                      child: SizedBox(
                        width: constraints.maxWidth,
                        child: FittedBox(
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.topCenter,
                          child: page,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: DriverTextStyles.medium12.copyWith(
              fontSize: 11,
              color: DriverColors.pdfMuted,
            ),
          ),
        ],
      ),
    );
  }
}
