import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'profilescreen.dart';

class CreatePharmacyScreen extends StatefulWidget {
  const CreatePharmacyScreen({Key? key}) : super(key: key);

  @override
  State<CreatePharmacyScreen> createState() => _CreatePharmacyScreenState();
}

class _CreatePharmacyScreenState extends State<CreatePharmacyScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController latitudeController = TextEditingController();
  final TextEditingController longitudeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool deliverySupport = true;
  bool isLoading = false;
  int ownerId = 0;

  @override
  void initState() {
    super.initState();
    loadOwnerId();
  }

  Future<void> loadOwnerId() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      ownerId = prefs.getInt("user_id") ?? 0;
    });
  }

  void goBackToProfile() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen()),
      (route) => false,
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> createPharmacy() async {
    final name = nameController.text.trim();
    final address = addressController.text.trim();
    final phone = phoneController.text.trim();

    final latitude = double.tryParse(latitudeController.text.trim());
    final longitude = double.tryParse(longitudeController.text.trim());

    if (ownerId == 0) {
      showMessage("لا يوجد مستخدم مسجل");
      return;
    }

    if (name.isEmpty) {
      showMessage("من فضلك ادخل اسم الصيدلية");
      return;
    }

    if (address.isEmpty) {
      showMessage("من فضلك ادخل عنوان الصيدلية");
      return;
    }

    if (latitude == null) {
      showMessage("من فضلك ادخل Latitude صحيح");
      return;
    }

    if (longitude == null) {
      showMessage("من فضلك ادخل Longitude صحيح");
      return;
    }

    if (phone.isEmpty) {
      showMessage("من فضلك ادخل رقم الهاتف");
      return;
    }

    setState(() {
  isLoading = true;
});

try {
  final phoneExists = await ApiService.checkPharmacyPhoneExists(
    phone: phone,
  );

  if (!mounted) return;

  if (phoneExists) {
    showMessage("رقم هاتف الصيدلية موجود بالفعل");
        setState(() {
          isLoading = false;
        });
        return;
      }

      final result = await ApiService.createPharmacy(
        name: name,
        address: address,
        latitude: latitude,
        longitude: longitude,
        phone: phone,
        deliverySupport: deliverySupport,
        ownerId: ownerId,
      );

      if (!mounted) return;

      if (result["success"] == true) {
        final pharmacy = result["pharmacy"];

        print("CREATED PHARMACY DATA: $pharmacy");

        showMessage("تم إنشاء الصيدلية بنجاح");

        goBackToProfile();
      } else {
        showMessage(result["message"]?.toString() ?? "فشل إنشاء الصيدلية");
      }
    } catch (e) {
      print("CREATE PHARMACY ERROR: $e");
      showMessage("مش قادر أوصل للسيرفر");
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Widget buildInput({
    required String title,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        Container(
          height: 58,
          decoration: BoxDecoration(
            color: Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              prefixIcon: Icon(
                icon,
                color: Colors.black,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 18,
              ),
            ),
          ),
        ),
        SizedBox(height: 28),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        goBackToProfile();
        return false;
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(height: 15),

                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                        size: 25,
                      ),
                      onPressed: goBackToProfile,
                    ),
                  ),

                  SizedBox(height: 15),

                  Center(
                    child: Text(
                      "إنشاء صيدلية",
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  SizedBox(height: 45),

                  buildInput(
                    title: "اسم الصيدلية",
                    hint: "ادخل اسم الصيدلية",
                    icon: Icons.local_pharmacy_outlined,
                    controller: nameController,
                  ),

                  buildInput(
                    title: "العنوان",
                    hint: "ادخل عنوان الصيدلية",
                    icon: Icons.location_on_outlined,
                    controller: addressController,
                  ),

                  buildInput(
                    title: "Latitude",
                    hint: "مثال: 29.3084",
                    icon: Icons.my_location_outlined,
                    controller: latitudeController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),

                  buildInput(
                    title: "Longitude",
                    hint: "مثال: 30.8428",
                    icon: Icons.explore_outlined,
                    controller: longitudeController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                  ),

                  buildInput(
                    title: "رقم الهاتف",
                    hint: "ادخل رقم هاتف الصيدلية",
                    icon: Icons.phone_outlined,
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                  ),

                  Text(
                    "دعم التوصيل",
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "لا",
                        style: TextStyle(fontSize: 16),
                      ),
                      Radio<bool>(
                        value: false,
                        groupValue: deliverySupport,
                        activeColor: Color(0xFF21D98B),
                        onChanged: isLoading
                            ? null
                            : (value) {
                                setState(() {
                                  deliverySupport = value ?? false;
                                });
                              },
                      ),

                      SizedBox(width: 35),

                      Text(
                        "نعم",
                        style: TextStyle(fontSize: 16),
                      ),
                      Radio<bool>(
                        value: true,
                        groupValue: deliverySupport,
                        activeColor: Color(0xFF21D98B),
                        onChanged: isLoading
                            ? null
                            : (value) {
                                setState(() {
                                  deliverySupport = value ?? true;
                                });
                              },
                      ),
                    ],
                  ),

                  SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : createPharmacy,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF21D98B),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "تأكيد",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}