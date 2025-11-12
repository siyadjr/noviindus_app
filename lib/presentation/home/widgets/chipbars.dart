import 'package:flutter/material.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';

/// ChipBar with a fixed first chip, a fixed vertical divider, and a
/// horizontally scrollable list for the remaining chips.
///
/// - The first chip keeps its original selected color (AppColors.secondary).
/// - Scrollable chips when selected use a light-gray background.
class ChipBar extends StatelessWidget {
  final List<String> items;
  final int selectedIndex; // index in the original items list
  final ValueChanged<int> onTap;

  const ChipBar({
    Key? key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final first = items.first;
    final rest = items.length > 1 ? items.sublist(1) : <String>[];

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          // Fixed first chip
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 8),
            child: GestureDetector(
              onTap: () => onTap(0),
              child: _buildFirstChip(0, 'Explore', selectedIndex == 0),
            ),
          ),

          // Fixed divider
          Container(
            width: 1,
            height: 32,
            color: const Color(0xFF343434),
            margin: const EdgeInsets.only(right: 12),
          ),

          // Scrollable chips
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(rest.length, (i) {
                  final originalIndex = i + 1;
                  final label = rest[i];
                  final isSelected = selectedIndex == originalIndex;
                  return Padding(
                    padding: EdgeInsets.only(
                      right: i == rest.length - 1 ? 16 : 10,
                      top: 6,
                      bottom: 6,
                    ),
                    child: GestureDetector(
                      onTap: () => onTap(originalIndex),
                      child: _buildScrollChip(originalIndex, label, isSelected),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFirstChip(int index, String label, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.red, width: 1),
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
          // Image.asset(
          //   'assets/images/pngs/ankr-(ankr).png',
          //   color: AppColors.white,
          //   height: 20,
          // ),
          Icon(Icons.flag, color: AppColors.white, size: 20),
          SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Montserrat',
              color: AppColors.white,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScrollChip(int index, String label, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.gray : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSelected ? const Color(0xFFBDBDBD) : const Color(0xFF343434),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Montserrat',
          color: AppColors.white,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 14,
        ),
      ),
    );
  }
}
