import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_network_images.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'widgets/active_rental_book_header.dart';
import 'widgets/active_rental_destination_card.dart';
import 'widgets/active_rental_logistics_card.dart';
import 'widgets/active_rental_payment_card.dart';
import 'widgets/active_rental_status_card.dart';

class ActiveRentalDetailsScreen extends StatelessWidget {
  const ActiveRentalDetailsScreen({super.key});

  static const String bookImage = AppNetworkImages.bookAtomicHabitsAlt;
  static const String cafeImage = AppNetworkImages.cafeBlueTokai;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Rental Details',
      actions: [
        IconButton(
          tooltip: 'Copy rental details',
          icon: Icon(Icons.share_outlined, color: colors.onSurfaceVariant),
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(
                text:
                    'Atomic Habits by James Clear\n'
                    'Return: The Coffee Cup Cafe\n'
                    'Total Paid: \u00A340.50',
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
      maxWidth: 850,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ActiveRentalBookHeader(
            bookImage: bookImage,
            title: 'Atomic Habits',
            author: 'James Clear',
            categories: ['Self-Help', 'Productivity'],
          ),

          SizedBox(height: 28),

          ActiveRentalStatusCard(
            statusText: 'In Progress',
            dueInText: 'Due in 3 days',
            progress: 0.7,
            progressPercentage: '70% Complete',
            startDate: 'Started Oct 12',
            dueDate: 'Due Oct 26',
          ),

          SizedBox(height: 16),

          ActiveRentalDestinationCard(
            cafeName: 'The Coffee Cup Cafe',
            address: '123 Brew St, London, UK',
          ),

          SizedBox(height: 24),

          ActiveRentalLogisticsCard(
            cafeImage: cafeImage,
            collectionPointName: 'The Coffee Cup (Collection Point)',
            pickupDate: 'Oct 12, 2023 \u2022 10:30 AM',
            returnDueDate: 'Oct 26, 2023 \u2022 06:00 PM',
            verifiedUserName: 'Alex Reed (Verified)',
          ),

          SizedBox(height: 24),

          ActiveRentalPaymentCard(
            rentalFee: '\u00A314.00',
            securityDeposit: '\u00A325.00',
            serviceCharge: '\u00A31.50',
            totalPaid: '\u00A340.50',
          ),
        ],
      ),
    );
  }
}
