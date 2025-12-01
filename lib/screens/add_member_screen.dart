import 'dart:io';
import 'package:family_trees/database/eventHelper.dart';
import 'package:family_trees/models/event.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/family_member.dart';
import '../database/memberHelper.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';

class AddMemberScreen extends StatefulWidget {
  final String? parentId;
  final String? spouseId;
  final FamilyMember? editMember;

  AddMemberScreen({Key? key, this.parentId, this.spouseId, this.editMember})
    : super(key: key);
  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _avatarController;
  late TextEditingController _addressController;
  late TextEditingController _contactController;
  late TextEditingController _noteController;
  late TextEditingController _isDeadController;
  final uuid = Uuid();

  File? _pickedImage;
  String _selectedGender = "Nam";
  int _selectedisDead = 1;
  DateTime? _selectedBorn;
  DateTime? _selectedDead;

  // final AuthService _authService = AuthService(); // ⬅️ Thêm
  // final SyncService _syncService = SyncService.instance; // ⬅️ Thêm

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.editMember?.name ?? '',
    );
    _ageController = TextEditingController(
      text: widget.editMember?.age != null
          ? widget.editMember!.age.toString()
          : '',
    );
    _avatarController = TextEditingController(
      text: widget.editMember?.avatarUrl ?? '',
    );
    _selectedGender = widget.editMember?.gender ?? 'Nam';
    _addressController = TextEditingController(
      text: widget.editMember?.address ?? '',
    );
    _contactController = TextEditingController(
      text: widget.editMember?.contact ?? '',
    );
    _noteController = TextEditingController(
      text: widget.editMember?.notes ?? '',
    );
    _isDeadController = TextEditingController(
      text: widget.editMember?.isDead != null
          ? widget.editMember!.isDead.toString()
          : '',
    );
    _selectedBorn = widget.editMember?.bornDate != null
        ? DateTime.tryParse(widget.editMember!.bornDate!)
        : null;
    _selectedDead = widget.editMember?.deadDate != null
        ? DateTime.tryParse(widget.editMember!.deadDate!)
        : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _avatarController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _noteController.dispose();
    _isDeadController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
        _avatarController.text = pickedFile.path;
      });
    }
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) return;

    final String userId = AuthService.instance.currentUserId;

    // 🔹 ParentId xử lý theo spouse / thêm con
    String? finalParentId = widget.editMember?.parentId ?? widget.parentId;

    if (widget.spouseId != null) {
      final allMembers = await MemberHelper.instance.getAllMembersByUser(
        userId,
      );
      final selected = allMembers.firstWhere(
        (m) => m.memberId == widget.spouseId,
      );
      finalParentId = selected.parentId;
    }

    // 🔹 Convert bornDate sang String YYYY-MM-DD
    final bornString = _selectedBorn != null
        ? "${_selectedBorn!.year}-${_selectedBorn!.month.toString().padLeft(2, '0')}-${_selectedBorn!.day.toString().padLeft(2, '0')}"
        : null;

    final deadString = _selectedDead != null
        ? "${_selectedDead!.year}-${_selectedDead!.month.toString().padLeft(2, '0')}-${_selectedDead!.day.toString().padLeft(2, '0')}"
        : null;

    final now = DateTime.now().millisecondsSinceEpoch;

    // ----------------- TẠO OBJECT MEMBER ------------------
    final member = FamilyMember(
      memberId: widget.editMember?.memberId ?? uuid.v4(),
      userId: userId,
      name: _nameController.text,
      age: int.tryParse(_ageController.text),
      gender: _selectedGender,
      address: _addressController.text,
      avatarUrl: _avatarController.text.isNotEmpty
          ? _avatarController.text
          : (_selectedGender == "Nam"
                ? "https://tse4.mm.bing.net/th/id/OIP.J-_RuS8-1B5_Wic6U_nqzwAAAA?rs=1&pid=ImgDetMain&o=7&rm=3"
                : "https://i.pravatar.cc/150?img=2"),
      contact: _contactController.text,
      notes: _noteController.text,
      parentId: finalParentId,
      spouseId: widget.spouseId,
      bornDate: bornString,
      isDead: widget.editMember?.isDead ?? 0,
      deadDate: deadString,
      createdAt: widget.editMember?.createdAt ?? now,
      updatedAt: now,
      lastSyncedAt: widget.editMember?.lastSyncedAt,
      isDeleted: widget.editMember?.isDeleted ?? 0,
    );

    final eventHelper = EventHelper.instance;
    final isNewMember = widget.editMember == null;

    if (isNewMember) {
      await MemberHelper.instance.createMember(member);

      if (bornString != null) {
        final birthdayEvent = Event(
          eventId: uuid.v4(),
          userId: userId,
          title: "Sinh nhật ${member.name}",
          date: bornString,
          type: "birthday",
          memberId: member.memberId,
          note: "Ngày sinh của ${member.name}",
          createdAt: now,
          updatedAt: now,
        );

        await eventHelper.createEvent(birthdayEvent);
        print("✅ Đã tạo event sinh nhật cho ${member.name}");
      }

      if (deadString != null) {
        final deathEvent = Event(
          eventId: uuid.v4(),
          userId: userId,
          title: "Ngày mất ${member.name}",
          date: deadString,
          type: "death",
          memberId: member.memberId,
          note: "Ngày mất của ${member.name}",
          createdAt: now,
          updatedAt: now,
        );

        await eventHelper.createEvent(deathEvent);
        print("✅ Đã tạo event ngày mất cho ${member.name}");
      }

      if (widget.spouseId != null) {
        final allMembers = await MemberHelper.instance.getAllMembersByUser(
          userId,
        );
        final spouse = allMembers.firstWhere(
          (m) => m.memberId == widget.spouseId,
        );

        final updatedSpouse = spouse.copyWith(spouseId: member.memberId);
        await MemberHelper.instance.updateMember(updatedSpouse);
      }
    } else {
      await MemberHelper.instance.updateMember(member);

      final existingEvents = await eventHelper.getEventsByMember(
        member.memberId,
      );

      final birthdayEvent = existingEvents.firstWhere(
        (e) => e.type == "birthday",
        orElse: () => Event(
          eventId: "",
          userId: "",
          title: "",
          date: "",
          type: "",
          memberId: "",
          createdAt: 0,
          updatedAt: 0,
        ),
      );

      if (bornString != null) {
        if (birthdayEvent.eventId.isEmpty) {
          final newBirthdayEvent = Event(
            eventId: uuid.v4(),
            userId: userId,
            title: "Sinh nhật ${member.name}",
            date: bornString,
            type: "birthday",
            memberId: member.memberId,
            note: "Ngày sinh của ${member.name}",
            createdAt: now,
            updatedAt: now,
          );
          await eventHelper.createEvent(newBirthdayEvent);
          print("✅ Đã tạo event sinh nhật mới cho ${member.name}");
        } else if (birthdayEvent.date != bornString ||
            birthdayEvent.title != "Sinh nhật ${member.name}") {
          final updatedBirthdayEvent = birthdayEvent.copyWith(
            title: "Sinh nhật ${member.name}",
            date: bornString,
            note: "Ngày sinh của ${member.name}",
            updatedAt: now,
          );
          await eventHelper.updateEvent(updatedBirthdayEvent);
          print("✅ Đã cập nhật event sinh nhật cho ${member.name}");
        }
      }

      final deathEvent = existingEvents.firstWhere(
        (e) => e.type == "death",
        orElse: () => Event(
          eventId: "",
          userId: "",
          title: "",
          date: "",
          type: "",
          memberId: "",
          createdAt: 0,
          updatedAt: 0,
        ),
      );

      if (deadString != null) {
        if (deathEvent.eventId.isEmpty) {
          final newDeathEvent = Event(
            eventId: uuid.v4(),
            userId: userId,
            title: "Ngày mất ${member.name}",
            date: deadString,
            type: "death",
            memberId: member.memberId,
            note: "Ngày mất của ${member.name}",
            createdAt: now,
            updatedAt: now,
          );
          await eventHelper.createEvent(newDeathEvent);
          print("✅ Đã tạo event ngày mất mới cho ${member.name}");
        } else if (deathEvent.date != deadString ||
            deathEvent.title != "Ngày mất ${member.name}") {
          final updatedDeathEvent = deathEvent.copyWith(
            title: "Ngày mất ${member.name}",
            date: deadString,
            note: "Ngày mất của ${member.name}",
            updatedAt: now,
          );
          await eventHelper.updateEvent(updatedDeathEvent);
          print("✅ Đã cập nhật event ngày mất cho ${member.name}");
        }
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNewMember
              ? '✅ Đã thêm ${member.name}${bornString != null ? " và tạo event sinh nhật" : ""}${deadString != null ? " và tạo event ngày mất" : ""}'
              : '✅ Đã cập nhật ${member.name}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    Navigator.pop(context, true);
  }

  Future<void> _pickBornDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBorn ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedBorn = picked;
      });
    }
  }

  Future<void> _pickDeadDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDead ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDead = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editMember != null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(isEditing ? "Sửa thành viên" : "Thêm thành viên"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Tên"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Nhập tên" : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Tuổi"),
                validator: (value) {
                  if (value == null || value.isEmpty) return null;
                  final age = int.tryParse(value);
                  if (age == null) return "Tuổi phải là số";
                  if (age < 0) return "Tuổi phải lớn hơn 0";
                  return null;
                },
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickBornDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Ngày sinh",
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedBorn == null
                        ? "Chưa chọn"
                        : "${_selectedBorn!.day}/${_selectedBorn!.month}/${_selectedBorn!.year}",
                    style: TextStyle(
                      color: _selectedBorn == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: _pickedImage != null
                        ? FileImage(_pickedImage!)
                        : (_avatarController.text.isNotEmpty
                              ? NetworkImage(_avatarController.text)
                                    as ImageProvider
                              : NetworkImage(
                                  _selectedGender == "Nam"
                                      ? "https://tse4.mm.bing.net/th/id/OIP.J-_RuS8-1B5_Wic6U_nqzwAAAA?rs=1&pid=ImgDetMain&o=7&rm=3"
                                      : "https://i.pravatar.cc/150?img=2",
                                )),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _pickImage,
                    child: const Text("Chọn ảnh"),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(labelText: "Giới tính"),
                items: const [
                  DropdownMenuItem(value: "Nam", child: Text("Nam")),
                  DropdownMenuItem(value: "Nữ", child: Text("Nữ")),
                  DropdownMenuItem(value: "Null", child: Text("Chưa biết")),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value ?? "Nam";
                  });
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: "Địa chỉ"),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(labelText: "Liên hệ (SĐT)"),
                validator: (value) {
                  if (value == null || value.isEmpty) return null;
                  if (!RegExp(r'^[0][0-9]{9,}$').hasMatch(value)) {
                    return "SĐT phải bắt đầu bằng 0 và có ít nhất 10 số";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: _selectedisDead,
                decoration: const InputDecoration(labelText: "Tình trạng"),
                items: const [
                  DropdownMenuItem(value: 1, child: Text("Còn sống")),
                  DropdownMenuItem(value: 0, child: Text("Đã chết")),
                  DropdownMenuItem(value: -1, child: Text("Chưa biết")),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedisDead = value ?? 1;
                    if (_selectedisDead != 0) {
                      _selectedDead = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),

              if (_selectedisDead == 0) ...[
                InkWell(
                  onTap: _pickDeadDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Ngày mất",
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      _selectedDead == null
                          ? "Chưa chọn"
                          : "${_selectedDead!.day}/${_selectedDead!.month}/${_selectedDead!.year}",
                      style: TextStyle(
                        color: _selectedDead == null
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: "Ghi chú"),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _saveMember,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? "Cập nhật" : "Lưu"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
