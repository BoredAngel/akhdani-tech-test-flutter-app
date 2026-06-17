import 'dart:async';

import 'package:flutter/material.dart';

import 'package:reimbursement_form_app/core/constants/app_constants.dart';
import 'package:reimbursement_form_app/core/di/app_dependencies.dart';
import 'package:reimbursement_form_app/features/reimburse/data/reimburse_model.dart';

class PendingSyncPage extends StatefulWidget {
  const PendingSyncPage({super.key});

  @override
  State<PendingSyncPage> createState() => _PendingSyncPageState();
}

class _PendingSyncPageState extends State<PendingSyncPage> {
  List<ReimbursementDraft> _items = [];
  StreamSubscription<void>? _updates;

  @override
  void initState() {
    super.initState();
    _load();
    _updates = AppDependencies.updates.listen((_) => _load());
  }

  @override
  void dispose() {
    _updates?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final items = await AppDependencies.reimbursementQueue
        .pendingReimbursements();
    if (!mounted) return;
    setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _items
        .where(
          (item) =>
              item.status == SyncStatus.pending ||
              item.status == SyncStatus.syncing,
        )
        .length;
    final failedCount = _items
        .where((item) => item.status == SyncStatus.failed)
        .length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(8),
              child: Image.asset(logoAsset),
            ),
            const SizedBox(width: 14),
            const Text(
              'Pending Sync',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xffdddddd)),
              ),
              child: Row(
                children: [
                  Icon(
                    failedCount > 0 ? Icons.error : Icons.schedule,
                    color: failedCount > 0 ? dangerRed : primaryOrange,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      failedCount > 0
                          ? 'Backend down, retrying automatically'
                          : 'Waiting for connection to sync',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: darkGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Pending',
                    count: pendingCount,
                    color: primaryOrange,
                    background: const Color(0xfffff1dc),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Sync Failed',
                    count: failedCount,
                    color: dangerRed,
                    background: const Color(0xffffe9e7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '${_items.length} SUBMISSIONS',
              style: const TextStyle(
                color: mutedGrey,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 14),
            if (_items.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Center(
                  child: Text(
                    'No pending reimbursements.',
                    style: TextStyle(color: darkGrey, fontSize: 16),
                  ),
                ),
              )
            else
              for (final item in _items) _PendingCard(item: item),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
  });

  final String label;
  final int count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$count $label',
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.item});

  final ReimbursementDraft item;

  @override
  Widget build(BuildContext context) {
    final failed = item.status == SyncStatus.failed;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffe1e1e1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: failed
                      ? const Color(0xffffe9e7)
                      : const Color(0xfffff1dc),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  failed ? Icons.sync_problem : Icons.restaurant,
                  color: failed ? dangerRed : primaryOrange,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.placeName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xff252525),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _dateText(item.date),
                      style: const TextStyle(color: darkGrey),
                    ),
                  ],
                ),
              ),
              Text(
                _rupiah(item.totalCost),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: failed ? const Color(0xfffff4f3) : const Color(0xfffff8ef),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: failed ? dangerRed : primaryOrange),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  failed ? Icons.sync_problem : Icons.schedule,
                  size: 16,
                  color: failed ? dangerRed : primaryOrange,
                ),
                const SizedBox(width: 6),
                Text(
                  failed ? 'Sync Failed' : 'Pending Sync',
                  style: TextStyle(
                    color: failed ? dangerRed : primaryOrange,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (item.notes != null && item.notes!.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(),
            const SizedBox(height: 8),
            Text(item.notes!, style: const TextStyle(color: darkGrey)),
          ],
        ],
      ),
    );
  }
}

String _dateText(DateTime date) {
  const months = [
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _rupiah(int amount) {
  final value = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final reverseIndex = value.length - i;
    buffer.write(value[i]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write('.');
  }
  return 'Rp $buffer';
}
