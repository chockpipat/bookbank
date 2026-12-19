import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class PopupDelete extends StatelessWidget {
  final String title;
  final String content;
  final Function()? onPressed;

  const PopupDelete({
    super.key,
    required this.title,
    required this.content,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.read<LocalizationProvider>().loc;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),

      title: Text(
        title,
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
      ),

      content: Text(
        content,
        textAlign: TextAlign.start,
        style: TextStyle(fontSize: 12.sp),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(loc.cancel),
        ),

        SizedBox(
          height: 40.h,
          width: 90.w,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7.r),
              ),
            ),
            child: Text(loc.delete),
          ),
        ),
      ],
    );
  }
}
