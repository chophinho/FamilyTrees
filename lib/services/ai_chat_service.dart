import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/family_member.dart';
import '../database/memberHelper.dart';
import 'rag_service.dart';

class AIChatService {
  static final AIChatService instance = AIChatService._init();
  AIChatService._init();

  // ⚠️ QUAN TRỌNG: Thay bằng API key của bạn từ https://ai.google.dev/
  static const String _apiKey = 'AIzaSyDjfOzcGqQyx5TaNJHdrqkRzcabugZbXBw';

  late final GenerativeModel _model;
  final RAGService _ragService = RAGService.instance;
  bool _isInitialized = false;

  void initialize() {
    if (_isInitialized) return;
    _model = GenerativeModel(
      model: 'gemini-2.0-flash', // Mod el miễn phí
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 1000,
      ),
    );
    _isInitialized = true;
  }

  // Tạo context từ danh sách members
  String _buildFamilyContext(List<FamilyMember> members) {
    if (members.isEmpty) return 'Chưa có thành viên nào trong gia đình.';

    final buffer = StringBuffer();
    buffer.writeln('THÔNG TIN GIA PHẢ:');
    buffer.writeln('Tổng số thành viên: ${members.length}');
    buffer.writeln('\nDANH SÁCH THÀNH VIÊN:');

    for (var member in members) {
      buffer.writeln('\n--- Thành viên ---');
      buffer.writeln('ID: ${member.memberId}');
      buffer.writeln('Tên: ${member.name}');
      buffer.writeln('Tuổi: ${member.age ?? "Chưa rõ"}');
      buffer.writeln('Giới tính: ${member.gender ?? "Chưa rõ"}');

      // Quan hệ cha mẹ
      if (member.parentId != null) {
        final parent = members.firstWhere(
          (m) => m.memberId == member.parentId,
          orElse: () => member,
        );
        if (parent.memberId != member.memberId) {
          buffer.writeln('Cha/Mẹ: ${parent.name}');
        }
      }

      // Quan hệ vợ chồng
      if (member.spouseId != null) {
        final spouse = members.firstWhere(
          (m) => m.memberId == member.spouseId,
          orElse: () => member,
        );
        if (spouse.memberId != member.memberId) {
          buffer.writeln('Vợ/Chồng: ${spouse.name}');
        }
      }

      // Con cái
      final children = members
          .where((m) => m.parentId == member.memberId)
          .toList();
      if (children.isNotEmpty) {
        buffer.writeln('Con cái: ${children.map((c) => c.name).join(", ")}');
      }

      // Ngày sinh
      if (member.bornDate != null) {
        buffer.writeln('Ngày sinh: ${member.bornDate}');
      }

      // Trạng thái
      if (member.isDead == 1) {
        buffer.writeln('Đã mất: ${member.deadDate ?? "Chưa rõ ngày"}');
      }
    }

    return buffer.toString();
  }

  // Gửi tin nhắn và nhận phản hồi
  //   Future<String> sendMessage(String userMessage, String userId) async {
  //     try {
  //       // Lấy thông tin gia đình từ database
  //       final members = await MemberHelper.instance.getAllMembersByUser(userId);

  //       // Tạo context
  //       final familyContext = _buildFamilyContext(members);

  //       // Tạo prompt với context
  //       final prompt =
  //           '''
  // Bạn là trợ lý AI chuyên về gia phả và quan hệ gia đình Việt Nam.

  // $familyContext

  // NHIỆM VỤ:
  // - Trả lời câu hỏi của người dùng về gia đình dựa trên thông tin trên
  // - Sử dụng cách xưng hô Việt Nam chuẩn xác (bố, mẹ, con, cháu, anh, chị, em, ông, bà...)
  // - Nếu hỏi về quan hệ giữa 2 người, hãy giải thích cả 2 chiều xưng hô
  // - Nếu không tìm thấy thông tin, hãy nói rõ và đề xuất cách thêm thông tin
  // - Trả lời ngắn gọn, súc tích, thân thiện
  // - Luôn dùng tiếng Việt

  // CÂU HỎI CỦA NGƯỜI DÙNG:
  // $userMessage
  // ''';

  //       // Gọi API Gemini
  //       final content = [Content.text(prompt)];
  //       final response = await _model.generateContent(content);

  //       if (response.text == null || response.text!.isEmpty) {
  //         return 'Xin lỗi, tôi không thể trả lời câu hỏi này. Vui lòng thử lại.';
  //       }

  //       return response.text!;
  //     } catch (e) {
  //       print('❌ Lỗi AI Chat: $e');
  //       return 'Đã xảy ra lỗi khi xử lý câu hỏi của bạn. Vui lòng kiểm tra kết nối mạng và thử lại.';
  //     }
  //   }

  //   // Gợi ý câu hỏi
  //   List<String> getSuggestedQuestions() {
  //     return [
  //       'Gia đình có bao nhiêu thành viên?',
  //       'Ai là người lớn tuổi nhất?',
  //       'Liệt kê tất cả con cháu của [Tên]',
  //       '[Tên A] là ai của [Tên B]?',
  //       'Ai sinh vào tháng này?',
  //       'Có bao nhiêu người nam/nữ?',
  //       'Tuổi trung bình của gia đình?',
  //       'Ai đã kết hôn?',
  //     ];
  //   }

  //   // Validate API key
  //   // bool isApiKeyValid() {
  //   //   return _apiKey.isNotEmpty &&
  //   //       _apiKey != 'AIzaSyDjfOzcGqQyx5TaNJHdrqkRzcabugZbXBw' &&
  //   //       _apiKey.length > 20;
  //   // }
  Future<String> sendMessage(String userMessage, String userId) async {
    try {
      print('\n========== AI CHAT WITH RAG ==========');
      print('📝 User message: $userMessage');
      print('👤 User ID: $userId');

      final retrievalResult = await _ragService.retrieveRelevantMembers(
        query: userMessage,
        userId: userId,
      );

      print('🎯 Intent detected: ${retrievalResult.intent.name}');
      print('👥 Retrieved ${retrievalResult.members.length} members');
      print('📅 Retrieved ${retrievalResult.events.length} events');

      final compactContext = _ragService.buildCompactContext(retrievalResult);

      print('📦 Context size: ${compactContext.length} chars');
      print('💾 Token estimate: ~${compactContext.length ~/ 4} tokens');

      final prompt =
          '''
Bạn là chuyên gia gia phả Việt Nam. Phân tích CHÍNH XÁC dựa trên dữ liệu sau:

$compactContext

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
QUY TẮC PHÂN TÍCH QUAN HỆ (ĐỌC KỸ):
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

1️⃣ QUAN HỆ CƠ BẢN:
   • ParentId + Giới tính Nam = Cha
   • ParentId + Giới tính Nữ = Mẹ
   • Cùng ParentId = Anh/Chị/Em ruột (so sánh tuổi)
   • SpouseId = Vợ/Chồng

2️⃣ ÔNG BÀ - CHÁU:
   • Cha của Cha = Ông nội
   • Mẹ của Cha = Bà nội
   • Cha của Mẹ = Ông ngoại
   • Mẹ của Mẹ = Bà ngoại
   • Con của Con = Cháu

3️⃣ CÔ - DÌ - CHÚ - BÁC - CẬU:
   
   BÊN NỘI (anh/em của Cha):
   • Anh trai của Cha = Bác trai
   • Em trai của Cha = Chú
   • Chị/Em gái của Cha = Cô
   
   BÊN NGOẠI (anh/em của Mẹ):
   • Anh/Em trai của Mẹ = Cậu
   • Chị/Em gái của Mẹ = Dì

4️⃣ VỢ/CHỒNG CỦA HỌ HÀNG:
   • Vợ của Chú = Thím
   • Vợ của Cậu = Mợ
   • Chồng của Cô/Dì = Dượng
   • Vợ/Chồng của Bác = Bác

5️⃣ ANH CHỊ EM HỌ:
   • Con của (Chú/Bác/Cô) = Em/Anh/Chị họ (họ nội)
   • Con của (Cậu/Dì) = Em/Anh/Chị họ (họ ngoại)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
CÁCH TRẢ LỜI:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ CHỈ dùng thông tin từ "THÀNH VIÊN LIÊN QUAN" ở trên
✅ Khi hỏi "A là gì của B?", trả lời CẢ HAI CHIỀU:
   - A gọi B là: ...
   - B gọi A là: ...
✅ Giải thích ngắn gọn, dễ hiểu
✅ Nếu thiếu dữ liệu (không có giới tính, tuổi, parentId), nói rõ
✅ LUÔN dùng tiếng Việt

❌ KHÔNG tự suy luận thông tin không có
❌ KHÔNG dùng kiến thức chung nếu dữ liệu không đủ

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$userMessage

LƯU Ý: Chỉ dùng thông tin từ phần "THÔNG TIN LIÊN QUAN" bên trên. Không thêm thông tin từ kiến thức chung.
''';

      print('🤖 Calling Gemini API with optimized context...');
      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      print('✅ Response received');
      print('========== END ==========\n');

      if (response.text == null || response.text!.isEmpty) {
        return 'Xin lỗi, tôi không thể trả lời câu hỏi này. Vui lòng thử lại.';
      }

      return response.text!;
    } catch (e) {
      print('❌ Lỗi AI Chat: $e');
      print('❌ Error type: ${e.runtimeType}');

      if (e.toString().contains('API key')) {
        return 'Lỗi API Key. Vui lòng kiểm tra lại API key trong file ai_chat_service.dart';
      } else if (e.toString().contains('quota')) {
        return 'Đã hết quota API. Vui lòng đợi 1 phút hoặc kiểm tra tại ai.google.dev';
      } else if (e.toString().contains('network')) {
        return 'Lỗi kết nối mạng. Vui lòng kiểm tra internet và thử lại.';
      }

      return 'Đã xảy ra lỗi: $e';
    }
  }

  List<String> getSuggestedQuestions() {
    return [
      'Gia đình có bao nhiêu thành viên?',
      'Ai là người lớn tuổi nhất?',
      'Liệt kê tất cả con cháu của [Tên]',
      '[Tên A] là ai của [Tên B]?',
      'Ai sinh vào tháng này?',
      'Có bao nhiêu người nam/nữ?',
      'Tuổi trung bình của gia đình?',
      'Ai đã kết hôn?',
    ];
  }

  // Validate API key
  // bool isApiKeyValid() {
  //   return _apiKey.isNotEmpty &&
  //          _apiKey != 'YOUR_GEMINI_API_KEY_HERE' &&
  //          _apiKey.length > 20;
  // }
}
