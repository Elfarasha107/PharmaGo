import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profilescreen.dart';
import 'api_service.dart';

class ChangeNameScreen extends StatefulWidget {
  @override
  State<ChangeNameScreen> createState() => _ChangeNameScreenState();
}

class _ChangeNameScreenState extends State<ChangeNameScreen> {
  final TextEditingController nameController = TextEditingController();

  bool isLoading = false;
  int userId = 0;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    userId = prefs.getInt("user_id") ?? 0;
    String oldName = prefs.getString("user_name") ?? "";

    nameController.text = oldName;
  }

  void goToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  Future<void> confirmChangeName() async {
    String newName = nameController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("من فضلك ادخل الاسم الجديد")),
      );
      return;
    }

    if (userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("لا يوجد مستخدم مسجل")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await ApiService.updateUserName(
        id: userId,
        name: newName,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final data = result["data"];
        final user = data["user"];

        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          "user_name",
          user?["name"]?.toString() ?? newName,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم تغيير الاسم بنجاح")),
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

  @override
  void dispose() {
    nameController.dispose();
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
                  "تغيير الاسم",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                SizedBox(height: 35),

                Text(
                  "ادخل الاسم الجديد",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 12),

                TextField(
                  controller: nameController,
                  keyboardType: TextInputType.name,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: "الاسم الجديد",
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(Icons.person_outline),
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
                    onPressed: isLoading ? null : confirmChangeName,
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