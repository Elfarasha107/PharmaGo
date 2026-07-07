import 'package:flutter/material.dart';

import 'profilescreen.dart';

class MedicineManagementScreen extends StatelessWidget {
  void goToProfile(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        goToProfile(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,

        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: 20),

                /// سهم الرجوع
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      size: 24,
                      color: Colors.black,
                    ),
                    onPressed: () {
                      goToProfile(context);
                    },
                  ),
                ),

                SizedBox(height: 35),

                /// العنوان
                Text(
                  "إدارة الطلبات",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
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