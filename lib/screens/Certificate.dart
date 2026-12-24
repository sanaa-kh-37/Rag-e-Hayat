import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';

class Certificate extends StatelessWidget {
  const Certificate({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final donation =
        ModalRoute.of(context)?.settings.arguments as Donation? ??
            (app.donations.isEmpty ? null : app.donations.first);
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
                    'Certificate',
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
                child: donation == null
                    ? const Text(
                  'Your certificate will appear here after your first donation.',
                  style: TextStyle(color: _muted, fontSize: 14),
                )
                    : Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  decoration: BoxDecoration(
                    color: _soft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _border),
                  ),
                  child: Column(
                    children: [
                      Image.asset('assets/images/Blood drop brand mark.png',
                          height: 48),
                      const SizedBox(height: 8),
                      const Text(
                        'RAG-E-HAYAT  /  ABBOTTABAD',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _red,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Certificate of appreciation',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _dark,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Presented to',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        app.profile.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _dark,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'In recognition of voluntarily donating blood at ${donation.hospitalName}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${formatDate(donation.date).toUpperCase()}  ·  ${donation.certificateId}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _red,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'SAMPLE  ·  NOT AN OFFICIAL DOCUMENT',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: SizedBox(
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
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
