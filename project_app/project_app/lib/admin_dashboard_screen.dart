import 'package:flutter/material.dart';
import 'admin_users_screen.dart';
import 'admin_medicines_screen.dart';
import 'admin_pharmacies_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  Widget adminCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 15),
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.arrow_back_ios, size: 17, color: Colors.grey),
            Spacer(),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 14),
            CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFFEAFBF3),
              child: Icon(
                icon,
                color: Color(0xFF21D98B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void comingSoon(BuildContext context, String page) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("هنفتح صفحة $page")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 15),

                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                    Expanded(
                      child: Text(
                        "لوحة تحكم الأدمن",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 48),
                  ],
                ),

                SizedBox(height: 25),

                adminCard(
                  title: "إدارة المستخدمين",
                  icon: Icons.people_outline,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminUsersScreen(),
                      ),
                    );
                  },
                ),

                adminCard(
                  title: "إدارة الأدوية",
                  icon: Icons.medical_services_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminMedicinesScreen(),
                      ),
                    );
                  },
                ),

                adminCard(
                  title: "إدارة الصيدليات",
                  icon: Icons.local_pharmacy_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminPharmaciesScreen(),
                      ),
                    );
                  },
                ),

                adminCard(
                  title: "إدارة الطلبات",
                  icon: Icons.inventory_2_outlined,
                  onTap: () {
                    comingSoon(context, "إدارة الطلبات");
                    // بعدين:
                    // Navigator.push(context, MaterialPageRoute(
                    //   builder: (_) => AdminOrdersScreen(),
                    // ));
                  },
                ),

                adminCard(
                  title: "إدارة المخازن",
                  icon: Icons.store_outlined,
                  onTap: () {
                    comingSoon(context, "إدارة المخازن");
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}