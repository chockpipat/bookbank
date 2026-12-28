import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/features/notebook/providers/note_provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class NoteSearchBar extends StatefulWidget {
  const NoteSearchBar({super.key});

  @override
  State<NoteSearchBar> createState() => _NoteSearchBarState();
}

class _NoteSearchBarState extends State<NoteSearchBar> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<NoteProvider>().searchQuery,
    );
    _searchController.addListener(() {
      context.read<NoteProvider>().setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noteProvider = Provider.of<NoteProvider>(context);
    final loc = Provider.of<LocalizationProvider>(context);
    final categories = noteProvider.getCategories(loc);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ────────── Search field ──────────
        SizedBox(
          height: 50.h,
          child: TextField(
            controller: _searchController,
            style: TextStyle(fontSize: 12.sp),
            decoration: InputDecoration(
              hintText: loc.loc.search,
              hintStyle: TextStyle(
                fontSize: 12.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              prefixIcon: Icon(
                Icons.search,
                size: 18.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
              filled: true,
              fillColor: theme.colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(50.r),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),

        // ────────── Category Chips ──────────
        SizedBox(
          height: 34.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, index) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final category = categories[index];
              final categoryKey = noteProvider.getCategoryKey(category, loc);
              final isSelected = noteProvider.selectedCategory == categoryKey;

              return GestureDetector(
                onTap: () => noteProvider.setCategory(category, loc),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                  child: Center(
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isSelected
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
