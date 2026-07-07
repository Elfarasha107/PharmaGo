import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profilescreen.dart';
import 'api_service.dart';

class ChangeGenderScreen extends StatefulWidget {
  @override
  State<ChangeGenderScreen> createState() => _ChangeGenderScreenState();
}

class _ChangeGenderScreenState extends State<ChangeGenderScreen> {
  String selectedGender = "male";
  bool isLoading = false;
  int userId = 0;

  @override
  void initState() {
    super.initState();
    loadCurrentGender();
  }

  Future<void> loadCurrentGender() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    userId = prefs.getInt("user_id") ?? 0;
    String currentGender = prefs.getString("user_gender") ?? "male";

    setState(() {
      selectedGender =
          currentGender.toLowerCase() == "female" ? "female" : "male";
    });
  }

  void goToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  Future<void> confirmChangeGender() async {
    if (userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("لا يوجد مستخدم مسجل")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.updateUserGender(
        id: userId,
        gender: selectedGender,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          "user_gender",
          user?["gender"]?.toString() ?? selectedGender,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم تغيير النوع بنجاح")),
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

  Widget genderOption({
    required String title,
    required String value,
    required IconData icon,
  }) {
    bool isSelected = selectedGender == value;

    return Expanded(
      child: GestureDetector(
        onTap: isLoading
            ? null
            : () {
                setState(() {
                  selectedGender = value;
                });
              },
        child: Container(
          height: 55,
          margin: EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: isSelected ? Colors.green : Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? Colors.green : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.black54,
              ),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 16,
                  fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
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
                    onPressed: () {
                      goToProfile();
                    },
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "تغيير النوع",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "اختر النوع",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 15),

                Row(
                  children: [
                    genderOption(
                      title: "أنثى",
                      value: "female",
                      icon: Icons.female,
                    ),
                    genderOption(
                      title: "ذكر",
                      value: "male",
                      icon: Icons.male,
                    ),
                  ],
                ),

                Spacer(),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : confirmChangeGender,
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