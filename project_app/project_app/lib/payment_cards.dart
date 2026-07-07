import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentCardsScreen extends StatefulWidget {
  @override
  State<PaymentCardsScreen> createState() => _PaymentCardsScreenState();
}

class _PaymentCardsScreenState extends State<PaymentCardsScreen> {
  final TextEditingController cardHolderController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  String savedLast4 = "";
  String savedHolder = "";
  String savedExpiry = "";

  @override
  void initState() {
    super.initState();
    loadSavedCard();
  }

  @override
  void dispose() {
    cardHolderController.dispose();
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  Future<void> loadSavedCard() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      savedLast4 = prefs.getString("payment_card_last4") ?? "";
      savedHolder = prefs.getString("payment_card_holder") ?? "";
      savedExpiry = prefs.getString("payment_card_expiry") ?? "";

      cardHolderController.text = savedHolder;
      expiryController.text = savedExpiry;
    });
  }

  String cleanCardNumber(String value) {
    return value.replaceAll(" ", "");
  }

  Future<void> saveCard() async {
    final holder = cardHolderController.text.trim();
    final cardNumber = cleanCardNumber(cardNumberController.text.trim());
    final expiry = expiryController.text.trim();
    final cvv = cvvController.text.trim();

    if (holder.isEmpty) {
      showMessage("من فضلك ادخل اسم صاحب البطاقة");
      return;
    }

    if (cardNumber.length != 16) {
      showMessage("رقم البطاقة يجب أن يكون 16 رقم");
      return;
    }

    if (expiry.length != 5 || !expiry.contains("/")) {
      showMessage("اكتب تاريخ الانتهاء بهذا الشكل MM/YY");
      return;
    }

    if (cvv.length < 3) {
      showMessage("من فضلك ادخل CVV صحيح");
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final last4 = cardNumber.substring(cardNumber.length - 4);

    await prefs.setString("payment_card_last4", last4);
    await prefs.setString("payment_card_holder", holder);
    await prefs.setString("payment_card_expiry", expiry);

    setState(() {
      savedLast4 = last4;
      savedHolder = holder;
      savedExpiry = expiry;
    });

    cvvController.clear();

    showMessage("تم حفظ بيانات الدفع");
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  Widget buildInput({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF333333),
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 8),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textAlign: TextAlign.right,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(
                color: Color(0xFF12C98B),
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSavedCard() {
    if (savedLast4.isEmpty) {
      return SizedBox();
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 22),
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color(0xFF12C98B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(
            Icons.credit_card,
            color: Colors.white,
            size: 32,
          ),

          SizedBox(height: 18),

          Text(
            "**** **** **** $savedLast4",
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          SizedBox(height: 12),

          Text(
            savedHolder,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
            ),
          ),

          SizedBox(height: 4),

          Text(
            "ينتهي في: $savedExpiry",
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: Text(
            "كروت الدفع",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.arrow_forward,
                color: Colors.black,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),

        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              buildSavedCard(),

              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    buildInput(
                      label: "اسم صاحب البطاقة",
                      hint: "اسم صاحب البطاقة",
                      controller: cardHolderController,
                      keyboardType: TextInputType.name,
                    ),

                    SizedBox(height: 24),

                    buildInput(
                      label: "رقم البطاقة",
                      hint: "0000 0000 0000 0000",
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(16),
                        CardNumberFormatter(),
                      ],
                    ),

                    SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: buildInput(
                            label: "تاريخ الانتهاء",
                            hint: "MM/YY",
                            controller: expiryController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                              ExpiryDateFormatter(),
                            ],
                          ),
                        ),

                        SizedBox(width: 14),

                        Expanded(
                          child: buildInput(
                            label: "CVV",
                            hint: "123",
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(4),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 55),

                    Center(
                      child: SizedBox(
                        width: 300,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: saveCard,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF12C98B),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          child: Text(
                            "حفظ بيانات الدفع",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(" ", "");

    final buffer = StringBuffer();

    for (int i = 0; i < digitsOnly.length; i++) {
      buffer.write(digitsOnly[i]);

      final int index = i + 1;
      if (index % 4 == 0 && index != digitsOnly.length) {
        buffer.write(" ");
      }
    }

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll("/", "");

    final buffer = StringBuffer();

    for (int i = 0; i < digitsOnly.length; i++) {
      if (i == 2) {
        buffer.write("/");
      }
      buffer.write(digitsOnly[i]);
    }

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}