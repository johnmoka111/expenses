import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryIcon extends StatelessWidget {
  final CategoryModel category;
  final double size;
  final bool showLabel;
  final bool isSelected;
  final VoidCallback? onTap;

  const CategoryIcon({
    super.key,
    required this.category,
    this.size = 48,
    this.showLabel = false,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = category.color;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isSelected ? color : color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(size * 0.3),
              border: isSelected
                  ? Border.all(color: color, width: 2)
                  : Border.all(color: Colors.transparent),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : [],
            ),
            child: Center(
              child: Icon(
                category.icon,
                color: isSelected ? Colors.white : color,
                size: size * 0.5,
              ),
            ),
          ),
          if (showLabel) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: size + 16,
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? color : null,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Category Selector Grid ───────────────────────────────────────────────────
class CategorySelectorGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const CategorySelectorGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 8,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (_, i) {
        final cat = categories[i];
        return CategoryIcon(
          category: cat,
          isSelected: selectedId == cat.id,
          showLabel: true,
          onTap: () => onSelected(cat.id),
        );
      },
    );
  }
}
