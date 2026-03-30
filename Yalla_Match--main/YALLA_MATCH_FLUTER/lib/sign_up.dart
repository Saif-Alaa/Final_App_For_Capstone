import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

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
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> signUp() async {
    final email = emailController.text.trim();
    final pass = passwordController.text;
    final confirm = confirmController.text;

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an email')));
      return;
    }
    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password must be at least 6 characters')));
      return;
    }
    if (pass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    final url = Uri.parse("https://689f5fa73fed484cf879fb8e.mockapi.io/User");
    try {
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "Fris_Name": firstNameController.text,
          "Last_Name": lastNameController.text,
          "Phone": phoneController.text,
          "Email": email,
          "Password": pass,
          "Confrime_Password": confirm,
          "Role": "User"
        }),
      );

      if (res.statusCode == 201) {
        final data = jsonDecode(res.body);
        final userId = data["id"]; // مهم

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created')));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(userId: userId),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error creating account')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: Center(
        child: SingleChildScrollView(
          child: SlideTransition(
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
                          child: const Text('⚽', style: TextStyle(fontSize: 130, color: Color(0xFF333333))),
                        ),
                      ),
                    ),
                  ),
                  MouseRegion(
                    onEnter: (_) => setState(() => _isHovered = true),
                    onExit: (_) => setState(() => _isHovered = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 420,
                      margin: const EdgeInsets.symmetric(horizontal: 15),
                      padding: const EdgeInsets.all(35),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F0F0F),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: _isHovered ? const Color(0xFF67F9AD) : const Color(0xFF1A1A1A),
                        ),
                        boxShadow: [
                          BoxShadow(
                              color: Color.fromARGB((0.8 * 255).round(), 0, 0, 0),
                              blurRadius: 50,
                              offset: const Offset(0, 20))
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Create Account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                          const SizedBox(height: 10),
                          const Text('Join the league and start booking', style: TextStyle(color: Color(0xFF666666), fontSize: 14)),
                          const SizedBox(height: 25),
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
                          const SizedBox(height: 20),
                          _buildDivider('PLAYER DETAILS'),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(child: _buildTextField('First Name', controller: firstNameController)),
                              const SizedBox(width: 10),
                              Expanded(child: _buildTextField('Last Name', controller: lastNameController)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildTextField('Email Address', controller: emailController),
                          const SizedBox(height: 12),
                          _buildTextField('Phone Number', keyboardType: TextInputType.phone, controller: phoneController),
                          const SizedBox(height: 12),
                          _buildTextField('Create Password', isPassword: true, controller: passwordController),
                          const SizedBox(height: 12),
                          _buildTextField('Confirm Password', isPassword: true, controller: confirmController),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: signUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF67F9AD),
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              child: const Text('JOIN THE TEAM'),
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Already a player? ', style: TextStyle(color: Color(0xFF444444))),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Text('Sign In', style: TextStyle(color: Color(0xFF67F9AD), fontWeight: FontWeight.bold)),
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
        ),
      ),
    );
  }

  Widget _buildDivider(String text) {
    return Row(
      children: [
        Expanded(child: Divider(color: const Color(0xFF1A1A1A), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(text, style: const TextStyle(color: Color(0xFF333333), fontSize: 10, fontWeight: FontWeight.bold)),
        ),
        Expanded(child: Divider(color: const Color(0xFF1A1A1A), thickness: 1)),
      ],
    );
  }

  Widget _buildTextField(String hint,
      {bool isPassword = false,
      TextInputType keyboardType = TextInputType.text,
      TextEditingController? controller}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF666666)),
        filled: true,
        fillColor: const Color(0xFF0A0A0A),
        contentPadding: const EdgeInsets.all(16),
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