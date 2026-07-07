import 'package:flutter/material.dart';
import 'api_service.dart';

class PharmacyInventoryScreen extends StatefulWidget {
  final int pharmacyId;
  final String pharmacyName;

  const PharmacyInventoryScreen({
    Key? key,
    required this.pharmacyId,
    required this.pharmacyName,
  }) : super(key: key);

  @override
  State<PharmacyInventoryScreen> createState() =>
      _PharmacyInventoryScreenState();
}

class _PharmacyInventoryScreenState extends State<PharmacyInventoryScreen> {
  bool isLoading = true;
  bool isSaving = false;

  List<Map<String, dynamic>> medicines = [];
  Map<int, TextEditingController> quantityControllers = {};
  Set<int> changedMedicineIds = {};

  @override
  void initState() {
    super.initState();
    loadMedicines();
  }

  int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  double toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  Future<void> loadMedicines() async {
    setState(() {
      isLoading = true;
    });

    try {
      final allMedicines = await ApiService.getAllMedicinesForInventory();

      final savedQuantities = await ApiService.getPharmacyInventory(
        pharmacyId: widget.pharmacyId,
      );

      if (!mounted) return;

      medicines = allMedicines;

      for (var controller in quantityControllers.values) {
        controller.dispose();
      }

      quantityControllers.clear();
      changedMedicineIds.clear();

      for (var medicine in medicines) {
        final id = toInt(medicine["id"]);
        final savedQuantity = savedQuantities[id] ?? 0;

        quantityControllers[id] = TextEditingController(
          text: savedQuantity.toString(),
        );
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("LOAD MEDICINES ERROR: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("مش قادر أجيب الأدوية")),
      );
    }
  }

  Future<void> saveInventory() async {
    if (changedMedicineIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("مفيش أي تعديل يتحفظ")),
      );
      return;
    }

    List<Map<String, dynamic>> items = [];

    for (var medicineId in changedMedicineIds) {
      final quantityText = quantityControllers[medicineId]?.text.trim() ?? "0";
      final quantity = int.tryParse(quantityText) ?? 0;

      items.add({
        "medicineId": medicineId,
        "quantity": quantity,
      });
    }

    setState(() {
      isSaving = true;
    });

    try {
      final result = await ApiService.savePharmacyInventory(
        pharmacyId: widget.pharmacyId,
        items: items,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("تم حفظ التعديلات")),
        );

        await loadMedicines();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "فشل حفظ المخزن")),
        );
      }
    } catch (e) {
      print("SAVE INVENTORY ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("مش قادر أحفظ المخزن")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    for (var controller in quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget buildTable() {
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Color(0xFFEAFBF3)),
            columns: const [
              DataColumn(label: Text("ID")),
              DataColumn(label: Text("اسم الدواء")),
              DataColumn(label: Text("القسم")),
              DataColumn(label: Text("السعر")),
              DataColumn(label: Text("الكمية")),
            ],
            rows: medicines.map((medicine) {
              final id = toInt(medicine["id"]);
              final name = medicine["name"]?.toString() ?? "";
              final category = medicine["category"]?.toString() ?? "";
              final price = toDouble(medicine["price"]);

              return DataRow(
                cells: [
                  DataCell(Text(id.toString())),
                  DataCell(
                    SizedBox(
                      width: 220,
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 160,
                      child: Text(
                        category,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataCell(Text(price.toStringAsFixed(1))),
                  DataCell(
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: quantityControllers[id],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        onChanged: (value) {
                          changedMedicineIds.add(id);
                        },
                        decoration: InputDecoration(
                          hintText: "0",
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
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
          child: Column(
            children: [
              SizedBox(height: 12),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                    Expanded(
                      child: Text(
                        "إدارة أدوية ${widget.pharmacyName}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 48),
                  ],
                ),
              ),

              SizedBox(height: 10),

              Expanded(
                child: isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF21D98B),
                        ),
                      )
                    : medicines.isEmpty
                        ? Center(
                            child: Text(
                              "لا توجد أدوية",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : Padding(
                            padding: EdgeInsets.all(10),
                            child: buildTable(),
                          ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : saveInventory,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF21D98B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isSaving
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            "حفظ المخزن",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}