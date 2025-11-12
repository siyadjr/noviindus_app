import 'package:flutter/material.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';

class ChipTabBar extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const ChipTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 54,
      child: Row(
        children: [
          Chip(
            items: [items[0]],
            selectedIndex: selectedIndex == 0 ? 0 : -1,
            onTap: (index) => onTap(0),
            isFixed: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Chip(
                items: items.sublist(1),
                selectedIndex: selectedIndex > 0 ? selectedIndex - 1 : -1,
                onTap: (index) => onTap(index + 1),
                isFixed: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Chip extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isFixed;

  const Chip({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    required this.isFixed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isFixed ? 16 : 0),
      child: Row(
        children: [
          if (isFixed == false)
            Container(
              width: 1,
              height: 32,
              color: const Color(0xFF343434),
              margin: const EdgeInsets.symmetric(horizontal: 12),
            ),
          ...List.generate(items.length, (index) {
            final isSelected = index == selectedIndex;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => onTap(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.secondary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.red
                          : const Color(0xFF343434),
                      width: 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      if (items[index].toLowerCase() == 'explore')
                        const Padding(
                          padding: EdgeInsets.only(right: 8.0),
                          child: Icon(
                            Icons.explore,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      Text(
                        items[index],
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          color: isSelected
                              ? AppColors.white
                              : const Color(0xFF9A9A9A),
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
