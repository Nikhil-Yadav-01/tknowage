import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';

class AuthStepper extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String stepTitle;

  const AuthStepper({
    required this.currentStep,
    required this.totalSteps,
    required this.stepTitle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              Row(
                children: List<Widget>.generate(totalSteps, (index) {
                  final int step = index + 1;
                  final bool completed = step < currentStep;
                  final bool active = step == currentStep;

                  return Expanded(
                    child: Row(
                      children: [
                        _StepCircle(
                          step: step,
                          active: active,
                          completed: completed,
                        ),
                        if (step < totalSteps)
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              height: 3,
                              color: step < currentStep
                                  ? colors.primary
                                  : colors.surfaceContainer,
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    stepTitle,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppStrings.percentComplete.replaceFirst(
                      '{percent}',
                      '${(currentStep / totalSteps * 100).round()}',
                    ),
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  final int step;
  final bool active;
  final bool completed;

  const _StepCircle({
    required this.step,
    required this.active,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      width: active ? 34 : 28,
      height: active ? 34 : 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active || completed
            ? LinearGradient(colors: [colors.primaryContainer, colors.primary])
            : null,
        color: active || completed ? null : colors.surfaceContainer,
        border: Border.all(
          color: active || completed
              ? Colors.transparent
              : colors.outlineVariant,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: colors.primary.withAlpha(60),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: completed
          ? Icon(Icons.check_rounded, color: colors.onPrimary, size: 17)
          : Text(
              '$step',
              style: TextStyle(
                color: active ? colors.onPrimary : colors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
