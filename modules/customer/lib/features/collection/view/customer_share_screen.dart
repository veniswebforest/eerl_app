import 'dart:async';
import 'dart:ui' as ui;

import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/collection/widgets/customer_share_card.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/utils/file_sharer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// CS-M01 Share Achievement: the card on a dark page, with the phone's own
/// share sheet over it. The card goes as a picture, with a short message.
/// The page closes when the share sheet does.
class CustomerShareScreen extends StatefulWidget {
  const CustomerShareScreen({
    super.key,
    required this.milestone,
    required this.pickupPointName,
    this.area,
    this.city,
  });

  final CustomerMilestone milestone;
  final String pickupPointName;
  final String? area;
  final String? city;

  /// The dark backdrop behind the card.
  static const _backdrop = Color(0xFF3A3F3B);

  @override
  State<CustomerShareScreen> createState() => _CustomerShareScreenState();
}

class _CustomerShareScreenState extends State<CustomerShareScreen> {
  final _cardKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _shareWhenShown());
  }

  /// The card can be turned into a picture only once the page has slid in
  /// and painted.
  Future<void> _shareWhenShown() async {
    final animation = ModalRoute.of(context)?.animation;
    if (animation != null && !animation.isCompleted) {
      await animation.toFuture();
    }
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) await _share();
  }

  Future<void> _share() async {
    final l10n = CustomerLocalizations.of(context);
    final message = l10n.shareMessage(
      widget.milestone.reached,
      (widget.city ?? '').replaceAll(' ', ''),
    );
    final title = l10n.milestoneRecycled(widget.milestone.reached);
    final origin = FileSharer.originOf(_cardKey.currentContext!);
    try {
      final boundary =
          _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (png == null) return;
      await FileSharer.share(
        bytes: png.buffer.asUint8List(),
        fileName: 'ecovision-milestone.png',
        mimeType: 'image/png',
        title: title,
        text: message,
        origin: origin,
      );
    } finally {
      if (mounted) Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CustomerShareScreen._backdrop,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).maybePop(),
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
                child: RepaintBoundary(
                  key: _cardKey,
                  child: CustomerShareCard(
                    key: const Key('customer-share-card'),
                    milestone: widget.milestone,
                    pickupPointName: widget.pickupPointName,
                    area: widget.area,
                    city: widget.city,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension on Animation<double> {
  /// Completes when the animation reaches its end.
  Future<void> toFuture() {
    if (isCompleted) return Future.value();
    final done = Completer<void>();
    void listener(AnimationStatus status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        removeStatusListener(listener);
        if (!done.isCompleted) done.complete();
      }
    }

    addStatusListener(listener);
    return done.future;
  }
}
