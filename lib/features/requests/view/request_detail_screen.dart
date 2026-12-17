import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/shared/widgets/app_image_preview_dialog.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';

typedef RequestDetailLoader = Future<RequestModel?> Function(String requestId);
typedef RequestPhotoLoader = Future<List<String>> Function(String requestId);

/// The agent's request, top to bottom: where it stands (with the
/// supervisor's answer once it is closed), the proof the supervisor added,
/// then what the agent asked and the photos the agent attached.
class RequestDetailScreen extends StatefulWidget {
  const RequestDetailScreen({
    super.key,
    required this.request,
    this.detailLoader,
    this.answerPhotoLoader,
    this.requestPhotoLoader,
  });

  final RequestModel request;
  final RequestDetailLoader? detailLoader;
  final RequestPhotoLoader? answerPhotoLoader;
  final RequestPhotoLoader? requestPhotoLoader;

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late Future<RequestModel?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _loadRequest();
  }

  @override
  void didUpdateWidget(covariant RequestDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id ||
        oldWidget.detailLoader != widget.detailLoader) {
      _detailFuture = _loadRequest();
    }
  }

  Future<RequestModel?> _loadRequest() =>
      (widget.detailLoader ?? EerlLocalRepository.instance.getRequest)(
        widget.request.id,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    key: const Key('agent-request-detail-screen'),
    backgroundColor: AppColors.backgroundColor,
    body: SafeArea(
      child: FutureBuilder<RequestModel?>(
        future: _detailFuture,
        initialData: widget.request,
        builder: (context, snapshot) {
          final request = snapshot.data ?? widget.request;
          final closed = _isClosed(request.status);
          final requestPhotoLoader =
              widget.requestPhotoLoader ??
              EerlLocalRepository.instance.getRequestPhotoSources;
          return AppDetailBody(
            scrollKey: const Key('request-detail-scroll'),
            header: AppDetailHeader(
              title: context.l10n.requestDetailsTitle,
              subtitle: _text(request.number),
            ),
            children: [
              _statusBanner(context, request, closed),
              if (closed)
                _PhotoSection(
                  title: context.l10n.requestCompletionProof,
                  future:
                      (widget.answerPhotoLoader ??
                      EerlLocalRepository
                          .instance
                          .getRequestAnswerPhotoSources)(request.id),
                  initialData: request.answerPhotoUrls,
                ),
              _RequestInfoSection(request: request),
              _PhotoSection(
                title: closed
                    ? context.l10n.supervisorAgentRequestAttachment
                    : context.l10n.requestAttachmentByYou,
                future: requestPhotoLoader(request.id),
                initialData: request.photoUrls,
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _statusBanner(
    BuildContext context,
    RequestModel request,
    bool closed,
  ) {
    if (!closed) {
      final followUp = _dateTime(context, request.followUpAt);
      return AppDetailStatusBanner(
        tone: AppDetailTone.pending,
        title: context.l10n.requestAwaitingResponse,
        subtitle: [
          if (followUp != null) context.l10n.requestFollowupBy(followUp),
          if (request.overdue) context.l10n.requestOverdue,
        ].join(' · '),
      );
    }
    final answeredAt = _dateTime(context, request.answeredAt);
    return AppDetailStatusBanner(
      tone: AppDetailTone.done,
      title: answeredAt == null
          ? context.l10n.requestCompletedLabel
          : context.l10n.requestCompletedValue(answeredAt),
      subtitle: _text(request.supervisorName),
      detail: request.answer,
    );
  }

  bool _isClosed(String status) =>
      const {'ANSWERED', 'RESOLVED', 'CLOSED'}.contains(status.toUpperCase());
}

/// What the agent asked: who it went to, how urgent, when, the text and who
/// wrote it.
class _RequestInfoSection extends StatelessWidget {
  const _RequestInfoSection({required this.request});

  final RequestModel request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = <(String, String)>[
      if (_text(request.supervisorName) case final name?)
        (l10n.requestAssignTo, name),
      (l10n.supervisorTaskPriority, _priority(context, request.priority)),
      if (_dateTime(context, request.createdAt) case final created?)
        (l10n.expenseDateTime, created),
    ];
    return DetailSection(
      title: l10n.details,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DetailInfoGrid(entries: entries),
          const Divider(height: 28, color: AppColors.cool200),
          AppDetailNote(
            label: l10n.requestDescriptionPlain,
            text: request.body,
            author: _text(request.createdByName) ?? request.createdBy,
          ),
        ],
      ),
    );
  }

  String _priority(BuildContext context, String value) =>
      switch (value.toUpperCase()) {
        'HIGH' => context.l10n.requestPriorityHigh,
        'LOW' => context.l10n.requestPriorityLow,
        _ => context.l10n.requestPriorityNormal,
      };
}

/// A titled card of photos, hidden when there are none.
class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.title,
    required this.future,
    required this.initialData,
  });

  final String title;
  final Future<List<String>> future;
  final List<String> initialData;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
    future: future,
    initialData: initialData,
    builder: (context, snapshot) {
      final images = snapshot.data ?? const <String>[];
      if (images.isEmpty) return const SizedBox.shrink();
      return DetailSection(
        title: title,
        child: _RequestPhotoStrip(images: images),
      );
    },
  );
}

class _RequestPhotoStrip extends StatelessWidget {
  const _RequestPhotoStrip({required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var index = 0; index < images.length; index++)
        SizedBox.square(
          key: ValueKey('request-detail-photo-$index'),
          dimension: 88,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Material(
              color: AppColors.cool100,
              child: InkWell(
                key: ValueKey('preview-request-detail-photo-$index'),
                onTap: () =>
                    AppImagePreviewDialog.showSource(context, images[index]),
                child: CachedAppImage(source: images[index], fit: BoxFit.cover),
              ),
            ),
          ),
        ),
    ],
  );
}

String? _text(String? value) =>
    value?.trim().isNotEmpty == true ? value!.trim() : null;

/// "Today, 11:30 AM" for today, else "28 Oct 2026, 11:30 AM", in IST.
String? _dateTime(BuildContext context, String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  if (parsed == null) return null;
  final at = IstDateTime.fromUtc(parsed);
  final time = DateFormat('hh:mm a').format(at);
  if (DateUtils.isSameDay(at, IstDateTime.now())) {
    return context.l10n.requestTodayTime(time);
  }
  return DateFormat(
    'dd MMM yyyy, hh:mm a',
    Localizations.localeOf(context).toLanguageTag(),
  ).format(at);
}
