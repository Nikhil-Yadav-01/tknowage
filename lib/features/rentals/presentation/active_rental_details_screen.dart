
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ActiveRentalDetailsScreen extends StatelessWidget {
  const ActiveRentalDetailsScreen({super.key});

  static const primary = Color(0xFF00658E);
  static const primaryLight = Color(0xFF35B6F6);
  static const background = Color(0xFFF4FAFD);
  static const textColor = Color(0xFF171C20);
  static const secondaryText = Color(0xFF3E4850);
  static const outline = Color(0xFFBDC8D1);
  static const error = Color(0xFFBA1A1A);
  static const muted = Color(0xFF6E7881);

  static const String bookImage =
      'https://lh3.googleusercontent.com/aida/'
      'AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b';

  static const String cafeImage =
      'https://lh3.googleusercontent.com/aida-public/'
      'AB6AXuBWBWB3A1V0EwsuXNlK8PlSQs_KzjGgYFR4xFCI5V2joFKVLWRcijSqPhGKJajWdMLd5EjGnFkHuHxuye_-C9-1vMrLD8ICsrd25rIkie5x__0ape5dZ1CwsQcqpuQg5ocUIVw8E2gotB0kEEc2PJH0cAUep0W_tclSZSOzW-tNEj_6Sfpn7o-KdzVnyQt-I3uh3kUldf-1_1uPueOQCbhunfNtlGafn4frza_D_ta0CaeZZ6tLlfXSXQ';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primary,
            size: 20,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Rental Details',
          style: TextStyle(
            color: primary,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Copy rental details',
            icon: const Icon(
              Icons.share_outlined,
              color: secondaryText,
            ),
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(
                  text:
                  'Atomic Habits by James Clear\n'
                      'Return: The Coffee Cup Cafe\n'
                      'Total Paid: Â£40.50',
                ),
              );

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rental details copied'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: Color(0xFFE4E9EE),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              20, 24, 20, 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildBookHeader(),
                const SizedBox(height: 28),
                _buildStatusCard(),
                const SizedBox(height: 16),
                _buildDestinationCard(),
                const SizedBox(height: 24),
                _buildLogisticsCard(),
                const SizedBox(height: 24),
                _buildPaymentCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // BOOK INFORMATION
  Widget _buildBookHeader() {
    return Column(
      children: [
        Container(
          width: 182,
          height: 272,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33102A3A),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  bookImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return const ColoredBox(
                      color: Color(0xFFE4E9EE),
                      child: Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: primary,
                          size: 60,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(235),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'RENTAL COPY',
                      style: TextStyle(
                        color: primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Atomic Habits',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'James Clear',
          style: TextStyle(
            fontSize: 17,
            color: secondaryText,
          ),
        ),
        const SizedBox(height: 16),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _CategoryChip(label: 'Self-Help'),
            _CategoryChip(label: 'Productivity'),
          ],
        ),
      ],
    );
  }

  // RENTAL STATUS
  Widget _buildStatusCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'CURRENT STATUS',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F4FA),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: primary,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'In Progress',
                      style: TextStyle(
                        color: primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Due in 3 days',
            style: TextStyle(
              color: primary,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Rental Progress',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '70% Complete',
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.7,
              minHeight: 10,
              backgroundColor: Color(0xFFEAEEF4),
              valueColor: AlwaysStoppedAnimation<Color>(
                primaryLight,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Started Oct 12',
                  style: TextStyle(
                    fontSize: 12,
                    color: muted,
                  ),
                ),
              ),
              Text(
                'Due Oct 26',
                style: TextStyle(
                  fontSize: 12,
                  color: muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // RETURN DESTINATION
  Widget _buildDestinationCard() {
    return _sectionCard(
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFE4F4FC),
              borderRadius: BorderRadius.all(
                Radius.circular(12),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(13),
              child: Icon(
                Icons.storefront_rounded,
                size: 26,
                color: primary,
              ),
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Return Destination',
                  style: TextStyle(
                    fontSize: 13,
                    color: muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'The Coffee Cup Cafe',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '123 Brew St, London, UK',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // LOGISTICS
  Widget _buildLogisticsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: outline.withAlpha(90),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Logistics',
                style: TextStyle(
                  color: textColor,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 190,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    cafeImage,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return const ColoredBox(
                        color: Color(0xFFE4E9EE),
                        child: Center(
                          child: Icon(
                            Icons.storefront,
                            size: 50,
                            color: primary,
                          ),
                        ),
                      );
                    },
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Color(0xBB000000),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 20,
                          color: Colors.white,
                        ),
                        SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'The Coffee Cup (Collection Point)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _detailRow(
                    Icons.calendar_month_outlined,
                    'Pickup Date',
                    'Oct 12, 2023 â€¢ 10:30 AM',
                  ),
                  const SizedBox(height: 22),
                  _detailRow(
                    Icons.event_repeat_rounded,
                    'Return Due Date',
                    'Oct 26, 2023 â€¢ 06:00 PM',
                    valueColor: error,
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ID Verification',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Alex Reed (Verified)',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.verified_rounded,
                          color: primaryLight,
                          size: 28,
                        ),
                      ],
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

  // PAYMENT SUMMARY
  Widget _buildPaymentCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          _paymentRow(
            'Rental Fee (14 days)',
            'Â£14.00',
          ),
          const SizedBox(height: 18),
          _paymentRow(
            'Security Deposit (Refundable)',
            'Â£25.00',
          ),
          const SizedBox(height: 18),
          _paymentRow(
            'Platform Service Charge',
            'Â£1.50',
          ),
          const SizedBox(height: 20),
          const Divider(
            color: Color(0xFFE4E9EE),
            height: 1,
          ),
          const SizedBox(height: 20),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Total Amount Paid',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Â£40.50',
                style: TextStyle(
                  color: primary,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value, {
        Color valueColor = textColor,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5FC),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primary,
            size: 21,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paymentRow(String label, String amount) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: secondaryText,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          amount,
          style: const TextStyle(
            color: textColor,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: outline.withAlpha(90),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;

  const _CategoryChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF004B71),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: const Color(0xFFCBE6FF),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
