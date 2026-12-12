import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class AmountForm extends StatelessWidget {
  final TextEditingController controller;
  final Function(String)? onChanged;
  final Function(String)? onSaved;

  const AmountForm({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = context.watch<LocalizationProvider>().loc;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.amount,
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
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '0.00',

              prefixIcon: SizedBox(
                width: 24.w,
                child: Center(
                  child: Text(
                    locProvider.currencySymbol,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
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
