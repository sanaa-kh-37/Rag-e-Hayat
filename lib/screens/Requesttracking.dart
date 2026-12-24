import 'package:flutter/material.dart';
import 'package:ragehayat/screens/Extendclosedialog.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/launch_helper.dart';
import 'package:ragehayat/utils/run_task.dart';

class Requesttracking extends StatelessWidget {
  const Requesttracking({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);
  static const _greenBg = Color(0xFFE4F4EC);
  static const _green = Color(0xFF146344);

  Widget _wave(String km, String status, Color barColor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 4,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            km,
            style: const TextStyle(
              color: _dark,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _counter(String value, String label, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDialog(BuildContext context, BloodRequest request) async {
    final app = AppScope.read(context);
    final action = await showDialog<String>(
      context: context,
      builder: (_) => const Extendclosedialog(),
    );
    if (action == null || !context.mounted) return;
    if (action == 'extend') {
      final done = await runTask(context, () => app.extendRequest(request));
      if (!done || !context.mounted) return;
      showMessage(context,
          'Extended. ${formatNeededBy(app.latest(request).neededBy)}.');
    } else {
      final done = await runTask(context, () => app.closeRequest(request));
      if (!done || !context.mounted) return;
      showMessage(context, 'Request closed. Donors are no longer notified.');
    }
  }

  Future<void> _delete(BuildContext context, BloodRequest request) async {
    final app = AppScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this request?'),
        content: const Text('It will be removed from My requests for good.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final done = await runTask(context, () => app.deleteRequest(request));
    if (!done || !context.mounted) return;
    showMessage(context, 'Request deleted.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final request = app.latest(
        ModalRoute.of(context)!.settings.arguments as BloodRequest);
    final step = request.searchStep;
    final active = request.isActive;
    final badge = !active
        ? request.status.label
        : (request.verified ? 'Verified' : 'Active');

    String waveStatus(int index) {
      if (index < step) return 'Sent';
      if (!active) return 'Stopped';
      return index == step ? 'Notifying' : 'Next';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: _dark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Track request',
                    style: TextStyle(
                      color: _dark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Request id + Verified badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${request.code}  /  ${request.bloodGroup} BLOOD',
                            style: const TextStyle(
                              color: _red,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? _greenBg : _soft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                  !active
                                      ? Icons.block
                                      : request.verified
                                      ? Icons.verified_user_outlined
                                      : Icons.search,
                                  color: active ? _green : _muted,
                                  size: 16),
                              const SizedBox(width: 8),
                              Text(
                                badge,
                                style: TextStyle(
                                  color: active ? _green : _muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      request.hospital.name,
                      style: const TextStyle(
                        color: _dark,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${request.patient}  ·  ${formatUnits(request.units)}  ·  ${formatNeededBy(request.neededBy)}',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),

                    // Search radius card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Search radius',
                            style: TextStyle(
                              color: _dark,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _wave('3 km', waveStatus(0), _red),
                              const SizedBox(width: 8),
                              _wave('7 km', waveStatus(1),
                                  step >= 1 ? _red : _border),
                              const SizedBox(width: 8),
                              _wave('Region', waveStatus(2),
                                  step >= 2 ? _red : _border),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Counters
                    Row(
                      children: [
                        _counter('${request.notified}', 'Notified', _dark),
                        const SizedBox(width: 8),
                        _counter(
                            '${request.donors.length}', 'Accepted', _green),
                      ],
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      'Responding donors',
                      style: TextStyle(
                        color: _dark,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (request.donors.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'No donors have accepted yet.',
                          style: TextStyle(color: _muted, fontSize: 14),
                        ),
                      ),

                    // Donor cards
                    for (final donor in request.donors) ...[
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/donordetails',
                          arguments:
                          DonorDetailsArgs(request: request, donor: donor),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: _soft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 12),
                                decoration: BoxDecoration(
                                  color: _border,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  donor.bloodGroup,
                                  style: const TextStyle(
                                    color: _dark,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      donor.name,
                                      style: const TextStyle(
                                        color: _dark,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Accepted  ·  ${donor.distanceKm} km',
                                      style: const TextStyle(
                                        color: _green,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right,
                                  color: _red, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Early-search state button
                    if (active && request.donors.isEmpty) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _red,
                            side: const BorderSide(color: _border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/nodonorsfound',
                                  arguments: request),
                          child: const Text(
                            'View early-search state',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    // Next update card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            active ? 'Next update' : 'Search stopped',
                            style: const TextStyle(
                              color: _dark,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            !active
                                ? 'This request is no longer active.'
                                : step == 0
                                ? 'If more matching donors are needed, the search will expand to 7 km.'
                                : step == 1
                                ? 'If more matching donors are needed, the search will expand to the region.'
                                : 'We’re searching the whole region.',
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!active)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _red,
                      side: const BorderSide(color: _border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _delete(context, request),
                    child: const Text(
                      'Delete request',
                      style:
                      TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            if (active)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _red,
                                side: const BorderSide(color: _border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => _openDialog(context, request),
                              child: const Text(
                                'Extend',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _red,
                                side: const BorderSide(color: _border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => _openDialog(context, request),
                              child: const Text(
                                'Close',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _red,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => shareOnWhatsApp(context, request),
                        child: const Text(
                          'Share via WhatsApp',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
