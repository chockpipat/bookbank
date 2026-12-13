// ────────── MyData ──────────
class MyData {
  MyData({
    this.id,
    required this.amount,
    required this.moneyList,
    required this.moneyType,
    required this.moneyGroup,
    this.date,
    this.title,
    this.source,
    this.slipScanId,
    this.occurredAt,
  });

  int? id;
  num amount;
  String moneyList;
  String moneyType;
  String moneyGroup;
  String? date;
  String? title;
  String? source;
  int? slipScanId;
  String? occurredAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'moneyList': moneyList,
      'moneyType': moneyType,
      'moneyGroup': moneyGroup,
      'date': date,
      'title': title,
      'source': source,
      'slipScanId': slipScanId,
      'occurredAt': occurredAt,
    };
  }

  factory MyData.fromMap(Map<String, dynamic> map) {
    return MyData(
      id: map['id'] as int?,
      amount: (map['amount'] as num?) ?? 0,
      moneyList: (map['moneyList'] as String?) ?? '',
      moneyType: (map['moneyType'] as String?) ?? '',
      moneyGroup: (map['moneyGroup'] as String?) ?? '',
      date: map['date'] as String?,
      title: map['title'] as String?,
      source: map['source'] as String?,
      slipScanId: map['slipScanId'] as int?,
      occurredAt: map['occurredAt'] as String?,
    );
  }
}

// ────────── GroupSettings ──────────
class GroupSettings {
  GroupSettings({
    this.id,
    required this.groupId,
    required this.groupName,
    required this.iconCodePoint,
    required this.colorValue,
    required this.savingsGoalEnabled,
    this.savingsGoalAmount = 0,
  });

  int? id;
  String groupId;
  String groupName;
  int iconCodePoint;
  int colorValue;
  bool savingsGoalEnabled;
  double savingsGoalAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'groupName': groupName,
      'iconCodePoint': iconCodePoint,
      'colorValue': colorValue,
      'savingsGoalEnabled': savingsGoalEnabled ? 1 : 0,
      'savingsGoalAmount': savingsGoalAmount,
    };
  }

  factory GroupSettings.fromMap(Map<String, dynamic> map) {
    return GroupSettings(
      id: map['id'] as int?,
      groupId: (map['groupId'] as String?) ?? '',
      groupName: (map['groupName'] as String?) ?? '',
      iconCodePoint: (map['iconCodePoint'] as int?) ?? 0,
      colorValue: (map['colorValue'] as int?) ?? 0,
      savingsGoalEnabled: (map['savingsGoalEnabled'] as int?) == 1,
      savingsGoalAmount: (map['savingsGoalAmount'] as num?)?.toDouble() ?? 0,
    );
  }
}

// ────────── QuickNote ──────────
class QuickNote {
  QuickNote({this.id, required this.note, this.sortOrder = 0, this.icon});

  int? id;
  String note;
  int sortOrder;
  String? icon;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'note': note,
      'sortOrder': sortOrder,
      'icon': icon,
    };
  }

  factory QuickNote.fromMap(Map<String, dynamic> map) {
    return QuickNote(
      id: map['id'] as int?,
      note: (map['note'] as String?) ?? '',
      sortOrder: (map['sortOrder'] as int?) ?? 0,
      icon: map['icon'] as String?,
    );
  }
}

// ────────── NoteModel ──────────
class NoteModel {
  NoteModel({
    this.id,
    required this.title,
    required this.content,
    required this.colorValue,
    required this.date,
    this.category = 'General',
    this.isPinned = false,
  });

  int? id;
  String title;
  String content;
  int colorValue;
  String date;
  String category;
  bool isPinned;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'colorValue': colorValue,
      'date': date,
      'category': category,
      'isPinned': isPinned ? 1 : 0,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      content: (map['content'] as String?) ?? '',
      colorValue: (map['colorValue'] as int?) ?? 0xFF2196F3,
      date: (map['date'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'General',
      isPinned: (map['isPinned'] as int?) == 1,
    );
  }

  NoteModel copyWith({
    int? id,
    String? title,
    String? content,
    int? colorValue,
    String? date,
    String? category,
    bool? isPinned,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      colorValue: colorValue ?? this.colorValue,
      date: date ?? this.date,
      category: category ?? this.category,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}

// ────────── SlipScan ──────────
class SlipScan {
  SlipScan({
    this.id,
    required this.mediaStoreId,
    required this.contentUri,
    required this.fingerprint,
    this.generationAdded,
    this.status = 'pending',
    this.amount,
    this.direction,
    this.dateTime,
    this.bank,
    this.confidence = 0,
    this.ocrText,
    this.imagePath,
    this.transactionId,
    this.error,
    this.createdAt,
    this.updatedAt,
  });

  int? id;
  String mediaStoreId;
  String contentUri;
  String fingerprint;
  int? generationAdded;
  String status;
  num? amount;
  String? direction;
  String? dateTime;
  String? bank;
  double confidence;
  String? ocrText;
  String? imagePath;
  int? transactionId;
  String? error;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mediaStoreId': mediaStoreId,
      'contentUri': contentUri,
      'fingerprint': fingerprint,
      'generationAdded': generationAdded,
      'status': status,
      'amount': amount,
      'direction': direction,
      'dateTime': dateTime,
      'bank': bank,
      'confidence': confidence,
      'ocrText': ocrText,
      'imagePath': imagePath,
      'transactionId': transactionId,
      'error': error,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory SlipScan.fromMap(Map<String, dynamic> map) {
    return SlipScan(
      id: map['id'] as int?,
      mediaStoreId: (map['mediaStoreId'] as String?) ?? '',
      contentUri: (map['contentUri'] as String?) ?? '',
      fingerprint: (map['fingerprint'] as String?) ?? '',
      generationAdded: map['generationAdded'] as int?,
      status: (map['status'] as String?) ?? 'pending',
      amount: map['amount'] as num?,
      direction: map['direction'] as String?,
      dateTime: map['dateTime'] as String?,
      bank: map['bank'] as String?,
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0,
      ocrText: map['ocrText'] as String?,
      imagePath: map['imagePath'] as String?,
      transactionId: map['transactionId'] as int?,
      error: map['error'] as String?,
      createdAt: map['createdAt'] as String?,
      updatedAt: map['updatedAt'] as String?,
    );
  }

  SlipScan copyWith({
    int? id,
    String? mediaStoreId,
    String? contentUri,
    String? fingerprint,
    int? generationAdded,
    String? status,
    num? amount,
    String? direction,
    String? dateTime,
    String? bank,
    double? confidence,
    String? ocrText,
    String? imagePath,
    int? transactionId,
    String? error,
    String? createdAt,
    String? updatedAt,
  }) {
    return SlipScan(
      id: id ?? this.id,
      mediaStoreId: mediaStoreId ?? this.mediaStoreId,
      contentUri: contentUri ?? this.contentUri,
      fingerprint: fingerprint ?? this.fingerprint,
      generationAdded: generationAdded ?? this.generationAdded,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      dateTime: dateTime ?? this.dateTime,
      bank: bank ?? this.bank,
      confidence: confidence ?? this.confidence,
      ocrText: ocrText ?? this.ocrText,
      imagePath: imagePath ?? this.imagePath,
      transactionId: transactionId ?? this.transactionId,
      error: error ?? this.error,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
