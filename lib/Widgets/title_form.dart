import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class TitleForm extends StatelessWidget {
  final TextEditingController controller;
  final void Function(String?)? onSaved;
  final void Function(String)? onChanged;

  const TitleForm({
    super.key,
    required this.controller,
    this.onSaved,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.title,
          style: TextStyle(
            fontSize: 12.sp,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        SizedBox(height: 8.h),

        SizedBox(
          width: double.infinity,
          height: 50.h,
          child: TextFormField(
            controller: controller,
            style: TextStyle(fontSize: 12.sp),
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              labelText: 'Enter your item name...',

              prefixIcon: SizedBox(
                width: 24.w,
                child: Center(
                  child: Icon(LucideIcons.tag, size: 18.sp),
                ),
              ),

              floatingLabelBehavior: FloatingLabelBehavior.never,

              labelStyle: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: 12.sp,
              ),

              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  width: 1.w,
                ),
              ),

              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 1.w,
                ),
              ),

              // errorBorder: OutlineInputBorder(
              //   borderRadius: BorderRadius.circular(7.r),
              //   borderSide: BorderSide(color: Colors.red, width: 1.w),
              // ),

              // errorText: loc.pleaseEnterAmount,
            ),

            onChanged: (value) => onChanged?.call(value),
            onSaved: (value) => onSaved?.call(value ?? ''),
          ),
        ),
      ],
    );
  }
}
