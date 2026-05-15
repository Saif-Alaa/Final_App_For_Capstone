import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color bg = Color(0xFF050505);
const Color card = Color(0xFF0F0F0F);
const Color green = Color(0xFF67F9AD);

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
  final String api =
      "https://69f89a14f7044aa0103e21cd.mockapi.io/capbookv";

  List bookings = [];
  Set<String> blocked = {};

  int selectedDay = 0;
  int? selectedHour; // الساعة اللي اليوزر اختارها

  bool isLoading = true;
  bool isBooking = false;
  String? message;

  final days = List.generate(
    7,
    (i) => DateTime.now().add(Duration(days: i)),
  );

  final List<String> dayNames = [
    "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"
  ];

  @override
  void initState() {
    super.initState();
    fetch();
  }

  Future<void> fetch() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(api));
      final data = jsonDecode(res.body);

      setState(() {
        bookings = data;
        blocked.clear();

        for (var b in data) {
          if (b["CourtId"].toString() ==
              widget.court["id"].toString()) {
            if (b["Status"] == "booked" ||
                b["Status"] == "closed") {
              int f = int.tryParse(b["From"].toString()) ?? 0;
              int t = int.tryParse(b["To"].toString()) ?? 0;
              String d = b["Date"];
              for (int i = f; i <= t; i++) {
                blocked.add("$d|$i");
              }
            }
          }
        }
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  bool isBlockedHour(String date, int hour) {
    return blocked.contains("$date|$hour");
  }

  String formatHour(int h) {
    final suffix = h >= 12 ? "PM" : "AM";
    final hour = h % 12 == 0 ? 12 : h % 12;
    return "$hour:00 $suffix";
  }

  String getDate(int dayIndex) {
    return days[dayIndex].toString().split(" ")[0];
  }

  Future<void> book() async {
    if (selectedHour == null) {
      setState(() => message = "Please select an hour first");
      return;
    }

    final date = getDate(selectedDay);

    if (isBlockedHour(date, selectedHour!)) {
      setState(() => message = "This hour is already booked!");
      return;
    }

    setState(() {
      isBooking = true;
      message = null;
    });

    try {
      await http.post(
        Uri.parse(api),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserId": widget.userId,
          "CourtId": widget.court["id"].toString(),
          "From": selectedHour.toString(),
          "To": selectedHour.toString(),
          "Date": date,
          "Status": "booked",
          "Price": widget.court["price"].toString(),
        }),
      );

      setState(() {
        message = "Booked successfully! ✅";
        selectedHour = null;
        isBooking = false;
      });

      await fetch();
    } catch (e) {
      setState(() {
        message = "Booking failed. Try again.";
        isBooking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final date = getDate(selectedDay);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: Text(
          widget.court["Name"] ?? "Booking",
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: green))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Court info
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Text(
                    "${widget.court["palce"] ?? ""} • ${widget.court["price"]} EGP/hr",
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 13),
                  ),
                ),

                // Day selector
                const Padding(
                  padding: EdgeInsets.only(left: 16, top: 8, bottom: 4),
                  child: Text(
                    "Select Day",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),
                SizedBox(
                  height: 72,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: days.length,
                    itemBuilder: (c, i) {
                      final sel = i == selectedDay;
                      final d = days[i];
                      return GestureDetector(
                        onTap: () => setState(() {
                          selectedDay = i;
                          selectedHour = null;
                          message = null;
                        }),
                        child: Container(
                          width: 60,
                          margin: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 4),
                          decoration: BoxDecoration(
                            color: sel ? green : card,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dayNames[d.weekday % 7],
                                style: TextStyle(
                                  color: sel ? Colors.black : Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                d.day.toString(),
                                style: TextStyle(
                                  color: sel ? Colors.black : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Hour list label
                const Padding(
                  padding: EdgeInsets.only(left: 16, top: 12, bottom: 4),
                  child: Text(
                    "Select Hour",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),

                // Legend
                Padding(
                  padding: const EdgeInsets.only(left: 16, bottom: 8),
                  child: Row(
                    children: [
                      _legend(Colors.red.shade700, "Booked / Closed"),
                      const SizedBox(width: 16),
                      _legend(green, "Available"),
                      const SizedBox(width: 16),
                      _legend(Colors.blue.shade700, "Selected"),
                    ],
                  ),
                ),

                // Hours grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    itemCount: 24,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 3.2,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemBuilder: (c, i) {
                      final bookedHour = isBlockedHour(date, i);
                      final isSelected = selectedHour == i;

                      Color cellColor;
                      if (bookedHour) {
                        cellColor = Colors.red.shade700;
                      } else if (isSelected) {
                        cellColor = Colors.blue.shade700;
                      } else {
                        cellColor = green;
                      }

                      return GestureDetector(
                        onTap: bookedHour
                            ? null
                            : () {
                                setState(() {
                                  selectedHour = i;
                                  message = null;
                                });
                              },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cellColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              formatHour(i),
                              style: TextStyle(
                                color: bookedHour
                                    ? Colors.white60
                                    : Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Message
                if (message != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Text(
                      message!,
                      style: TextStyle(
                        color: message!.contains("✅")
                            ? green
                            : Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ),

                // Selected hour info
                if (selectedHour != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 4),
                    child: Text(
                      "Selected: ${formatHour(selectedHour!)} → ${formatHour(selectedHour! + 1)}   |   ${widget.court["price"]} EGP",
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ),

                // Book button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isBooking ? null : book,
                      child: isBooking
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              "Confirm Booking",
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}