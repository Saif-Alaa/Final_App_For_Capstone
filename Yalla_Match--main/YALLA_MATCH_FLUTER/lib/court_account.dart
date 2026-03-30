import 'package:flutter/material.dart';
import 'main.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class CourtAccountPage extends StatelessWidget {
  final String courtName;
  final String ownerName;
  final String ownerEmail;
  final String ownerPhone;

  const CourtAccountPage({
    super.key,
    required this.courtName,
    this.ownerName = 'Court Owner',
    this.ownerEmail = 'owner@example.com',
    this.ownerPhone = '+201234567890',
  });

  @override
  Widget build(BuildContext context) {
      print("You are in CourtAccountPage for $courtName with owner $ownerName");

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title: Text('$courtName Account', style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _cardBg, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(courtName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Court details', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Icon(Icons.location_on, color: Colors.white70),
                    SizedBox(width: 8),
                    Expanded(child: Text('Sports Center Address, City', style: TextStyle(color: Colors.white70))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    Icon(Icons.sports_soccer, color: Colors.white70),
                    SizedBox(width: 8),
                    Text('Surface: Artificial', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _cardBg, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Owner Account', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person, color: Colors.white70),
                  title: Text(ownerName, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(ownerEmail, style: const TextStyle(color: Colors.grey)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.white70),
                    const SizedBox(width: 8),
                    Text(ownerPhone, style: const TextStyle(color: Colors.white70)),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(backgroundColor: _accentGreen, foregroundColor: Colors.black),
                      child: const Text('Edit Account'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
          child: const Text('Log Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
