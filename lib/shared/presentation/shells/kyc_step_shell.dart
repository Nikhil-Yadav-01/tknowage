import 'package:flutter/material.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/design/app_sizes.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized T9A KYC Verification Flow Shell.
///
/// Provides a consistent branded top bar, optional step progress indicator,
/// centered responsive body layout, and sticky bottom action button.
class KycStepShell extends StatelessWidget {
  final String title;
  final String? stepTitle;
  final String? stepSubtitle;
  final TextAlign stepTitleAlign;
  final int? currentStep;
  final int totalSteps;
  final Widget body;
  final Widget? bottomButton;
  final VoidCallback? onBack;
  final bool showBackButton;
  final Widget? leading;
  final bool centerTitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final RefreshCallback? onRefresh;

  const KycStepShell({
    super.key,
    this.title = 'T9A',
    this.stepTitle,
    this.stepSubtitle,
    this.stepTitleAlign = TextAlign.center,
    this.currentStep,
    this.totalSteps = 3,
    required this.body,
    this.bottomButton,
    this.onBack,
    this.showBackButton = true,
    this.leading,
    this.centerTitle = false,
    this.actions,
    this.bottom,
    this.maxWidth = AppSizes.formMaxWidth,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 32),
    this.backgroundColor,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final effectiveBg =
        backgroundColor ?? context.theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: effectiveBg,
      appBar: AppBar(
        toolbarHeight: AppSizes.appBarHeight,
        backgroundColor: colors.surface.withAlpha(240),
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: colors.shadow.withAlpha(30),
        leading:
            leading ??
            (showBackButton
                ? IconButton(
                    icon: Icon(Icons.arrow_back_rounded, color: colors.primary),
                    onPressed: () {
                      if (onBack != null) {
                        onBack!();
                      } else {
                        AppNavigator.maybePop(context);
                      }
                    },
                  )
                : null),
        title: Text(
          title,
          style: AppTypography.screenTitle.copyWith(
            color: colors.primary,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: centerTitle,
        actions: actions,
        bottom: bottom,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: () {
            Widget scrollContent = SingleChildScrollView(
              physics: onRefresh != null
                  ? const AlwaysScrollableScrollPhysics()
                  : null,
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (currentStep != null) ...[
                    _buildStepIndicator(context),
                    const SizedBox(height: 24),
                  ],
                  if (stepTitle != null) ...[
                    Text(
                      stepTitle!,
                      textAlign: stepTitleAlign,
                      style: AppTypography.headlineMedium.copyWith(
                        color: colors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (stepSubtitle != null) ...[
                    Text(
                      stepSubtitle!,
                      textAlign: stepTitleAlign,
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  body,
                ],
              ),
            );

            if (onRefresh != null) {
              scrollContent = RefreshIndicator(
                onRefresh: onRefresh!,
                color: colors.primary,
                child: scrollContent,
              );
            }

            return scrollContent;
          }(),
        ),
      ),
      bottomNavigationBar: bottomButton != null
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Center(
                  heightFactor: 1.0,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: bottomButton!,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStepIndicator(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: List.generate(totalSteps, (index) {
        final stepNum = index + 1;
        final isCompleted = stepNum < currentStep!;
        final isCurrent = stepNum == currentStep!;

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index < totalSteps - 1 ? 8 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: isCompleted || isCurrent
                  ? colors.primary
                  : colors.outlineVariant.withAlpha(128),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}
