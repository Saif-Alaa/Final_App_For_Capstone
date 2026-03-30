import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color _bgColor = Color(0xFF050505);
const Color _accentGreen = Color(0xFF1E880E); // الأخضر الغامق اللي في الصورة
const Color _inputFill = Color(0xFF1A1A1A);

// TextInputFormatter مخصص للشهر (حد أقصى 12)
class MonthInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final int? value = int.tryParse(newValue.text);
    if (value != null && value > 12) {
      return oldValue;
    }
    return newValue;
  }
}

// TextInputFormatter مخصص لرقم البطاقة (مسافة بعد كل 4 أرقام)
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    String text = newValue.text.replaceAll(' ', '');
    
    if (text.isEmpty) return newValue;
    
    StringBuffer buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      if ((i + 1) % 4 == 0 && (i + 1) != text.length) {
        buffer.write(' ');
      }
    }
    
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.toString().length),
    );
  }
}

class AddPaymentPage extends StatefulWidget {
  const AddPaymentPage({super.key});

  @override
  State<AddPaymentPage> createState() => _AddPaymentPageState();
}

class _AddPaymentPageState extends State<AddPaymentPage> {
  int _selectedMethod = 1; // 0: PayPal, 1: MasterCard, 2: Visa

  @override
  Widget build(BuildContext context) {
      print("You are in AddPaymentPage");

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.grey, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add Payment Methods', 
          style: TextStyle(color: Colors.white, fontSize: 16)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter your payment details', 
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(color: Colors.grey, fontSize: 13),
                children: [
                  TextSpan(text: 'By continuing you agree to our '),
                  TextSpan(text: 'Terms', style: TextStyle(color: Colors.blueAccent)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // اختيارات الفيزا والماستر كارد (اللوجو)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildMethodLogo(0, 'https://upload.wikimedia.org/wikipedia/commons/b/b5/PayPal.svg'),
                const SizedBox(width: 20),
                _buildMethodLogo(1, 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2a/Mastercard-logo.svg/1280px-Mastercard-logo.svg.png'),
                const SizedBox(width: 20),
                _buildMethodLogo(2, 'https://upload.wikimedia.org/wikipedia/commons/d/d6/Visa_2021.svg'),
              ],
            ),
            const SizedBox(height: 40),

            // الحقول النصية
            _buildLabel('Cardholder name'),
            _buildTextField('Saif ALAA', isItalic: true),
            
            const SizedBox(height: 20),
            _buildLabel('Card Number'),
            _buildTextField('**** **** **** 3947', numericOnly: true, maxLength: 19, additionalFormatter: CardNumberInputFormatter()),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Exp Month'),
                      _buildTextField('12', numericOnly: true, maxLength: 2, additionalFormatter: MonthInputFormatter()),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Exp Year'),
                      _buildTextField('2024', numericOnly: true, maxLength: 4),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            _buildLabel('CVC'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 150, child: _buildTextField('123', numericOnly: true, maxLength: 3)),
                const SizedBox(width: 20),
                const Expanded(
                  child: Text(
                    '3 or 4 digits usually found on the signature strip',
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),
            // زرار Add Now
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentGreen,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Add now', 
                style: TextStyle(color: Colors.white, fontSize: 16, fontStyle: FontStyle.italic)),
            ),
          ],
        ),
      ),
    );
  }

  // ودجت اللوجو مع علامة الصح الخضراء
  Widget _buildMethodLogo(int index, String url) {
    bool isSelected = _selectedMethod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 70,
            height: 50,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _inputFill,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isSelected ? Colors.white24 : Colors.transparent),
            ),
            child: Image.network(url, fit: BoxFit.contain),
          ),
          if (isSelected)
            const Positioned(
              bottom: -5,
              right: -5,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Colors.white,
                child: Icon(Icons.check_circle, color: Color(0xFF00D287), size: 20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 14)),
    );
  }

  Widget _buildTextField(String hint, {bool isItalic = false, bool numericOnly = false, int? maxLength, TextInputFormatter? additionalFormatter}) {
    List<TextInputFormatter> formatters = [];
    if (numericOnly) {
      formatters.add(FilteringTextInputFormatter.digitsOnly);
    }
    if (additionalFormatter != null) {
      formatters.add(additionalFormatter);
    }
    if (maxLength != null) {
      formatters.add(LengthLimitingTextInputFormatter(maxLength));
    }
    
    return TextField(
      style: TextStyle(color: Colors.white, fontStyle: isItalic ? FontStyle.italic : FontStyle.normal),
      keyboardType: numericOnly ? TextInputType.number : TextInputType.text,
      inputFormatters: formatters,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: _inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }
}
