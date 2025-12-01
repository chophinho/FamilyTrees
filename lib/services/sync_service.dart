// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import '../models/family_member.dart';
// import '../database/memberHelper.dart';

// class SyncService {
//   static final SyncService instance = SyncService._init();
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final MemberHelper _localDb = MemberHelper.instance;

//   bool _isSyncing = false; // ⬅️ Tránh sync nhiều lần cùng lúc

//   SyncService._init();

//   CollectionReference _getMembersCollection(String userId) {
//     return _firestore.collection('users').doc(userId).collection('members');
//   }

//   // Kiểm tra kết nối internet
//   Future<bool> hasInternet() async {
//     try {
//       var connectivityResult = await Connectivity().checkConnectivity();
//       return connectivityResult != ConnectivityResult.none;
//     } catch (e) {
//       return false;
//     }
//   }

//   // Đồng bộ từ local lên Firestore
//   Future<void> syncToCloud(String userId) async {
//     try {
//       final localMembers = await _localDb.getAllMembers();

//       for (var member in localMembers) {
//         if (member.id != null) {
//           await _getMembersCollection(userId).doc(member.id.toString()).set({
//             'name': member.name,
//             'age': member.age,
//             'gender': member.gender,
//             'avatarUrl': member.avatarUrl,
//             'address': member.address,
//             'contact': member.contact,
//             'notes': member.notes,
//             'born': member.born?.toIso8601String(),
//             'parentId': member.parentId,
//             'localId': member.id, // ⬅️ Lưu ID local để mapping
//             'updatedAt': FieldValue.serverTimestamp(),
//           }, SetOptions(merge: true));
//         }
//       }

//       print('✅ Sync lên cloud thành công: ${localMembers.length} members');
//     } catch (e) {
//       print('❌ Lỗi sync lên cloud: $e');
//       rethrow;
//     }
//   }

//   // Đồng bộ từ Firestore xuống local
//   Future<void> syncFromCloud(String userId) async {
//     try {
//       final snapshot = await _getMembersCollection(userId).get();

//       if (snapshot.docs.isEmpty) {
//         print('ℹ️ Cloud trống, giữ nguyên data local');
//         return;
//       }

//       // Lấy danh sách ID local hiện có
//       final localMembers = await _localDb.getAllMembers();
//       final localIds = localMembers.map((m) => m.id).toSet();

//       // Sync từng member từ cloud
//       for (var doc in snapshot.docs) {
//         final data = doc.data() as Map<String, dynamic>;
//         final localId = data['localId'] as int?;

//         final member = FamilyMember(
//           id: localId ?? int.tryParse(doc.id),
//           name: data['name'] ?? '',
//           age: data['age'] ?? 0,
//           gender: data['gender'] ?? 'Nam',
//           avatarUrl: data['avatarUrl'] ?? '',
//           address: data['address'] ?? '',
//           contact: data['contact'] ?? '',
//           notes: data['notes'] ?? '',
//           born: data['born'] != null ? DateTime.parse(data['born']) : null,
//           parentId: data['parentId'],
//         );

//         // Nếu member đã có trong local thì update, không thì insert
//         if (localId != null && localIds.contains(localId)) {
//           await _localDb.updateMember(member);
//           print('🔄 Updated member: ${member.name}');
//         } else {
//           await _localDb.insertMember(member);
//           print('➕ Added member: ${member.name}');
//         }
//       }

//       print('✅ Sync từ cloud thành công: ${snapshot.docs.length} members');
//     } catch (e) {
//       print('❌ Lỗi sync từ cloud: $e');
//       rethrow;
//     }
//   }

//   // ⬅️ Đồng bộ thông minh: merge data từ cả 2 phía
//   Future<void> smartSync(String userId) async {
//     if (_isSyncing) {
//       print('⚠️ Đang sync, vui lòng đợi...');
//       return;
//     }

//     _isSyncing = true;

//     try {
//       // Kiểm tra internet
//       if (!await hasInternet()) {
//         print('⚠️ Không có internet, dùng data offline');
//         _isSyncing = false;
//         return;
//       }

//       print('🔄 Bắt đầu smart sync...');

//       // Lấy data từ cả 2 phía
//       final localMembers = await _localDb.getAllMembers();
//       final cloudSnapshot = await _getMembersCollection(userId).get();

//       // Nếu cloud trống, sync local lên cloud
//       if (cloudSnapshot.docs.isEmpty && localMembers.isNotEmpty) {
//         print('☁️ Cloud trống, đang upload data local...');
//         await syncToCloud(userId);
//         _isSyncing = false;
//         return;
//       }

//       // Nếu local trống, sync cloud xuống local
//       if (localMembers.isEmpty && cloudSnapshot.docs.isNotEmpty) {
//         print('📱 Local trống, đang download data cloud...');
//         await syncFromCloud(userId);
//         _isSyncing = false;
//         return;
//       }

//       // Cả 2 đều có data: sync 2 chiều
//       print('🔄 Đang merge data từ cả 2 phía...');
//       await syncToCloud(userId);
//       await syncFromCloud(userId);

//       _isSyncing = false;
//       print('✅ Smart sync hoàn tất!');
//     } catch (e) {
//       _isSyncing = false;
//       print('❌ Lỗi smart sync: $e');
//       rethrow;
//     }
//   }

//   // Auto sync khi có thay đổi
//   Future<void> autoSync(
//     String userId,
//     FamilyMember member,
//     String action,
//   ) async {
//     try {
//       if (!await hasInternet()) {
//         print('⚠️ Offline - sẽ sync sau');
//         return;
//       }

//       switch (action) {
//         case 'add':
//           await _getMembersCollection(userId).doc(member.id.toString()).set({
//             'name': member.name,
//             'age': member.age,
//             'gender': member.gender,
//             'avatarUrl': member.avatarUrl,
//             'address': member.address,
//             'contact': member.contact,
//             'notes': member.notes,
//             'born': member.born?.toIso8601String(),
//             'parentId': member.parentId,
//             'localId': member.id,
//             'createdAt': FieldValue.serverTimestamp(),
//             'updatedAt': FieldValue.serverTimestamp(),
//           });
//           print('✅ Added to cloud: ${member.name}');
//           break;

//         case 'update':
//           await _getMembersCollection(userId).doc(member.id.toString()).update({
//             'name': member.name,
//             'age': member.age,
//             'gender': member.gender,
//             'avatarUrl': member.avatarUrl,
//             'address': member.address,
//             'contact': member.contact,
//             'notes': member.notes,
//             'born': member.born?.toIso8601String(),
//             'parentId': member.parentId,
//             'updatedAt': FieldValue.serverTimestamp(),
//           });
//           print('✅ Updated on cloud: ${member.name}');
//           break;

//         case 'delete':
//           await _getMembersCollection(
//             userId,
//           ).doc(member.id.toString()).delete();
//           print('✅ Deleted from cloud: ${member.name}');
//           break;
//       }
//     } catch (e) {
//       print('❌ Lỗi auto sync: $e');
//       // Không throw error để không ảnh hưởng UX
//     }
//   }

//   // Đếm số member trên cloud
//   Future<int> getCloudMemberCount(String userId) async {
//     try {
//       final snapshot = await _getMembersCollection(userId).get();
//       return snapshot.docs.length;
//     } catch (e) {
//       return 0;
//     }
//   }
// }
