import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'court_account.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class CourtManagementPage extends StatefulWidget {
  final String ownerId;

  const CourtManagementPage({super.key, required this.ownerId});

  @override
  State<CourtManagementPage> createState() => _CourtManagementPageState();
}

class _CourtManagementPageState extends State<CourtManagementPage> {
  List<dynamic> _courts = [];
  int _selectedCourt = 0;

  bool _isLoading = true;

  int _selectedDayIndex = 0;

  int _startHourIndex = 10;
  int _endHourIndex = 11;

  final List<DateTime> _days =
      List.generate(8, (i) => DateTime.now().add(Duration(days: i)));
  final List<int> _hours = List.generate(24, (i) => i);

  final Set<String> _closedSlots = <String>{};

  String _slotKey(int court, int day, int hour) => '$court|$day|$hour';

  @override
  void initState() {
    super.initState();
    fetchCourts();
  }

  Future<void> fetchCourts() async {
    final url =
        Uri.parse("https://689f5fa73fed484cf879fb8e.mockapi.io/Court");

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    final myCourts =
        data.where((c) => c["OnwerID"] == widget.ownerId).toList();

    setState(() {
      _courts = myCourts;
      _isLoading = false;
    });
  }

  String formatHour(int h) {
    if (h == 0) return "12am";
    if (h < 12) return "${h}am";
    if (h == 12) return "12pm";
    return "${h - 12}pm";
  }

  Future<void> _closeSelectedSlot() async {
    final court = _courts[_selectedCourt];

    final date = _days[_selectedDayIndex]
        .toIso8601String()
        .split("T")[0];

    final url = Uri.parse(
        "https://69c6ab21f272266f3eacf480.mockapi.io/bookCourt");

    await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserId": null,
          "CourtId": court["id"],
          "Date": date,
          "Hour_From": formatHour(_startHourIndex),
          "Hour_To": formatHour(_endHourIndex + 1),
          "Status": "booked",
          "Price": court["price"],
        }));

    setState(() {
      for (int i = _startHourIndex; i <= _endHourIndex; i++) {
        _closedSlots.add(
            _slotKey(_selectedCourt, _selectedDayIndex, i));
      }
    });
  }

  Future<void> _reopenSlot() async {
    final court = _courts[_selectedCourt];

    final date = _days[_selectedDayIndex]
        .toIso8601String()
        .split("T")[0];

    final url = Uri.parse(
        "https://69c6ab21f272266f3eacf480.mockapi.io/bookCourt");

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    for (var booking in data) {
      if (booking["CourtId"] == court["id"] &&
          booking["Date"] == date) {
        await http.delete(Uri.parse("$url/${booking["id"]}"));
      }
    }

    setState(() {
      for (int i = _startHourIndex; i <= _endHourIndex; i++) {
        _closedSlots.remove(
            _slotKey(_selectedCourt, _selectedDayIndex, i));
      }
    });
  }

  bool _isClosed(int court, int day, int hour) =>
      _closedSlots.contains(_slotKey(court, day, hour));

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: _bgColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_courts.isEmpty) {
      return const Scaffold(
        backgroundColor: _bgColor,
        body: Center(
          child: Text("No Courts Found",
              style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title: const Text('Court Management',
            style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CourtAccountPage(
                      courtName:
                          _courts[_selectedCourt]['Name'])));
            },
            icon: const Icon(Icons.account_circle,
                color: Colors.white),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Center Name',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(12)),
              child: DropdownButton<int>(
                dropdownColor: _cardBg,
                value: _selectedCourt,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: List.generate(
                  _courts.length,
                  (i) => DropdownMenuItem(
                    value: i,
                    child: Text(
                      _courts[i]['Name'],
                      style:
                          const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                onChanged: (v) =>
                    setState(() => _selectedCourt = v ?? 0),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Days',
                style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),

            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final date = _days[index];
                  final isSelected =
                      _selectedDayIndex == index;

                  return GestureDetector(
                    onTap: () =>
                        setState(() => _selectedDayIndex = index),
                    child: AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 200),
                      width: 70,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _accentGreen
                            : _cardBg,
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Text(_getDayName(date.weekday),
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.black
                                      : Colors.grey)),
                          const SizedBox(height: 8),
                          Text(date.day.toString(),
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.black
                                      : Colors.white)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text('Hours',
                style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),

            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _hours.length,
                itemBuilder: (context, index) {
                  final hour = _hours[index];

                  final isInRange =
                      index >= _startHourIndex &&
                          index <= _endHourIndex;

                  final closed = _isClosed(
                      _selectedCourt,
                      _selectedDayIndex,
                      index);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_startHourIndex ==
                            _endHourIndex) {
                          _endHourIndex = index;
                        } else {
                          _startHourIndex = index;
                          _endHourIndex = index;
                        }

                        if (_startHourIndex >
                            _endHourIndex) {
                          final temp = _startHourIndex;
                          _startHourIndex =
                              _endHourIndex;
                          _endHourIndex = temp;
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(
                          milliseconds: 200),
                      width: 80,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 6),
                      decoration: BoxDecoration(
                        color: closed
                            ? Colors.red
                            : (isInRange
                                ? _accentGreen
                                : _cardBg),
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          '${hour.toString().padLeft(2, '0')}:00',
                          style: TextStyle(
                              color: isInRange
                                  ? Colors.black
                                  : Colors.white),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _closeSelectedSlot,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                    child: const Text('Close Slot'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _reopenSlot,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _accentGreen),
                    child: const Text('Reopen Slot',
                        style: TextStyle(
                            color: Colors.black)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun'
    ];
    return days[(weekday - 1) % 7];
  }
}