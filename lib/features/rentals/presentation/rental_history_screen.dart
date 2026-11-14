
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'active_rental_details_screen.dart';


class RentalHistoryScreen extends StatefulWidget {
  const RentalHistoryScreen({super.key});

  @override
  State<RentalHistoryScreen> createState() =>
      _RentalHistoryScreenState();
}

class _RentalHistoryScreenState extends State<RentalHistoryScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color background = AppColors.backgroundLight;
  static const Color textColor = AppColors.darkText;
  static const Color secondaryText = AppColors.bodyText;
  static const Color outline = AppColors.outlineVariant;
  static const Color error = AppColors.error;

  String selectedFilter = 'All';
  String searchQuery = '';

  final List<String> filters = [
    'All',
    'Active',
    'Completed',
    'Late',
  ];

  final List<Map<String, String>> rentals = [
    {
      'title': 'Atomic Habits',
      'author': 'James Clear',
      'status': 'Active',
      'description': 'Active - 4 days left',
      'cost': '\$4.50',
      'image':
      'https://lh3.googleusercontent.com/aida/AP1WRLtiE9fJj3GEGM3PLx80rCFLuphgX0dDISm6TDEn6r9yIzGLkujqEs0mVpf9gBnAEjXqojsu0VOc-lK8VWQ3TOEHu84klgbBZ1D1l4Ls1n7_sgIu0qeg9wQmxXdmtfrCRpBMK1uAi26UMpuoW44xO6dRd4vkswhxjcRQ2GkgAICkzy_I7Spnb9hY844MNotTPN1_1xUgTAFBDUD9cumNZ9gfQ8t_LzmvG7NPrQTaywPJY4vChR-SPiCv3M3b',
    },
    {
      'title': 'The Great Gatsby',
      'author': 'F. Scott Fitzgerald',
      'status': 'Completed',
      'description': 'Returned on Oct 20',
      'cost': '\$3.00',
      'image':
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCUUyRIYCIHvRXDaORZqM1o9g6I8k6BeTa7T7Rt0c3yfd_Y76d25X5yKlMfjxUpxTxlO_fCVudxVwt8ztyPFroQrxEj00i7DaleONvTZHQD1PgC4GEDZ1yal-wpyV8kGvRqBer6rLyNw1zyVMlVNaEa58aFrRaK7j-sVU2xe_YrZLp3ZzYPRxS5-_9r0HAgh42xkC8U56-ouOortAC7pnPF1Jzsr2BGYNwoqAlDX4Adncr71PoQzRjhNg',
    },
    {
      'title': 'Dune',
      'author': 'Frank Herbert',
      'status': 'Late',
      'description': 'Overdue - 2 days late',
      'cost': '\$8.25',
      'image':
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDKa7UKkFCeZfTzZTlZBWQdAJc_PKpiKu6vh00Lq_rH_57HYWWJJBbcQMRCbafB3WvZAX7n3vA4DaAOtbhpSCEpc6DWjnnNU7mjIWM-aLcNhlZNqEzLntE30aKFtm-zrLHCesJfE4HomZ-kktlH5625gTq8hf94RPbs-ArE8OUPTAzkLy1nVVWNlPbEU0eAxloBRTAfca2Wiu8Iy7-SIODiE3n3HWQp0ZSA4kmWAV_0kYkkpw1cLtKlmw',
    },
    {
      'title': 'Meditations',
      'author': 'Marcus Aurelius',
      'status': 'Completed',
      'description': 'Returned on Sep 12',
      'cost': '\$2.50',
      'image':
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAdJQDuk9n5j09aZubgJy8hQAiYklWZ8V9wotkFfjtzS2xl8VXScbibnH-4XLJ2q495Xguw1lCsP-DoZpFZPAYR1dxYdE-87C7v75IrLNDDj7X-xpNFfBe5rAsY2322gfJMRJD8OeinBwUqrfRbDAAMsgMslFSGat52C85aYjNl5zxcy8TP0jskv-qeGeoZqyZYgByWRJyCPxda03V5SFAMylrbDhcL5wOqYkEHZAG6o7j2ZHgQwhIuZw',
    },
  ];

  List<Map<String, String>> get filteredRentals {
    return rentals.where((rental) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          rental['title']!.toLowerCase().contains(query) ||
              rental['author']!.toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          rental['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: primary),
          onPressed: () {},
        ),
        title: const Text(
          'T9A',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFFC7E7FF),
              child: Icon(Icons.person, color: primary),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Rentals',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.history_edu,
                      color: primaryLight,
                      size: 28,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Find specific rentals...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: outline),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: outline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: primaryLight,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, _) =>
                    const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = filters[index];
                      final selected = selectedFilter == filter;

                      return ChoiceChip(
                        label: Text(filter),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: primary,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: selected ? primary : outline,
                        ),
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedFilter = filter;
                          });
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredRentals.isEmpty
                ? const Center(
              child: Text('No rentals found'),
            )
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                20, 4, 20, 24,
              ),
              itemCount: filteredRentals.length,
              separatorBuilder: (_, _) =>
              const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return rentalCard(filteredRentals[index]);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomNavigation(),
    );
  }

  Widget rentalCard(Map<String, String> rental) {
    final status = rental['status']!;
    final isLate = status == 'Late';
    final isActive = status == 'Active';

    final Color statusColor = isLate
        ? error
        : isActive
        ? primary
        : secondaryText;

    final Color statusBackground = isLate
        ? const Color(0xFFFFDAD6)
        : isActive
        ? const Color(0xFFDFF4FF)
        : const Color(0xFFDEE3E8);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            children: [
              if (isLate)
                Container(
                  width: 4,
                  color: error,
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          rental['image']!,
                          width: 88,
                          height: 124,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return Container(
                              width: 88,
                              height: 124,
                              color: const Color(0xFFE4E9EE),
                              child: const Icon(
                                Icons.menu_book,
                                color: primary,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              rental['title']!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              rental['author']!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: secondaryText,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status == 'Completed'
                                    ? 'Returned'
                                    : status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  isLate
                                      ? Icons.warning_amber
                                      : isActive
                                      ? Icons.calendar_today
                                      : Icons.check_circle,
                                  size: 16,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    rental['description']!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: 'Total Cost: ',
                                          style: TextStyle(
                                            color: secondaryText,
                                            fontSize: 11,
                                          ),
                                        ),
                                        TextSpan(
                                          text: rental['cost']!,
                                          style: const TextStyle(
                                            color: textColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const ActiveRentalDetailsScreen(),
                                      ),
                                    );
                                  },
                                  child: const CircleAvatar(
                                    radius: 16,
                                    backgroundColor:
                                    Color(0xFFE1F5FE),
                                    child: Icon(
                                      Icons.arrow_forward_ios,
                                      color: primary,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bottomNavigation() {
    const navItems = [
      (Icons.auto_stories_outlined, 'Discover'),
      (Icons.history_edu_outlined, 'Rentals'),
      (Icons.storefront_outlined, 'Caf\u00E9s'),
      (Icons.person, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE4E9EE)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: List.generate(navItems.length, (index) {
              final selected = index == 3;

              return Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      navItems[index].$1,
                      color: selected ? primary : secondaryText,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      navItems[index].$2,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: selected ? primary : secondaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 16,
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: selected
                            ? const LinearGradient(
                          colors: [
                            primaryLight,
                            primary,
                          ],
                        )
                            : null,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
