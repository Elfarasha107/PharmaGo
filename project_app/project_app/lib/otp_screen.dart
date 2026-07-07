import 'package:flutter/material.dart';
import 'dart:async';
import 'complete_profile_screen.dart';
import 'Change_password.dart';

class OTPScreen extends StatefulWidget {
  final String phone;
  final bool isForgetPassword;

  OTPScreen({
    required this.phone,
    this.isForgetPassword = false,
  });

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  int seconds = 48;
  Timer? timer;
  bool isLoading = false;
  bool isResending = false;

  List<TextEditingController> controllers =
      List.generate(6, (index) => TextEditingController());

  List<FocusNode> focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (seconds > 0) {
        setState(() => seconds--);
      } else {
        t.cancel();
      }
    });
  }

  String getOtpCode() {
    return controllers.map((c) => c.text.trim()).join();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> verifyOtp() async {
    final otp = getOtpCode();

    if (otp.length != 6) {
      showMessage("ادخل كود التحقق كامل");
      return;
    }

    if (otp == "123456") {
      if (widget.isForgetPassword) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(
              identifier: widget.phone,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CompleteProfileScreen(phone: widget.phone),
          ),
        );
      }
    } else {
      showMessage("الكود غير صحيح");
    }
}

  Future<void> resendCode() async {
    setState(() => isResending = true);

    await Future.delayed(Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() {
      seconds = 48;
      isResending = false;
    });

    startTimer();
    showMessage("الكود الثابت هو 123456");
  }

  @override
  void dispose() {
    timer?.cancel();
    for (var c in controllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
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
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "ادخل رمز التحقق",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text("تم إرسال الكود إلى:"),
              Text(widget.phone, style: TextStyle(color: Colors.blue)),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: TextField(
                      controller: controllers[index],
                      focusNode: focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      decoration: InputDecoration(
                        counterText: "",
                        filled: true,
                        fillColor: Color(0xFFEDEDED),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          FocusScope.of(context).requestFocus(focusNodes[index + 1]);
                        }
                        if (value.isEmpty && index > 0) {
                          FocusScope.of(context).requestFocus(focusNodes[index - 1]);
                        }
                      },
                    ),
                  );
                }),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : verifyOtp,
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
                      : Text("تأكيد", style: TextStyle(color: Colors.white)),
                ),
              ),
              SizedBox(height: 20),
              Center(
                child: seconds > 0
                    ? Text("إعادة الإرسال بعد $seconds ثانية")
                    : TextButton(
                        onPressed: isResending ? null : resendCode,
                        child: Text(isResending ? "جاري الإرسال..." : "إعادة إرسال الرمز"),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
