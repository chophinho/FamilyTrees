// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:google_generative_ai/google_generative_ai.dart';

// void main() async {
//   const apiKey = 'AIzaSyDjfOzcGqQyx5TaNJHdrqkRzcabugZbXBw';

//   print("🔍 Testing: List Models (REST)...");
//   await listModels(apiKey);

//   print("\n===============================");
//   print("🧪 Testing generateContent...");
//   await testGenerate(apiKey);

//   print("\n===============================");
//   print("📡 Testing Streaming...");
//   await testStreaming(apiKey);
// }

// // =====================================================
// // 1. LIST MODELS (SDK không có → dùng HTTP REST)
// // =====================================================
// Future<void> listModels(String apiKey) async {
//   final url = Uri.parse(
//     "https://generativelanguage.googleapis.com/v1/models?key=$apiKey",
//   );

//   try {
//     final res = await http.get(url);

//     if (res.statusCode == 200) {
//       final data = jsonDecode(res.body);
//       final models = data["models"] ?? [];

//       print("📌 Available Models:");
//       for (var m in models) {
//         print(" - ${m['name']}");
//       }
//     } else {
//       print("❌ Error listing models: ${res.body}");
//     }
//   } catch (e) {
//     print("❌ Exception: $e");
//   }
// }

// // =====================================================
// // 2. generateContent test
// // =====================================================
// Future<void> testGenerate(String apiKey) async {
//   final model = GenerativeModel(model: 'gemini-2.0-flash', apiKey: apiKey);

//   try {
//     final response = await model.generateContent([
//       Content.text("Hello! Bạn khỏe không?"),
//     ]);

//     print("📥 Response: ${response.text}");
//   } catch (e) {
//     print("❌ generateContent ERROR: $e");
//   }
// }

// // =====================================================
// // 3. Streaming test
// // =====================================================
// Future<void> testStreaming(String apiKey) async {
//   final model = GenerativeModel(model: 'gemini-2.0-flash', apiKey: apiKey);

//   try {
//     final stream = model.generateContentStream([
//       Content.text("Hãy kể 1 câu chuyện vui ngắn gọn:"),
//     ]);

//     await for (final chunk in stream) {
//       if (chunk.text?.isNotEmpty == true) {
//         print(chunk.text);
//       }
//     }

//     print("✅ Streaming complete!");
//   } catch (e) {
//     print("❌ Streaming ERROR: $e");
//   }
// }
