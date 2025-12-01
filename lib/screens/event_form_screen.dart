import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/event.dart';
import '../database/eventHelper.dart';

class EventFormScreen extends StatefulWidget {
  final Event? event;
  final String userId;
  final String memberId;

  const EventFormScreen({
    super.key,
    this.event,
    required this.userId,
    required this.memberId,
  });

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _noteController;
  DateTime? _selectedDate;
  String _selectedType = 'birthday';

  final List<Map<String, dynamic>> _eventTypes = [
    {'value': 'birthday', 'label': 'Sinh nhật', 'icon': Icons.cake},
    {'value': 'wedding', 'label': 'Đám cưới', 'icon': Icons.favorite},
    {'value': 'death', 'label': 'Ngày mất', 'icon': Icons.spa},
    {'value': 'anniversary', 'label': 'Kỷ niệm', 'icon': Icons.celebration},
    {'value': 'other', 'label': 'Khác', 'icon': Icons.event},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event?.title ?? '');
    _noteController = TextEditingController(text: widget.event?.note ?? '');

    if (widget.event?.date != null) {
      try {
        _selectedDate = DateTime.parse(widget.event!.date);
      } catch (e) {
        print('Error parsing date: $e');
        _selectedDate = null;
      }
    }

    _selectedType = widget.event?.type ?? 'birthday';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _formatDateToString(DateTime date) {
    return date.toIso8601String().split('T')[0];
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: const Locale('vi', 'VN'),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vui lòng chọn ngày')));
      return;
    }

    final eventHelper = EventHelper.instance;
    final uuid = const Uuid();

    final newEvent = Event(
      eventId: widget.event?.eventId ?? uuid.v4(),
      userId: widget.userId,
      title: _titleController.text.trim(),
      type: _selectedType,
      memberId: widget.memberId,
      note: _noteController.text.trim(),
      date: _formatDateToString(_selectedDate!),
      createdAt:
          widget.event?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    try {
      if (widget.event == null) {
        await eventHelper.createEvent(newEvent);
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã tạo sự kiện')));
      } else {
        await eventHelper.updateEvent(newEvent);
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Đã cập nhật sự kiện')));
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.event != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Sửa sự kiện" : "Thêm sự kiện")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Tên sự kiện",
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? "Vui lòng nhập tên sự kiện"
                    : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: "Loại sự kiện",
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _eventTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['value'],
                    child: Row(
                      children: [
                        Icon(type['icon'], size: 20),
                        const SizedBox(width: 8),
                        Text(type['label']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Ngày sự kiện",
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedDate == null
                        ? "Chọn ngày"
                        : "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}",
                    style: TextStyle(
                      color: _selectedDate == null ? Colors.grey : Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: "Ghi chú",
                  prefixIcon: Icon(Icons.note),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _saveEvent,
                icon: const Icon(Icons.save),
                label: Text(
                  isEditing ? "Cập nhật" : "Lưu",
                  style: const TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
