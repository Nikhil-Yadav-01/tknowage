import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'active_rental_details_screen.dart';
import 'widgets/rental_history_bottom_nav.dart';
import 'widgets/rental_history_card.dart';
import 'widgets/rental_history_header.dart';
import 'widgets/rental_history_models.dart';

class RentalHistoryScreen extends StatefulWidget {
  const RentalHistoryScreen({super.key});

  @override
  State<RentalHistoryScreen> createState() => _RentalHistoryScreenState();
}

class _RentalHistoryScreenState extends State<RentalHistoryScreen> {
  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> filters = const ['All', 'Active', 'Completed', 'Late'];

  final List<RentalHistoryItem> rentals = const [
    RentalHistoryItem(
      title: 'Atomic Habits',
      author: 'James Clear',
      status: 'Active',
      description: 'Active - 4 days left',
      cost: '\$4.50',
      image:
          'https://lh3.googleusercontent.com/aida/AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b',
    ),
    RentalHistoryItem(
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      status: 'Completed',
      description: 'Returned on Oct 20',
      cost: '\$3.00',
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCUUyRIYCIHvRXDaORZqM1o9g6I8k6BeTa7T7Rt0c3yfd_Y76d25X5yKlMfjxUpxTxlO_fCVudxVwt8ztyPFroQrxEj00i7DaleONvTZHQD1PgC4GEDZ1yal-wpyV8kGvRqBer6rLyNw1zyVMlVNaEa58aFrRaK7j-sVU2xe_YrZLp3ZzYPRxS5-_9r0HAgh42xkC8U56-ouOortAC7pnPF1Jzsr2BGYNwoqAlDX4Adncr71PoQzRjhNg',
    ),
    RentalHistoryItem(
      title: 'Dune',
      author: 'Frank Herbert',
      status: 'Late',
      description: 'Overdue - 2 days late',
      cost: '\$8.25',
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuDKa7UKkFCeZfTzZTlZBWQdAJc_PKpiKu6vh00Lq_rH_57HYWWJJBbcQMRCbafB3WvZAX7n3vA4DaAOtbhpSCEpc6DWjnnNU7mjIWM-aLcNhlZNqEzLntE30aKFtm-zrLHCesJfE4HomZ-kktlH5625gTq8hf94RPbs-ArE8OUPTAzkLy1nVVWNlPbEU0eAxloBRTAfca2Wiu8Iy7-SIODiE3n3HWQp0ZSA4kmWAV_0kYkkpw1cLtKlmw',
    ),
    RentalHistoryItem(
      title: 'Meditations',
      author: 'Marcus Aurelius',
      status: 'Completed',
      description: 'Returned on Sep 12',
      cost: '\$2.50',
      image:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAdJQDuk9n5j09aZubgJy8hQAiYklWZ8V9wotkFfjtzS2xl8VXScbibnH-4XLJ2q495Xguw1lCsP-DoZpFZPAYR1dxYdE-87C7v75IrLNDDj7X-xpNFfBe5rAsY2322gfJMRJD8OeinBwUqrfRbDAAMsgMslFSGat52C85aYjNl5zxcy8TP0jskv-qeGeoZqyZYgByWRJyCPxda03V5SFAMylrbDhcL5wOqYkEHZAG6o7j2ZHgQwhIuZw',
    ),
  ];

  List<RentalHistoryItem> get filteredRentals {
    return rentals.where((rental) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          rental.title.toLowerCase().contains(query) ||
          rental.author.toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || rental.status == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'T9A',
      leading: IconButton(
        icon: Icon(Icons.menu, color: colors.primary),
        onPressed: () {},
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: colors.primaryContainer,
            child: Icon(Icons.person, color: colors.primary),
          ),
        ),
      ],
      hasOwnScroll: true,
      maxWidth: 850,
      body: Column(
        children: [
          RentalHistoryHeader(
            searchQuery: searchQuery,
            onSearchChanged: (value) =>
                setState(() => searchQuery = value.trim()),
            selectedFilter: selectedFilter,
            onFilterSelected: (filter) =>
                setState(() => selectedFilter = filter),
            filters: filters,
          ),
          Expanded(
            child: filteredRentals.isEmpty
                ? const Center(child: Text('No rentals found'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredRentals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = filteredRentals[index];

                      return RentalHistoryCard(
                        rental: item,
                        onTapDetails: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ActiveRentalDetailsScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const RentalHistoryBottomNav(selectedIndex: 1),
    );
  }
}
