import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
      appBar: AppBar(title: const Text("Book Court")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            Text(
              widget.court["Name"],
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // الأيام
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                itemBuilder: (context, index) {
                  final date = _days[index];
                  final isSelected = index == _selectedDayIndex;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDayIndex = index),
                    child: Container(
                      width: 70,
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.green : Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          "${date.day}",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // من ساعة
            DropdownButton<int>(
              value: _fromHour,
              items: _hours
                  .map((h) => DropdownMenuItem(
                        value: h,
                        child: Text(formatHour(h)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _fromHour = v!),
            ),

            // إلى ساعة
            DropdownButton<int>(
              value: _toHour,
              items: _hours
                  .map((h) => DropdownMenuItem(
                        value: h,
                        child: Text(formatHour(h)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _toHour = v!),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : bookCourt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Confirm Booking"),
              ),
            )
          ],
        ),
      ),
    );
  }
}