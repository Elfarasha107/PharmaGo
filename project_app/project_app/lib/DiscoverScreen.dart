import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'map_screen.dart';
import 'alarm.dart';
import 'profilescreen.dart';
import 'cart.dart';
import 'HomeScreen.dart';

class DiscoverScreen extends StatelessWidget {
  Future<void> openNearbyPharmacies(BuildContext context) async {
    final Uri url = Uri.parse("geo:0,0?q=pharmacy+near+me");

    try {
      final bool launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("مش قادر أفتح خرائط جوجل")),
        );
      }
    } catch (e) {
      print("OPEN MAP ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("حصل خطأ أثناء فتح الخريطة")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context);
        return false;
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.shopping_cart, color: Colors.black),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CartScreen(locationText: ""),
                      ),
                    );
                  },
                ),
              ),

              Text(
                "اكتشف",
                style: TextStyle(color: Colors.black),
              ),

              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),

        body: GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.primaryVelocity! > 0) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreen(locationText: ""),
                ),
              );
            } else if (details.primaryVelocity! < 0) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => HomeScreen(),
                ),
                (route) => false,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        /// صورة الخريطة
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: () => openNearbyPharmacies(context),
                            child: Image.network(
                              "https://static-maps.yandex.ru/1.x/?ll=31.2357,30.0444&z=14&size=650,450&l=map&scale=2",
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Color(0xFFEFECE4),
                                  child: Center(
                                    child: Icon(
                                      Icons.map,
                                      size: 90,
                                      color: Colors.grey,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        /// طبقة خفيفة
                        Positioned.fill(
                          child: GestureDetector(
                            onTap: () => openNearbyPharmacies(context),
                            child: Container(
                              color: Colors.black.withOpacity(0.05),
                            ),
                          ),
                        ),

                        /// شريط البحث
                        Positioned(
                          top: 15,
                          left: 15,
                          right: 15,
                          child: GestureDetector(
                            onTap: () => openNearbyPharmacies(context),
                            child: Container(
                              height: 45,
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "ابحث عن أقرب صيدلية...",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => openNearbyPharmacies(context),
                                    child: Icon(Icons.search),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        /// الأيقونات على اليمين
                        Positioned(
                          right: 15,
                          top: 80,
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () => openNearbyPharmacies(context),
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.my_location),
                                ),
                              ),

                              SizedBox(height: 10),

                              GestureDetector(
                                onTap: () => openNearbyPharmacies(context),
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.refresh),
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// علامة موقع في النص شكل فقط
                        Center(
                          child: GestureDetector(
                            onTap: () => openNearbyPharmacies(context),
                            child: Icon(
                              Icons.location_on,
                              size: 55,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        bottomNavigationBar: SafeArea(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            padding: EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 5),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildNavItem(Icons.person, "حسابي", false, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfileScreen(),
                    ),
                  );
                }),

                buildNavItem(Icons.alarm, "منبه", false, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AlarmScreen(),
                    ),
                  );
                }),

                buildNavItem(Icons.shopping_cart, "العربة", false, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreen(locationText: ""),
                    ),
                  );
                }),

                buildNavItem(Icons.search, "اكتشف", true, () {}),

                buildNavItem(Icons.home, "الرئيسية", false, () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomeScreen(),
                    ),
                    (route) => false,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNavItem(
      IconData icon, String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? Colors.green : Colors.grey),
          Text(
            text,
            style: TextStyle(
              color: active ? Colors.green : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}