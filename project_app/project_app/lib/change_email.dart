import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profilescreen.dart';
import 'api_service.dart';

class ChangeEmailScreen extends StatefulWidget {
  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  static const String fixedOtp = "123456";

  bool otpStep = false;
  bool isLoading = false;
  int userId = 0;

  @override
  void initState() {
    super.initState();
    loadUserId();
  }

  Future<void> loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    userId = prefs.getInt("user_id") ?? 0;
    String oldEmail = prefs.getString("user_email") ?? "";

    emailController.text = oldEmail;
  }

  void goToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  Future<void> checkEmailAndShowOtp() async {
    String email = emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل البريد الإلكتروني")),
      );
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل بريد إلكتروني صحيح")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final exists = await ApiService.checkEmailExists(email);
      if (!mounted) return;

      if (exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("الإيميل مسجل بالفعل")),
        );
      } else {
        setState(() {
          otpStep = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("كود OTP الثابت هو 123456")),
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

  Future<void> confirmChangeEmail() async {
    String email = emailController.text.trim();
    String otp = otpController.text.trim();

    if (userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("لا يوجد مستخدم مسجل")),
      );
      return;
    }

    if (otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل كود OTP")),
      );
      return;
    }

    if (otp != fixedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("كود OTP غير صحيح")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.changeEmail(
        id: userId,
        newEmail: email,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        print("CHANGE EMAIL DATA: $data");
        print("TOKEN FROM CHANGE EMAIL: ${data["token"]}");

        SharedPreferences prefs = await SharedPreferences.getInstance();

        if (data["token"] != null && data["token"].toString().isNotEmpty) {
          await prefs.setString("token", data["token"].toString());
        }

        await prefs.setString(
          "user_email",
          user?["email"]?.toString() ?? email,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم تغيير البريد الإلكتروني بنجاح")),
        );

        goToProfile();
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

  Future<void> buttonAction() async {
    if (otpStep) {
      await confirmChangeEmail();
    } else {
      await checkEmailAndShowOtp();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        goToProfile();
        return false;
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      size: 24,
                      color: Colors.black87,
                    ),
                    onPressed: () {
                      goToProfile();
                    },
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "تغيير البريد الإلكتروني",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "البريد الإلكتروني الجديد",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 12),

                TextField(
                  controller: emailController,
                  enabled: !otpStep,
                  keyboardType: TextInputType.emailAddress,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: "البريد الإلكتروني",
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(Icons.email_outlined),
                    filled: true,
                    fillColor: Color(0xFFEDEDED),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 18,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                if (otpStep) SizedBox(height: 20),

                if (otpStep)
                  Text(
                    "كود OTP",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                if (otpStep) SizedBox(height: 12),

                if (otpStep)
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    decoration: InputDecoration(
                      counterText: "",
                      hintText: "ادخل كود OTP",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: Color(0xFFEDEDED),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : buttonAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4CAF50),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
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
      ),
    );
  }
}