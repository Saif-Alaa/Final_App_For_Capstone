import 'package:flutter/material.dart';
import 'football_court.dart';
import 'padel_court.dart';
import 'my_booking.dart';
import 'booking_history.dart';
import 'alerts_page.dart';
import 'settings_page.dart';
import 'user_account.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class HomePage extends StatefulWidget {
  final String userId;

  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      children: [
                        const TextSpan(text: 'YALLAH '),
                        TextSpan(text: 'MATCH', style: const TextStyle(color: Color(0xFF67F9AD))),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage())),
                        icon: const Icon(Icons.settings_outlined, color: Colors.white),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UserAccountPage())),
                        icon: const Icon(Icons.account_circle, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 25),

              // Booking Tracker Card
              GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyBookingPage())),
                child: const BookingTracker(),
              ),

              const SizedBox(height: 30),
              const Text(
                'Choose Sport',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 15),

              // Categories (stacked vertically, centered & wider)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.9,
                      child: SizedBox(
                        height: 160,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FootballCourtPage(userId: widget.userId))),
                          child: const CategoryCard(title: 'Football', icon: '⚽'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Bottom Navigation Bar (بدون علامة الزائد)
      bottomNavigationBar: Container(
        height: 75,
        decoration: const BoxDecoration(
          color: Color(0xFF080808),
          border: Border(top: BorderSide(color: Color(0xFF1A1A1A), width: 1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home_filled, 'Home'),
            _buildNavItem(1, Icons.history_rounded, 'History'),
            _buildNavItem(2, Icons.notifications_none_rounded, 'Alerts'),
            _buildNavItem(3, Icons.settings_outlined, 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          // History - Navigate to Booking History Page
Navigator.of(context).push(MaterialPageRoute(
  builder: (_) => BookingHistoryPage(userId: widget.userId),
));        } else if (index == 2) {
          // Alerts - Navigate to Alerts Page
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlertsPage()));
        } else if (index == 3) {
          // Settings - Navigate to Settings Page
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
        } else {
          setState(() => _selectedIndex = index);
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? _accentGreen : Colors.grey.shade700, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isSelected ? _accentGreen : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

// Booking Tracker Widget
class BookingTracker extends StatelessWidget {
  const BookingTracker({super.key});

  @override
  Widget build(BuildContext context) {
      print("You are in HomePage");

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1A1A1A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('FOLLOW MY BOOKING',
              style: TextStyle(color: Color(0xFF666666), fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pitch 7 - Football', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  Text('Today at 9:00 PM', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                      color: Color.fromARGB((0.1 * 255).round(), (_accentGreen.r * 255.0).round(), (_accentGreen.g * 255.0).round(), (_accentGreen.b * 255.0).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Confirmed', style: TextStyle(color: Color(0xFF67F9AD), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }
}

// Category Card Widget with Hover Effect
class CategoryCard extends StatefulWidget {
  final String title;
  final String icon;
  const CategoryCard({super.key, required this.title, required this.icon});

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: _isHovered ? Matrix4.translationValues(0, -8, 0) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _isHovered ? _accentGreen : const Color(0xFF1A1A1A)),
        ),
        child: Stack(
          clipBehavior: Clip.antiAlias,
          children: [
            // Background Large Emoji (The Ball)
            Positioned(
              bottom: -15,
              right: -15,
              child: Opacity(
                opacity: _isHovered ? 0.2 : 0.05,
                child: Transform.rotate(
                  angle: _isHovered ? 0.8 : 0,
                  child: const Text('⚽', style: TextStyle(fontSize: 80)),
                ),
              ),
            ),
            // Main Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.icon, style: const TextStyle(fontSize: 45)),
                  const SizedBox(height: 10),
                  Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
