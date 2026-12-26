class AppLocalizations {
  final String languageCode;

  const AppLocalizations(this.languageCode);

  static const Map<String, Map<String, String>> _translations = {
    // English
    'en': {
      // Header / Menu
      'header_description': 'Save your entries',
      'edit_group': 'Edit Group',
      'dark_theme': 'Dark Theme',
      'change_language': 'Change Language',
      'change_currency': 'Change Currency',
      'about': 'About',
      'app_version': 'Version',
      'app_description':
          '        An app for tracking your income and expenses that also shows spending trends, helping you plan your finances more effectively. Regarding security, your data is stored exclusively on your device.',
      'developer': 'Developer',

      // Navigation
      'home': 'Home',
      'record': 'Record',
      'charts': 'Charts',
      'settings': 'Settings',

      // Dashboard
      'total_balance': 'Total Balance',
      'valid_today': 'Valid today',
      'bank': 'Bank',
      'cash': 'Cash',
      'income': 'Income',
      'expense': 'Expense',
      'cash_box': 'Cash box',

      // Charts
      'dashboard': 'Dashboard',
      'view_stats': 'View your statistics in detail.',
      'data_for_day': 'Data for this day',
      'chart_day': 'Daily chart',
      'chart_month': 'Monthly chart',
      'chart_year': 'Yearly chart',
      'monthly_data': 'Monthly data',
      'period_monthly': 'Monthly',
      'period_yearly': 'Yearly',
      'net': 'Net',
      'not_enough_data': 'Not enough data',
      'expense_categories': 'Expense categories',
      'date_range': 'Date range',
      'from': 'From',
      'to': 'To',
      'select_date': 'Select date',
      'select_month': 'Select month',
      'select_year': 'Select year',
      'contribution_graph': 'Contribution graph',

      // Record screen
      'transaction_history': 'Transaction History',
      'filter': 'Filter',
      'all': 'All',
      'search': 'Search for program name...',
      'selected': 'selected',
      'records': 'records',
      'amount': 'Amount',
      'date': 'Date',
      'edit': 'Edit',
      'delete': 'Delete',

      // Add transaction
      'add_list': 'Add List',
      'money_list': 'Money List',
      'money_position': 'Money Position',
      'category': 'Category',
      'save': 'Save',

      // Record detail
      'group': 'Category',

      // Transfer
      'transfer': 'Transfer',
      'alternate': 'Alternate',
      'anonymous': 'Anonymous',
      'transfer_amount_not_enough': 'Insufficient funds',
      'transfer_to': 'Transfer to',
      'transfer_title': 'Transfer money between groups',
      'transfer_remaining': 'Remaining balance',
      'transfer_money': 'Transfer money',
      'transfer_success': 'Transfer money success',

      // Notebook
      'notebook': 'NoteBook',
      'notes_subtitle': 'Personal notes and reminders',
      'add': 'Add',
      'items': 'Items',
      'notes': 'Notes',
      'recorded_on': 'Recorded on',
      'confirm_delete': 'Confirm Delete',
      'confirm_delete_note': 'Are you sure you want to delete the note',
      'note_deleted': 'Note deleted successfully',
      'noRecord': 'No Records.',
      'addNotePrompt':
          'Start recording memories or important notes easily by clicking the add note button below.',
      'pin': 'Pin',
      'unpin': 'Unpin',

      // Note editor
      'addNote': 'Add Note',
      'edit_note': 'Edit Note',
      'create_note': 'Create Note',
      'save_changes': 'Save Changes',
      'note_color': 'Select Color Tag',
      'title': 'Title',
      'content': 'Content',
      'enter_title': 'Please enter a title',
      'enter_note_title': 'Enter note title...',
      'enter_note_content': 'Enter note content...',
      'enter_content': 'Please enter note content',
      'note': 'Note',
      'manage_notes': 'Manage Notes',
      'latest': 'Latest',
      'empty_notes': 'No notes yet. Tap + to add one.',
      'enter_quick_note': 'Enter note...',

      // Note categories
      'category_all': 'All',
      'category_general': 'General',
      'category_finance': 'Finance',
      'category_goals': 'Goals',
      'category_food': 'Food',
      'category_transport': 'Transport',
      'category_shopping': 'Shopping',
      'category_entertainment': 'Entertainment',
      'category_bills': 'Bills',

      // Settings
      'settings_subtitle': 'Settings for your app preferences',
      'general_settings': 'General settings',
      'scan_settings': 'Scan settings',
      'scan_settings_title': 'Scan Settings',
      'scan_notification': 'Scan notification',
      'additional_settings': 'Additional settings',
      'download_data': 'Download Data',
      'delete_data': 'Delete Data',
      'advanced_settings': 'Advanced settings',
      'negative_amount': 'Negative amount',
      'bank_transaction_notifications': 'Bank transaction notifications',
      'notifications_from_logs': 'Record notification',
      'notifications': 'Notifications',
      'no_notifications': 'No notifications',
      'no_limit': 'No limit',
      'import_data': 'Import Data (.csv)',
      'export_data_success': 'Data exported to {path}',
      'export_failed': 'Export failed',
      'confirm_delete_all_data': 'Delete all data? This cannot be undone.',
      'data_deleted': 'All data deleted',
      'info': 'Info',
      'close': 'Close',
      'off': 'Off',
      'manage': 'Manage',
      'set_spending_limits': 'Set spending limits',
      'enable_spending_limit': 'Enable spending limit',
      'spending_limit_subtitle':
          'Show a daily spending limit on the home screen.',
      'select_spending_category': 'Select category',

      // Urgent items
      'urgent_items': 'Urgent Items',
      'bookmark_saved': 'Bookmarked successfully',
      'no_urgent_items': 'No urgent items yet',
      'edit_urgent_item': 'Edit Urgent Item',
      'confirm_delete_urgent':
          'Are you sure you want to delete this urgent item?',
      'urgent_item_deleted': 'Urgent item deleted',
      'confirm_transaction': 'Confirm Transaction',
      'type': 'Type',

      // Slip scan
      'scan_images': 'Scan slips',
      'scan_images_info':
          'Tangrao checks new photos for bank slips, reads the amount and date, then asks you to confirm before saving.',
      'scan_now': 'Scan now',
      'scanning_in_progress': 'Scanning…',
      'scan_finished': 'Scan finished',
      'show_all': 'Show all',
      'scan_auto_slip': 'Auto scan new slips',
      'scan_permission_required':
          'Photo access is needed to find new bank slip images.',
      'grant_permission': 'Grant access',
      'scan_unsupported': 'Slip scanning is available on Android only.',
      'no_scans_found': 'No scanned slips yet.',
      'review_slip': 'Review slip',
      'dismiss_scan': 'Dismiss',
      'scan_dismissed': 'Slip dismissed',
      'undo': 'Undo',
      'status_confirmed': 'Saved',
      'status_review': 'Needs review',
      'status_failed': 'Scan failed',
      'status_not_slip': 'Not a slip',
      'direction': 'Direction',
      'confidence': 'Confidence',
      'bank_detected': 'Bank',
      'use_as_template': 'Use as template',
      'template_set': 'Template slip saved',
      'template_cleared': 'Template cleared',

      // Group settings
      'icon': 'Icon',
      'icons': 'Icons',
      'brands': 'Brands',
      'color': 'Color',
      'enable_savings_goal': 'Enable Savings Goal',
      'savings_goal_amount': 'Savings Goal Amount',
      'no_category': 'No categories recorded',
      'add_category': 'Add Category',
      'avatar': 'Avatar',
      'app_image': 'Image',
      'upload_image': 'Upload',
      'choose_icon': 'Choose icon',
      'choose_image': 'Choose image',

      // Popup
      'this_is': 'This is ',
      'out_of_total': ' out of the total',
      'target': 'Target',

      // Action feedback
      'added_success': 'Added successfully',
      'updated_success': 'Updated successfully',

      // General
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'load_failed': 'Failed to load data. Please try again.',
      'retry': 'Retry',
      'please_enter_amount': '*Please enter an amount',

      // Date & time
      'select_date_time': 'Select Date and Time',
      'time': 'Time',

      // Month abbreviations
      'month_jan': 'Jan',
      'month_feb': 'Feb',
      'month_mar': 'Mar',
      'month_apr': 'Apr',
      'month_may': 'May',
      'month_jun': 'Jun',
      'month_jul': 'Jul',
      'month_aug': 'Aug',
      'month_sep': 'Sep',
      'month_oct': 'Oct',
      'month_nov': 'Nov',
      'month_dec': 'Dec',

      // Onboarding
      'welcome_title': 'Welcome to the Tangrao app.',
      'welcome_subtitle':
          'Conveniently record your income and expenses, and view detailed spending statistics.',
      'next': 'Next',
      'select_currency': 'Select your currency',
      'start': 'Start',
      'select_language': 'Select Language',
      'currency_baht_display': '฿ - Baht (THB)',
      'currency_dollar_display': '\$ - Dollar (USD)',
      'currency_yuan_display': '¥ - Yuan (CNY)',

      // Privacy policy
      'privacy_policy': 'Privacy Policy',
      'privacy_policy_title': 'Privacy Policy',
      'privacy_policy_content': '''
Data Collection:
We collect minimal data necessary for the app to function, including your financial records and app settings.

Data Storage:
All your data is stored locally on your device. We do not store any personal information on external servers.

Data Usage:
Your data is used solely for the purpose of tracking your finances and providing app functionality.

Data Sharing:
We do not share your personal data with any third parties.

Security:
We implement reasonable security measures to protect your data, but please note that no method of transmission over the internet is 100% secure.

Contact:
If you have any questions about this privacy policy, please contact the developer.
      ''',
      'privacy_policy_close': 'Close',
    },

    // Thai
    'th': {
      // Header / Menu
      'header_description': 'บันทึกรายรับรายจ่ายของคุณ',
      'edit_group': 'แก้ไขกลุ่ม',
      'dark_theme': 'โหมดมืด',
      'change_language': 'เปลี่ยนภาษา',
      'change_currency': 'เปลี่ยนสกุลเงิน',
      'about': 'เกี่ยวกับ',
      'app_version': 'เวอร์ชั่น',
      'app_description':
          '        แอปพลิเคชันจัดการการประวัติรายรับ-รายจ่าย พร้อมบอกแนวโน้มการใช้จ่ายช้วยให้คุณสามารถวางแผนการเงินได้ดีขึ้น ในด้านความปลอดภัย เราได้จัดการข้อมูลโดยการเก็บไว้ในเครื่องของคุณเท่านั้น',
      'developer': 'ผู้พัฒนา',

      // Navigation
      'home': 'หน้าหลัก',
      'record': 'บันทึก',
      'charts': 'กราฟ',
      'settings': 'ตั้งค่า',

      // Dashboard
      'total_balance': 'ยอดที่ใช้ได้',
      'valid_today': 'ใช้ได้วันนี้',
      'bank': 'ธนาคาร',
      'cash': 'เงินสด',
      'income': 'รายรับ',
      'expense': 'รายจ่าย',
      'cash_box': 'กล่องเก็บเงิน',

      // Charts
      'dashboard': 'แดชบอร์ด',
      'view_stats': 'ดูสถิติของคุณในรายละเอียด',
      'data_for_day': 'ข้อมูลวันนี้',
      'chart_day': 'กราฟรายวัน',
      'chart_month': 'กราฟรายเดือน',
      'chart_year': 'กราฟรายปี',
      'monthly_data': 'ข้อมูลรายเดือน',
      'period_monthly': 'รายเดือน',
      'period_yearly': 'รายปี',
      'net': 'สุทธิ',
      'not_enough_data': 'ไม่มีข้อมูล',
      'expense_categories': 'หมวดหมู่รายจ่าย',
      'date_range': 'ช่วงวันที่',
      'from': 'จาก',
      'to': 'ถึง',
      'select_date': 'เลือกวันที่',
      'select_month': 'เลือกเดือน',
      'select_year': 'เลือกปี',
      'contribution_graph': 'กราฟการใช้จ่าย',

      // Record screen
      'transaction_history': 'ประวัติธุรกรรม',
      'filter': 'ตัวกรอง',
      'all': 'ทั้งหมด',
      'search': 'ค้นหาชื่อรายการ...',
      'selected': 'รายการที่เลือก',
      'records': 'รายการ',
      'amount': 'จำนวนเงิน',
      'date': 'วันที่',
      'edit': 'แก้ไข',
      'delete': 'ลบ',

      // Add transaction
      'add_list': 'เพิ่มรายการ',
      'money_list': 'ประเภทเงิน',
      'money_position': 'ตำแหน่งเงิน',
      'category': 'หมวดหมู่',
      'save': 'บันทึก',

      // Record detail
      'group': 'หมวดหมู่',

      // Transfer
      'transfer': 'โอน',
      'alternate': 'สลับ',
      'anonymous': 'ไม่ระบุชื่อ',
      'transfer_amount_not_enough': 'ยอดเงินไม่พอ',
      'transfer_to': 'ย้ายไป',
      'transfer_title': 'ย้ายเงินระหว่างหมวดหมู่',
      'transfer_remaining': 'ยอดคงเหลือ',
      'transfer_money': 'ย้ายเงิน',
      'transfer_success': 'ย้ายเงินสำเร็จ',

      // Notebook
      'notebook': 'สมุดโน้ต',
      'notes_subtitle': 'บันทึกและการแจ้งเตือนส่วนตัว',
      'add': 'เพิ่ม',
      'items': 'รายการ',
      'notes': 'บันทึก',
      'recorded_on': 'บันทึกเมื่อ',
      'confirm_delete': 'ยืนยันการลบ',
      'confirm_delete_note': 'คุณแน่ใจหรือไม่ว่าต้องการลบโน้ต',
      'note_deleted': 'ลบโน้ตสำเร็จ',
      'noRecord': 'ไม่พบรายการ',
      'addNotePrompt':
          'เริ่มบันทึกความทรงจำหรือบันทึกสำคัญได้ง่ายๆ โดยการคลิกที่ปุ่มเพิ่มโน้ตด้านล่าง',
      'pin': 'ปักหมุด',
      'unpin': 'ยกเลิกปักหมุด',

      // Note editor
      'addNote': 'เพิ่มโน้ต',
      'edit_note': 'แก้ไขโน้ต',
      'create_note': 'สร้างโน้ต',
      'save_changes': 'บันทึกการเปลี่ยนแปลง',
      'note_color': 'เลือกสีแท็ก',
      'title': 'ชื่อเรื่อง',
      'content': 'เนื้อหา',
      'enter_title': 'กรุณาใส่ชื่อเรื่อง',
      'enter_note_title': 'ใส่ชื่อโน้ต...',
      'enter_note_content': 'ใส่เนื้อหาโน้ต...',
      'enter_content': 'กรุณาใส่เนื้อหา',
      'note': 'โน้ต',
      'manage_notes': 'จัดการโน้ต',
      'latest': 'ล่าสุด',
      'empty_notes': 'ยังไม่มีโน้ต แตะ + เพื่อเพิ่ม',
      'enter_quick_note': 'ใส่โน้ต...',

      // Note categories
      'category_all': 'ทั้งหมด',
      'category_general': 'ทั่วไป',
      'category_finance': 'การเงิน',
      'category_goals': 'เป้าหมาย',
      'category_food': 'อาหาร',
      'category_transport': 'การเดินทาง',
      'category_shopping': 'ช้อปปิ้ง',
      'category_entertainment': 'บันเทิง',
      'category_bills': 'บิล',

      // Settings
      'settings_subtitle': 'การตั้งค่าแอปของคุณ',
      'general_settings': 'การตั้งค่าทั่วไป',
      'scan_settings': 'การตั้งค่าการสแกน',
      'scan_settings_title': 'การตั้งค่าการสแกน',
      'scan_notification': 'การแจ้งเตือนการสแกน',
      'additional_settings': 'การตั้งค่าเพิ่มเติม',
      'download_data': 'ดาวน์โหลดข้อมูล',
      'delete_data': 'ลบข้อมูล',
      'advanced_settings': 'การตั้งค่าขั้นสูง',
      'negative_amount': 'จำนวนเงินติดลบ',
      'bank_transaction_notifications': 'การแจ้งเตือนธุรกรรมธนาคาร',
      'notifications_from_logs': 'แจ้งเตือนจากบันทึก',
      'notifications': 'การแจ้งเตือน',
      'no_notifications': 'ไม่มีการแจ้งเตือน',
      'no_limit': 'ไม่จำกัด',
      'import_data': 'นำเข้าข้อมูล (.csv)',
      'export_data_success': 'ส่งออกข้อมูลไปที่ {path}',
      'export_failed': 'ส่งออกไม่สำเร็จ',
      'confirm_delete_all_data': 'ลบข้อมูลทั้งหมด? ไม่สามารถย้อนกลับได้',
      'data_deleted': 'ลบข้อมูลทั้งหมดแล้ว',
      'info': 'ข้อมูล',
      'close': 'ปิด',
      'off': 'ปิด',
      'manage': 'จัดการ',
      'set_spending_limits': 'ตั้งขีดจำกัดการใช้จ่าย',
      'enable_spending_limit': 'เปิดใช้ขีดจำกัดการใช้จ่าย',
      'spending_limit_subtitle': 'แสดงวงเงินใช้จ่ายรายวันบนหน้าแรก',
      'select_spending_category': 'เลือกหมวดหมู่',

      // Urgent items
      'urgent_items': 'รายการด่วน',
      'bookmark_saved': 'บุ๊กมาร์กสำเร็จ',
      'no_urgent_items': 'ยังไม่มีรายการด่วน',
      'edit_urgent_item': 'แก้ไขรายการด่วน',
      'confirm_delete_urgent': 'คุณแน่ใจหรือไม่ว่าต้องการลบรายการด่วนนี้?',
      'urgent_item_deleted': 'ลบรายการด่วนแล้ว',
      'confirm_transaction': 'ยืนยันรายการ',
      'type': 'ประเภท',

      // Slip scan
      'scan_images': 'สแกนสลิป',
      'scan_images_info':
          'Tangrao จะตรวจหารูปสลิปธนาคารใหม่ อ่านจำนวนเงินและวันที่ แล้วให้คุณยืนยันก่อนบันทึก',
      'scan_now': 'สแกนตอนนี้',
      'scanning_in_progress': 'กำลังสแกน…',
      'scan_finished': 'สแกนเสร็จแล้ว',
      'show_all': 'แสดงทั้งหมด',
      'scan_auto_slip': 'สแกนอัตโนมัติเมื่อมีสลิปใหม่',
      'scan_permission_required':
          'ต้องการสิทธิ์เข้าถึงรูปภาพเพื่อค้นหารูปสลิปธนาคารใหม่',
      'grant_permission': 'ให้สิทธิ์เข้าถึง',
      'scan_unsupported': 'ฟีเจอร์สแกนสลิปใช้ได้เฉพาะ Android',
      'no_scans_found': 'ยังไม่มีสลิปที่สแกน',
      'review_slip': 'ตรวจสอบสลิป',
      'dismiss_scan': 'ไม่ใช่รายการ',
      'scan_dismissed': 'ปิดรายการสลิปแล้ว',
      'undo': 'ย้อนกลับ',
      'status_confirmed': 'บันทึกแล้ว',
      'status_review': 'ต้องตรวจสอบ',
      'status_failed': 'สแกนไม่สำเร็จ',
      'status_not_slip': 'ไม่ใช่สลิป',
      'direction': 'ทิศทาง',
      'confidence': 'ความมั่นใจ',
      'bank_detected': 'ธนาคาร',
      'use_as_template': 'ใช้เป็นต้นแบบ',
      'template_set': 'บันทึกต้นแบบสลิปแล้ว',
      'template_cleared': 'ล้างต้นแบบแล้ว',

      // Group settings
      'icon': 'ไอคอน',
      'icons': 'ไอคอนทั่วไป',
      'brands': 'แบรนด์',
      'color': 'สี',
      'enable_savings_goal': 'เปิดใช้เป้าหมายการออม',
      'savings_goal_amount': 'จำนวนเงินเป้าหมายการออม',
      'no_category': 'ไม่มีหมวดหมู่ที่บันทึก',
      'add_category': 'เพิ่มหมวดหมู่',
      'avatar': 'รูปประจำ',
      'app_image': 'รูปภาพ',
      'upload_image': 'อัปโหลด',
      'choose_icon': 'เลือกไอคอน',
      'choose_image': 'เลือกรูปภาพ',

      // Popup
      'this_is': 'นี่คือ ',
      'out_of_total': ' จากทั้งหมด',
      'target': 'เป้าหมาย',

      // Action feedback
      'added_success': 'เพิ่มสำเร็จ',
      'updated_success': 'อัปเดตสำเร็จ',

      // General
      'cancel': 'ยกเลิก',
      'confirm': 'ยืนยัน',
      'load_failed': 'โหลดข้อมูลไม่สำเร็จ กรุณาลองใหม่อีกครั้ง',
      'retry': 'ลองใหม่',
      'please_enter_amount': '*กรุณาใส่จำนวนเงิน',

      // Date & time
      'select_date_time': 'เลือกวันที่และเวลา',
      'time': 'เวลา',

      // Month abbreviations
      'month_jan': 'ม.ค.',
      'month_feb': 'ก.พ.',
      'month_mar': 'มี.ค.',
      'month_apr': 'เม.ย.',
      'month_may': 'พ.ค.',
      'month_jun': 'มิ.ย.',
      'month_jul': 'ก.ค.',
      'month_aug': 'ส.ค.',
      'month_sep': 'ก.ย.',
      'month_oct': 'ต.ค.',
      'month_nov': 'พ.ย.',
      'month_dec': 'ธ.ค.',

      // Onboarding
      'welcome_title': 'ยินดีต้อนรับสู่แอป Tangrao',
      'welcome_subtitle':
          'บันทึกรายรับและรายจ่ายได้อย่างสะดวก และดูสถิติการใช้จ่ายโดยละเอียด',
      'next': 'ถัดไป',
      'select_currency': 'เลือกสกุลเงินของคุณ',
      'start': 'เริ่มต้น',
      'select_language': 'เลือกภาษา',
      'currency_baht_display': '฿ - บาท (THB)',
      'currency_dollar_display': '\$ - ดอลลาร์ (USD)',
      'currency_yuan_display': '¥ - หยวน (CNY)',

      // Privacy policy
      'privacy_policy': 'นโยบายความเป็นส่วนตัว',
      'privacy_policy_title': 'นโยบายความเป็นส่วนตัว',
      'privacy_policy_content': '''
การเก็บข้อมูล:
เราเก็บข้อมูลขั้นต่ำที่จำเป็นสำหรับการทำงานของแอป รวมถึงบันทึกทางการเงินและการตั้งค่าแอปของคุณ

การจัดเก็บข้อมูล:
ข้อมูลทั้งหมดของคุณถูกจัดเก็บในเครื่องของคุณ เราไม่ได้จัดเก็บข้อมูลส่วนบุคคลใดๆ บนเซิร์ฟเวอร์ภายนอก

การใช้ข้อมูล:
ข้อมูลของคุณถูกใช้เพื่อการติดตามการเงินและให้บริการฟังก์ชันแอปเท่านั้น

การแบ่งปันข้อมูล:
เราไม่ได้แบ่งปันข้อมูลส่วนบุคคลของคุณกับบุคคลภายนอกใดๆ

ความปลอดภัย:
เราใช้มาตรการความปลอดภัยที่เหมาะสมเพื่อปกป้องข้อมูลของคุณ แต่โปรดทราบว่าไม่มีวิธีการส่งข้อมูลผ่านอินเทอร์เน็ตที่ปลอดภัย 100%

ติดต่อ:
หากคุณมีคำถามเกี่ยวกับนโยบายความเป็นส่วนตัวนี้ โปรดติดต่อผู้พัฒนา
      ''',
      'privacy_policy_close': 'ปิด',
    },

    // Chinese (Simplified)
    'zh': {
      // Header / Menu
      'header_description': '记录您的收入和支出',
      'edit_group': '编辑分组',
      'dark_theme': '深色主题',
      'change_language': '更改语言',
      'change_currency': '更改货币',
      'about': '关于',
      'app_version': '版本',
      'app_description':
          '        款收支记账应用，可展示消费趋势，助您更高效地规划财务。在安全性方面，您的数据仅存储于您的设备中',
      'developer': '开发者',

      // Navigation
      'home': '首页',
      'record': '记录',
      'charts': '图表',
      'settings': '设置',

      // Dashboard
      'total_balance': '总余额',
      'valid_today': '今天有效',
      'bank': '银行',
      'cash': '现金',
      'income': '收入',
      'expense': '支出',
      'cash_box': '钱箱',

      // Charts
      'dashboard': '仪表盘',
      'view_stats': '查看您的详细统计数据',
      'data_for_day': '今日数据',
      'chart_day': '日图表',
      'chart_month': '月图表',
      'chart_year': '年图表',
      'monthly_data': '月度数据',
      'period_monthly': '每月',
      'period_yearly': '每年',
      'net': '净额',
      'not_enough_data': '没有足够数据',
      'expense_categories': '支出类别',
      'date_range': '日期范围',
      'from': '从',
      'to': '到',
      'select_date': '选择日期',
      'select_month': '选择月份',
      'select_year': '选择年份',
      'contribution_graph': '贡献图',

      // Record screen
      'transaction_history': '交易历史',
      'filter': '筛选',
      'all': '全部',
      'search': '搜索...',
      'selected': '已选择',
      'records': '条记录',
      'amount': '金额',
      'date': '日期',
      'edit': '编辑',
      'delete': '删除',

      // Add transaction
      'add_list': '添加条目',
      'money_list': '资金类型',
      'money_position': '资金位置',
      'category': '分类',
      'save': '保存',

      // Record detail
      'group': '分类',

      // Transfer
      'transfer': '转账',
      'alternate': '切换',
      'anonymous': '匿名',
      'transfer_amount_not_enough': '余额不足',
      'transfer_to': '转到',
      'transfer_title': '转账',
      'transfer_remaining': '还剩下',
      'transfer_money': '转账',
      'transfer_success': '转账成功',

      // Notebook
      'notebook': '笔记本',
      'notes_subtitle': '个人笔记和提醒',
      'add': '添加',
      'items': '条',
      'notes': '笔记',
      'recorded_on': '记录于',
      'confirm_delete': '确认删除',
      'confirm_delete_note': '您确定要删除笔记吗',
      'note_deleted': '笔记删除成功',
      'noRecord': '未找到记录',
      'addNotePrompt': '开始记录回忆或重要笔记，只需点击下方的添加笔记按钮。',
      'pin': '置顶',
      'unpin': '取消置顶',

      // Note editor
      'addNote': '添加笔记',
      'edit_note': '编辑笔记',
      'create_note': '创建笔记',
      'save_changes': '保存更改',
      'note_color': '选择颜色标签',
      'title': '标题',
      'content': '内容',
      'enter_title': '请输入标题',
      'enter_note_title': '输入笔记标题...',
      'enter_note_content': '输入笔记内容...',
      'enter_content': '请输入笔记内容',
      'note': '备注',
      'manage_notes': '管理笔记',
      'latest': '最近',
      'empty_notes': '暂无笔记，点击 + 添加',
      'enter_quick_note': '输入备注...',

      // Note categories
      'category_all': '全部',
      'category_general': '一般',
      'category_finance': '财务',
      'category_goals': '目标',
      'category_food': '餐饮',
      'category_transport': '交通',
      'category_shopping': '购物',
      'category_entertainment': '娱乐',
      'category_bills': '账单',

      // Settings
      'settings_subtitle': '您的应用偏好设置',
      'general_settings': '常规设置',
      'scan_settings': '扫描设置',
      'scan_settings_title': '扫描设置',
      'scan_notification': '扫描通知',
      'additional_settings': '附加设置',
      'download_data': '下载数据',
      'delete_data': '删除数据',
      'advanced_settings': '高级设置',
      'negative_amount': '负数金额',
      'bank_transaction_notifications': '银行交易通知',
      'notifications_from_logs': '记录通知',
      'notifications': '通知',
      'no_notifications': '暂无通知',
      'no_limit': '无限制',
      'import_data': '导入数据 (.csv)',
      'export_data_success': '数据已导出至 {path}',
      'export_failed': '导出失败',
      'confirm_delete_all_data': '删除所有数据？此操作无法撤销。',
      'data_deleted': '已删除所有数据',
      'info': '信息',
      'close': '关闭',
      'off': '关闭',
      'manage': '管理',
      'set_spending_limits': '设置支出限额',
      'enable_spending_limit': '启用支出限额',
      'spending_limit_subtitle': '在主页显示每日支出限额',
      'select_spending_category': '选择分类',

      // Urgent items
      'urgent_items': '紧急事项',
      'bookmark_saved': '收藏成功',
      'no_urgent_items': '暂无紧急事项',
      'edit_urgent_item': '编辑紧急事项',
      'confirm_delete_urgent': '确定要删除此紧急事项吗？',
      'urgent_item_deleted': '已删除紧急事项',
      'confirm_transaction': '确认交易',
      'type': '类型',

      // Slip scan
      'scan_images': '扫描小票',
      'scan_images_info': 'Tangrao 会检查新照片中的银行小票，读取金额和日期，并在保存前请求确认。',
      'scan_now': '立即扫描',
      'scanning_in_progress': '正在扫描…',
      'scan_finished': '扫描完成',
      'show_all': '显示全部',
      'scan_auto_slip': '自动扫描新小票',
      'scan_permission_required': '需要照片访问权限才能查找新的银行小票图片。',
      'grant_permission': '授予访问权限',
      'scan_unsupported': '小票扫描仅支持 Android。',
      'no_scans_found': '尚未扫描到小票。',
      'review_slip': '检查小票',
      'dismiss_scan': '忽略',
      'scan_dismissed': '已忽略小票',
      'undo': '撤销',
      'status_confirmed': '已保存',
      'status_review': '需要检查',
      'status_failed': '扫描失败',
      'status_not_slip': '不是小票',
      'direction': '方向',
      'confidence': '置信度',
      'bank_detected': '银行',
      'use_as_template': '用作模板',
      'template_set': '已保存模板小票',
      'template_cleared': '已清除模板',

      // Group settings
      'icon': '图标',
      'icons': '图标',
      'brands': '品牌',
      'color': '颜色',
      'enable_savings_goal': '启用储蓄目标',
      'savings_goal_amount': '储蓄目标金额',
      'no_category': '没有分类记录',
      'add_category': '添加分类',
      'avatar': '头像',
      'app_image': '图片',
      'upload_image': '上传',
      'choose_icon': '选择图标',
      'choose_image': '选择图片',

      // Popup
      'this_is': '占 ',
      'out_of_total': ' 的总额',
      'target': '目标',

      // Action feedback
      'added_success': '添加成功',
      'updated_success': '更新成功',

      // General
      'cancel': '取消',
      'confirm': '确认',
      'load_failed': '加载数据失败，请重试',
      'retry': '重试',
      'please_enter_amount': '*请输入金额',

      // Date & time
      'select_date_time': '选择日期和时间',
      'time': '时间',

      // Month abbreviations
      'month_jan': '1月',
      'month_feb': '2月',
      'month_mar': '3月',
      'month_apr': '4月',
      'month_may': '5月',
      'month_jun': '6月',
      'month_jul': '7月',
      'month_aug': '8月',
      'month_sep': '9月',
      'month_oct': '10月',
      'month_nov': '11月',
      'month_dec': '12月',

      // Onboarding
      'welcome_title': '欢迎使用 Tangrao 应用',
      'welcome_subtitle': '便捷记录您的收支，查看详细的消费统计',
      'next': '下一步',
      'select_currency': '选择您的货币',
      'start': '开始',
      'select_language': '选择语言',
      'currency_baht_display': '฿ - 泰铢 (THB)',
      'currency_dollar_display': '\$ - 美元 (USD)',
      'currency_yuan_display': '¥ - 人民币 (CNY)',

      // Privacy policy
      'privacy_policy': '隐私政策',
      'privacy_policy_title': '隐私政策',
      'privacy_policy_content': '''
数据收集：
我们收集应用程序运行所需的最少数据，包括您的财务记录和应用程序设置。

数据存储：
您的所有数据都存储在您的设备本地。我们不会在外部服务器上存储任何个人信息。

数据使用：
您的数据仅用于跟踪您的财务状况和提供应用程序功能。

数据共享：
我们不会与任何第三方共享您的个人数据。

安全：
我们采取合理的安全措施来保护您的数据，但请注意，没有任何互联网传输方法是100%安全的。

联系：
如果您对此隐私政策有任何疑问，请联系开发者。
      ''',
      'privacy_policy_close': '关闭',
    },
  };

  String translate(String key) {
    return _translations[languageCode]?[key] ??
        _translations['en']?[key] ??
        key;
  }

  // Header / Menu
  String get headerDescription => translate('header_description');
  String get editGroup => translate('edit_group');
  String get darkTheme => translate('dark_theme');
  String get changeLanguage => translate('change_language');
  String get changeCurrency => translate('change_currency');
  String get about => translate('about');
  String get appVersion => translate('app_version');
  String get appDescription => translate('app_description');
  String get developer => translate('developer');

  // Navigation
  String get home => translate('home');
  String get record => translate('record');
  String get charts => translate('charts');
  String get settings => translate('settings');

  // Dashboard
  String get totalBalance => translate('total_balance');
  String get validToday => translate('valid_today');
  String get bank => translate('bank');
  String get cash => translate('cash');
  String get income => translate('income');
  String get expense => translate('expense');
  String get cashBox => translate('cash_box');

  // Charts
  String get dashboard => translate('dashboard');
  String get viewStats => translate('view_stats');
  String get dataForDay => translate('data_for_day');
  String get chartDay => translate('chart_day');
  String get chartMonth => translate('chart_month');
  String get chartYear => translate('chart_year');
  String get monthlyData => translate('monthly_data');
  String get periodMonthly => translate('period_monthly');
  String get periodYearly => translate('period_yearly');
  String get net => translate('net');
  String get notEnoughData => translate('not_enough_data');
  String get expenseCategories => translate('expense_categories');
  String get dateRange => translate('date_range');
  String get from => translate('from');
  String get to => translate('to');
  String get selectDate => translate('select_date');
  String get selectMonth => translate('select_month');
  String get selectYear => translate('select_year');
  String get contributionGraph => translate('contribution_graph');

  // Record screen
  String get transactionHistory => translate('transaction_history');
  String get filter => translate('filter');
  String get all => translate('all');
  String get search => translate('search');
  String get selected => translate('selected');
  String get records => translate('records');
  String get amount => translate('amount');
  String get date => translate('date');
  String get edit => translate('edit');
  String get delete => translate('delete');
  String get loadFailed => translate('load_failed');
  String get retry => translate('retry');

  // Add transaction
  String get addList => translate('add_list');
  String get moneyList => translate('money_list');
  String get moneyPosition => translate('money_position');
  String get category => translate('category');
  String get save => translate('save');

  // Record detail
  String get group => translate('group');

  // Transfer
  String get transfer => translate('transfer');
  String get alternate => translate('alternate');
  String get anonymous => translate('anonymous');
  String get transferAmountNotEnough => translate('transfer_amount_not_enough');
  String get transferTo => translate('transfer_to');
  String get transferTitle => translate('transfer_title');
  String get transferRemaining => translate('transfer_remaining');
  String get transferMoney => translate('transfer_money');
  String get transferSuccess => translate('transfer_success');

  // Notebook
  String get notebook => translate('notebook');
  String get notesSubtitle => translate('notes_subtitle');
  String get add => translate('add');
  String get items => translate('items');
  String get notes => translate('notes');
  String get recordedOn => translate('recorded_on');
  String get confirmDelete => translate('confirm_delete');
  String get confirmDeleteNote => translate('confirm_delete_note');
  String get noteDeleted => translate('note_deleted');
  String get noRecord => translate('noRecord');
  String get addNotePrompt => translate('addNotePrompt');
  String get pin => translate('pin');
  String get unpin => translate('unpin');

  // Note editor
  String get addNote => translate('addNote');
  String get editNote => translate('edit_note');
  String get createNote => translate('create_note');
  String get saveChanges => translate('save_changes');
  String get noteColor => translate('note_color');
  String get title => translate('title');
  String get content => translate('content');
  String get enterTitle => translate('enter_title');
  String get enterNoteTitle => translate('enter_note_title');
  String get enterNoteContent => translate('enter_note_content');
  String get enterContent => translate('enter_content');
  String get note => translate('note');
  String get manageNotes => translate('manage_notes');
  String get latest => translate('latest');
  String get emptyNotes => translate('empty_notes');
  String get enterQuickNote => translate('enter_quick_note');

  // Note categories
  String get categoryAll => translate('category_all');
  String get categoryGeneral => translate('category_general');
  String get categoryFinance => translate('category_finance');
  String get categoryGoals => translate('category_goals');
  String get categoryFood => translate('category_food');
  String get categoryTransport => translate('category_transport');
  String get categoryShopping => translate('category_shopping');
  String get categoryEntertainment => translate('category_entertainment');
  String get categoryBills => translate('category_bills');

  // Settings
  String get settingsSubtitle => translate('settings_subtitle');
  String get generalSettings => translate('general_settings');
  String get scanSettings => translate('scan_settings');
  String get scanSettingsTitle => translate('scan_settings_title');
  String get scanNotification => translate('scan_notification');
  String get additionalSettings => translate('additional_settings');
  String get downloadData => translate('download_data');
  String get deleteData => translate('delete_data');
  String get advancedSettings => translate('advanced_settings');
  String get negativeAmount => translate('negative_amount');
  String get bankTransactionNotifications =>
      translate('bank_transaction_notifications');
  String get notificationsFromLogs => translate('notifications_from_logs');
  String get notifications => translate('notifications');
  String get noNotifications => translate('no_notifications');
  String get noLimit => translate('no_limit');
  String get importData => translate('import_data');
  String exportDataSuccessAt(String path) =>
      translate('export_data_success').replaceAll('{path}', path);
  String get exportFailed => translate('export_failed');
  String get confirmDeleteAllData => translate('confirm_delete_all_data');
  String get dataDeleted => translate('data_deleted');
  String get info => translate('info');
  String get close => translate('close');
  String get off => translate('off');
  String get manage => translate('manage');
  String get setSpendingLimits => translate('set_spending_limits');
  String get enableSpendingLimit => translate('enable_spending_limit');
  String get spendingLimitSubtitle => translate('spending_limit_subtitle');
  String get selectSpendingCategory => translate('select_spending_category');

  // Urgent items
  String get urgentItems => translate('urgent_items');
  String get bookmarkSaved => translate('bookmark_saved');
  String get noUrgentItems => translate('no_urgent_items');
  String get editUrgentItem => translate('edit_urgent_item');
  String get confirmDeleteUrgent => translate('confirm_delete_urgent');
  String get urgentItemDeleted => translate('urgent_item_deleted');
  String get confirmTransaction => translate('confirm_transaction');
  String get type => translate('type');

  // Slip scan
  String get scanImages => translate('scan_images');
  String get scanImagesInfo => translate('scan_images_info');
  String get scanNow => translate('scan_now');
  String get scanningInProgress => translate('scanning_in_progress');
  String get scanFinished => translate('scan_finished');
  String get showAll => translate('show_all');
  String get scanAutoSlip => translate('scan_auto_slip');
  String get scanPermissionRequired => translate('scan_permission_required');
  String get grantPermission => translate('grant_permission');
  String get scanUnsupported => translate('scan_unsupported');
  String get noScansFound => translate('no_scans_found');
  String get reviewSlip => translate('review_slip');
  String get dismissScan => translate('dismiss_scan');
  String get scanDismissed => translate('scan_dismissed');
  String get undo => translate('undo');
  String get statusConfirmed => translate('status_confirmed');
  String get statusReview => translate('status_review');
  String get statusFailed => translate('status_failed');
  String get statusNotSlip => translate('status_not_slip');
  String get direction => translate('direction');
  String get confidence => translate('confidence');
  String get bankDetected => translate('bank_detected');
  String get useAsTemplate => translate('use_as_template');
  String get templateSet => translate('template_set');
  String get templateCleared => translate('template_cleared');

  // Group settings
  String get icon => translate('icon');
  String get icons => translate('icons');
  String get brands => translate('brands');
  String get color => translate('color');
  String get enableSavingsGoal => translate('enable_savings_goal');
  String get savingsGoalAmount => translate('savings_goal_amount');
  String get noCategory => translate('no_category');
  String get addCategory => translate('add_category');
  String get avatar => translate('avatar');
  String get appImage => translate('app_image');
  String get uploadImage => translate('upload_image');
  String get chooseIcon => translate('choose_icon');
  String get chooseImage => translate('choose_image');

  // Popup
  String get thisIs => translate('this_is');
  String get outOfTotal => translate('out_of_total');
  String get target => translate('target');

  // Action feedback
  String get addedSuccess => translate('added_success');
  String get updatedSuccess => translate('updated_success');

  // General
  String get cancel => translate('cancel');
  String get confirm => translate('confirm');
  String get pleaseEnterAmount => translate('please_enter_amount');

  // Date & time
  String get selectDateTime => translate('select_date_time');
  String get time => translate('time');

  // Month abbreviations
  String get monthJan => translate('month_jan');
  String get monthFeb => translate('month_feb');
  String get monthMar => translate('month_mar');
  String get monthApr => translate('month_apr');
  String get monthMay => translate('month_may');
  String get monthJun => translate('month_jun');
  String get monthJul => translate('month_jul');
  String get monthAug => translate('month_aug');
  String get monthSep => translate('month_sep');
  String get monthOct => translate('month_oct');
  String get monthNov => translate('month_nov');
  String get monthDec => translate('month_dec');

  // Onboarding
  String get welcomeTitle => translate('welcome_title');
  String get welcomeSubtitle => translate('welcome_subtitle');
  String get next => translate('next');
  String get selectCurrency => translate('select_currency');
  String get start => translate('start');
  String get selectLanguage => translate('select_language');
  String get currencyBahtDisplay => translate('currency_baht_display');
  String get currencyDollarDisplay => translate('currency_dollar_display');
  String get currencyYuanDisplay => translate('currency_yuan_display');

  // Privacy policy
  String get privacyPolicy => translate('privacy_policy');
  String get privacyPolicyTitle => translate('privacy_policy_title');
  String get privacyPolicyContent => translate('privacy_policy_content');
  String get privacyPolicyClose => translate('privacy_policy_close');
}
