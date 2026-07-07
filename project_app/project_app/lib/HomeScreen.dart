import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'ProductDetailsScreen.dart';
import 'api_config.dart';
import 'alarm.dart';
import 'DiscoverScreen.dart';
import 'profilescreen.dart';
import 'cart.dart';
import 'ProductsScreen.dart';
import 'ChatBotScreen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> images = [
    "images/daily_care.jpeg",
    "images/skin_care.jpeg",
    "images/hair_care.jpeg",
    "images/medicine.jpeg",
    "images/medical.jpeg",
    "images/vitamins.jpeg",
    "images/mother_child.jpeg",
    "images/makeup.jpeg",
  ];

  List<String> titles = [
    "العناية اليومية",
    "العناية بالبشرة",
    "العناية بالشعر",
    "أدوية",
    "المستلزمات الطبيه",
    "الفيتاميات والمكملات",
    "الأم والطفل",
    "المكياج والاكسسوارات",
  ];

  List<String> brandImages = [
    "images/oralB.jpeg",
    "images/gillette.jpeg",
    "images/vatika.jpeg",
    "images/molfix.jpeg",
    "images/nivea.jpeg",
    "images/beesline.jpeg",
    "images/eva.jpeg",
    "images/dettol.jpeg",
  ];

  String locationText = "جاري تحديد الموقع...";

  int currentPage = 0;
  PageController controller = PageController();

  ScrollController bestSellerController = ScrollController();
  Timer? bestSellerTimer;

  List<Map<String, dynamic>> bestSellers = [];
  bool bestSellersLoading = true;
  final TextEditingController homeSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    saveUserSeenHome();
    getLocation();
    fetchBestSellers();
  }

  @override
  void dispose() {
    controller.dispose();
    bestSellerController.dispose();
    bestSellerTimer?.cancel();
    homeSearchController.dispose();
    super.dispose();
  }

  void searchFromHome() {
    final value = homeSearchController.text.trim();

    if (value.isEmpty) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductsScreen(
          initialSearch: value,
        ),
      ),
    );
  }

  void saveUserSeenHome() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool("seenHome", true);
  }

  /// 📍 جلب الموقع
  Future<void> getLocation() async {
    try {
      LocationPermission permission;

      permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        setState(() {
          locationText = "لم يتم تحديد الموقع";
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      Placemark place = placemarks[0];

      if (!mounted) return;

      setState(() {
        locationText = "${place.street}, ${place.locality}";
      });
    } catch (e) {
      print("LOCATION ERROR: $e");

      if (!mounted) return;

      setState(() {
        locationText = "لم يتم تحديد الموقع";
      });
    }
  }

  /// 🔥 تحميل 10 منتجات للأكثر مبيعًا من الباك
  Future<void> fetchBestSellers() async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/medicines"),
      );

      print("BEST SELLERS STATUS: ${response.statusCode}");
      print("BEST SELLERS BODY: ${utf8.decode(response.bodyBytes)}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        final List data = decoded["medicineList"] ?? [];

        final medicines = data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();

        medicines.shuffle(Random());

        if (!mounted) return;

        setState(() {
          bestSellers = medicines.take(10).toList();
          bestSellersLoading = false;
        });

        startBestSellerAutoScroll();
      } else {
        if (!mounted) return;

        setState(() {
          bestSellersLoading = false;
        });
      }
    } catch (e) {
      print("BEST SELLERS ERROR: $e");

      if (!mounted) return;

      setState(() {
        bestSellersLoading = false;
      });
    }
  }

  /// 🔄 حركة تلقائية للأكثر مبيعًا
  void startBestSellerAutoScroll() {
    bestSellerTimer?.cancel();

    bestSellerTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (!mounted) return;
      if (!bestSellerController.hasClients) return;
      if (bestSellers.isEmpty) return;

      final maxScroll = bestSellerController.position.maxScrollExtent;
      final currentScroll = bestSellerController.offset;

      double nextScroll = currentScroll + 180;

      if (nextScroll >= maxScroll) {
        nextScroll = 0;
      }

      bestSellerController.animateTo(
        nextScroll,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void scrollBestSellersNext() {
    if (!bestSellerController.hasClients) return;

    final maxScroll = bestSellerController.position.maxScrollExtent;
    final currentScroll = bestSellerController.offset;

    double nextScroll = currentScroll + 180;

    if (nextScroll > maxScroll) {
      nextScroll = maxScroll;
    }

    bestSellerController.animateTo(
      nextScroll,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void scrollBestSellersPrevious() {
    if (!bestSellerController.hasClients) return;

    final currentScroll = bestSellerController.offset;

    double previousScroll = currentScroll - 180;

    if (previousScroll < 0) {
      previousScroll = 0;
    }

    bestSellerController.animateTo(
      previousScroll,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget buildBestSellerCard(Map<String, dynamic> medicine) {
    final name = medicine["name"]?.toString() ?? "منتج";
    final price = medicine["price"]?.toString() ?? "0";
    final imageUrl = medicine["imageUrl"]?.toString() ?? "";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(
              medicine: medicine,
              locationText: locationText,
              categoryTitle: medicine["category"]?.toString(),
            ),
          ),
        );
      },
  child: Container(
      width: 160,
      margin: EdgeInsets.symmetric(horizontal: 8),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: Color(0xFFFF4BA0),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                "خصم %10",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),

          Expanded(
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.medication,
                        size: 60,
                        color: Colors.grey,
                      );
                    },
                  )
                : Icon(
                    Icons.medication,
                    size: 60,
                    color: Colors.grey,
                  ),
          ),

          SizedBox(height: 6),

          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
            ),
          ),

          SizedBox(height: 6),

          Text(
            "$price جنيه",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),

          SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton(
              onPressed: () async {
                await CartStorage.addToCart(medicine);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("تمت إضافة المنتج إلى العربة")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF21D98B),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: Text(
                "أضف للعربة",
                style: TextStyle(
                  fontSize: 12,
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

  Widget buildBestSellersSlider() {
    if (bestSellersLoading) {
      return SizedBox(
        height: 245,
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (bestSellers.isEmpty) {
      return SizedBox(
        height: 245,
        child: Center(
          child: Text("لا توجد منتجات"),
        ),
      );
    }

    return SizedBox(
      height: 245,
      child: Stack(
        children: [
          ListView.builder(
            controller: bestSellerController,
            scrollDirection: Axis.horizontal,
            itemCount: bestSellers.length,
            padding: EdgeInsets.symmetric(horizontal: 28),
            itemBuilder: (context, index) {
              return buildBestSellerCard(bestSellers[index]);
            },
          ),

          Positioned(
            right: 0,
            top: 95,
            child: IconButton(
              icon: Icon(Icons.arrow_forward_ios),
              onPressed: scrollBestSellersNext,
            ),
          ),

          Positioned(
            left: 0,
            top: 95,
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios),
              onPressed: scrollBestSellersPrevious,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        exit(0);
      },
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (details.primaryVelocity! < 0) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DiscoverScreen(),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: Color(0xFFF5F5F5),

          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatBotScreen(),
                      ),
                    );
                  },
                  child: Image.asset(
                    "images/ChatPT.png",
                    width: 65,
                    height: 65,
                  ),
                ),

                Row(
                  children: [
                    Text(
                      "PharmaGo",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.menu, color: Colors.black),
                  ],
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
                    builder: (context) => DiscoverScreen(),
                  ),
                );
              }
            },
            child: ListView(
              padding: EdgeInsets.all(15),
              children: [
                /// 📍 التوصيل
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text("التوصيل إلى"),
                    Text(
                      locationText,
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),

                SizedBox(height: 15),

                /// 🔍 Search
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextField(
                    controller: homeSearchController,
                    textAlign: TextAlign.right,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) {
                      searchFromHome();
                    },
                    decoration: InputDecoration(
                      hintText: "ابحث هنا...",
                      border: InputBorder.none,
                      prefixIcon: IconButton(
                        icon: Icon(Icons.search),
                        onPressed: searchFromHome,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  "مرحباً",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                Text(
                  "كيف نستطيع تقديم المساعدة؟",
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.grey),
                ),

                SizedBox(height: 20),

                /// 🧩 الأقسام
                Text(
                  "الأقسام",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: List.generate(8, (index) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductsScreen(
                              initialCategory: titles[index],
                            ),
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey[200],
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                images[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            titles[index],
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  }),
                ),

                SizedBox(height: 20),

                /// 🔥 العروض
                Text(
                  "العروض",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                SizedBox(
                  height: 120,
                  child: PageView(
                    controller: controller,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                    children: [
                      buildBannerImage("images/offer1.jpeg"),
                      buildBannerImage("images/offer2.jpeg"),
                      buildBannerImage("images/offer2.jpeg"),
                    ],
                  ),
                ),

                SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      width: currentPage == index ? 12 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: currentPage == index
                            ? Colors.green
                            : Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    );
                  }),
                ),

                SizedBox(height: 20),

                /// 🏷️ الماركات
                Text(
                  "الماركات",
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  children: List.generate(8, (index) {
                    return Container(
                      margin: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Image.asset(
                          brandImages[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  }),
                ),

                SizedBox(height: 20),

                /// 🔥 الأكثر مبيعًا
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductsScreen(),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            "عرض المزيد",
                            style: TextStyle(color: Colors.green),
                          ),
                          SizedBox(width: 5),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 14,
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),

                    Text(
                      "الأكثر مبيعًا",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                buildBestSellersSlider(),

                SizedBox(height: 20),
              ],
            ),
          ),

          /// 🔻 Bottom Navigation
          bottomNavigationBar: SafeArea(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              padding: EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  buildNavItem(Icons.person, "حسابي", false, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfileScreen(),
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
                        builder: (context) => CartScreen(
                          locationText: locationText,
                        ),
                      ),
                    );
                  }),
                  buildNavItem(Icons.search, "اكتشف", false, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DiscoverScreen(),
                      ),
                    );
                  }),
                  buildNavItem(Icons.home, "الرئيسية", true, () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔻 Bottom Item
  Widget buildNavItem(
    IconData icon,
    String text,
    bool active,
    VoidCallback onTap,
  ) {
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
            ),
          ),
        ],
      ),
    );
  }

  /// 🔥 Banner Image
  Widget buildBannerImage(String imagePath) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Color(0xFFF5F5F5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Center(
          child: Image.asset(
            imagePath,
            fit: BoxFit.scaleDown,
          ),
        ),
      ),
    );
  }
}