import 'package:flutter/material.dart';
import 'main.dart';

const Color _bgColor = Color(0xFF050505);
const Color _cardBg = Color(0xFF0F0F0F);
const Color _accentGreen = Color(0xFF67F9AD);

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _language = 'Arabic';

  void _showLanguagePicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              const Text('Choose language', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ListTile(
                title: const Text('Arabic'),
                trailing: _language == 'Arabic' ? const Icon(Icons.check, color: _accentGreen) : null,
                onTap: () {
                  setModalState(() => _language = 'Arabic');
                  setState(() => _language = 'Arabic');
                  Navigator.of(ctx).pop();
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: _language == 'English' ? const Icon(Icons.check, color: _accentGreen) : null,
                onTap: () {
                  setModalState(() => _language = 'English');
                  setState(() => _language = 'English');
                  Navigator.of(ctx).pop();
                },
              ),
              const SizedBox(height: 12),
            ],
          );
        });
      },
    );
  }

  void _openPolicy(String title, String content) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PolicyPage(title: title, content: content)));
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () {
            Navigator.of(context).pop(); // close dialog
            // Navigate to LoginPage and clear navigation stack
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          }, child: const Text('Confirm')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _cardBg, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                CircleAvatar(radius: 28, backgroundColor: _accentGreen, child: const Text('U', style: TextStyle(color: Colors.black))),
                const SizedBox(width: 12),
                Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Username', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      SizedBox(height: 4),
                      Text('user@example.com', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(onPressed: () {}, icon: const Icon(Icons.edit, color: Colors.white))
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            color: _cardBg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline, color: Colors.white),
                  title: const Text('Account Info', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('Edit profile', style: TextStyle(color: Colors.grey)),
                  onTap: () {},
                ),
                const Divider(color: Colors.black26, height: 1),
                ListTile(
                  leading: const Icon(Icons.language, color: Colors.white),
                  title: const Text('Language', style: TextStyle(color: Colors.white)),
                  subtitle: Text(_language, style: const TextStyle(color: Colors.grey)),
                  onTap: _showLanguagePicker,
                ),
                const Divider(color: Colors.black26, height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined, color: Colors.white),
                  title: const Text('Privacy Policy', style: TextStyle(color: Colors.white)),
                  onTap: () => _openPolicy('Privacy Policy', 'This is the Privacy Policy page. Put your policy text here.'),
                ),
                const Divider(color: Colors.black26, height: 1),
                ListTile(
                  leading: const Icon(Icons.article_outlined, color: Colors.white),
                  title: const Text('Terms & Conditions', style: TextStyle(color: Colors.white)),
                  onTap: () => _openPolicy('Terms & Conditions', 'This is the Terms & Conditions page. Put your terms text here.'),
                ),
                const Divider(color: Colors.black26, height: 1),
                ListTile(
                  leading: const Icon(Icons.copyright, color: Colors.white),
                  title: const Text('Copyright', style: TextStyle(color: Colors.white)),
                  subtitle: const Text('All rights reserved', style: TextStyle(color: Colors.grey)),
                  onTap: () => _openPolicy('Copyright', '© 2026 YALLA MATCH. All rights reserved.'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          TextButton(
            style: TextButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: _logout,
            child: const Text('Log Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class PolicyPage extends StatelessWidget {
  final String title;
  final String content;
  const PolicyPage({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _cardBg, borderRadius: BorderRadius.circular(12)),
          child: Text(content, style: const TextStyle(color: Colors.white70)),
        ),
      ),
    );
  }
}
