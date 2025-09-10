import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/screens/HomeScreen.dart';

class PaymentScreen extends StatefulWidget {
  final double price;
  final String title;

  const PaymentScreen({
    super.key,
    required this.price,
    required this.title,
  });

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _selectedPlan;

  final TextEditingController cardHolderName = TextEditingController();
  final TextEditingController cardNumber = TextEditingController();
  final TextEditingController cvv = TextEditingController();
  final TextEditingController expiryDate = TextEditingController();

  // Form key for validation
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // Clean up controllers
    cardHolderName.dispose();
    cardNumber.dispose();
    cvv.dispose();
    expiryDate.dispose();
    super.dispose();
  }
  Future<void> _savePayment() async {
    final supabase = Supabase.instance.client;
    try {
      final response = await supabase.from('payments').insert({
        'card_name': cardHolderName.text,
        'card_number': cardNumber.text.replaceAll(' ', ''),
        'expiry_date': _convertExpiryToDate(expiryDate.text),
        'cvv': cvv.text,
        'amount': widget.price,
      }).select(); // <- important, returns inserted row(s)

      print("Inserted: $response");
    } catch (e) {
      print("Insert failed: $e");
    }
  }
  String _convertExpiryToDate(String expiry) {
    final parts = expiry.split('/');
    final month = parts[0].padLeft(2, '0');
    final year = '20${parts[1]}'; // "29" → "2029"
    return "$year-$month-01"; // e.g. "2029-12-01"
  }


  Widget paymentCard({
    required String planId,
    required String imagePath,
    required String title,
  }) {
    final isSelected = _selectedPlan == planId;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlan = planId;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(
            height: 20,
          ),
          TextFormField(
            controller: cardHolderName,
            decoration: InputDecoration(
              focusColor: Colors.grey,
              hintText: "Card Holder Name",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Card holder name is required";
              }
              if (value.trim().length < 2) {
                return "Name must be at least 2 characters";
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          // Card number field
          TextFormField(
            controller: cardNumber,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
              _CardNumberFormatter(),
            ],
            decoration: InputDecoration(
              focusColor: Colors.grey,
              hintText: "Card Number",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Card number is required";
              }

              final cleanValue = value.replaceAll(' ', '');
              if (cleanValue.length < 13 || cleanValue.length > 19) {
                return "Invalid card number length";
              }

              // Basic Luhn algorithm check
              if (!_isValidCardNumber(cleanValue)) {
                return "Invalid card number";
              }

              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4), // Some cards have 4-digit CVV
                  ],
                  controller: cvv,
                  keyboardType: TextInputType.number,
                  obscureText: true, // Hide CVV for security
                  decoration: InputDecoration(
                    focusColor: Colors.grey,
                    hintText: "CVV",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "CVV required";
                    }
                    if (value.length < 3 || value.length > 4) {
                      return "Invalid CVV";
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: expiryDate,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "MM/YY",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                    _ExpiryDateFormatter(),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Required";
                    }

                    final cleanValue = value.replaceAll('/', '');
                    if (cleanValue.length != 4) {
                      return "Enter MM/YY";
                    }

                    final month = int.tryParse(cleanValue.substring(0, 2));
                    final year = int.tryParse(cleanValue.substring(2));

                    if (month == null || month < 1 || month > 12) {
                      return "Invalid month";
                    }

                    final now = DateTime.now();
                    final fourDigitYear = 2000 + year!;
                    final expiryDate = DateTime(fourDigitYear, month + 1, 0);

                    if (expiryDate.isBefore(now)) {
                      return "Expired";
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isValidCardNumber(String cardNumber) {
    // Remove spaces or dashes
    cardNumber = cardNumber.replaceAll(RegExp(r'\s+|-'), '');

    // Must be digits only
    if (!RegExp(r'^\d+$').hasMatch(cardNumber)) return false;

    // Check plausible length
    if (cardNumber.length < 13 || cardNumber.length > 19) return false;

    int sum = 0;
    bool alternate = false;

    for (int i = cardNumber.length - 1; i >= 0; i--) {
      int n = int.parse(cardNumber[i]);

      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }

      sum += n;
      alternate = !alternate;
    }

    return (sum % 10) == 0;
  }

  // Method to handle payment validation and processing
  void _handlePayment() async {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Processing payment of \$${widget.price.toStringAsFixed(2)}..."),
          backgroundColor: Colors.green,
        ),
      );

      await _savePayment();

      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user != null) {
        await supabase.from('users').update({'is_premium': true}).eq('id', user.id);
      }

      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => HomeScreen(),),);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Payment successful! You are now Premium 🎉")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please correct the errors above"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Align(
          alignment: Alignment.topLeft,
          child: Text("Payment Details"),
        ),
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PaymentCard(
                userName: cardHolderName.text,
                cardNumber: cardNumber.text,
                cardType: "VISA",
              ),
              const SizedBox(height: 20),
              // Payment form
              Expanded(
                child: paymentCard(
                  planId: "default",
                  imagePath: "",
                  title: "Payment",
                ),
              ),

              // Price and pay button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Total: \$${widget.price.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _handlePayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFFB3C6),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: Text(
                        "Pay Now",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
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
    );
  }
}

// Custom formatter for card number spacing
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(text[i]);
    }

    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

// Custom formatter for expiry date
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text.replaceAll('/', '');

    if (text.length >= 2) {
      final month = text.substring(0, 2);
      final year = text.length > 2 ? text.substring(2) : '';
      final formatted = year.isEmpty ? month : '$month/$year';

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }

    return newValue;
  }
}

class PaymentCard extends StatelessWidget {
  final String userName;
  final String cardNumber;
  final String cardType;

  const PaymentCard({
    super.key,
    required this.userName,
    required this.cardNumber,
    required this.cardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFC2D1), Color(0xFFFF8FAB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cardType,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Icon(Icons.contactless, color: Colors.white70),
            ],
          ),
          const SizedBox(height: 30),

          Text(
            cardNumber.isNotEmpty
                ? _formatCardNumber(cardNumber)
                : "**** **** **** ****",
            style: const TextStyle(
              fontSize: 20,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),

          Text(
            userName.isNotEmpty ? userName.toUpperCase() : "CARDHOLDER NAME",
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 20),

          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              cardType.toUpperCase(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCardNumber(String number) {
    final cleaned = number.replaceAll(' ', '');
    if (cleaned.length <= 4) return cleaned;

    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }
}