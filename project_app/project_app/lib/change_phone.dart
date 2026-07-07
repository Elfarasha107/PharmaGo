import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profilescreen.dart';
import 'api_service.dart';

class ChangePhoneScreen extends StatefulWidget {
  @override
  State<ChangePhoneScreen> createState() => _ChangePhoneScreenState();
}

class _ChangePhoneScreenState extends State<ChangePhoneScreen> {
  String fullPhoneNumber = "";
  String phoneNumberOnly = "";

  static const String fixedOtp = "123456";

  final TextEditingController otpController = TextEditingController();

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
  }

  void goToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  String normalizePhone() {
    return fullPhoneNumber.replaceAll("+20", "0").replaceAll(" ", "");
  }

  Future<void> checkPhoneAndShowOtp() async {
    String phone = normalizePhone();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل رقم الهاتف")),
      );
      return;
    }

    if (phone.length != 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("رقم الهاتف لازم يكون 11 رقم")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final exists = await ApiService.checkPhoneExists(phone);

      if (!mounted) return;

      if (exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("الرقم مسجل بالفعل")),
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

  Future<void> confirmChangePhone() async {
    String phone = normalizePhone();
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
      final result = await ApiService.updateUserPhone(
        id: userId,
        phone: phone,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        SharedPreferences prefs = await SharedPreferences.getInstance();

        if (data["token"] != null && data["token"].toString().isNotEmpty) {
          await prefs.setString("token", data["token"].toString());
        }

        await prefs.setString(
          "user_phone",
          user?["phone"]?.toString() ?? phone,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم تغيير رقم الهاتف بنجاح")),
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
      await confirmChangePhone();
    } else {
      await checkPhoneAndShowOtp();
    }
  }

  @override
  void dispose() {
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
                  "تغيير رقم الهاتف",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "رقم الهاتف الجديد",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 12),

                Directionality(
                  textDirection: TextDirection.ltr,
                  child: IntlPhoneField(
                    initialCountryCode: 'EG',
                    disableLengthCheck: true,
                    enabled: !otpStep,
                    decoration: InputDecoration(
                      hintText: "رقم الهاتف",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      filled: true,
                      fillColor: Color(0xFFEDEDED),
                      counterText: "",
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (phone) {
                      setState(() {
                        fullPhoneNumber = phone.completeNumber;
                        phoneNumberOnly = phone.number;
                      });
                    },
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "${normalizePhone().length}/11",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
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