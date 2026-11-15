import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'home_network_image.dart';
import 'home_section_header.dart';

class ContinueReadingSection extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onViewAll;

  const ContinueReadingSection({
    super.key,
    required this.onTap,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        children: [
          SectionHeader(
            title: 'Continue Reading',
            trailing: IconButton(
              onPressed: onViewAll,
              icon: Icon(Icons.arrow_forward_rounded, color: colors.primary),
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.3),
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
                    child: const SizedBox(
                      width: 92,
                      height: 126,
                      child: HomeNetworkImage(
                        imageUrl:
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuBxropy0E8BZJq37A62UHd0Rnjn0ZnOsSxAP0GLEh7pp-Edto0iT8DVFIvBXe9hofrpewhXK1ZvfR6ibSv5I41EEgbrCxw9ieSmpNv9SCKqJT14FW0FsSIhUmmT3nS95RfIwtYMStzP3SGwXZPx1RSNTlVKrf6beGqDhTZCHQqs1uy6qjmijU_So3WMHhV_fwgXzG07E0zdqIrR-GqSGTNAYTgLDYYh3vpPNEb107jcWKjQEcHSvBnxfnvDL_YXyCm8WGdWQUkPrrI3',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The Psychology of Money',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 18,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Morgan Housel',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: 0.65,
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainer,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.primaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '65% Complete',
                          style: TextStyle(
                            color: colors.primary,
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
}
