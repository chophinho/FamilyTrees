import 'package:flutter/material.dart';
import '../models/family_member.dart';

class DetailScreen extends StatelessWidget {
  final FamilyMember member;

  const DetailScreen({super.key, required this.member});

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : "Chưa có",
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chi tiết: ${member.name}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(member.avatarUrl ?? ''),
              radius: 60,
            ),
            const SizedBox(height: 16),
            Text(
              member.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 32, thickness: 1),
            _buildInfoRow(
              "Tuổi",
              (member.age ?? 0) > 0 ? member.age.toString() : "",
            ),
            _buildInfoRow("Giới tính", member.gender ?? ''),
            _buildInfoRow("Địa chỉ", member.address ?? ''),
            _buildInfoRow("Liên hệ", member.contact ?? ''),
            _buildInfoRow("Ghi chú", member.notes ?? ''),
          ],
        ),
      ),
    );
  }
}
