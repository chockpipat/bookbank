import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tangrao/Widgets/amount_form.dart';
import 'package:tangrao/Widgets/title_form.dart';

class UrgentItemsDialog extends StatefulWidget {
  const UrgentItemsDialog({super.key});

  @override
  State<UrgentItemsDialog> createState() => _UrgentItemsDialogState();
}

class _UrgentItemsDialogState extends State<UrgentItemsDialog> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 500,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Urgent Items',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 12.h),

          Center(
            child: IconButton(
              onPressed: () {},
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.3,
                ),
                foregroundColor: theme.colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7.r),
                ),
              ),
              icon: Icon(
                Icons.add,
                color: theme.colorScheme.primary,
                size: 30.w,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          TitleForm(controller: TextEditingController()),
          SizedBox(height: 12.h),

          AmountForm(controller: TextEditingController()),
        ],
      ),
    );
  }
}
