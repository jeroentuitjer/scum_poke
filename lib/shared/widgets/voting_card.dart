import 'package:flutter/material.dart';
import 'package:scumpoke/app/theme/app_theme.dart';
import 'package:scumpoke/shared/models/vote.dart';

class VotingCard extends StatelessWidget {
  final String value;
  final bool isSelected;
  final bool isRevealed;
  final VoidCallback? onTap;
  final bool isClickable;

  const VotingCard({
    super.key,
    required this.value,
    this.isSelected = false,
    this.isRevealed = false,
    this.onTap,
    this.isClickable = true,
  });

  @override
  Widget build(BuildContext context) {
    final isSpecialCard = value == '?' || value == '∞' || value == '☕';

    return GestureDetector(
      onTap: isClickable ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 80,
        height: 120,
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor
              : isRevealed
              ? AppTheme.cardColor
              : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : AppTheme.primaryColor.withOpacity(0.3),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: isSelected ? AppTheme.neonShadow : AppTheme.primaryShadow,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isRevealed || isSelected) ...[
                Text(
                  value,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: isSelected
                        ? AppTheme.backgroundColor
                        : AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isSpecialCard) ...[
                  const SizedBox(height: 4),
                  Text(
                    PlanningPokerCards.getDescription(value),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? AppTheme.backgroundColor.withOpacity(0.8)
                          : AppTheme.textSecondaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ] else ...[
                // Show card back when not revealed
                Icon(
                  Icons.question_mark,
                  size: 32,
                  color: AppTheme.textSecondaryColor,
                ),
                const SizedBox(height: 8),
                Text(
                  'Hidden',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class VotingCardGrid extends StatelessWidget {
  final String? selectedValue;
  final bool isRevealed;
  final Function(String) onCardSelected;
  final bool isClickable;

  const VotingCardGrid({
    super.key,
    this.selectedValue,
    this.isRevealed = false,
    required this.onCardSelected,
    this.isClickable = true,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.67,
      ),
      itemCount: PlanningPokerCards.values.length,
      itemBuilder: (context, index) {
        final value = PlanningPokerCards.values[index];
        final isSelected = selectedValue == value;

        return VotingCard(
          value: value,
          isSelected: isSelected,
          isRevealed: isRevealed,
          isClickable: isClickable,
          onTap: () => onCardSelected(value),
        );
      },
    );
  }
}
