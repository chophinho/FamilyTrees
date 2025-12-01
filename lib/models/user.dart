class User {
  final String userId;
  final String taiKhoan;
  final String matKhau;
  final int createdAt;
  final int updatedAt;
  final int? lastSyncedAt;
  final int isDeleted;

  User({
    required this.userId,
    required this.taiKhoan,
    required this.matKhau,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
    this.isDeleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'tai_khoan': taiKhoan,
      'mat_khau': matKhau,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'last_synced_at': lastSyncedAt,
      'is_deleted': isDeleted,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['user_id'] as String,
      taiKhoan: map['tai_khoan'] as String,
      matKhau: map['mat_khau'] as String,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
      lastSyncedAt: map['last_synced_at'] as int?,
      isDeleted: map['is_deleted'] as int? ?? 0,
    );
  }

  User copyWith({
    String? userId,
    String? taiKhoan,
    String? matKhau,
    int? createdAt,
    int? updatedAt,
    int? lastSyncedAt,
    int? isDeleted,
  }) {
    return User(
      userId: userId ?? this.userId,
      taiKhoan: taiKhoan ?? this.taiKhoan,
      matKhau: matKhau ?? this.matKhau,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'User(userId: $userId, taiKhoan: $taiKhoan, createdAt: $createdAt)';
  }
}
