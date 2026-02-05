import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';

class RadiusSelector extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final Animation<double> scaleAnimation;
  final Animation<Offset> slideAnimation;
  final List<double> options;
  final double selectedRadius;
  final ValueChanged<double> onRadiusSelected;

  const RadiusSelector({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.scaleAnimation,
    required this.slideAnimation,
    required this.options,
    required this.selectedRadius,
    required this.onRadiusSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (expanded)
          ScaleTransition(
            scale: scaleAnimation,
            alignment: Alignment.topRight,
            child: SlideTransition(
              position: slideAnimation,
              child: Container(
                margin: const EdgeInsets.only(top: 12, right: 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Search Radius',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: options.map((radius) {
                        final isSelected = selectedRadius == radius;
                        return GestureDetector(
                          onTap: () {
                            onRadiusSelected(radius);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : Colors.grey[200],
                              borderRadius: BorderRadius.circular(20),
                              border: isSelected
                                  ? Border.all(
                                      color: AppColors.primary,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Text(
                              '${radius.toStringAsFixed(0)} km',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : Colors.grey[700],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        FloatingActionButton(
          heroTag: 'radiusFab',
          onPressed: onToggle,
          backgroundColor: AppColors.primary,
          elevation: 6,
          child: const Text(
            'R',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
