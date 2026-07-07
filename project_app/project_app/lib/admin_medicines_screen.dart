import 'package:flutter/material.dart';
import 'api_service.dart';

class AdminMedicinesScreen extends StatefulWidget {
  const AdminMedicinesScreen({Key? key}) : super(key: key);

  @override
  State<AdminMedicinesScreen> createState() => _AdminMedicinesScreenState();
}

class _AdminMedicinesScreenState extends State<AdminMedicinesScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> medicines = [];

  @override
  void initState() {
    super.initState();
    loadMedicines();
  }

  Future<void> loadMedicines() async {
    setState(() => isLoading = true);

    final result = await ApiService.adminGetMedicines();

    if (!mounted) return;

    setState(() {
      medicines = result;
      isLoading = false;
    });
  }

  Future<void> deleteMedicine(int id) async {
    final result = await ApiService.adminDeleteMedicine(id: id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result["message"] ?? "تم تنفيذ العملية")),
    );

    if (result["success"] == true) {
      loadMedicines();
    }
  }

  Future<void> editMedicine(Map<String, dynamic> medicine) async {
    final id = int.tryParse(medicine["id"].toString()) ?? 0;

    final nameController = TextEditingController(
      text: medicine["name"]?.toString() ?? "",
    );
    final categoryController = TextEditingController(
      text: medicine["category"]?.toString() ?? "",
    );
    final priceController = TextEditingController(
      text: medicine["price"]?.toString() ?? "0",
    );
    final descriptionController = TextEditingController(
      text: medicine["description"]?.toString() ?? "",
    );

    final save = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("تعديل الدواء", textAlign: TextAlign.right),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameController, textAlign: TextAlign.right, decoration: InputDecoration(labelText: "اسم الدواء")),
              TextField(controller: categoryController, textAlign: TextAlign.right, decoration: InputDecoration(labelText: "القسم")),
              TextField(controller: priceController, keyboardType: TextInputType.number, textAlign: TextAlign.right, decoration: InputDecoration(labelText: "السعر")),
              TextField(controller: descriptionController, textAlign: TextAlign.right, decoration: InputDecoration(labelText: "الوصف")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("إلغاء")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text("حفظ")),
        ],
      ),
    );

    if (save != true) return;

    final result = await ApiService.adminUpdateMedicine(
      id: id,
      name: nameController.text.trim(),
      category: categoryController.text.trim(),
      price: double.tryParse(priceController.text.trim()) ?? 0,
      description: descriptionController.text.trim(),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result["message"] ?? "تم تنفيذ العملية")),
    );

    if (result["success"] == true) {
      loadMedicines();
    }
  }

  Widget medicineCard(Map<String, dynamic> medicine) {
    final id = int.tryParse(medicine["id"].toString()) ?? 0;
    final name = medicine["name"]?.toString() ?? "بدون اسم";
    final category = medicine["category"]?.toString() ?? "";
    final price = medicine["price"]?.toString() ?? "0";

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
            onPressed: () => deleteMedicine(id),
            icon: Icon(Icons.delete_outline, color: Colors.red),
          ),
          IconButton(
            onPressed: () => editMedicine(medicine),
            icon: Icon(Icons.edit_outlined, color: Colors.blue),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (category.isNotEmpty) Text(category, style: TextStyle(color: Colors.grey[700])),
                Text("$price جنيه", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: Color(0xFFEAFBF3),
            child: Icon(Icons.medical_services_outlined, color: Color(0xFF21D98B)),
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
                        "إدارة الأدوية",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(onPressed: loadMedicines, icon: Icon(Icons.refresh)),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: isLoading
                      ? Center(child: CircularProgressIndicator(color: Color(0xFF21D98B)))
                      : medicines.isEmpty
                          ? Center(child: Text("لا توجد أدوية"))
                          : ListView.builder(
                              itemCount: medicines.length,
                              itemBuilder: (_, index) => medicineCard(medicines[index]),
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