import 'package:flutter/material.dart';
import 'package:task_noviindus/presentation/home/widgets/chipbars.dart';

class ChipTabBar extends StatelessWidget {
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const ChipTabBar({
    Key? key,
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    // Use the consolidated ChipBar which already renders the fixed first chip
    // followed by the scrollable rest. This keeps behavior consistent.
    return ChipBar(items: items, selectedIndex: selectedIndex, onTap: onTap);
  }
}
