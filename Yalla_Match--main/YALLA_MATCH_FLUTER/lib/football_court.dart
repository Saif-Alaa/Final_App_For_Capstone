import 'package:flutter/material.dart';
import 'dart:convert';
import 'booking_page.dart';
import 'package:http/http.dart' as http;

class FootballCourtPage extends StatefulWidget {
  final String userId;

  const FootballCourtPage({super.key, required this.userId});

  @override
  State<FootballCourtPage> createState() => _FootballCourtPageState();
}

class _FootballCourtPageState extends State<FootballCourtPage> {

Future<List> fetchCourts() async {
  final res = await http.get(
    Uri.parse('https://689f5fa73fed484cf879fb8e.mockapi.io/Court'),
  );

  if (res.statusCode == 200) {
    final data = jsonDecode(res.body);
    return data as List; // بدل data['Court']
  } else {
    throw Exception('Failed to load courts');
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Football Courts"),
      ),

      body: FutureBuilder(
        future: fetchCourts(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading data"));
          }

          final courts = snapshot.data as List? ?? [];
return ListView.builder(
  itemCount: courts.length,
  itemBuilder: (context, index) {
    final court = courts[index];

    return Card(
      margin: const EdgeInsets.all(10),
      child: Container(
        width: double.infinity, // نقدر نقلل العرض عن طريق تحديد قيمة أقل من double.infinity
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (court['ImgUrl'] != null && court['ImgUrl'] != "")
              Image.network(
                court['ImgUrl'],
                width: double.infinity,
                height: 150, // قللنا ارتفاع الصورة
                fit: BoxFit.cover,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                court['Name'] ?? "No Name",
                style: const TextStyle(
                  fontSize: 16, // قللنا حجم الخط شويّة
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(court['palce'] ?? "No Place"),
            Text("${court['price'] ?? "0"} EGP"),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, // لون أخضر
                ),
             onPressed: () {
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => BookingPage(
      court: court,
      userId: widget.userId,
    ),
  ),
);
},
                child: const Text("Book Now"),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
        },
      ),
    );
  }
}