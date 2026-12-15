import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Shared bottom-sheet shell with drag handle, rounded top corners, and
/// keyboard-aware padding for Profile modal sheets.
class ProfileSheetContainer extends StatelessWidget {
  final Widget child;
  final double? maxHeightFactor;

  const ProfileSheetContainer({
    super.key,
    required this.child,
    this.maxHeightFactor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget sheet = Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
    if (maxHeightFactor != null) {
      sheet = ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * maxHeightFactor!,
        ),
        child: sheet,
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: maxHeightFactor != null ? sheet : SingleChildScrollView(child: sheet),
    );
  }
}
