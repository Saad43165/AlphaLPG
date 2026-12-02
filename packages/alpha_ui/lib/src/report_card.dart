import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'brand.dart';

/// What goes on a shareable report card.
class ReportCardData {
  const ReportCardData({
    required this.title,
    required this.period,
    required this.tiles,
    this.sections = const [],
    this.footer = '',
  });
  final String title;
  final String period;

  /// Big numbers: (label, value).
  final List<(String, String)> tiles;

  /// Titled lists: (heading, [(label, value)]).
  final List<(String, List<(String, String)>)> sections;
  final String footer;
}

/// A finished-looking report: brand header, big numbers, short lists. It is
/// always light, so it reads well when shared as a picture.
class ReportPaper extends StatelessWidget {
  const ReportPaper({super.key, required this.data, required this.logo});
  final ReportCardData data;
  final Widget logo;

  static const _ink = Brand.navy;
  static const _muted = Color(0xFF51657A);
  static const _line = Color(0xFFD5E0EA);

  @override
  Widget build(BuildContext context) {
    final tiles = data.tiles;
    return Container(
      width: 360,
      color: Colors.white,
      child: DefaultTextStyle(
        style: const TextStyle(
          color: _ink,
          fontFamily: 'Inter',
          fontFamilyFallback: ['NotoNaskh'],
          fontSize: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: const BoxDecoration(gradient: Brand.headerGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30, child: logo),
                  const SizedBox(height: 14),
                  Text(
                    data.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.period,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final t in tiles)
                    Container(
                      width: (360 - 32 - 10) / 2,
                      height: 76,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4FB),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              t.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 22,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.$1,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            for (final s in data.sections)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.$1.toUpperCase(),
                      style: const TextStyle(
                        color: _muted,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final (i, r) in s.$2.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          border: Border(
                            top: i == 0
                                ? const BorderSide(color: _ink, width: 1.5)
                                : const BorderSide(color: _line),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(r.$1)),
                            const SizedBox(width: 8),
                            Text(
                              r.$2,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Text(
                data.footer,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _muted, fontSize: 11.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the report card as a preview with a "Share" button that sends it as a
/// picture (WhatsApp, email, anywhere).
Future<void> showReportPreview(
  BuildContext context, {
  required ReportCardData data,
  required Widget logo,
  required String fileName,
  String shareLabel = 'Share report',
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (sheet) => _ReportPreview(
    data: data,
    logo: logo,
    fileName: fileName,
    shareLabel: shareLabel,
  ),
);

class _ReportPreview extends StatefulWidget {
  const _ReportPreview({
    required this.data,
    required this.logo,
    required this.fileName,
    required this.shareLabel,
  });
  final ReportCardData data;
  final Widget logo;
  final String fileName;
  final String shareLabel;

  @override
  State<_ReportPreview> createState() => _ReportPreviewState();
}

class _ReportPreviewState extends State<_ReportPreview> {
  final _key = GlobalKey();
  bool _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png'),
          ],
          fileNameOverrides: ['${widget.fileName}.png'],
          subject: widget.data.title,
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not share the report')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: RepaintBoundary(
                    key: _key,
                    child: ReportPaper(data: widget.data, logo: widget.logo),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(_busy ? 'Preparing…' : widget.shareLabel),
            ),
          ),
        ],
      ),
    ),
  );
}
