import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profilescreen.dart';
import 'api_service.dart';
import 'Change_password.dart';

class ChangePasswordScreen extends StatefulWidget {
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController codeController = TextEditingController();

  String savedPhone = "";
  String savedEmail = "";
  bool isLoading = false;
  bool codeSent = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    savedPhone = prefs.getString("user_phone") ?? "";
    savedEmail = prefs.getString("user_email") ?? "";

    identifierController.text =
        savedPhone.isNotEmpty ? savedPhone : savedEmail;
  }

  void goToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  Future<void> confirmAction() async {
    String identifier = identifierController.text.trim();
    String code = codeController.text.trim();

    if (identifier.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل رقم الهاتف أو البريد الإلكتروني")),
      );
      return;
    }

    /// أول ضغطة على تأكيد
    if (!codeSent) {
      bool isSameCurrentAccount =
          identifier == savedPhone || identifier == savedEmail;

      if (!isSameCurrentAccount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ادخل رقم الهاتف أو الإيميل الخاص بحسابك الحالي"),
          ),
        );
        return;
      }

      setState(() {
        codeSent = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("كود التحقق الثابت هو 123456")),
      );

      return;
    }

    /// تاني ضغطة بعد ما يظهر الكود
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل الكود")),
      );
      return;
    }

    if (code != "123456") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("الكود غير صحيح")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(
          identifier: identifier,
          goProfileAfterReset: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    identifierController.dispose();
    codeController.dispose();
    super.dispose();
  }

  Widget buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey,
          fontSize: 14,
        ),
        prefixIcon: Icon(icon),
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
      ),
    );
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
                    onPressed: goToProfile,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "تغيير كلمة المرور",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "ادخل رقم الهاتف أو البريد الإلكتروني",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 12),

                buildInput(
                  controller: identifierController,
                  hint: "رقم الهاتف أو البريد الإلكتروني",
                  icon: Icons.person_outline,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !codeSent,
                ),

                if (codeSent) ...[
                  SizedBox(height: 25),

                  Text(
                    "ادخل الكود",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 12),

                  buildInput(
                    controller: codeController,
                    hint: "الكود",
                    icon: Icons.lock_outline,
                    keyboardType: TextInputType.number,
                  ),
                ],

                Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : confirmAction,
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