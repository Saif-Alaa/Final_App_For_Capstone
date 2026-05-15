import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class CourtAccountPage extends StatefulWidget {
  final String courtName;
  final String ownerId;

  const CourtAccountPage({
    super.key,
    required this.courtName,
    required this.ownerId,
  });

  @override
  State<CourtAccountPage> createState() => _CourtAccountPageState();
}

class _CourtAccountPageState extends State<CourtAccountPage> {
  String name = "";
  String email = "";
  String phone = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchOwner();
  }

  Future<void> fetchOwner() async {
    final url = Uri.parse(
        "https://689f5fa73fed484cf879fb8e.mockapi.io/user");

    final res = await http.get(url);
    final data = jsonDecode(res.body);

    final user = data.firstWhere(
        (u) => u["id"] == widget.ownerId,
        orElse: () => null);

    if (user != null) {
      setState(() {
        name = user["Fris_Name"] + " " + user["Last_Name"];
        email = user["Email"];
        phone = user["Phone"];
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: _bgColor,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title: Text('${widget.courtName} Account',
            style: const TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.courtName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text("Owner: $name",
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person,
                      color: Colors.white70),
                  title: Text(name,
                      style: const TextStyle(color: Colors.white)),
                  subtitle: Text(email,
                      style: const TextStyle(color: Colors.grey)),
                ),
                Row(
                  children: [
                    const Icon(Icons.phone,
                        color: Colors.white70),
                    const SizedBox(width: 10),
                    Text(phone,
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}