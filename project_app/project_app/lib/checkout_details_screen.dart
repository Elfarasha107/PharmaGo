import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CheckoutDetailsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final String locationText;
  final double subtotal;
  final double deliveryPrice;
  final double total;

  const CheckoutDetailsScreen({
    Key? key,
    required this.cartItems,
    required this.locationText,
    required this.subtotal,
    required this.deliveryPrice,
    required this.total,
  }) : super(key: key);

  @override
  State<CheckoutDetailsScreen> createState() => _CheckoutDetailsScreenState();
}

class _CheckoutDetailsScreenState extends State<CheckoutDetailsScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  String paymentMethod = "كاش";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    nameController.text = prefs.getString("user_name") ?? "";
    phoneController.text = prefs.getString("user_phone") ?? "";

    if (widget.locationText.trim().isNotEmpty) {
      addressController.text = widget.locationText;
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> confirmOrder() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final address = addressController.text.trim();

    if (name.isEmpty) {
      showMessage("من فضلك ادخل الاسم");
      return;
    }

    if (phone.isEmpty) {
      showMessage("من فضلك ادخل رقم الهاتف");
      return;
    }

    if (address.isEmpty) {
      showMessage("من فضلك ادخل عنوان التوصيل");
      return;
    }

    setState(() {
      isLoading = true;
    });

    final orderData = {
      "customerName": name,
      "phone": phone,
      "address": address,
      "notes": notesController.text.trim(),
      "paymentMethod": paymentMethod,
      "subtotal": widget.subtotal,
      "deliveryPrice": widget.deliveryPrice,
      "total": widget.total,
      "items": widget.cartItems,
    };

    print("ORDER DATA: $orderData");

    await Future.delayed(Duration(milliseconds: 600));

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          "تم إنشاء الأوردر",
          textAlign: TextAlign.right,
        ),
        content: Text(
          "تم إنشاء الأوردر بنجاح",
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("تمام"),
          ),
        ],
      ),
    );

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  Widget buildInput({
    required String title,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFFEDEDED),
            borderRadius: BorderRadius.circular(9),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.black),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 16,
              ),
            ),
          ),
        ),
        SizedBox(height: 20),
      ],
    );
  }

  Widget summaryRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 15,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: bold ? 17 : 15,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
    super.dispose();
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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                    Expanded(
                      child: Text(
                        "إكمال بيانات الطلب",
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
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(height: 20),

                      buildInput(
                        title: "الاسم",
                        hint: "ادخل الاسم",
                        icon: Icons.person_outline,
                        controller: nameController,
                      ),

                      buildInput(
                        title: "رقم الهاتف",
                        hint: "ادخل رقم الهاتف",
                        icon: Icons.phone_outlined,
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                      ),

                      buildInput(
                        title: "عنوان التوصيل",
                        hint: "ادخل عنوان التوصيل",
                        icon: Icons.location_on_outlined,
                        controller: addressController,
                        maxLines: 2,
                      ),

                      buildInput(
                        title: "ملاحظات",
                        hint: "اكتب أي ملاحظات للطلب",
                        icon: Icons.note_alt_outlined,
                        controller: notesController,
                        maxLines: 2,
                      ),

                      Text(
                        "طريقة الدفع",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Color(0xFFEDEDED),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: paymentMethod,
                            isExpanded: true,
                            items: [
                              DropdownMenuItem(
                                value: "كاش",
                                child: Text("كاش"),
                              ),
                              DropdownMenuItem(
                                value: "فيزا",
                                child: Text("فيزا"),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                paymentMethod = value ?? "كاش";
                              });
                            },
                          ),
                        ),
                      ),

                      SizedBox(height: 25),

                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            summaryRow(
                              "عدد المنتجات",
                              "${widget.cartItems.length}",
                            ),
                            summaryRow(
                              "سعر المنتجات",
                              "${widget.subtotal.toStringAsFixed(1)} جنيه",
                            ),
                            summaryRow(
                              "التوصيل",
                              "${widget.deliveryPrice.toStringAsFixed(1)} جنيه",
                            ),
                            Divider(),
                            summaryRow(
                              "الإجمالي",
                              "${widget.total.toStringAsFixed(1)} جنيه",
                              bold: true,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 18),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : confirmOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF21D98B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}