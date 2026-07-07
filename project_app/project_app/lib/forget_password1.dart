import 'package:flutter/material.dart';
import 'otp_screen.dart';
import 'api_service.dart';

class forgetpassword extends StatefulWidget {
  @override
  _forgetpasswordState createState() => _forgetpasswordState();
}

class _forgetpasswordState extends State<forgetpassword> { 
  TextEditingController emailOrPhoneController = TextEditingController();

  bool isLoading = false;

  Future<void> goToOtp() async {
    String emailOrPhone = emailOrPhoneController.text.trim();

    if (emailOrPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
          content: Text("من فضلك ادخل رقم الهاتف أو البريد الإلكتروني"),
        ),
      );
      return;
    }

      setState(() => isLoading = true);

      try {
        final exists = await ApiService.checkAccountExists(emailOrPhone);
        if (!mounted) return;

        if (exists) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OTPScreen(
                phone: emailOrPhone,
                isForgetPassword: true,
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("الهاتف أو الإيميل غير موجود")),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("مش قادر أوصل للسيرفر")),
        );
        print(e);
      } finally {
        if (mounted) setState(() => isLoading = false);
      }
  }

  @override
  void dispose() {
    emailOrPhoneController.dispose();
    super.dispose();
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

              /// رجوع
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

              SizedBox(height: 20),

              Text(
                "نسيت كلمة المرور",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 30),

              Text(
                "رقم الهاتف أو البريد الإلكتروني",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 10),

              /// رقم الهاتف أو الإيميل
              TextField(
                controller: emailOrPhoneController,
                keyboardType: TextInputType.emailAddress,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: "رقم الهاتف أو البريد الإلكتروني",
                  filled: true,
                  fillColor: Color(0xFFEDEDED),
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 30),

              /// استمرار
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : goToOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          "استمرار",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}