import 'package:alpha_core/alpha_core.dart';
import 'package:material_ui/material_ui.dart' hide Text;
import 'package:provider/provider.dart';

import '../../l10n/lang.dart';
import '../../l10n/text.dart';
import '../../services/backend.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/live.dart';
import '../../widgets/skeleton.dart';

enum _Range { month, quarter, all }

/// "My order report": what the customer ordered and spent. It follows the
/// orders live, so it changes by itself as new orders are delivered.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  _Range _range = _Range.month;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  DateTime? get _from {
    final n = DateTime.now();
    return switch (_range) {
      _Range.month => DateTime(n.year, n.month),
      _Range.quarter => DateTime(n.year, n.month - 2),
      _Range.all => null,
    };
  }

  String get _rangeLabel => switch (_range) {
    _Range.month => 'This month',
    _Range.quarter => 'Last 3 months',
    _Range.all => 'All time',
  };

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AppState, String?>((s) => s.uid);
    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBack(),
        title: const Text('My order report'),
      ),
      body: uid == null
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Sign in to see your report',
            )
          : Live<List<LpgOrder>>(
              cacheKey: uid,
              stream: () =>
                  context.read<Backend>().orders.watchCustomerOrders(uid),
              builder: (context, snap) {
                if (!snap.hasData) return const OrderListSkeleton(count: 2);
                return _body(context, snap.data!);
              },
            ),
    );
  }

  Widget _body(BuildContext context, List<LpgOrder> all) {
    final pal = context.pal;
    final from = _from;
    DateTime when(LpgOrder o) =>
        o.timeOf(OrderStatus.delivered) ?? o.createdAt ?? DateTime(2000);
    final delivered = [
      for (final o in all)
        if (o.status == OrderStatus.delivered &&
            (from == null || !when(o).isBefore(from)))
          o,
    ];
    final cancelled = all
        .where(
          (o) =>
              o.status == OrderStatus.cancelled &&
              (from == null || !(o.createdAt ?? DateTime(2000)).isBefore(from)),
        )
        .length;
    final spent = delivered.fold(0, (n, o) => n + o.total);
    final cylinders = delivered.fold(0, (n, o) => n + o.cylinderCount);
    final extras = delivered.fold(0, (n, o) => n + o.accessoryCount);
    final saved = delivered.fold(
      0,
      (n, o) => n + o.couponDiscount + o.pointsDiscount,
    );
    final average = delivered.isEmpty ? 0 : spent ~/ delivered.length;

    final byProduct = <String, int>{};
    for (final o in delivered) {
      for (final i in o.items) {
        byProduct[i.name] = (byProduct[i.name] ?? 0) + i.quantity;
      }
    }
    final products = byProduct.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final byMonth = <String, int>{};
    final order = <String>[];
    for (final o in delivered.reversed) {
      final t = when(o);
      final k = '${_months[t.month - 1]} ${t.year}';
      if (!byMonth.containsKey(k)) order.add(k);
      byMonth[k] = (byMonth[k] ?? 0) + o.total;
    }
    final maxMonth = byMonth.values.fold(1, (a, b) => a > b ? a : b);

    Widget tile(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pal.card,
          borderRadius: BorderRadius.circular(Brand.radius),
          border: Border.all(color: pal.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 21,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: pal.muted, fontSize: 12.5)),
          ],
        ),
      ),
    );

    final card = ReportCardData(
      title: tr('My order report'),
      period: tr(_rangeLabel),
      tiles: [
        (tr('Orders delivered'), '${delivered.length}'),
        (tr('Total spent'), formatRupees(spent)),
        (tr('Cylinders'), '$cylinders'),
        (tr('Average order'), formatRupees(average)),
        if (extras > 0) (tr('Stoves and accessories'), '$extras'),
        if (saved > 0) (tr('Saved with offers'), formatRupees(saved)),
      ],
      sections: [
        if (order.length > 1)
          (
            tr('Spent each month'),
            [for (final k in order) (k, formatRupees(byMonth[k]!))],
          ),
        if (products.isNotEmpty)
          (
            tr('What you order most'),
            [for (final e in products.take(5)) (e.key, '× ${e.value}')],
          ),
      ],
      footer:
          '${tr('Alpha LPG')} · ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        SegmentedButton<_Range>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: _Range.month, label: Text('This month')),
            ButtonSegment(value: _Range.quarter, label: Text('3 months')),
            ButtonSegment(value: _Range.all, label: Text('All time')),
          ],
          selected: {_range},
          onSelectionChanged: (v) => setState(() => _range = v.first),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            tile('Orders delivered', '${delivered.length}'),
            const SizedBox(width: 10),
            tile('Total spent', formatRupees(spent)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            tile('Cylinders', '$cylinders'),
            const SizedBox(width: 10),
            tile('Average order', formatRupees(average)),
          ],
        ),
        if (extras > 0 || saved > 0 || cancelled > 0) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              if (extras > 0) tile('Stoves and accessories', '$extras'),
              if (extras > 0 && saved > 0) const SizedBox(width: 10),
              if (saved > 0) tile('Saved with offers', formatRupees(saved)),
              if ((extras > 0 || saved > 0) && cancelled > 0)
                const SizedBox(width: 10),
              if (cancelled > 0) tile('Cancelled', '$cancelled'),
            ],
          ),
        ],
        if (delivered.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: EmptyState(
              icon: Icons.insights_rounded,
              title: 'No delivered orders yet',
              message:
                  'Your report fills in by itself after your first delivery.',
            ),
          ),
        if (order.length > 1) ...[
          const SectionTitle('Spent each month'),
          for (final k in order)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 74,
                    child: Text(
                      k,
                      style: TextStyle(color: pal.muted, fontSize: 12.5),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) => TweenAnimationBuilder<double>(
                        tween: Tween(end: byMonth[k]! / maxMonth),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, f, _) => Container(
                          height: 12,
                          width: c.maxWidth * f,
                          decoration: BoxDecoration(
                            color: pal.blue,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupees(byMonth[k]!),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
        ],
        if (products.isNotEmpty) ...[
          const SectionTitle('What you order most'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(Brand.radius),
              border: Border.all(color: pal.line),
            ),
            child: Column(
              children: [
                for (final (n, e) in products.take(5).indexed) ...[
                  if (n > 0) Divider(height: 1, color: pal.line),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(child: Text(e.key)),
                        Text(
                          '× ${e.value}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (delivered.isNotEmpty) ...[
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => showReportPreview(
              context,
              data: card,
              logo: const BrandLogo(height: 30, white: true),
              fileName: 'Alpha-LPG-report',
              shareLabel: tr('Share report'),
            ),
            icon: const Icon(Icons.ios_share_rounded),
            label: const Text('Share my report'),
          ),
        ],
      ],
    );
  }
}
