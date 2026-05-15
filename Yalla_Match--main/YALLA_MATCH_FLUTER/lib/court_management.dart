import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color bg = Color(0xFF050505);
const Color card = Color(0xFF0F0F0F);
const Color green = Color(0xFF67F9AD);

class CourtManagementPage extends StatefulWidget {
  final String ownerId;

  const CourtManagementPage({
    super.key,
    required this.ownerId,
  });

  @override
  State<CourtManagementPage> createState() => _CourtManagementPageState();
}

class _CourtManagementPageState extends State<CourtManagementPage> {
  final String bookingsApi =
      "https://69f89a14f7044aa0103e21cd.mockapi.io/capbookv";
  final String courtsApi =
      "https://689f5fa73fed484cf879fb8e.mockapi.io/Court";

  List courts = [];
  List bookings = [];
  Set<String> blocked = {};

  int selectedCourt = 0;
  int selectedDay = 0;

  bool isLoading = true;
  bool isClosing = false;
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
    load();
  }

  Future<void> load() async {
    setState(() => isLoading = true);
    try {
      final res1 = await http.get(Uri.parse(courtsApi));
      final res2 = await http.get(Uri.parse(bookingsApi));

      final allCourts = jsonDecode(res1.body) as List;
      final allBookings = jsonDecode(res2.body) as List;

      setState(() {
        courts = allCourts
            .where((c) => c["OnwerID"] == widget.ownerId)
            .toList();
        bookings = allBookings;
        isLoading = false;
        _rebuildBlocked();
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _rebuildBlocked() {
    if (courts.isEmpty) return;
    final courtId = courts[selectedCourt]["id"].toString();
    blocked.clear();

    for (var b in bookings) {
      if (b["CourtId"].toString() == courtId) {
        if (b["Status"] == "booked" || b["Status"] == "closed") {
          int f = int.tryParse(b["From"].toString()) ?? 0;
          int t = int.tryParse(b["To"].toString()) ?? 0;
          String d = b["Date"];
          for (int i = f; i <= t; i++) {
            blocked.add("$d|$i");
          }
        }
      }
    }
  }

  String getDate(int dayIndex) {
    return days[dayIndex].toString().split(" ")[0];
  }

  bool isBlockedHour(String date, int hour) {
    return blocked.contains("$date|$hour");
  }

  String formatHour(int h) {
    final suffix = h >= 12 ? "PM" : "AM";
    final hour = h % 12 == 0 ? 12 : h % 12;
    return "$hour:00 $suffix";
  }

  // إحصائيات للداشبورد
  int get totalBookings {
    if (courts.isEmpty) return 0;
    final courtId = courts[selectedCourt]["id"].toString();
    return bookings
        .where((b) =>
            b["CourtId"].toString() == courtId &&
            b["Status"] == "booked")
        .length;
  }

  int get closedSlots {
    if (courts.isEmpty) return 0;
    final courtId = courts[selectedCourt]["id"].toString();
    return bookings
        .where((b) =>
            b["CourtId"].toString() == courtId &&
            b["Status"] == "closed")
        .length;
  }

  double get totalRevenue {
    if (courts.isEmpty) return 0;
    final courtId = courts[selectedCourt]["id"].toString();
    return bookings
        .where((b) =>
            b["CourtId"].toString() == courtId &&
            b["Status"] == "booked")
        .fold(
            0.0,
            (sum, b) =>
                sum + (double.tryParse(b["Price"].toString()) ?? 0));
  }

  Future<void> closeSlot(int hour) async {
    final court = courts[selectedCourt];
    final date = getDate(selectedDay);

    if (isBlockedHour(date, hour)) {
      setState(() => message = "This slot is already booked or closed.");
      return;
    }

    setState(() {
      isClosing = true;
      message = null;
    });

    try {
      await http.post(
        Uri.parse(bookingsApi),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "UserId": "ADMIN",
          "CourtId": court["id"].toString(),
          "From": hour.toString(),
          "To": hour.toString(),
          "Date": date,
          "Status": "closed",
          "Price": court["price"].toString(),
        }),
      );

      setState(() {
        message = "Slot ${formatHour(hour)} closed ✅";
        isClosing = false;
      });

      await load();
    } catch (e) {
      setState(() {
        message = "Failed to close slot. Try again.";
        isClosing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    if (courts.isEmpty) {
      return const Scaffold(
        backgroundColor: bg,
        body: Center(
          child: Text("No courts found for this owner.",
              style: TextStyle(color: Colors.white)),
        ),
      );
    }

    final date = getDate(selectedDay);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text(
          "Admin Panel",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: load,
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Court Selector ──
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<int>(
              value: selectedCourt,
              dropdownColor: card,
              decoration: InputDecoration(
                labelText: "Select Court",
                labelStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(color: Colors.white),
              items: List.generate(
                courts.length,
                (i) => DropdownMenuItem(
                  value: i,
                  child: Text(courts[i]["Name"] ?? "Court $i"),
                ),
              ),
              onChanged: (v) {
                setState(() {
                  selectedCourt = v!;
                  message = null;
                  _rebuildBlocked();
                });
              },
            ),
          ),

          // ── Dashboard ──
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _dashCard("Bookings", totalBookings.toString(),
                    Colors.blue.shade400),
                const SizedBox(width: 10),
                _dashCard(
                    "Closed Slots", closedSlots.toString(), Colors.orange),
                const SizedBox(width: 10),
                _dashCard("Revenue",
                    "${totalRevenue.toStringAsFixed(0)} EGP", green),
              ],
            ),
          ),

          // ── Day Selector ──
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 10, bottom: 4),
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
                    message = null;
                    _rebuildBlocked();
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

          // ── Hours Label + Legend ──
          const Padding(
            padding: EdgeInsets.only(left: 16, top: 10, bottom: 4),
            child: Text(
              "Hours  (tap to close a slot)",
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Row(
              children: [
                _legend(Colors.red.shade700, "Booked"),
                const SizedBox(width: 12),
                _legend(Colors.orange.shade700, "Closed by admin"),
                const SizedBox(width: 12),
                _legend(green, "Available"),
              ],
            ),
          ),

          // ── Hours Grid ──
          Expanded(
            child: GridView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              itemCount: 24,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 3.2,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              itemBuilder: (c, i) {
                // تحقق بالتفصيل عشان نميز booked من closed
                final bookedEntry = _getSlotStatus(date, i);
                final status = bookedEntry; // "booked" | "closed" | "free"

                Color cellColor;
                if (status == "booked") {
                  cellColor = Colors.red.shade700;
                } else if (status == "closed") {
                  cellColor = Colors.orange.shade700;
                } else {
                  cellColor = green;
                }

                return GestureDetector(
                  onTap: status != "free"
                      ? null
                      : () => _confirmClose(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cellColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formatHour(i),
                            style: TextStyle(
                              color: status == "free"
                                  ? Colors.black
                                  : Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (status == "booked")
                            const Text("●",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 8)),
                          if (status == "closed")
                            const Icon(Icons.lock,
                                size: 10, color: Colors.white70),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Message ──
          if (message != null)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                message!,
                style: TextStyle(
                  color:
                      message!.contains("✅") ? green : Colors.redAccent,
                  fontSize: 13,
                ),
              ),
            ),

          if (isClosing)
            const Padding(
              padding: EdgeInsets.all(8),
              child: Center(
                  child: CircularProgressIndicator(color: green)),
            ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  /// بيرجع status الساعة: "booked" | "closed" | "free"
  String _getSlotStatus(String date, int hour) {
    if (courts.isEmpty) return "free";
    final courtId = courts[selectedCourt]["id"].toString();

    for (var b in bookings) {
      if (b["CourtId"].toString() == courtId) {
        int f = int.tryParse(b["From"].toString()) ?? -1;
        int t = int.tryParse(b["To"].toString()) ?? -1;
        String d = b["Date"];
        if (d == date && hour >= f && hour <= t) {
          if (b["Status"] == "booked") return "booked";
          if (b["Status"] == "closed") return "closed";
        }
      }
    }
    return "free";
  }

  void _confirmClose(int hour) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: card,
        title: const Text("Close Slot",
            style: TextStyle(color: Colors.white)),
        content: Text(
          "Close ${formatHour(hour)} on ${getDate(selectedDay)}?",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel",
                style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange),
            onPressed: () {
              Navigator.pop(context);
              closeSlot(hour);
            },
            child: const Text("Close Slot",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _dashCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.4), width: 1),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label,
                style:
                    const TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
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
            style:
                const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}