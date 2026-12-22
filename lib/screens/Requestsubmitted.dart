import 'package:flutter/material.dart';
import 'package:ragehayat/data/app_state.dart';
import 'package:ragehayat/data/models.dart';
import 'package:ragehayat/utils/format.dart';

class Requestsubmitted extends StatelessWidget {
  const Requestsubmitted({super.key});

  static const _red = Color(0xFFBB2B29);
  static const _dark = Color(0xFF530404);
  static const _muted = Color(0xFF774849);
  static const _border = Color(0xFFECA0A0);
  static const _soft = Color(0xFFFFE8E8);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final request =
        ModalRoute.of(context)?.settings.arguments as BloodRequest? ??
            app.myRequests.first;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF9F9),
        body: SafeArea(
          child: Column(
            children: [
              // Top bar (no back arrow)
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                alignment: Alignment.centerLeft,
                child: const Text(
                  'Request submitted',
                  style: TextStyle(
                    color: _dark,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Column(
                    children: [
                      // Illustration card
                      Container(
                        width: double.infinity,
                        height: 208,
                        decoration: BoxDecoration(
                          color: _soft,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Image.asset(
                          'assets/images/Status illustration.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'REQUEST  ·  ${request.id}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _red,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Your request is live',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _dark,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'We’re notifying matching donors near ${request.hospital.name}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 14),
                      ),
                      const SizedBox(height: 16),

                      // Summary card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _soft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${request.bloodGroup}  ·  ${formatUnits(request.units)}',
                              style: const TextStyle(
                                color: _dark,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${request.patient}  ·  ${formatNeededBy(request.neededBy)}',
                              style: const TextStyle(color: _muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, '/requesttracking',
                            arguments: request),
                        child: const Text(
                          'Track request',
                          style: TextStyle(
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
                        onPressed: () => Navigator.pushNamedAndRemoveUntil(
                            context, '/myrequests', (r) => false),
                        child: const Text(
                          'Go to My requests',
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
      ),
    );
  }
}
