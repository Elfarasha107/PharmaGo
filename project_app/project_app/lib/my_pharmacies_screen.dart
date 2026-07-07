import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pharmacy_inventory_screen.dart';
import 'api_service.dart';

class MyPharmaciesScreen extends StatefulWidget {
  final String mode;

  const MyPharmaciesScreen({
    Key? key,
    required this.mode,
  }) : super(key: key);

  @override
  State<MyPharmaciesScreen> createState() => _MyPharmaciesScreenState();
}

class _MyPharmaciesScreenState extends State<MyPharmaciesScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> pharmacies = [];

  @override
  void initState() {
    super.initState();
    loadPharmacies();
  }

  String get pageTitle {
    if (widget.mode == "medicines") {
      return "اختر صيدلية لإدارة الأدوية";
    }

    if (widget.mode == "orders") {
      return "اختر صيدلية لإدارة الطلبات";
    }

    return "صيدلياتي";
  }

  Future<void> loadPharmacies() async {
    final prefs = await SharedPreferences.getInstance();
    final ownerId = prefs.getInt("user_id") ?? 0;

    if (ownerId == 0) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final result = await ApiService.getPharmaciesByOwner(ownerId: ownerId);

    if (!mounted) return;

    setState(() {
      pharmacies = result;
      isLoading = false;
    });
  }

  void openPharmacy(Map<String, dynamic> pharmacy) {
    final pharmacyId = pharmacy["id"];
    final pharmacyName = pharmacy["name"]?.toString() ?? "الصيدلية";

    if (widget.mode == "medicines") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PharmacyInventoryScreen(
            pharmacyId: int.parse(pharmacyId.toString()),
            pharmacyName: pharmacyName,
          ),
        ),
      );
      return;
    }

    if (widget.mode == "orders") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("هنا هنفتح إدارة طلبات $pharmacyName")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PharmacyDetailsScreen(pharmacy: pharmacy),
      ),
    );
  }

  Widget pharmacyCard(Map<String, dynamic> pharmacy) {
    final name = pharmacy["name"]?.toString() ?? "صيدلية بدون اسم";
    final address = pharmacy["address"]?.toString() ?? "";
    final phone = pharmacy["phone"]?.toString() ?? "";

    return GestureDetector(
      onTap: () {
        openPharmacy(pharmacy);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(15),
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
            Icon(
              Icons.arrow_back_ios,
              size: 17,
              color: Colors.grey,
            ),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    name,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  if (address.isNotEmpty) ...[
                    SizedBox(height: 6),
                    Text(
                      address,
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],

                  if (phone.isNotEmpty) ...[
                    SizedBox(height: 6),
                    Text(
                      phone,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(width: 12),

            CircleAvatar(
              radius: 25,
              backgroundColor: Color(0xFFEAFBF3),
              child: Icon(
                Icons.local_pharmacy_outlined,
                color: Color(0xFF21D98B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyView() {
    return Center(
      child: Text(
        "لا توجد صيدليات لهذا الحساب",
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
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
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        pageTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    SizedBox(width: 48),
                  ],
                ),

                SizedBox(height: 20),

                if (isLoading)
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF21D98B),
                      ),
                    ),
                  )
                else if (pharmacies.isEmpty)
                  Expanded(child: emptyView())
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: pharmacies.length,
                      itemBuilder: (context, index) {
                        return pharmacyCard(pharmacies[index]);
                      },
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

class PharmacyDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> pharmacy;

  const PharmacyDetailsScreen({
    Key? key,
    required this.pharmacy,
  }) : super(key: key);

  String value(String key) {
    final v = pharmacy[key];

    if (v == null || v.toString().trim().isEmpty) {
      return "غير متوفر";
    }

    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final deliverySupport = pharmacy["deliverySupport"] == true;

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
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        "بيانات الصيدلية",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    SizedBox(width: 48),
                  ],
                ),

                SizedBox(height: 25),

                CircleAvatar(
                  radius: 45,
                  backgroundColor: Color(0xFFEAFBF3),
                  child: Icon(
                    Icons.local_pharmacy_outlined,
                    size: 48,
                    color: Color(0xFF21D98B),
                  ),
                ),

                SizedBox(height: 18),

                Text(
                  value("name"),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 30),

                infoItem(
                  title: "اسم الصيدلية",
                  data: value("name"),
                  icon: Icons.local_pharmacy_outlined,
                ),

                infoItem(
                  title: "العنوان",
                  data: value("address"),
                  icon: Icons.location_on_outlined,
                ),

                infoItem(
                  title: "رقم الهاتف",
                  data: value("phone"),
                  icon: Icons.phone_outlined,
                ),

                infoItem(
                  title: "Latitude",
                  data: value("latitude"),
                  icon: Icons.my_location_outlined,
                ),

                infoItem(
                  title: "Longitude",
                  data: value("longitude"),
                  icon: Icons.explore_outlined,
                ),

                infoItem(
                  title: "دعم التوصيل",
                  data: deliverySupport ? "نعم" : "لا",
                  icon: Icons.delivery_dining_outlined,
                  dataColor: deliverySupport ? Colors.green : Colors.red,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget infoItem({
    required String title,
    required String data,
    required IconData icon,
    Color? dataColor,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black87),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  data,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: dataColor ?? Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}