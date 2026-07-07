import 'package:flutter/material.dart';
import 'api_service.dart';

class AdminPharmaciesScreen extends StatefulWidget {
  const AdminPharmaciesScreen({Key? key}) : super(key: key);

  @override
  State<AdminPharmaciesScreen> createState() => _AdminPharmaciesScreenState();
}

class _AdminPharmaciesScreenState extends State<AdminPharmaciesScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> pharmacies = [];

  @override
  void initState() {
    super.initState();
    loadPharmacies();
  }

  Future<void> loadPharmacies() async {
    setState(() => isLoading = true);

    final result = await ApiService.adminGetPharmacies();

    if (!mounted) return;

    setState(() {
      pharmacies = result;
      isLoading = false;
    });
  }

  Future<void> deletePharmacy(int id) async {
    final result = await ApiService.adminDeletePharmacy(id: id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result["message"] ?? "تم تنفيذ العملية")),
    );

    if (result["success"] == true) {
      loadPharmacies();
    }
  }

  Widget pharmacyCard(Map<String, dynamic> pharmacy) {
    final id = int.tryParse(pharmacy["id"].toString()) ?? 0;
    final name = pharmacy["name"]?.toString() ?? "صيدلية بدون اسم";
    final address = pharmacy["address"]?.toString() ?? "";
    final phone = pharmacy["phone"]?.toString() ?? "";

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => deletePharmacy(id),
            icon: Icon(Icons.delete_outline, color: Colors.red),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (address.isNotEmpty) Text(address, style: TextStyle(color: Colors.grey[700])),
                if (phone.isNotEmpty) Text(phone, style: TextStyle(color: Colors.grey[700])),
              ],
            ),
          ),
          SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: Color(0xFFEAFBF3),
            child: Icon(Icons.local_pharmacy_outlined, color: Color(0xFF21D98B)),
          ),
        ],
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
                    IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.arrow_forward_ios)),
                    Expanded(
                      child: Text(
                        "إدارة الصيدليات",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(onPressed: loadPharmacies, icon: Icon(Icons.refresh)),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: isLoading
                      ? Center(child: CircularProgressIndicator(color: Color(0xFF21D98B)))
                      : pharmacies.isEmpty
                          ? Center(child: Text("لا توجد صيدليات"))
                          : ListView.builder(
                              itemCount: pharmacies.length,
                              itemBuilder: (_, index) => pharmacyCard(pharmacies[index]),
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