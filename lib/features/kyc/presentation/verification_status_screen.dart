import 'package:flutter/material.dart';
import '../../../shared/presentation/shells/kyc_step_shell.dart';

enum KycReviewStatus { underReview, verified, rejected }

/// UI screen only. `submissionConfirmed` should become true only after
/// a successful KYC API submission, not merely after capturing a selfie.
class VerificationStatusScreen extends StatefulWidget {
  final KycReviewStatus status;
  final String? capturedSelfiePath;
  final bool submissionConfirmed;
  final VoidCallback? onExploreBooks;

  const VerificationStatusScreen({
    super.key,
    this.status = KycReviewStatus.underReview,
    this.capturedSelfiePath,
    this.submissionConfirmed = false,
    this.onExploreBooks,
  });

  @override
  State<VerificationStatusScreen> createState() =>
      _VerificationStatusScreenState();
}

class _VerificationStatusScreenState extends State<VerificationStatusScreen>
    with SingleTickerProviderStateMixin {
  static const primary = Color(0xFF00658E);
  static const blue = Color(0xFF35B6F6);
  static const ink = Color(0xFF171C20);
  static const muted = Color(0xFF3E4850);
  static const red = Color(0xFFBA1A1A);
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  String get _title {
    if (!widget.submissionConfirmed) return 'Selfie Captured';
    switch (widget.status) {
      case KycReviewStatus.underReview:
        return 'Under Review';
      case KycReviewStatus.verified:
        return 'Verified';
      case KycReviewStatus.rejected:
        return 'Verification Rejected';
    }
  }

  String get _description {
    if (!widget.submissionConfirmed) {
      return 'Your selfie was captured on this device. '
          'KYC submission and verification are not connected yet.';
    }
    switch (widget.status) {
      case KycReviewStatus.underReview:
        return 'Your documents are being verified. '
            'We will notify you when the review is complete.';
      case KycReviewStatus.verified:
        return 'Your identity verification has been approved.';
      case KycReviewStatus.rejected:
        return 'Information mismatch. Please review and resubmit.';
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Widget _line(double width) => Container(
        width: width,
        height: 9,
        decoration: BoxDecoration(
          color: const Color(0xFFE4E9EE),
          borderRadius: BorderRadius.circular(12),
        ),
      );

  Widget _illustration() => SizedBox(
        width: 270,
        height: 246,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withAlpha(15),
              ),
            ),
            AnimatedBuilder(
              animation: _float,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, -15 * _float.value),
                child: child,
              ),
              child: Container(
                width: 183,
                height: 208,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE0E8EB)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x19000000),
                      blurRadius: 24,
                      offset: Offset(0, 9),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.description_outlined,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _line(88),
                    ]),
                    const SizedBox(height: 26),
                    _line(144),
                    const SizedBox(height: 12),
                    _line(110),
                    const SizedBox(height: 12),
                    _line(75),
                    const Spacer(),
                    const Icon(
                      Icons.verified_user_outlined,
                      color: blue,
                      size: 29,
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              bottom: 18,
              right: 5,
              child: CircleAvatar(
                radius: 43,
                backgroundColor: Color(0xFFD8F0FF),
                child: Icon(Icons.search, color: primary, size: 44),
              ),
            ),
            Positioned(
              top: 23,
              right: 3,
              child: _bubble(Icons.check, blue),
            ),
            Positioned(
              bottom: 26,
              left: 4,
              child: _bubble(Icons.schedule, primary),
            ),
          ],
        ),
      );

  Widget _bubble(IconData icon, Color color) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: Colors.white),
      );

  Widget _roadmapCard(
    String title,
    String description,
    IconData icon,
    Color color,
  ) =>
      Expanded(
        child: Container(
          constraints: const BoxConstraints(minHeight: 135),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border(
              left: BorderSide(color: color, width: 4),
              top: const BorderSide(color: Color(0xFFE0E8EB)),
              right: const BorderSide(color: Color(0xFFE0E8EB)),
              bottom: const BorderSide(color: Color(0xFFE0E8EB)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 7),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                description,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _activity(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: muted),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primary,
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => KycStepShell(
        title: 'T9A',
        maxWidth: 480,
        padding: const EdgeInsets.fromLTRB(20, 23, 20, 32),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _illustration()),
            const SizedBox(height: 14),
            Text(
              _title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                color: ink,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: muted,
                height: 1.6,
                fontSize: 15,
              ),
            ),
            if (widget.capturedSelfiePath != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Selfie captured on device',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 26),
            Container(
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [blue, primary]),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: widget.onExploreBooks ??
                      () => _showMessage('Connect Explore Books navigation'),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Explore Books',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 33),
            const Text(
              'STATUS ROADMAP',
              style: TextStyle(
                color: Color(0xFF6E7881),
                fontSize: 12,
                letterSpacing: 1.1,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 13),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _roadmapCard(
                  'Verified',
                  'Access to full marketplace features unlocked.',
                  Icons.verified,
                  primary,
                ),
                const SizedBox(width: 12),
                _roadmapCard(
                  'Rejected',
                  'Information mismatch. Requires re-submission.',
                  Icons.error_outline,
                  red,
                ),
              ],
            ),
            const SizedBox(height: 27),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE0E8EB)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0xFFDFEFFC),
                    child: Icon(Icons.security, color: primary),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Secure & Encrypted',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'KYC data must be transmitted and stored '
                          'securely by your backend.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Expanded(
                      child: Text(
                        'Current Activity',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: ink,
                        ),
                      ),
                    ),
                    CircleAvatar(radius: 5, backgroundColor: blue),
                  ]),
                  _activity(
                    'ID Document',
                    widget.submissionConfirmed
                        ? 'Processing'
                        : 'Not submitted',
                  ),
                  _activity(
                    'Selfie Match',
                    widget.submissionConfirmed
                        ? 'Pending'
                        : 'Not verified',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
