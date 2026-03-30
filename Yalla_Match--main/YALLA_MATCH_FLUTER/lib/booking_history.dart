import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class BookingHistoryPage extends StatefulWidget {
  final String userId;

  const BookingHistoryPage({super.key, required this.userId});

  @override
  State<BookingHistoryPage> createState() => _BookingHistoryPageState();
}

class _BookingHistoryPageState extends State<BookingHistoryPage> {
  late Future<List> _futureBookings;

  @override
  void initState() {
    super.initState();
    _futureBookings = fetchBookingHistory();
  }

  Future<List> fetchBookingHistory() async {
    final res = await http.get(
      Uri.parse('https://69c6ab21f272266f3eacf480.mockapi.io/bookCourt'),
    );

    print('Status code: ${res.statusCode}');
    print('Body: ${res.body}');

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as List;
      // فلترة حسب userId
      final filtered = data.where((b) => b['UserId'] == widget.userId).toList();
      return filtered;
    } else {
      print('Failed to load booking history');
      throw Exception('Failed to load booking history');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leadingWidth: 90,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_back, color: Colors.grey, size: 20),
              const SizedBox(width: 4),
              Text('Back', style: TextStyle(color: Colors.grey.shade400, fontSize: 16)),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Booking History',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List>(
              future: _futureBookings,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                final bookings = snapshot.data ?? [];
                if (bookings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, color: Colors.grey.shade700, size: 48),
                        const SizedBox(height: 16),
                        Text('No booking history', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return _buildBookingCard(booking);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map booking) {
    final isCompleted = booking['Status'] == 'Completed' || booking['Status'] == 'booked';
    final statusColor = isCompleted ? _accentGreen : const Color(0xFFFF6B6B);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الصف الأول: الملعب والحالة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Court ${booking['CourtId'] ?? 'Unknown'}',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${booking['UserId'] ?? ''} • ${booking['Hour_From'] ?? ''} - ${booking['Hour_To'] ?? ''}',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  booking['Status'] ?? 'Unknown',
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF1A1A1A), height: 1),
          const SizedBox(height: 12),
          // الصف الثاني: التاريخ والوقت والسعر
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, color: Colors.grey.shade600, size: 14),
                        const SizedBox(width: 6),
                        Text(booking['Date'] ?? '', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time, color: Colors.grey.shade600, size: 14),
                        const SizedBox(width: 6),
                        Text('${booking['Hour_From'] ?? ''} - ${booking['Hour_To'] ?? ''}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                booking['Price'] ?? '',
                style: const TextStyle(color: _accentGreen, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}