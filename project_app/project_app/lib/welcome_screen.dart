import 'package:flutter/material.dart';
import 'HomeScreen.dart';
import 'phone_screen.dart';
import 'forget_password1.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomeScreen extends StatefulWidget {
  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool isPasswordHidden = true;
  bool isLoading = false;

  final TextEditingController emailOrPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailOrPhoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> loginUser() async {
    final emailOrPhone = emailOrPhoneController.text.trim();
    final password = passwordController.text.trim();

    if (emailOrPhone.isEmpty || password.isEmpty) {
      showMessage("ادخل البريد/رقم الهاتف وكلمة المرور");
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.login(
        emailOrPhone: emailOrPhone,
        password: password,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setBool("isLoggedIn", true);
        await prefs.setInt("user_id", user?["id"] ?? 0);
        await prefs.setString("token", data["token"]?.toString() ?? "");
        await prefs.setString("user_role", data["role"]?.toString() ?? user?["role"]?.toString() ?? "");
        await prefs.setString("user_name", user?["name"]?.toString() ?? "");
        await prefs.setString("user_email", user?["email"]?.toString() ?? "");
        await prefs.setString("user_phone", user?["phone"]?.toString() ?? "");
        await prefs.setString("user_gender", user?["gender"]?.toString() ?? "");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        showMessage(result["message"]);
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () async {
                      SharedPreferences prefs = await SharedPreferences.getInstance();

                      await prefs.clear();
                      await prefs.setBool("isLoggedIn", false);

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                      );
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline, color: Colors.green),
                        SizedBox(width: 5),
                        Text("الدخول كزائر", style: TextStyle(color: Colors.black)),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 140,
                  height: 140,
                  child: ClipOval(
                    child: Image.asset(
                      "images/app_icon_pharmago.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text("مرحباً بك في تطبيق", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("PharmaGo", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 40),
                TextField(
                  controller: emailOrPhoneController,
                  decoration: InputDecoration(
                    hintText: "رقم الهاتف أو البريد الإلكتروني",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: isPasswordHidden,
                  decoration: InputDecoration(
                    hintText: "كلمة المرور",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(isPasswordHidden ? Icons.visibility_off : Icons.visibility),
                      onPressed: () {
                        setState(() => isPasswordHidden = !isPasswordHidden);
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => forgetpassword()),
                      );
                    },
                    child: Text("هل نسيت كلمة المرور؟", style: TextStyle(color: Colors.grey)),
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : loginUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text("تسجيل الدخول", style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(height: 15),
                Text("أو", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PhoneScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: BorderSide(color: Colors.green),
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone, color: Colors.green),
                        SizedBox(width: 10),
                        Text(
                          "إنشاء حساب جديد بالهاتف",
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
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
    );
  }
}
