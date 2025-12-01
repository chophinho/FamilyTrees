import '../models/family_member.dart';
import '../models/event.dart';
import '../database/memberHelper.dart';
import '../database/eventHelper.dart';

class RAGService {
  static final RAGService instance = RAGService._init();
  RAGService._init();

  // =========================
  // Utility: safe firstWhere
  // =========================
  FamilyMember? _safeFirstWhere(
    List<FamilyMember> list,
    bool Function(FamilyMember) test,
  ) {
    for (var item in list) {
      if (test(item)) return item;
    }
    return null;
  }

  // =========================
  // Helper functions
  // =========================
  FamilyMember? getParent(FamilyMember member, List<FamilyMember> allMembers) {
    if (member.parentId == null) return null;
    return _safeFirstWhere(allMembers, (m) => m.memberId == member.parentId);
  }

  FamilyMember? getSpouse(FamilyMember member, List<FamilyMember> allMembers) {
    if (member.spouseId == null) return null;
    return _safeFirstWhere(allMembers, (m) => m.memberId == member.spouseId);
  }

  List<FamilyMember> getChildren(
    FamilyMember member,
    List<FamilyMember> allMembers,
  ) {
    return allMembers.where((m) => m.parentId == member.memberId).toList();
  }

  List<FamilyMember> getSiblings(
    FamilyMember member,
    List<FamilyMember> allMembers,
  ) {
    if (member.parentId == null) return [];
    return allMembers
        .where(
          (m) => m.parentId == member.parentId && m.memberId != member.memberId,
        )
        .toList();
  }

  FamilyMember? getGrandparent(
    FamilyMember member,
    List<FamilyMember> allMembers,
  ) {
    final parent = getParent(member, allMembers);
    if (parent == null) return null;
    return getParent(parent, allMembers);
  }

  List<FamilyMember> getGrandchildren(
    FamilyMember member,
    List<FamilyMember> allMembers,
  ) {
    final children = getChildren(member, allMembers);
    final grandchildren = <FamilyMember>[];
    for (var c in children) {
      grandchildren.addAll(getChildren(c, allMembers));
    }
    return grandchildren;
  }

  List<FamilyMember> getCousins(
    FamilyMember member,
    List<FamilyMember> allMembers,
  ) {
    final parent = getParent(member, allMembers);
    if (parent == null) return [];
    final unclesAunts = getSiblings(parent, allMembers);
    final cousins = <FamilyMember>[];
    for (var ua in unclesAunts) {
      cousins.addAll(getChildren(ua, allMembers));
    }
    return cousins;
  }

  // =========================
  // Parse câu hỏi để tìm tên người
  // =========================
  List<String> _extractNames(String query) {
    final names = <String>[];

    // Remove common words
    final stopWords = [
      'là',
      'ai',
      'của',
      'có',
      'bao',
      'nhiêu',
      'thành',
      'viên',
      'cho',
      'tôi',
      'biết',
      'liệt',
      'kê',
      'tất',
      'cả',
      'con',
      'cháu',
      'người',
      'gia',
      'đình',
      'trong',
      'vào',
      'và',
      'với',
      'để',
    ];

    final originalWords = query.split(RegExp(r'\s+'));
    for (var word in originalWords) {
      if (word.isEmpty) continue;

      final first = word[0];
      if (first == first.toUpperCase() &&
          !stopWords.contains(word.toLowerCase())) {
        final cleaned = word.replaceAll(RegExp(r'[^\wÀ-ỿ-]'), '');
        if (cleaned.isNotEmpty) names.add(cleaned);
      }
    }

    return names;
  }

  // =========================
  // Phân tích intent của câu hỏi
  // =========================
  QueryIntent _analyzeIntent(String query) {
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('là ai của') ||
        lowerQuery.contains('quan hệ') ||
        lowerQuery.contains('gọi') ||
        lowerQuery.contains('xưng hô') ||
        lowerQuery.contains('gọi là') ||
        lowerQuery.contains('là gì của')) {
      return QueryIntent.relationship;
    }

    if ((lowerQuery.contains('con') || lowerQuery.contains('cháu')) &&
        (lowerQuery.contains('của') ||
            lowerQuery.contains('của tôi') ||
            lowerQuery.contains('của '))) {
      return QueryIntent.descendants;
    }

    if (lowerQuery.contains('thông tin') ||
        lowerQuery.contains('chi tiết') ||
        lowerQuery.contains('về ')) {
      return QueryIntent.personInfo;
    }

