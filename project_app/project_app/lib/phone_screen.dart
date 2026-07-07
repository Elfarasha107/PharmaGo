import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'otp_screen.dart';
import 'api_service.dart';

class PhoneScreen extends StatefulWidget {
  @override
  _PhoneScreenState createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  String fullPhoneNumber = "";
  bool isLoading = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

 Future<void> goToOtp() async {
  String phone = fullPhoneNumber.replaceAll("+20", "0").replaceAll(" ", "");

  if (phone.isEmpty) {
    showMessage("ادخل رقم الهاتف");
    return;
  }

  if (phone.length != 11) {
    showMessage("رقم الهاتف لازم يكون 11 رقم");
    return;
  }

  setState(() => isLoading = true);

  try {
    final exists = await ApiService.checkPhoneExists(phone);

    if (!mounted) return;

    if (exists) {
      showMessage("الرقم مسجل بالفعل");
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OTPScreen(phone: phone),
        ),
      );
    }
  } catch (e) {
    showMessage("مش قادر أوصل للسيرفر");
    print(e);
  } finally {
    if (mounted) setState(() => isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "مرحباً بك في تطبيق PharmaGo",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text("التسجيل من خلال الهاتف", style: TextStyle(color: Colors.grey)),
              SizedBox(height: 30),
              Text("رقم الهاتف", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              IntlPhoneField(
                initialCountryCode: 'EG',
                decoration: InputDecoration(
                  hintText: "رقم الهاتف",
                  filled: true,
                  fillColor: Color(0xFFEDEDED),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (phone) {
                  fullPhoneNumber = phone.completeNumber;
                },
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : goToOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text("استمرار", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
