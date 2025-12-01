import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/event.dart';
import '../services/auth_service.dart';
import '../database/eventHelper.dart';
import 'event_form_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Event>> _events = {};
  Map<DateTime, List<Event>> _recurringEvents = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => _loading = true);

    try {
      final String userId = AuthService.instance.currentUserId;
      final events = await EventHelper.instance.getAllEventsByUser(userId);

      final Map<DateTime, List<Event>> grouped = {};
      final Map<DateTime, List<Event>> recurring = {};

      for (var event in events) {
        try {
          final eventDate = DateTime.parse(event.date);

          if (event.type == 'birthday' || event.type == 'death') {
            _addRecurringEvents(event, eventDate, recurring);
          } else {
            final date = DateTime(
              eventDate.year,
              eventDate.month,
              eventDate.day,
            );
            if (grouped[date] == null) {
              grouped[date] = [];
            }
            grouped[date]!.add(event);
          }
        } catch (e) {
          debugPrint("Error parsing event date: ${event.date}, error: $e");
        }
      }

      setState(() {
        _events = grouped;
        _recurringEvents = recurring;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Lỗi khi load events: $e");
      setState(() => _loading = false);
    }
  }

  void _addRecurringEvents(
    Event originalEvent,
    DateTime originalDate,
    Map<DateTime, List<Event>> recurringMap,
  ) {
    final currentYear = DateTime.now().year;
    final startYear = currentYear - 5;
    final endYear = currentYear + 5;

    for (int year = startYear; year <= endYear; year++) {
      if (year == originalDate.year) continue;

      final recurringDate = DateTime(
        year,
        originalDate.month,
        originalDate.day,
      );

      if (recurringMap[recurringDate] == null) {
        recurringMap[recurringDate] = [];
      }

      final yearsPassed = year - originalDate.year;
      String title;
      String note;

      if (originalEvent.type == 'birthday') {
        if (yearsPassed > 0) {
          title =
              "${originalEvent.title.replaceAll('Sinh nhật ', '')} - Tuổi $yearsPassed";
          note = "Sinh nhật lần thứ $yearsPassed";
        } else {
          continue;
        }
      } else {
        if (yearsPassed > 0) {
          title =
              "${originalEvent.title.replaceAll('Ngày mất ', '')} - $yearsPassed năm";
          note = "Kỷ niệm $yearsPassed năm ngày mất";
        } else {
          continue;
        }
      }

      final recurringEvent = Event(
        eventId: "${originalEvent.eventId}_$year",
        userId: originalEvent.userId,
        title: title,
        date:
            "${recurringDate.year}-${recurringDate.month.toString().padLeft(2, '0')}-${recurringDate.day.toString().padLeft(2, '0')}",
        type: originalEvent.type,
        memberId: originalEvent.memberId,
        note: note,
        createdAt: originalEvent.createdAt,
        updatedAt: originalEvent.updatedAt,
      );

      recurringMap[recurringDate]!.add(recurringEvent);
    }
  }

  List<Event> _getEventsForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    final regularEvents = _events[date] ?? [];
    final recurringEventsForDay = _recurringEvents[date] ?? [];
    return [...regularEvents, ...recurringEventsForDay];
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    } catch (e) {
      return dateString;
    }
  }

  IconData _getEventIcon(String type) {
    switch (type) {
      case 'birthday':
        return Icons.cake;
      case 'wedding':
        return Icons.favorite;
      case 'death':
        return Icons.spa;
      case 'anniversary':
        return Icons.celebration;
      default:
        return Icons.event;
    }
  }

  Color _getEventColor(String type) {
    switch (type) {
      case 'birthday':
        return Colors.orange;
      case 'wedding':
        return Colors.pink;
      case 'death':
        return Colors.grey;
      case 'anniversary':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  bool _isRecurringEvent(Event event) {
    return event.eventId.contains('_');
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay ?? _focusedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "📆 Lịch sự kiện",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
            tooltip: 'Hôm nay',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEvents,
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SingleChildScrollView(
                  child: TableCalendar<Event>(
                    firstDay: DateTime.utc(1900, 1, 1),
                    lastDay: DateTime.utc(2100, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) {
                      return isSameDay(_selectedDay, day);
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    eventLoader: _getEventsForDay,
                    calendarStyle: CalendarStyle(
                      markersMaxCount: 3,
                      markerDecoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                    ),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                    locale: 'vi_VN',
                    onPageChanged: (focusedDay) {
                      _focusedDay = focusedDay;
                    },
                  ),
                ),

                const Divider(height: 1),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDay != null
                            ? "Ngày ${_selectedDay!.day}/${_selectedDay!.month}/${_selectedDay!.year}"
                            : "Chọn một ngày",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (selectedEvents.isNotEmpty)
                        Chip(
                          label: Text('${selectedEvents.length} sự kiện'),
                          backgroundColor: Theme.of(context).primaryColor,
                          labelStyle: const TextStyle(color: Colors.white),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 0,
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: selectedEvents.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                "Không có sự kiện nào",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(
                            left: 8,
                            right: 8,
                            top: 8,
                            bottom: 80,
                          ),
                          itemCount: selectedEvents.length,
                          itemBuilder: (context, index) {
                            final event = selectedEvents[index];
                            final isRecurring = _isRecurringEvent(event);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: _getEventColor(
                                    event.type,
                                  ).withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: Stack(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: _getEventColor(
                                        event.type,
                                      ).withOpacity(0.2),
                                      child: Icon(
                                        _getEventIcon(event.type),
                                        color: _getEventColor(event.type),
                                      ),
                                    ),
                                    if (isRecurring)
                                      Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: Colors.blue,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.repeat,
                                            size: 12,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                title: Text(
                                  event.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          "🕐 ${_formatDate(event.date)}",
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        if (isRecurring) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.withOpacity(
                                                0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              'Thường niên',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.blue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (event.note != null &&
                                        event.note!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          "📝 ${event.note}",
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey[400],
                                ),
                                onTap: isRecurring
                                    ? () => _showRecurringEventDialog(event)
                                    : () => _editEvent(event),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EventFormScreen(
                userId: AuthService.instance.currentUserId,
                memberId: 'member_id_placeholder',
              ),
            ),
          );
          if (result == true) _loadEvents();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showRecurringEventDialog(Event event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(_getEventIcon(event.type), color: _getEventColor(event.type)),
            const SizedBox(width: 8),
            const Expanded(child: Text('Sự kiện thường niên')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text('📅 ${_formatDate(event.date)}'),
              if (event.note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('📝 ${event.note}'),
                ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Đây là sự kiện thường niên tự động. Để chỉnh sửa, vui lòng cập nhật thông tin thành viên.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _editEvent(Event event) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormScreen(
          event: event,
          userId: AuthService.instance.currentUserId,
          memberId: event.memberId,
        ),
      ),
    );
    if (result == true) _loadEvents();
  }
}
