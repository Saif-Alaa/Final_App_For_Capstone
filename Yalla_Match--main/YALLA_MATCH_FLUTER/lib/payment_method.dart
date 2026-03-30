import 'package:flutter/material.dart';
import 'payment_data.dart';

const Color _bgColor = Color(0xFF050505);

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});

  @override
  Widget build(BuildContext context) {
      print("You are in PaymentMethodsPage");

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Payment Methods',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              // إضافة بطاقة جديدة
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          children: [
            // قائمة طرق الدفع
            _buildPaymentOption(
              context,
              title: 'Visa',
              logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/d/d6/Visa_2021.svg', // يمكنك استبدالها بأيقونة محلياً
              isSvg: true,
            ),
            _buildDivider(),
            _buildPaymentOption(
              context,
              title: 'MasterCard',
              logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/1280px-Mastercard-logo.svg.png',
            ),
            _buildDivider(),
            _buildPaymentOption(
              context,
              title: 'PayPal',
              logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/b/b5/PayPal.svg',
              isSvg: true,
            ),
            _buildDivider(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(BuildContext context, {required String title, required String logoUrl, bool isSvg = false}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      leading: Container(
        width: 60,
        height: 40,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A), // خلفية داكنة للأيقونة
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF333333)),
        ),
        child: Image.network(
          logoUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.credit_card, color: Colors.white),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddPaymentPage()),
        );
      },
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Divider(color: Color(0xFF1A1A1A), height: 1),
    );
  }
}
