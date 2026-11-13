// lib/HomeScreen/screens/home_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../books/presentation/book_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primary = Color(0xFF00658E);
  static const Color _primaryContainer = Color(0xFF35B6F6);
  static const Color _secondary = Color(0xFF006495);
  static const Color _tertiary = Color(0xFF006494);
  static const Color _background = Color(0xFFF6FAFF);
  static const Color _surfaceContainer = Color(0xFFEAEFF4);
  static const Color _surfaceContainerLow = Color(0xFFF0F4F9);
  static const Color _outlineVariant = Color(0xFFBDC8D1);
  static const Color _onSurface = Color(0xFF171C20);
  static const Color _onSurfaceVariant = Color(0xFF3E4850);
  static const Color _error = Color(0xFFBA1A1A);

  void _openBook(String title, {String author = 'James Clear'}) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookDetailsScreen(bookTitle: title, author: author)));
  }
  void _searchBooks(String query) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ExploreScreen()));
  }

  final TextEditingController _searchController =
  TextEditingController();

  final Set<int> _favoriteTrendingBooks = <int>{0};

  final List<_DashboardItem> _dashboardItems = const [
    _DashboardItem(
      title: 'Books Rented',
      value: '2',
      color: _primary,
    ),
    _DashboardItem(
      title: 'Active Rental',
      value: '1',
      color: _secondary,
    ),
    _DashboardItem(
      title: 'Books Listed',
      value: '3',
      color: _tertiary,
    ),
    _DashboardItem(
      title: 'Earnings',
      value: 'â‚¹1,250',
      color: Color(0xFF004466),
    ),
  ];

  final List<_BookItem> _trendingBooks = const [
    _BookItem(
      title: 'Modern Tech Trends',
      author: 'Sarah Jenkins',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAs7AeeB-kf91cDicsnO622xqX-EtOs4Xi2_qr2dnZw16lgxtjtvkliUejH2hunJv3rhN6Tzn18QcJ7B2UqoVdd8_M1baabPPlHOL7EbZ55Sc-37MGqx7LDOayH7jgre95vGurpxo7JeVVjzrpwlh03RGvputQU1yxc6mYLpKJ440B5KLVYSrpZ2UIaKt0b8NTvmhf6Je__JImf6wFRwoMbxgMTtA7i0tXo6bmkO4RTJx2KK2DUPlwGgXxkfE5e2xxEPkyBYmkTI4OZC80',
    ),
    _BookItem(
      title: 'The Psychology of Money',
      author: 'Morgan Housel',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBxropy0E8BZJq37A62UHd0Rnjn0ZnOsSxAP0GLEh7pp-Edto0iT8DVFIvBXe9hofrpewhXK1ZvfR6ibSv5I41EEgbrCxw9ieSmpNv9SCKqJT14FW0FsSIhUmmT3nS95RfIwtYMStzP3SGwXZPx1RSNTlVKrf6beGqDhTZCHQqs1uy6qjmijU_So3WMHhV_fwgXzG07E0zdqIrR-GqSGTNAYTgLDYYh3vpPNEb107jcWKjQEcHSvBnxfnvDL_YXyCm8WGdWQUkPrrI3',
    ),
    _BookItem(
      title: 'Atomic Habits',
      author: 'James Clear',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCYdAHbBeDLJ2jl0AKr3apkG8crzkk_gbImYE2GKAq3xPMGUNAM4WnRuA_iN2Mr5O71i3t5BbCgfwB5mhh_Vun21hWtV7yiE9_v-m74WR4q3wxXIyuBtE49djOu0Eeagd67UB5wfq6F_mz-IXM-35eFj2mNsiOKqY01lrjK70LNbJwXrOoq8F6-Od85lrW-R0wYaaPIfbC0KOet5IuX2fw1MH4Wj5iqcnF0YA7B5i1kJut2bY9qzTySoEi_pbix2vt4-Ga-3bC4YIwe',
    ),
  ];

  final List<_CafeItem> _cafes = const [
    _CafeItem(
      name: 'The Coffee Cup',
      address: '1.2 km â€¢ Koramangala 5th Block',
      rating: '4.8',
      books: '120+ Books',
      badge: 'Open Now',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCPuNZnf9yWcy-A1BlCB-5mf68c799STU2qcnQNy-dl3W72CJGdYg8jv1jbIttg-NYzY4Br7jOlGAu_Yi908CPpLVYw74bHgOhhDossatit4GJ24lZamuC-Kg44HSKrpgZjLL6HKxG9F3AQYwvpAMn0dHjAK681Sjp7hyxedMdHSK_gz0Lo2PRjLw-ZZ-gcNRBS_c_e1CGWNTttJ-7DXZaEh7_FjCKwQQ6FPpKS-sIBoPBOOUMc_CCekg',
    ),
    _CafeItem(
      name: 'Blue Tokai Books',
      address: '2.5 km â€¢ Indiranagar',
      rating: '4.9',
      books: '300+ Books',
      badge: 'Member Favorite',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCFwiWHK-fubbkKdh1nWtWexU6DezPSPIxST6ZUnngJvsIbQsgkw265O3HiN5JbjkORHxIMBgi2I9E93lpUacL82tfhU5oP2i3QYia2ccZME4vQtcohOa13gNu6oZQfOqMbqaI7ipJ3_BkBMTw_B1XIvB4WYdtlGuFiQrNLpJxy9Fms4PjlYRT5S3DAdJch5Jk5ZG0Tg-vE3ygKhLx43Wlm0XgE1elUFpX381XE7XjYHz4i3ei1O8S7Zx0gebw4pgTfDbrAVMB5N76e',
    ),
  ];

  final List<_AffordableBook> _affordableBooks = const [
    _AffordableBook(
      title: 'Atomic Habits',
      price: 'â‚¹39',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCYdAHbBeDLJ2jl0AKr3apkG8crzkk_gbImYE2GKAq3xPMGUNAM4WnRuA_iN2Mr5O71i3t5BbCgfwB5mhh_Vun21hWtV7yiE9_v-m74WR4q3wxXIyuBtE49djOu0Eeagd67UB5wfq6F_mz-IXM-35eFj2mNsiOKqY01lrjK70LNbJwXrOoq8F6-Od85lrW-R0wYaaPIfbC0KOet5IuX2fw1MH4Wj5iqcnF0YA7B5i1kJut2bY9qzTySoEi_pbix2vt4-Ga-3bC4YIwe',
    ),
    _AffordableBook(
      title: 'Deep Work',
      price: 'â‚¹45',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDNxfT8LcTSIUMcbKr4UIyE6eVoElpeJ0XJfuenJX6pTOsgCeuKkU9cXZiuvz3i5KXW0euyQZKX39BrJzYUsUUwcS2hcpLqIQmfz-Qcd8GiFOX-b0ajRS7liJ6Z-wksoBtdTa2YwoXZfReMBJyAiZS4XsNHoyb9uelNjMJpLNKRzacD5bgopQj0wH3urqsmx59ioQp7fDzBp2wtZpaq6B6sdmfYvUN_6pGj-y1HIlHDkbvHHEuL6EqpKlvSKYbF82jT86QAR_ojQ4xr',
    ),
    _AffordableBook(
      title: '1984',
      price: 'â‚¹29',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBrvyLEjGeVgtbFx1Vm2CFsFGC7IzTeV_JB2XgA0yL-XBNnnmjgR5r8RpJwIXwQxgOxR3W5Kt4Q0u85fGH7up6AiAfon-M_d67hJJjf8owar0rsf3GcAtlVhf2JWnZjUg0eG1yGEmPX3WsFEw1A8P0bhRVnDTLRZZGXOIhM_JHfjQPedV3SdoKNX8xfNYp6xyeMcIixFEBNaQhPo5O3CBm7AVznaikf9Jke-eDVNF9SYv00xYqBYPLuV1IPQZ1IDqwOpY-_xdWha07s',
    ),
    _AffordableBook(
      title: 'Think & Grow Rich',
      price: 'â‚¹49',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDMYzad1ZIQsivbYItXZRskgAsuN2hG2RtdBU1Cws-X2BVeX28c57nlNh6xg690TnH0URP4Y3rqtCq9lrto1b44RIIJWV6-0lbib1z1HFj7p7vyxt8zG66oOTe85Z11cSMmzc18kc2CLs7XWLv1T-avxv37sm2bjK3Z6eVnY5O_F-wBkBz6z1jBzKQDZ7Aqp2zqI1kbFmDO7swVsDqnteHhQP8-lDCCoOJQv88q_X2OPTCesY_q_IMnYCFOsoV_wqtHgAzfipExviW7',
    ),
  ];

  final List<_CommunityBook> _communityBooks = const [
    _CommunityBook(
      title: 'Circe',
      author: 'Madeline Miller',
      owner: 'Rahul S.',
      initials: 'RS',
      price: 'â‚¹80 / week',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuA0_MUOryZrkn9gyrcr33BkyrMKDBtmCfLZXZ0aXo5k1DUTeAAHw-8CllMbhNR73WgcSJ_pjYBRuZwq0A8dqjkSKTMzwU2Vbf3dzkw-hts2BJvlfiiuGw3MXFc3QFRGqYkpQ5Z6t7hR69O7EDlluz4uAdzEdILzDP_O7-em85CY6cHjVkzTP6_epJPQLLo32pi35JXgKQlVnyEZaVIL__3mIYyfpUrM85J7uj3HXbUG0_U5lNNQqFwEOQnryV0YxfL2vYxRISKDXRMz',
    ),
    _CommunityBook(
      title: 'SPQR: A History of Ancient Rome',
      author: 'Mary Beard',
      owner: 'Ananya K.',
      initials: 'AK',
      price: 'â‚¹120 / week',
      imageUrl:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAwZ3pHLn47P9OpxDVuoMjRPwDTg1PmRY8fJrrQ2L_T9mbKc2-7ZWbOzbr4G9IWEJjVChRePJhVDpS36a8Knfjg-NSEY0guXtf_k11S9s6__t3y8yQmm8BG1S0vhpMhskbqVsMdEloccVoLm_ZrOsbr4I8vs91MSOAIiywZNwQt_TC0eAzsymY_OnabJ7ETE5ToC72AKcnrK3b8HmS9Oqrpufy1LLvt6LSup3EVjS7rNnFuk1sqXD-utX32nbQOMD3n48pTWN8fbowr',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  children: [
                    _buildSearchSection(),
                    _buildDashboardSection(),
                    _buildHeroBanner(),
                    _buildContinueReadingSection(),
                    _buildTrendingSection(),
                    _buildCafeSection(),
                    _buildAffordableSection(),
                    _buildCommunitySection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 14,
          sigmaY: 14,
        ),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: _background.withValues(alpha: 0.82),
            border: const Border(
              bottom: BorderSide(
                color: Color(0x1ABDC8D1),
              ),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _primaryContainer,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida/AP1WRLtBPkZrkuHLME08Nu96cDVp-hCDgXVWLUYPrQAiAZFCy2YQHfwmOLowpvd9XRAVCAC1-fpclq4clDSoItZx6aZC4jtxKUCg6qaclp4aZDH71XnoOD7qIuoDCSWYuRHqrv6_t12S8e8iKVurOyvWw9WQZu9sT7tOC48KfWsudCp-WSi7HmhqbVWh7Tv1nq-ROeRxnMHbIUcllAW9jujbihHxH2IwlK7Lh5Da1QdrYLEbCim1NIXZvu1jtJtb',
                        fit: BoxFit.cover,
                        errorBuilder: (
                            context,
                            error,
                            stackTrace,
                            ) {
                          return const ColoredBox(
                            color: _surfaceContainer,
                            child: Icon(
                              Icons.person_rounded,
                              color: _primary,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    bottom: -5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'PRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Namaste, Alex',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _onSurface,
                        fontSize: 21,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: _onSurfaceVariant,
                          size: 15,
                        ),
                        SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            'Koramangala, Bangalore',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _onSurfaceVariant,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: () {
                      _showMessage('No new notifications.');
                    },
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: _onSurfaceVariant,
                    ),
                  ),
                  const Positioned(
                    top: 9,
                    right: 10,
                    child: CircleAvatar(
                      radius: 4,
                      backgroundColor: _error,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {
                  _showMessage('Menu clicked.');
                },
                icon: const Icon(
                  Icons.menu_rounded,
                  color: _onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _outlineVariant,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(
              Icons.search_rounded,
              color: Color(0xFF6E7881),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    _searchBooks(value.trim());
                  }
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search by title, author, ISBN...',
                  hintStyle: TextStyle(
                    color: Color(0xFF8A959D),
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                _showMessage('Voice search integration pending.');
              },
              icon: const Icon(
                Icons.mic_none_rounded,
                color: Color(0xFF6E7881),
              ),
            ),
            Container(
              width: 1,
              height: 25,
              color: _outlineVariant,
            ),
            IconButton(
              onPressed: () {
                _showMessage('Barcode scanner integration pending.');
              },
              icon: const Icon(
                Icons.qr_code_scanner_rounded,
                color: Color(0xFF6E7881),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: SizedBox(
        height: 94,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: _dashboardItems.length,
          separatorBuilder: (context, index) {
            return const SizedBox(width: 14);
          },
          itemBuilder: (context, index) {
            final _DashboardItem item = _dashboardItems[index];

            return _GlassDashboardCard(item: item);
          },
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 182),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _primaryContainer,
              Color(0xFF0873A8),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x4000658E),
              blurRadius: 22,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              bottom: -45,
              child: Icon(
                Icons.menu_book_rounded,
                size: 175,
                color: Colors.white.withValues(alpha: 0.18),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: 245,
                  child: Text(
                    'Unlimited Reading',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const SizedBox(
                  width: 245,
                  child: Text(
                    'Starting from just â‚¹99/month for early birds.',
                    style: TextStyle(
                      color: Color(0xD9FFFFFF),
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    _showMessage('Club membership selected.');
                  },
                  style: ElevatedButton.styleFrom(
                    foregroundColor: _primary,
                    backgroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Join Club',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueReadingSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        children: [
          _SectionHeader(
            title: 'Continue Reading',
            trailing: IconButton(
              onPressed: () {
                _showMessage('Continue reading clicked.');
              },
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: _primary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () {
              _openBook('The Psychology of Money', author: 'Morgan Housel');
            },
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0x33BDC8D1),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 92,
                      height: 126,
                      child: _NetworkImage(
                        imageUrl:
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuBxropy0E8BZJq37A62UHd0Rnjn0ZnOsSxAP0GLEh7pp-Edto0iT8DVFIvBXe9hofrpewhXK1ZvfR6ibSv5I41EEgbrCxw9ieSmpNv9SCKqJT14FW0FsSIhUmmT3nS95RfIwtYMStzP3SGwXZPx1RSNTlVKrf6beGqDhTZCHQqs1uy6qjmijU_So3WMHhV_fwgXzG07E0zdqIrR-GqSGTNAYTgLDYYh3vpPNEb107jcWKjQEcHSvBnxfnvDL_YXyCm8WGdWQUkPrrI3',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'The Psychology of Money',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _onSurface,
                            fontSize: 18,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Morgan Housel',
                          style: TextStyle(
                            color: _onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: const LinearProgressIndicator(
                            value: 0.65,
                            minHeight: 8,
                            backgroundColor: _surfaceContainer,
                            valueColor:
                            AlwaysStoppedAnimation<Color>(
                              _primaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '65% Complete',
                          style: TextStyle(
                            color: _primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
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
    );
  }

  Widget _buildTrendingSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionHeader(
              title: 'Trending Near You',
              trailing: TextButton(
                onPressed: () {
                  _showMessage('Showing all trending books.');
                },
                child: const Text(
                  'See All',
                  style: TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _trendingBooks.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 18);
              },
              itemBuilder: (context, index) {
                final _BookItem item = _trendingBooks[index];
                final bool isFavorite =
                _favoriteTrendingBooks.contains(index);

                return _TrendingBookCard(
                  item: item,
                  isFavorite: isFavorite,
                  onBookTap: () => _openBook(item.title, author: item.author),
                  onFavoriteTap: () {
                    setState(() {
                      if (isFavorite) {
                        _favoriteTrendingBooks.remove(index);
                      } else {
                        _favoriteTrendingBooks.add(index);
                      }
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCafeSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Featured Book CafÃ©s',
          ),
          const SizedBox(height: 14),
          ...List<Widget>.generate(
            _cafes.length,
                (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == _cafes.length - 1 ? 0 : 18,
                ),
                child: _CafeCard(
                  item: _cafes[index],
                  onTap: () {
                    _showMessage(
                      'Opening ${_cafes[index].name}.',
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAffordableSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SectionHeader(
              title: 'Rent Under â‚¹49',
              trailing: IconButton(
                onPressed: () {
                  _showMessage('Filter options clicked.');
                },
                icon: const Icon(
                  Icons.tune_rounded,
                  color: _primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 248,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _affordableBooks.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 14);
              },
              itemBuilder: (context, index) {
                return _AffordableBookCard(
                  item: _affordableBooks[index],
                  onTap: () {
                    _openBook(_affordableBooks[index].title);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunitySection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            title: 'Community Listed',
          ),
          const SizedBox(height: 14),
          ...List<Widget>.generate(
            _communityBooks.length,
                (index) {
              final _CommunityBook item =
              _communityBooks[index];

              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == _communityBooks.length - 1
                      ? 0
                      : 14,
                ),
                child: _CommunityBookCard(
                  item: item,
                  onAdd: () {
                    _showMessage(
                      '${item.title} added to your list.',
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GlassDashboardCard extends StatelessWidget {
  final _DashboardItem item;

  const _GlassDashboardCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          width: 145,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0x4DBDC8D1),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF3E4850),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                item.value,
                style: TextStyle(
                  color: item.color,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingBookCard extends StatelessWidget {
  final _BookItem item;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBookTap;

  const _TrendingBookCard({
    required this.item,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 178,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              GestureDetector(onTap: onBookTap, child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  width: 178,
                  height: 244,
                  child: _NetworkImage(
                    imageUrl: item.imageUrl,
                  ),
                ),
              )),
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onFavoriteTap,
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: const Color(0xFF00658E),
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C20),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF3E4850),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CafeCard extends StatelessWidget {
  final _CafeItem item;
  final VoidCallback onTap;

  const _CafeCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0x4DBDC8D1),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 14,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 170,
                      child: _NetworkImage(
                        imageUrl: item.imageUrl,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00658E)
                            .withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Text(
                        item.badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: Color(0xFF171C20),
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              const Icon(
                                Icons.map_outlined,
                                size: 15,
                                color: Color(0xFF3E4850),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  item.address,
                                  maxLines: 2,
                                  overflow:
                                  TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF3E4850),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5ABCFF),
                            borderRadius:
                            BorderRadius.circular(9),
                          ),
                          child: Text(
                            '${item.rating} â˜…',
                            style: const TextStyle(
                              color: Color(0xFF004A6F),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item.books,
                          style: const TextStyle(
                            color: Color(0xFF3E4850),
                            fontSize: 10,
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
    );
  }
}

class _AffordableBookCard extends StatelessWidget {
  final _AffordableBook item;
  final VoidCallback onTap;

  const _AffordableBookCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 138,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 138,
                    height: 195,
                    child: _NetworkImage(
                      imageUrl: item.imageUrl,
                    ),
                  ),
                ),
                Positioned(
                  left: 9,
                  bottom: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF35B6F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.price,
                      style: const TextStyle(
                        color: Color(0xFF004462),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF171C20),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityBookCard extends StatelessWidget {
  final _CommunityBook item;
  final VoidCallback onAdd;

  const _CommunityBookCard({
    required this.item,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0x33BDC8D1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 78,
              height: 112,
              child: _NetworkImage(
                imageUrl: item.imageUrl,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1A006495),
                              borderRadius:
                              BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Community',
                              style: TextStyle(
                                color: Color(0xFF006495),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF171C20),
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.author,
                            style: const TextStyle(
                              color: Color(0xFF3E4850),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onAdd,
                      icon: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Color(0xFF00658E),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor:
                      const Color(0xFF35B6F6),
                      child: Text(
                        item.initials,
                        style: const TextStyle(
                          color: Color(0xFF004462),
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Listed by ${item.owner}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF3E4850),
                          fontSize: 10,
                        ),
                      ),
                    ),
                    Text(
                      item.price,
                      style: const TextStyle(
                        color: Color(0xFF00658E),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF171C20),
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _NetworkImage extends StatelessWidget {
  final String imageUrl;

  const _NetworkImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (
          context,
          child,
          loadingProgress,
          ) {
        if (loadingProgress == null) return child;

        return const ColoredBox(
          color: Color(0xFFEAEFF4),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF00658E),
            ),
          ),
        );
      },
      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
        return const ColoredBox(
          color: Color(0xFFEAEFF4),
          child: Center(
            child: Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF00658E),
              size: 42,
            ),
          ),
        );
      },
    );
  }
}

class _DashboardItem {
  final String title;
  final String value;
  final Color color;

  const _DashboardItem({
    required this.title,
    required this.value,
    required this.color,
  });
}

class _BookItem {
  final String title;
  final String author;
  final String imageUrl;

  const _BookItem({
    required this.title,
    required this.author,
    required this.imageUrl,
  });
}

class _CafeItem {
  final String name;
  final String address;
  final String rating;
  final String books;
  final String badge;
  final String imageUrl;

  const _CafeItem({
    required this.name,
    required this.address,
    required this.rating,
    required this.books,
    required this.badge,
    required this.imageUrl,
  });
}

class _AffordableBook {
  final String title;
  final String price;
  final String imageUrl;

  const _AffordableBook({
    required this.title,
    required this.price,
    required this.imageUrl,
  });
}

class _CommunityBook {
  final String title;
  final String author;
  final String owner;
  final String initials;
  final String price;
  final String imageUrl;

  const _CommunityBook({
    required this.title,
    required this.author,
    required this.owner,
    required this.initials,
    required this.price,
    required this.imageUrl,
  });
}