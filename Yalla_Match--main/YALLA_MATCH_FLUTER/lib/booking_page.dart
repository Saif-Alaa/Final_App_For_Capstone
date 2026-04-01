import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class BookingPage extends StatefulWidget {
  final Map court;
  final String userId;

  const BookingPage({
    super.key,
    required this.court,
    required this.userId,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {

  int _selectedDayIndex = 0;
  int _fromHour = 10;
  int _toHour = 11;

  final List<DateTime> _days =
      List.generate(7, (i) => DateTime.now().add(Duration(days: i)));

  final List<int> _hours = List.generate(24, (i) => i);

  bool _isLoading = false;

  Future<void> bookCourt() async {
    setState(() => _isLoading = true);

    final url = Uri.parse(
        "https://69c6ab21f272266f3eacf480.mockapi.io/bookCourt");

    final selectedDate = _days[_selectedDayIndex];

    final body = {
      "UserId": widget.userId,
      "CourtId": widget.court["id"],
      "Date": selectedDate.toString().split(" ")[0],
      "Hour_From": "${_fromHour}:00",
      "Hour_To": "${_toHour}:00",
      "Status": "booked",
      "Price": widget.court["price"].toString(),
    };

    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Booked Successfully")),
        );
      } else {
        throw Exception("Failed");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String formatHour(int h) {
    final suffix = h >= 12 ? "PM" : "AM";
    final hour = h % 12 == 0 ? 12 : h % 12;
    return "$hour $suffix";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title: const Text("Book Court",
            style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              widget.court["Name"],
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),

            const SizedBox(height: 20),

            const Text("Select Day",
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
                  final isSelected = index == _selectedDayIndex;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDayIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 70,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? _accentGreen : _cardBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _getDayName(date.weekday),
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            date.day.toString(),
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.white),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text("Select Time",
                style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<int>(
                dropdownColor: _cardBg,
                value: _fromHour,
                isExpanded: true,
                underline: const SizedBox(),
                items: _hours
                    .map((h) => DropdownMenuItem(
                          value: h,
                          child: Text(
                            "From ${formatHour(h)}",
                            style:
                                const TextStyle(color: Colors.white),
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _fromHour = v!),
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<int>(
                dropdownColor: _cardBg,
                value: _toHour,
                isExpanded: true,
                underline: const SizedBox(),
                items: _hours
                    .map((h) => DropdownMenuItem(
                          value: h,
                          child: Text(
                            "To ${formatHour(h)}",
                            style:
                                const TextStyle(color: Colors.white),
                          ),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _toHour = v!),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : bookCourt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentGreen,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text("Confirm Booking",
                        style: TextStyle(color: Colors.black)),
              ),
            )
          ],
        ),
      ),
    );
  }

  String _getDayName(int weekday) {
    const days = [
      'Mon','Tue','Wed','Thu','Fri','Sat','Sun'
    ];
    return days[(weekday - 1) % 7];
  }
}