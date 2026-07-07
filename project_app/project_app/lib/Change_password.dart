import 'package:flutter/material.dart';
import 'HomeScreen.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profilescreen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String identifier;
  final bool goProfileAfterReset;
  

  ResetPasswordScreen({required this.identifier,this.goProfileAfterReset = false,});

  @override
  _ResetPasswordScreenState createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool isNewPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  Future<void> confirmPassword() async {
    String newPassword = newPasswordController.text.trim();
    String confirmPassword = confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل كلمة المرور")),
      );
      return;
    }

    if (newPassword.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("كلمة المرور لازم تكون 6 حروف أو أرقام على الأقل")),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("كلمة المرور غير متطابقة")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.resetPassword(
        identifier: widget.identifier,
        newPassword: newPassword,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setBool("isLoggedIn", true);
        await prefs.setInt("user_id", user?["id"] ?? 0);
        await prefs.setString("token", data["token"]?.toString() ?? "");
        await prefs.setString("user_role", data["role"]?.toString() ?? "");
        await prefs.setString("user_name", user?["name"]?.toString() ?? "");
        await prefs.setString("user_email", user?["email"]?.toString() ?? "");
        await prefs.setString("user_phone", user?["phone"]?.toString() ?? "");
        await prefs.setString("user_gender", user?["gender"]?.toString() ?? "");

        if (widget.goProfileAfterReset) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
            (route) => false,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"])),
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
    newPasswordController.dispose();
    confirmPasswordController.dispose();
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

              /// سهم الرجوع فوق على اليمين
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),

              SizedBox(height: 30),

              /// عنوان البوكس الأول
              Text(
                "ادخال كلمة المرور الجديدة",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              SizedBox(height: 10),

              /// بوكس كلمة المرور الجديدة
              TextField(
                controller: newPasswordController,
                obscureText: isNewPasswordHidden,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: "كلمة المرور الجديدة",
                  filled: true,
                  fillColor: Color(0xFFEDEDED),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isNewPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        isNewPasswordHidden = !isNewPasswordHidden;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 25),

              /// عنوان البوكس الثاني
              Text(
                "تأكيد كلمة المرور",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              SizedBox(height: 10),

              /// بوكس تأكيد كلمة المرور
              TextField(
                controller: confirmPasswordController,
                obscureText: isConfirmPasswordHidden,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: "تأكيد كلمة المرور",
                  filled: true,
                  fillColor: Color(0xFFEDEDED),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isConfirmPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        isConfirmPasswordHidden = !isConfirmPasswordHidden;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              Spacer(),

              /// زرار تأكيد تحت خالص
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : confirmPassword,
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
                          "تأكيد",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}