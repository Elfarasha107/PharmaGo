import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'HomeScreen.dart';
import 'welcome_screen.dart';
import 'change_name.dart';
import 'change_gender.dart';
import 'change_phone.dart';
import 'change_email.dart';
import 'api_service.dart';
import 'change-passwordByphoneoremail.dart';
import 'payment_cards.dart';
import 'create_pharmacy_screen.dart';
import 'my_pharmacies_screen.dart';
import 'admin_dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoggedIn = false;

  int userId = 0;
  String name = "";
  String email = "";
  String phone = "";
  String gender = "";
  String role = "";
  int selectedRating = 0;

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
      userId = prefs.getInt("user_id") ?? 0;
      name = prefs.getString("user_name") ?? "";
      email = prefs.getString("user_email") ?? "";
      phone = prefs.getString("user_phone") ?? "";
      gender = prefs.getString("user_gender") ?? "male";
      role = prefs.getString("user_role") ?? "";
    });
  }

  Future<void> deleteAccount(BuildContext context) async {
    if (userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("لا يوجد مستخدم مسجل")),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            "حذف الحساب",
            textAlign: TextAlign.right,
          ),
          content: Text(
            "هل أنت متأكد أنك تريد حذف الحساب؟ لا يمكن التراجع عن هذه العملية.",
            textAlign: TextAlign.right,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text("إلغاء"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: Text(
                "حذف",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final result = await ApiService.deleteUser(id: userId);

      if (result["success"] == true) {
        SharedPreferences prefs = await SharedPreferences.getInstance();

        await prefs.clear();
        await prefs.setBool("isLoggedIn", false);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => WelcomeScreen()),
          (route) => false,
        );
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
    }
  }

  void goHome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen()),
      (route) => false,
    );
  }

  Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.clear();
    await prefs.setBool("isLoggedIn", false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> showRatingDialog(BuildContext context) async {
    int tempRating = selectedRating;

    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                "تقييم التطبيق",
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "اختر تقييمك للتطبيق",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15),
                  ),
                  SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      int starNumber = index + 1;

                      return IconButton(
                        onPressed: () {
                          setDialogState(() {
                            tempRating = starNumber;
                          });
                        },
                        icon: Icon(
                          starNumber <= tempRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 34,
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 8),
                  Text(
                    tempRating == 0
                        ? "لم يتم اختيار تقييم"
                        : "تقييمك: $tempRating من 5",
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("إلغاء"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    if (tempRating == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("اختار تقييم الأول")),
                      );
                      return;
                    }

                    if (userId == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("لا يوجد مستخدم مسجل")),
                      );
                      return;
                    }

                    final result = await ApiService.addRating(
                      userId: userId,
                      stars: tempRating,
                    );

                    if (!mounted) return;

                    if (result["success"] == true) {
                      setState(() {
                        selectedRating = tempRating;
                      });

                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("شكراً على تقييمك")),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(result["message"])),
                      );
                    }
                  },
                  child: Text(
                    "إرسال",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void goToLogin(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => WelcomeScreen()),
      (route) => false,
    );
  }

  String get normalizedRole {
    return role.toUpperCase().replaceAll("ROLE_", "");
  }

  bool get isUser {
    return normalizedRole == "USER";
  }

  bool get isPharmacy {
    return normalizedRole == "PHARMACY" || normalizedRole == "PHARMACIST";
  }

  bool get isAdmin {
    return normalizedRole == "ADMIN";
  }

  String get roleText {
    if (isAdmin) {
      return "أدمن";
    }

    if (isPharmacy) {
      return "صيدلي";
    }

    if (isUser) {
      return "مستخدم";
    }

    return "غير متوفر";
  }

  String get genderText {
    if (gender.toLowerCase() == "male") {
      return "ذكر";
    }
    if (gender.toLowerCase() == "female") {
      return "أنثى";
    }
    return gender.isEmpty ? "غير متوفر" : gender;
  }

  Widget guestView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 90,
              color: Colors.grey,
            ),
            SizedBox(height: 20),
            Text(
              "أنت داخل كزائر",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "سجل الدخول لعرض بيانات حسابك",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  goToLogin(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  "تسجيل الدخول",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget loggedInView(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(
                  Icons.arrow_forward_ios,
                  size: 22,
                  color: Colors.black,
                ),
                onPressed: () {
                  goHome(context);
                },
              ),
            ),

            SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNameScreen(),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: Color(0xFF00AEEF),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  name.isEmpty ? "حسابي" : name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            SizedBox(height: 5),

            SizedBox(height: 25),

            sectionTitle("حسابي"),

            buildCard([
              buildItem(
                title: "البريد الالكتروني",
                subtitle: email.isEmpty ? "غير متوفر" : email,
                icon: Icons.email_outlined,
                showChange: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeEmailScreen(),
                    ),
                  );
                },
              ),
              divider(),
              buildItem(
                title: "الهاتف",
                subtitle: phone.isEmpty ? "غير متوفر" : phone,
                icon: Icons.phone_outlined,
                showChange: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangePhoneScreen(),
                    ),
                  );
                },
              ),
              divider(),
              buildItem(
                title: "النوع",
                subtitle: genderText,
                icon: Icons.wc_outlined,
                showChange: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeGenderScreen(),
                    ),
                  );
                },
              ),
              divider(),
              buildItem(
                title: "كلمة المرور",
                icon: Icons.lock_outline,
                showChange: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangePasswordScreen(),
                    ),
                  );
                },
              ),
            ]),

            SizedBox(height: 20),

            sectionTitle("الاعدادات"),

            buildCard([
              buildItem(
                title: "اللغة",
                subtitle: "العربية",
                icon: Icons.language,
              ),

              divider(),

              buildItem(
                title: "الدولة",
                subtitle: "مصر",
                icon: Icons.flag,
              ),

              if (isUser) divider(),

              if (isUser)
                buildItem(
                  title: "طلباتي",
                  icon: Icons.receipt_long_outlined,
                  onTap: () {
                    print("My Orders");
                    // بعد ما تعمل صفحة طلباتي حط هنا Navigator
                  },
                ),

              if (isAdmin) divider(),

              if (isAdmin)
                buildItem(
                  title: "لوحة تحكم الأدمن",
                  icon: Icons.admin_panel_settings_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminDashboardScreen(),
                      ),
                    );
                  },
                ),  

              if (isPharmacy) divider(),

              if (isPharmacy)
                buildItem(
                  title: "إنشاء صيدلية",
                  icon: Icons.local_pharmacy_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreatePharmacyScreen(),
                      ),
                    );
                  },
                ),

              if (isPharmacy) divider(),

              if (isPharmacy) divider(),

              if (isPharmacy)
                buildItem(
                  title: "إدارة الأدوية",
                  icon: Icons.medical_services_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyPharmaciesScreen(mode: "medicines"),
                      ),
                    );
                  },
                ),

              if (isPharmacy) divider(),  

              if (isPharmacy)
                buildItem(
                  title: "إدارة الطلبات",
                  icon: Icons.inventory_2_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyPharmaciesScreen(mode: "orders"),
                      ),
                    );
                  },
                ),

              if (isPharmacy) divider(),

              if (isPharmacy)
                buildItem(
                  title: "صيدلياتي",
                  icon: Icons.local_pharmacy_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyPharmaciesScreen(mode: "my"),
                      ),
                    );
                  },
                ),
            ]),

            SizedBox(height: 20),

            if (!isPharmacy) sectionTitle("الدفع"),

            if (!isPharmacy)
              buildItem(
                title: "كروت الدفع",
                icon: Icons.credit_card,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentCardsScreen(),
                    ),
                  );
                },
              ),

            if (!isPharmacy) SizedBox(height: 20),

            sectionTitle("المزيد"),

            buildCard([
              if (!isAdmin)
                buildItem(
                  title: "قيم التطبيق",
                  icon: Icons.star_border,
                  onTap: () {
                    showRatingDialog(context);
                  },
                ),

              if (!isAdmin) divider(),

              if (!isAdmin)
                buildItem(
                  title: "حذف الحساب",
                  icon: Icons.delete_outline,
                  isLogout: true,
                  showArrow: false,
                  onTap: () {
                    deleteAccount(context);
                  },
                ),

              if (!isAdmin) divider(),

              buildItem(
                title: "تسجيل الخروج",
                icon: Icons.logout,
                isLogout: true,
                showArrow: false,
                onTap: () {
                  logout(context);
                },
              ),
            ]),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        goHome(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: SafeArea(
          child: isLoggedIn ? loggedInView(context) : guestView(context),
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildCard(List<Widget> children) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget buildItem({
    required String title,
    String? subtitle,
    required IconData icon,
    VoidCallback? onTap,
    bool isLogout = false,
    bool showArrow = true,
    bool showChange = false,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 15),
      leading: showChange
          ? Text(
              "تغيير",
              style: TextStyle(
                color: Color(0xFF00AEEF),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            )
          : showArrow
              ? Icon(
                  Icons.arrow_back_ios,
                  size: 16,
                  color: isLogout ? Colors.red : Colors.black,
                )
              : SizedBox(width: 16),
      title: Text(
        title,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: isLogout ? Colors.red : Colors.black,
          fontWeight: isLogout ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.grey,
              ),
            )
          : null,
      trailing: Icon(
        icon,
        color: isLogout ? Colors.red : Colors.black,
      ),
    );
  }

  Widget divider() {
    return Divider(
      height: 1,
      thickness: 1,
    );
  }
}