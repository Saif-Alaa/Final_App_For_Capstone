import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'sign_up.dart';
import 'forgot_password.dart';
import 'home_page.dart';
import 'court_management.dart';

void main() {
  runApp(const YallahMatchLoginApp());
}

class YallahMatchLoginApp extends StatelessWidget {
  const YallahMatchLoginApp({super.key});

  @override
  Widget build(BuildContext context) {
      print("You are in main.dart");

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050505),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isLoading = false; // Loader flag
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> login() async {
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final url = Uri.parse("https://689f5fa73fed484cf879fb8e.mockapi.io/User");

    try {
      final res = await http.get(url);
      final data = jsonDecode(res.body);

      bool found = false;
      String role = 'user';

   String userId = '';

for (var user in data) {
  if (user["Email"] == email && user["Password"] == password) {
    found = true;
    role = user["Role"].toString().toLowerCase();
    userId = user["id"]; // مهم
    break;
  }
}

      if (found) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login Success")),
        );

if (role == 'admin') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => CourtManagementPage(ownerId: userId),
    ),
  );
} else {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => HomePage(userId: userId), // هنا التعديل
    ),
  );
}
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Wrong Email or Password")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _controller,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.fastOutSlowIn,
                      bottom: _isHovered ? 120 : 30,
                      right: _isHovered ? 80 : 40,
                      child: AnimatedScale(
                        scale: _isHovered ? 1.2 : 1.0,
                        duration: const Duration(milliseconds: 800),
                        child: AnimatedRotation(
                          turns: _isHovered ? 1.0 : 0,
                          duration: const Duration(milliseconds: 800),
                          child: Opacity(
                            opacity: _isHovered ? 0.3 : 0.15,
                            child: const Text(
                              '⚽',
                              style: TextStyle(fontSize: 130, color: Color(0xFF333333)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    MouseRegion(
                      onEnter: (_) => setState(() => _isHovered = true),
                      onExit: (_) => setState(() => _isHovered = false),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 380,
                        padding: const EdgeInsets.all(40),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F0F0F),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: _isHovered ? const Color(0xFF67F9AD) : const Color(0xFF1A1A1A),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromARGB(
                                  (0.8 * 255).round(),
                                  (Colors.black.r * 255.0).round(),
                                  (Colors.black.g * 255.0).round(),
                                  (Colors.black.b * 255.0).round()),
                              blurRadius: 50,
                              offset: const Offset(0, 20),
                            )
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'YALLAH MATCH',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF161616),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFF222222)),
                                    ),
                                    child: const Center(
                                      child: Text('G', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF161616),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFF222222)),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.facebook, size: 18, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 25),
                            _buildDivider(),
                            const SizedBox(height: 20),
                            _buildTextField('Email Address', false, controller: _emailController),
                            const SizedBox(height: 12),
                            _buildTextField('Password', true, controller: _passwordController),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF67F9AD),
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                  textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                ),
                                child: _isLoading
                                    ? const CircularProgressIndicator(color: Colors.black)
                                    : const Text('START MATCH'),
                              ),
                            ),
                            const SizedBox(height: 25),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
                                );
                              },
                              child: const Text('Forgot Password?', style: TextStyle(color: Color(0xFF67F9AD))),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('New Player? ', style: TextStyle(color: Color(0xFF444444))),
                                GestureDetector(
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpPage())),
                                  child: const Text('Join Now', style: TextStyle(color: Color(0xFF67F9AD), fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: const Color(0xFF1A1A1A), thickness: 1)),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text('TEAM LINEUP', style: TextStyle(color: Color(0xFF333333), fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        Expanded(child: Divider(color: const Color(0xFF1A1A1A), thickness: 1)),
      ],
    );
  }

  Widget _buildTextField(String hint, bool isPassword, {TextEditingController? controller}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFF0A0A0A),
        contentPadding: const EdgeInsets.all(18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF222222)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF67F9AD)),
        ),
      ),
    );
  }
}