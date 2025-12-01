class FamilyMember {
  final String memberId;
  final String userId;
  final String name;
  final int? age;
  final String? gender;
  final String? address;
  final String? avatarUrl;
  final String? contact;
  final String? notes;
  final String? parentId;
  final String? spouseId;
  final String? bornDate;
  final int isDead;
  final String? deadDate;
  final int createdAt;
  final int updatedAt;
  final int? lastSyncedAt;
  final int isDeleted;

  FamilyMember({
    required this.memberId,
    required this.userId,
    required this.name,
    this.age,
    this.gender,
    this.address,
    this.avatarUrl,
    this.contact,
    this.notes,
    this.parentId,
    this.spouseId,
    this.bornDate,
    this.isDead = 0,
    this.deadDate,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncedAt,
    this.isDeleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'member_id': memberId,
      'user_id': userId,
      'name': name,
      'age': age,
      'gender': gender,
      'address': address,
      'avatar_url': avatarUrl,
      'contact': contact,
      'notes': notes,
      'parent_id': parentId,
      'spouse_id': spouseId,
      'born_date': bornDate,
      'is_dead': isDead,
      'dead_date': deadDate,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'last_synced_at': lastSyncedAt,
      'is_deleted': isDeleted,
    };
  }

  factory FamilyMember.fromMap(Map<String, dynamic> map) {
    return FamilyMember(
      memberId: map['member_id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      age: map['age'] as int?,
      gender: map['gender'] as String?,
      address: map['address'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      contact: map['contact'] as String?,
      notes: map['notes'] as String?,
      parentId: map['parent_id'] as String?,
      spouseId: map['spouse_id'] as String?,
      bornDate: map['born_date'] as String?,
      isDead: map['is_dead'] as int? ?? 0,
      deadDate: map['dead_date'] as String?,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
      lastSyncedAt: map['last_synced_at'] as int?,
      isDeleted: map['is_deleted'] as int? ?? 0,
    );
  }

  FamilyMember copyWith({
    String? memberId,
    String? userId,
    String? name,
    int? age,
    String? gender,
    String? address,
    String? avatarUrl,
    String? contact,
    String? notes,
    String? parentId,
    String? spouseId,
    String? bornDate,
    int? isDead,
    String? deadDate,
    int? createdAt,
    int? updatedAt,
    int? lastSyncedAt,
    int? isDeleted,
  }) {
    return FamilyMember(
      memberId: memberId ?? this.memberId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      contact: contact ?? this.contact,
      notes: notes ?? this.notes,
      parentId: parentId ?? this.parentId,
      spouseId: spouseId ?? this.spouseId,
      bornDate: bornDate ?? this.bornDate,
      isDead: isDead ?? this.isDead,
      deadDate: deadDate ?? this.deadDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  String toString() {
    return 'FamilyMember(memberId: $memberId, name: $name, age: $age, isDead: $isDead)';
  }
}
