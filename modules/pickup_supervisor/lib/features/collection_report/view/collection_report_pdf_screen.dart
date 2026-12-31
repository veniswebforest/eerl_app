import 'dart:typed_data';

import 'package:eerl_app/core/utils/file_sharer.dart';
import 'package:eerl_app/features/outbound/data/collection_report_service.dart';
import 'package:flutter/material.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/utils/module_date_format.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/core/widgets/module_header.dart';
import 'package:pickup_supervisor/core/widgets/module_info_note.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/collection_report/data/collection_report_live_data.dart';
import 'package:pickup_supervisor/features/collection_report/data/report_pdf_renderer.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_mock_data.dart';
import 'package:pickup_supervisor/features/collection_report/model/collection_report_models.dart';
import 'package:pickup_supervisor/features/collection_report/widgets/collection_report_pdf_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';
import 'package:pickup_supervisor/core/layout/driver_layout.dart';

/// PS-M01 Collection report · PDF preview, opened from Share on the report.
///
/// Gets the server's one-page PDF of these days (online only) and shows that
/// very file; Share PDF opens the phone's share dialog with it (WhatsApp, Save
/// to Files). Without synced data it shows the design's sample page.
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
  /// Null in the design preview: a sample is shown, and never shared.
  OutboundLiveSession? _session;
  bool _started = false;
  bool _sharing = false;

  Uint8List? _pdf;
  List<PdfPagePicture>? _pages;

  /// Why there is no PDF; null while it loads and once it came.
  CollectionReportFailure? _failure;

  /// The PDF came, but this phone could not draw it.
  bool _notDrawn = false;

  String get _from => CollectionReportLive.day(widget.data.range.start);
  String get _to => CollectionReportLive.day(widget.data.range.end);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _session = OutboundLiveSession.of(context);
    if (_session != null) _load();
  }

  Future<void> _load() async {
    final Uint8List pdf;
    try {
      pdf = await CollectionReportService.instance.fetchPdf(
        from: _from,
        to: _to,
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _failure = error is CollectionReportException
            ? error.reason
            : CollectionReportFailure.failed,
      );
      return;
    }
    if (!mounted) return;
    setState(() => _pdf = pdf);
    try {
      final pages = await ReportPdfRenderer.render(pdf);
      if (mounted) setState(() => _pages = pages);
    } catch (_) {
      if (mounted) setState(() => _notDrawn = true);
    }
  }

  void _retry() {
    setState(() => _failure = null);
    _load();
  }

  /// [button] is the Share button: an iPad's dialog points at it.
  Future<void> _share(BuildContext button) async {
    final pdf = _pdf;
    if (_sharing) return;
    final l10n = DriverLocalizations.of(button);

    void notShared(String message) => ModuleToast.show(
      context,
      kind: ModuleToastKind.error,
      title: l10n.rpNotSharedTitle,
      message: message,
    );

    // No synced data: the page is the design sample, never share that.
    if (pdf == null) {
      notShared(l10n.rpNotSharedOffline);
      return;
    }
    _sharing = true;
    try {
      await FileSharer.share(
        bytes: pdf,
        fileName: _from == _to
            ? 'Collection-report_$_from.pdf'
            : 'Collection-report_${_from}_to_$_to.pdf',
        mimeType: 'application/pdf',
        title: l10n.rpPdfSubtitle(l10n.rangeLabel(widget.data.range)),
        origin: FileSharer.originOf(button),
      );
    } catch (_) {
      if (mounted) notShared(l10n.rpNotSharedFailed);
    } finally {
      _sharing = false;
    }
  }

  Widget _page(DriverLocalizations l10n) {
    final data = widget.data;
    if (_session == null) {
      return _PdfViewer(
        hint: l10n.rpPdfPageHint,
        child: FittedBox(
          child: ReportPdfPage(
            data: data,
            period: widget.period,
            supervisorName:
                data.madeBy ?? CollectionReportMockData.supervisorName,
            madeAt: data.madeAt ?? CollectionReportMockData.madeAt,
          ),
        ),
      );
    }
    if (_failure case final failure?) {
      return _PdfMessage(
        message: switch (failure) {
          CollectionReportFailure.offline => l10n.rpNotSharedOffline,
          CollectionReportFailure.invalidPeriod => l10n.rpNotSharedPeriod,
          CollectionReportFailure.failed => l10n.rpNotSharedFailed,
        },
        // Other days are picked on the report, not here.
        onRetry: failure == CollectionReportFailure.invalidPeriod
            ? null
            : _retry,
      );
    }
    if (_notDrawn) return _PdfMessage(message: l10n.rpPdfNotDrawn);
    final pages = _pages;
    if (pages == null) {
      return const Center(
        child: CircularProgressIndicator(color: DriverColors.primary500),
      );
    }
    Widget picture(PdfPagePicture page) => AspectRatio(
      aspectRatio: page.aspectRatio,
      child: Image.memory(
        page.bytes,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        semanticLabel: l10n.rpPdfTitle,
      ),
    );
    return _PdfViewer(
      hint: pages.length == 1 ? l10n.rpPdfPageHint : null,
      child: pages.length == 1
          ? picture(pages.single)
          : SingleChildScrollView(
              child: Column(
                spacing: 12,
                children: [for (final page in pages) picture(page)],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => DriverLocalizationScope(
    child: Builder(
      builder: (context) {
        final l10n = DriverLocalizations.of(context);
        final data = widget.data;
        final ready = _session == null || _pdf != null;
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
                          child: _page(l10n),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Builder(
                        builder: (button) => Opacity(
                          opacity: ready ? 1 : 0.5,
                          child: ModuleButton(
                            key: const Key('report-share-pdf'),
                            label: l10n.rpSharePdf,
                            height: 52,
                            onPressed: ready ? () => _share(button) : null,
                          ),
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

/// Grey viewer holding the whole page, with pinch-to-zoom and a page hint
/// underneath.
class _PdfViewer extends StatelessWidget {
  const _PdfViewer({required this.child, required this.hint});

  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    decoration: BoxDecoration(
      color: DriverColors.pdfViewer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Flexible(
          child: ClipRect(
            child: InteractiveViewer(
              key: const Key('report-pdf-viewer'),
              maxScale: 5,
              child: child,
            ),
          ),
        ),
        if (hint case final hint?)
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

/// In the page's place when there is none: why, and Try again.
class _PdfMessage extends StatelessWidget {
  const _PdfMessage({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ModuleInfoNote(key: const Key('report-pdf-message'), message: message),
        if (onRetry case final onRetry?)
          ModuleButton(
            key: const Key('report-pdf-retry'),
            label: DriverLocalizations.of(context).psTryAgain,
            height: 44,
            variant: ModuleButtonVariant.outline,
            onPressed: onRetry,
          ),
      ],
    ),
  );
}
