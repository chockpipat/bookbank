import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UrgentItems extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Widget? iconWidget;

  const UrgentItems({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    this.iconWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color, width: 2.w),
      ),
      child: Column(
        children: [
          iconWidget ?? Icon(icon, color: Colors.white, size: 20.sp),
          SizedBox(height: 8.h),

          Text(
            title,
            style: TextStyle(color: Colors.white, fontSize: 12.sp),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),

          Text(
            amount,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
