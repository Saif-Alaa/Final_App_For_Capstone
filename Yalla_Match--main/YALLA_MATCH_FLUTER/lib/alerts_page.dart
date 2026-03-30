import 'package:flutter/material.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final upcomingBookings = [
      {
        'title': 'Booking Reminder',
        'subtitle': 'Your football booking at Elite Sports Arena',
        'time': 'Tomorrow at 9:00 PM',
        'type': 'booking',
        'icon': Icons.sports_soccer,
      },
      {
        'title': 'Upcoming Reservation',
        'subtitle': 'Padel court at City Padel Club',
        'time': 'Dec 26, 2025 at 6:00 PM',
        'type': 'booking',
        'icon': Icons.sports_tennis,
      },
      {
        'title': 'Last Minute Deal',
        'subtitle': '25% OFF on all football bookings this weekend!',
        'time': 'Valid until Dec 26',
        'type': 'promotion',
        'icon': Icons.local_offer,
      },
      {
        'title': 'Special Offer',
        'subtitle': 'Book 3 times and get the 4th booking free',
        'time': 'Limited time offer',
        'type': 'promotion',
        'icon': Icons.card_giftcard,
      },
      {
        'title': 'Weather Alert',
        'subtitle': 'Possible rain tomorrow evening - Check your booking',
        'time': 'Weather forecast updated',
        'type': 'alert',
        'icon': Icons.wb_cloudy,
      },
      {
        'title': 'New Court Available',
        'subtitle': 'Premium pitch now available at Elite Sports Arena',
        'time': 'Available from tomorrow',
        'type': 'info',
        'icon': Icons.star,
      },
    ];
   print("You are in AlertsPage");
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
          // عنوان الصفحة
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Alerts & Notifications',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),

          Expanded(
            child: upcomingBookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none_rounded, color: Colors.grey.shade700, size: 48),
                        const SizedBox(height: 16),
                        Text('No alerts yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('You\'re all caught up!', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: upcomingBookings.length,
                    itemBuilder: (listContext, index) {
                      final alert = upcomingBookings[index];
                      return _buildAlertCard(
                        listContext,
                        alert['title'] as String,
                        alert['subtitle'] as String,
                        alert['time'] as String,
                        alert['type'] as String,
                        alert['icon'] as IconData,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(BuildContext context, String title, String subtitle, String time, String type, IconData icon) {
    Color accentColor;
    Color backgroundColor;

    switch (type) {
      case 'booking':
        accentColor = _accentGreen;
        backgroundColor = _accentGreen.withValues(alpha: 0.15);
        break;
      case 'promotion':
        accentColor = Color(0xFFFFB84D);
        backgroundColor = Color(0xFFFFB84D).withValues(alpha: 0.15);
        break;
      case 'alert':
        accentColor = Color(0xFFFF6B6B);
        backgroundColor = Color(0xFFFF6B6B).withValues(alpha: 0.15);
        break;
      default:
        accentColor = Color(0xFF4ECDC4);
        backgroundColor = Color(0xFF4ECDC4).withValues(alpha: 0.15);
    }

    return GestureDetector(
      onTap: () {
        // Handle alert tap - Show detailed dialog
        _showAlertDialog(context, title, subtitle, time, type, icon);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1A1A1A)),
        ),
        child: Row(
          children: [
            // الأيقونة الملونة
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 28),
            ),
            const SizedBox(width: 14),
            // المحتوى
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Colors.grey.shade600, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        time,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // السهم
            Icon(Icons.chevron_right, color: Colors.grey.shade700, size: 20),
          ],
        ),
      ),
    );
  }

  void _showAlertDialog(BuildContext context, String title, String subtitle, String time, String type, IconData icon) {
    Color accentColor;
    Color backgroundColor;

    switch (type) {
      case 'booking':
        accentColor = _accentGreen;
        backgroundColor = _accentGreen.withValues(alpha: 0.15);
        break;
      case 'promotion':
        accentColor = Color(0xFFFFB84D);
        backgroundColor = Color(0xFFFFB84D).withValues(alpha: 0.15);
        break;
      case 'alert':
        accentColor = Color(0xFFFF6B6B);
        backgroundColor = Color(0xFFFF6B6B).withValues(alpha: 0.15);
        break;
      default:
        accentColor = Color(0xFF4ECDC4);
        backgroundColor = Color(0xFF4ECDC4).withValues(alpha: 0.15);
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1A1A1A)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الأيقونة العلوية الكبيرة
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: accentColor, size: 44),
                ),
                const SizedBox(height: 20),

                // العنوان
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // الوصف
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),

                // الوقت
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, color: accentColor, size: 14),
                      const SizedBox(width: 8),
                      Text(
                        time,
                        style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // الأزرار
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1A1A1A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Dismiss', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          // Handle action based on type
                          if (type == 'booking') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Booking confirmed!'),
                                backgroundColor: accentColor,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          } else if (type == 'promotion') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Offer applied!'),
                                backgroundColor: accentColor,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Take Action', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