    if (lowerQuery.contains('bao nhiêu') ||
        lowerQuery.contains('tổng') ||
        lowerQuery.contains('đếm') ||
        lowerQuery.contains('số')) {
      return QueryIntent.statistics;
    }

    if (lowerQuery.contains('sinh nhật') ||
        lowerQuery.contains('ngày sinh') ||
        lowerQuery.contains('tháng') ||
        lowerQuery.contains('sự kiện')) {
      return QueryIntent.events;
    }

    if (lowerQuery.contains('tìm') ||
        (lowerQuery.contains('ai') && lowerQuery.contains('?'))) {
      return QueryIntent.search;
    }

    return QueryIntent.general;
  }

  // =========================
  // RETRIEVAL: Tìm kiếm members liên quan
  // =========================
  Future<RetrievalResult> retrieveRelevantMembers({
    required String query,
    required String userId,
  }) async {
    print('\n🔍 RAG RETRIEVAL START');
    print('📝 Query: $query');

    final memberHelper = MemberHelper.instance;
    final eventHelper = EventHelper.instance;

    final intent = _analyzeIntent(query);
    print('🎯 Intent: ${intent.name}');

    final names = _extractNames(query);
    print('👤 Names found: $names');

    final relevantMembers = <FamilyMember>[];
    final relevantEvents = <Event>[];
    final metadata = <String, dynamic>{};

    final allMembers = await memberHelper.getAllMembersByUser(userId);
    print('👥 Total members in DB: ${allMembers.length}');

    switch (intent) {
      case QueryIntent.relationship:
        {
          final matchedMembers = <FamilyMember>[];
          for (var name in names) {
            final m = _findMemberByName(allMembers, name);
            if (m != null) matchedMembers.add(m);
          }

          if (matchedMembers.isEmpty) {
            break;
          }

          relevantMembers.addAll(matchedMembers);

          for (var m in matchedMembers) {
            final parent = getParent(m, allMembers);
            if (parent != null) relevantMembers.add(parent);

            final spouse = getSpouse(m, allMembers);
            if (spouse != null) relevantMembers.add(spouse);

            final children = getChildren(m, allMembers);
            relevantMembers.addAll(children);

            if (parent != null) {
              final parentSpouse = getSpouse(parent, allMembers);
              if (parentSpouse != null) relevantMembers.add(parentSpouse);
            }
          }

          for (var m in matchedMembers) {
            final parent = getParent(m, allMembers);
            if (parent != null) {
              final grandparent = getParent(parent, allMembers);
              if (grandparent != null) relevantMembers.add(grandparent);
            }
          }

          final parentList = <FamilyMember>{};
          for (var m in matchedMembers) {
            final p = getParent(m, allMembers);
            if (p != null) parentList.add(p);
          }

          for (var parent in parentList) {
            final parentSiblings = getSiblings(parent, allMembers);
            relevantMembers.addAll(parentSiblings);

            for (var s in parentSiblings) {
              final sSpouse = getSpouse(s, allMembers);
              if (sSpouse != null) relevantMembers.add(sSpouse);
            }

            for (var s in parentSiblings) {
              final cousins = getChildren(s, allMembers);
              relevantMembers.addAll(cousins);
            }
          }

          if (matchedMembers.length > 1) {
            for (var m in matchedMembers) {
              final p = getParent(m, allMembers);
              if (p != null) {
                final gp = getParent(p, allMembers);
                if (gp != null) relevantMembers.add(gp);
              }
            }
          }

          break;
        }

      case QueryIntent.descendants:
        {
          if (names.isNotEmpty) {
            final rootMember = _findMemberByName(allMembers, names.first);
            if (rootMember != null) {
              relevantMembers.add(rootMember);
              _addAllDescendants(rootMember, allMembers, relevantMembers);
            }
          }
          break;
        }

      case QueryIntent.personInfo:
        {
          if (names.isNotEmpty) {
            final member = _findMemberByName(allMembers, names.first);
            if (member != null) {
              relevantMembers.add(member);

              final parent = getParent(member, allMembers);
              if (parent != null) relevantMembers.add(parent);

              final spouse = getSpouse(member, allMembers);
              if (spouse != null) relevantMembers.add(spouse);

              relevantEvents.addAll(
                await eventHelper.getEventsByMember(member.memberId),
              );
            }
          }
          break;
        }

      case QueryIntent.statistics:
        {
          metadata['totalMembers'] = allMembers.length;
          metadata['maleCount'] = allMembers
              .where((m) => m.gender == 'Nam')
              .length;
          metadata['femaleCount'] = allMembers
              .where((m) => m.gender == 'Nữ')
              .length;
          metadata['marriedCount'] = allMembers
              .where((m) => m.spouseId != null)
              .length;
          metadata['livingCount'] = allMembers
              .where((m) => m.isDead == 0)
              .length;
          metadata['deceasedCount'] = allMembers
              .where((m) => m.isDead == 1)
              .length;

          final ages = allMembers
              .where((m) => m.age != null)
              .map((m) => m.age!);
          if (ages.isNotEmpty) {
            metadata['avgAge'] = ages.reduce((a, b) => a + b) / ages.length;
          }
          break;
        }

      case QueryIntent.events:
        {
          if (query.contains('tháng')) {
            final monthMatch = RegExp(
              r'tháng\s+(\d+)',
            ).firstMatch(query.toLowerCase());
            if (monthMatch != null) {
              final month = int.parse(monthMatch.group(1)!);
              final year = DateTime.now().year;
              relevantEvents.addAll(
                await eventHelper.getEventsByMonth(userId, year, month),
              );

              for (var event in relevantEvents) {
                final member = _safeFirstWhere(
                  allMembers,
                  (m) => m.memberId == event.memberId,
                );
                if (member != null) relevantMembers.add(member);
              }
            }
          } else {
            relevantEvents.addAll(
              await eventHelper.getUpcomingEvents(userId, days: 30),
            );
          }
          break;
        }

      case QueryIntent.search:
      case QueryIntent.general:
        {
          if (names.isNotEmpty) {
            for (var name in names) {
              final results = await memberHelper.searchMembersByName(
                userId,
                name,
              );
              relevantMembers.addAll(results);
            }
          }

          if (relevantMembers.isEmpty) {
            relevantMembers.addAll(allMembers.take(10));
          }
          break;
        }
    }

    final uniqueMembers = <FamilyMember>[];
    final seen = <String>{};
    for (var m in relevantMembers) {
      if (m.memberId == null) continue;
      if (!seen.contains(m.memberId)) {
        uniqueMembers.add(m);
        seen.add(m.memberId!);
      }
    }

    print(
      '✅ Retrieved ${uniqueMembers.length} members, ${relevantEvents.length} events',
    );
    print('📊 Metadata: $metadata');

    return RetrievalResult(
      members: uniqueMembers,
      events: relevantEvents,
      metadata: metadata,
      intent: intent,
    );
  }

  // =========================
  // Helper: Find member by name (case-insensitive contains)
  // =========================
  FamilyMember? _findMemberByName(List<FamilyMember> members, String name) {
    try {
      return members.firstWhere(
        (m) => m.name.toLowerCase().contains(name.toLowerCase()),
      );
    } catch (e) {
      return null;
    }
  }

  // =========================
  // Helper: Add all descendants recursively
  // =========================
  void _addAllDescendants(
    FamilyMember root,
    List<FamilyMember> allMembers,
    List<FamilyMember> result,
  ) {
    final children = allMembers.where((m) => m.parentId == root.memberId);
    for (var child in children) {
      if (!result.contains(child)) {
        result.add(child);
        _addAllDescendants(child, allMembers, result);
      }
    }
  }

  // =========================
  // Build compact context from retrieval result
  // (including metadata ID/Parent/Spouse to help LLM)
  // =========================

  String buildCompactContext(RetrievalResult result) {
    final buffer = StringBuffer();

    if (result.metadata.isNotEmpty) {
      buffer.writeln('📊 THỐNG KÊ GIA ĐÌNH:');
      result.metadata.forEach((key, value) {
        buffer.writeln('- $key: $value');
      });
      buffer.writeln();
    }

    if (result.members.isNotEmpty) {
      buffer.writeln(
        '👥 THÀNH VIÊN LIÊN QUAN (${result.members.length} người):',
      );
      buffer.writeln(
        'LƯU Ý: ParentId luôn là CHA hoặc MẸ (kiểm tra giới tính để biết)',
      );
      buffer.writeln();

      for (var member in result.members) {
        buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
        buffer.writeln('👤 TÊN: ${member.name}');
        buffer.writeln('   ID: ${member.memberId}');
        buffer.writeln('   Giới tính: ${member.gender ?? "Chưa rõ"}');
        if (member.age != null) buffer.writeln('   Tuổi: ${member.age}');
        if (member.bornDate != null)
          buffer.writeln('   Ngày sinh: ${member.bornDate}');
        if (member.isDead == 1)
          buffer.writeln(
            '   ⚰️ Đã mất${member.deadDate != null ? " (${member.deadDate})" : ""}',
          );

        buffer.writeln();

        // QUAN HỆ GIA ĐÌNH:
        buffer.writeln('   📍 QUAN HỆ:');

        // 1. Cha/Mẹ (phân biệt rõ ràng)
        if (member.parentId != null) {
          final parent = _safeFirstWhere(
            result.members,
            (m) => m.memberId == member.parentId,
          );
          if (parent != null) {
            final parentRole = parent.gender == 'Nam'
                ? 'Cha'
                : parent.gender == 'Nữ'
                ? 'Mẹ'
                : 'Cha/Mẹ';
            buffer.writeln(
              '   ├─ $parentRole: ${parent.name} (ID: ${parent.memberId})',
            );
          } else {
            buffer.writeln(
              '   ├─ ParentId: ${member.parentId} (không có trong danh sách)',
            );
          }
        } else {
          buffer.writeln(
            '   ├─ Không có cha/mẹ trong hệ thống (có thể là thế hệ gốc)',
          );
        }

        // 2. Vợ/Chồng
        if (member.spouseId != null) {
          final spouse = _safeFirstWhere(
            result.members,
            (m) => m.memberId == member.spouseId,
          );
          if (spouse != null) {
            final spouseRole = spouse.gender == 'Nam'
                ? 'Chồng'
                : spouse.gender == 'Nữ'
                ? 'Vợ'
                : 'Vợ/Chồng';
            buffer.writeln(
              '   ├─ $spouseRole: ${spouse.name} (ID: ${spouse.memberId})',
            );
          }
        }

        // 3. Con cái
        final children = result.members
            .where((m) => m.parentId == member.memberId)
            .toList();
        if (children.isNotEmpty) {
          buffer.writeln('   ├─ Con cái (${children.length} người):');
          for (var child in children) {
            final childGender = child.gender == 'Nam'
                ? '♂️'
                : child.gender == 'Nữ'
                ? '♀️'
                : '👤';
            buffer.writeln(
              '   │  • $childGender ${child.name} (${child.age ?? "?"}t, ID: ${child.memberId})',
            );
          }
        }

        // 4. Anh/Chị/Em ruột
        if (member.parentId != null) {
          final siblings = result.members
              .where(
                (m) =>
                    m.parentId == member.parentId &&
                    m.memberId != member.memberId,
              )
              .toList();

          if (siblings.isNotEmpty) {
            buffer.writeln('   └─ Anh/Chị/Em ruột (${siblings.length} người):');
            for (var sib in siblings) {
              final sibGender = sib.gender == 'Nam'
                  ? '♂️'
                  : sib.gender == 'Nữ'
                  ? '♀️'
                  : '👤';

              // So sánh tuổi để xác định anh/chị/em
              String relation = '?';
              if (member.age != null && sib.age != null) {
                if (sib.age! > member.age!) {
                  relation = sib.gender == 'Nam' ? 'Anh' : 'Chị';
                } else {
                  relation = 'Em';
                }
              }

              buffer.writeln(
                '   │  • $sibGender ${sib.name} ($relation, ${sib.age ?? "?"}t, ID: ${sib.memberId})',
              );
            }
          }
        }

        buffer.writeln();
      }
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln();
    }

    if (result.events.isNotEmpty) {
      buffer.writeln('📅 SỰ KIỆN LIÊN QUAN (${result.events.length} sự kiện):');
      for (var event in result.events) {
        buffer.writeln('• ${event.title} - ${event.date}');
        if (event.note != null) buffer.writeln('  Ghi chú: ${event.note}');
      }
    }

    return buffer.toString();
  }
}

// Query Intent Enum
enum QueryIntent {
  relationship,
  descendants,
  personInfo,
  statistics,
  events,
  search,
  general,
}

class RetrievalResult {
  final List<FamilyMember> members;
  final List<Event> events;
  final Map<String, dynamic> metadata;
  final QueryIntent intent;

  RetrievalResult({
    required this.members,
    required this.events,
    required this.metadata,
    required this.intent,
  });
}
