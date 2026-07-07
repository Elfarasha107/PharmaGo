import 'package:flutter/material.dart';
import 'HomeScreen.dart';
import 'api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CompleteProfileScreen extends StatefulWidget {
  final String phone;
  CompleteProfileScreen({required this.phone});

  @override
  _CompleteProfileScreenState createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  bool isPasswordHidden = true;
  bool isLoading = false;
  String userType = "visitor";
  String gender = "male";

  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (route) => false,
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget buildInput(
    String hint, {
    bool isPassword = false,
    required TextEditingController controller,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Color(0xFFEDEDED),
        borderRadius: BorderRadius.circular(15),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? isPasswordHidden : false,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(isPasswordHidden ? Icons.visibility_off : Icons.visibility),
                  onPressed: () {
                    setState(() => isPasswordHidden = !isPasswordHidden);
                  },
                )
              : null,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> registerUser() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final role = userType == "pharmacist" ? "PHARMACY" : "USER";

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showMessage("كمل كل البيانات الأول");
      return;
    }

    if (!email.contains("@")) {
      showMessage("ادخل بريد إلكتروني صحيح");
      return;
    }

    if (password.length < 6) {
      showMessage("كلمة المرور لازم تكون 6 حروف أو أرقام على الأقل");
      return;
    }

    setState(() => isLoading = true);

    try {
      final success = await ApiService.registerUser(
        name: name,
        email: email,
        password: password,
        phone: widget.phone,
        gender: gender,
        role: role,
      );

      if (!mounted) return;

      if (success) {
        if (success) {
          final loginResult = await ApiService.login(
            emailOrPhone: email,
            password: password,
          );

          if (loginResult["success"] == true) {
            final data = loginResult["data"];
            final user = data["user"];

            SharedPreferences prefs = await SharedPreferences.getInstance();

            await prefs.setBool("isLoggedIn", true);
            await prefs.setInt("user_id", user?["id"] ?? 0);
            await prefs.setString("token", data["token"]?.toString() ?? "");
            await prefs.setString("user_role", data["role"]?.toString() ?? user?["role"]?.toString() ?? "");
            await prefs.setString("user_name", user?["name"]?.toString() ?? name);
            await prefs.setString("user_email", user?["email"]?.toString() ?? email);
            await prefs.setString("user_phone", user?["phone"]?.toString() ?? widget.phone);
            await prefs.setString("user_gender", user?["gender"]?.toString() ?? gender);

            goHome();
          } else {
            showMessage("تم إنشاء الحساب، سجل الدخول");
          }
        }
      } else {
        showMessage("الإيميل أو الرقم مسجل بالفعل");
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
          child: SingleChildScrollView(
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
                  "أكمل بياناتك الشخصية",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text("من فضلك قم باستكمال بياناتك", style: TextStyle(color: Colors.grey)),
                SizedBox(height: 10),
                Text("رقم الهاتف: ${widget.phone}", style: TextStyle(color: Colors.blue)),
                SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => userType = "visitor"),
                        child: Container(
                          height: 55,
                          decoration: BoxDecoration(
                            color: userType == "visitor" ? Colors.green : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Text(
                              "زائر",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: userType == "visitor" ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => userType = "pharmacist"),
                        child: Container(
                          height: 55,
                          decoration: BoxDecoration(
                            color: userType == "pharmacist" ? Colors.green : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Center(
                            child: Text(
                              "صيدلي",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: userType == "pharmacist" ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30),
                Text("الاسم"),
                SizedBox(height: 10),
                buildInput("ادخل اسمك", controller: nameController),
                SizedBox(height: 20),
                Text("البريد الالكتروني"),
                SizedBox(height: 10),
                buildInput("mail@mail.com", controller: emailController),
                SizedBox(height: 20),
                Text("كلمة المرور"),
                SizedBox(height: 10),
                buildInput("كلمة المرور", isPassword: true, controller: passwordController),
                SizedBox(height: 20),
                Text("النوع"),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text("ذكر"),
                    Radio(
                      value: "male",
                      groupValue: gender,
                      onChanged: (value) => setState(() => gender = value.toString()),
                    ),
                    SizedBox(width: 20),
                    Text("أنثى"),
                    Radio(
                      value: "female",
                      groupValue: gender,
                      onChanged: (value) => setState(() => gender = value.toString()),
                    ),
                  ],
                ),
                SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : registerUser,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
