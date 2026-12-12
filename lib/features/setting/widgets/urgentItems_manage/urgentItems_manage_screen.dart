import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:tangrao/features/setting/widgets/urgentItems_manage/urgentItems_dialog.dart';

// ────────── Main Widget Class ──────────
class UrgentItemsManageScreen extends StatefulWidget {
  const UrgentItemsManageScreen({super.key});

  @override
  State<UrgentItemsManageScreen> createState() =>
      _UrgentItemsManageScreenState();
}

// ────────── Main State Class ──────────
class _UrgentItemsManageScreenState extends State<UrgentItemsManageScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ────────── App Bar ──────────
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Urgent Items Manage', style: TextStyle(fontSize: 14.sp)),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.info, size: 18.sp),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Information'),
                  content: Text(
                    'This is the urgent items manage screen. Here you can manage urgent items.',
                  ),
                ),
              );
            },
          ),
        ],
      ),

      // ────────── Add button ──────────
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => Dialog(child: const UrgentItemsDialog()),
          );
        },
        child: Icon(LucideIcons.plus, size: 18.sp),
      ),

      // ────────── Body container ──────────
      body: Center(child: Text('Urgent Items Manage Screen')),
    );
  }
}
