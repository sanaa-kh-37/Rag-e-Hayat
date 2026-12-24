import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';
import 'package:ragehayat/utils/run_task.dart';

class Requestdetails extends StatelessWidget {
  const Requestdetails({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);
  static const _greenBg = Color(0xFFE4F4EC);
  static const _green = Color(0xFF146344);

  Widget _statColumn(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _red,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: _dark,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _accept(
      BuildContext context, AppState app, BloodRequest request) async {
    if (request.reply != DonorReply.accepted) {
      final done = await runTask(
          context, () => app.reply(request, DonorReply.accepted));
      if (!done || !context.mounted) return;
    }
    Navigator.pushNamed(context, '/accepted', arguments: request);
  }

  Future<void> _decline(
      BuildContext context, AppState app, BloodRequest request) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await runTask(
        context, () => app.reply(request, DonorReply.declined));
    if (!done || !context.mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Request declined.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await app.reply(request, DonorReply.none);
              } catch (error) {
                messenger.showSnackBar(
                    SnackBar(content: Text(errorMessage(error))));
              }
            },
          ),
        ),
      );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final request = app.latest(
        ModalRoute.of(context)!.settings.arguments as BloodRequest);
    final reply = request.reply;
    final blockReason = reply == DonorReply.none
        ? app.acceptBlockReason(request)
        : null;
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
                    'Request details',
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
                    // Badges
                    Row(
                      children: [
                        if (request.verified)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _greenBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_user_outlined,
                                    color: _green, size: 16),
                                SizedBox(width: 8),
                                Text(
                                  'Verified',
                                  style: TextStyle(
                                    color: _green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (request.verified) const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _border,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            request.bloodGroup,
                            style: const TextStyle(
                              color: _dark,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${request.urgency.toUpperCase()}  /  ${request.code}',
                      style: const TextStyle(
                        color: _red,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      request.hospital.name,
                      style: const TextStyle(
                        color: _dark,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${request.hospital.area}  ·  ${request.hospital.distanceKm} km away',
                      style: const TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 16),

                    // Units / Needed by
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _soft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _statColumn('UNITS NEEDED', formatUnits(request.units)),
                          const SizedBox(width: 8),
                          _statColumn(
                              'NEEDED BY ${formatDay(request.neededBy).toUpperCase()}',
                              formatTime(request.neededBy)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Patient card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_outline,
                              color: _red, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Patient: ${request.patient}',
                                  style: const TextStyle(
                                    color: _dark,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Text(
                                  'Report to the hospital blood bank on arrival.',
                                  style:
                                  TextStyle(color: _muted, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Confirm donation eligibility with the blood bank before donating.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                    if (blockReason != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        blockReason,
                        style: const TextStyle(
                          color: _red,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (reply == DonorReply.donated) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'You have already donated for this request.',
                        style: TextStyle(
                          color: _green,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (reply != DonorReply.donated)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  children: [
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
                        // Disabled when the donor can't help with this request
                        onPressed: blockReason != null
                            ? null
                            : () => _accept(context, app, request),
                        child: Text(
                          reply == DonorReply.accepted
                              ? 'View your response'
                              : 'Accept request',
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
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
                        onPressed: () => _decline(context, app, request),
                        child: const Text(
                          'Decline',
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
