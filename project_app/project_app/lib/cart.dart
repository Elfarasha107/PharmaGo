import 'dart:convert';
import 'AddressScreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'checkout_details_screen.dart';

class CartStorage {
  static const String cartKey = "cart_items";

  static int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static Future<List<Map<String, dynamic>>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(cartKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    } catch (e) {
      print("READ CART ERROR: $e");
    }

    return [];
  }

  static Future<void> saveCartItems(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cartKey, jsonEncode(items));
  }

  static Future<void> addToCart(
    Map<String, dynamic> medicine, {
    int quantity = 1,
  }) async {
    final items = await getCartItems();

    final int medicineId = toInt(medicine["id"]);

    if (medicineId == 0) {
      return;
    }

    final existingIndex = items.indexWhere(
      (item) => toInt(item["id"]) == medicineId,
    );

    if (existingIndex != -1) {
      final oldQuantity = toInt(items[existingIndex]["quantity"]);
      items[existingIndex]["quantity"] = oldQuantity + quantity;
    } else {
      items.add({
        "id": medicineId,
        "name": medicine["name"]?.toString() ?? "",
        "description": medicine["description"]?.toString() ?? "",
        "category": medicine["category"]?.toString() ?? "",
        "price": toDouble(medicine["price"]),
        "imageUrl": medicine["imageUrl"]?.toString() ?? "",
        "requiresPrescription": medicine["requiresPrescription"] ?? false,
        "quantity": quantity,
      });
    }

    await saveCartItems(items);
  }

  static Future<void> removeFromCart(int medicineId) async {
    final items = await getCartItems();

    items.removeWhere(
      (item) => toInt(item["id"]) == medicineId,
    );

    await saveCartItems(items);
  }

  static Future<void> updateQuantity({
    required int medicineId,
    required int quantity,
  }) async {
    final items = await getCartItems();

    final index = items.indexWhere(
      (item) => toInt(item["id"]) == medicineId,
    );

    if (index == -1) return;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index]["quantity"] = quantity;
    }

    await saveCartItems(items);
  }
}

class CartScreen extends StatefulWidget {
  final String locationText;

  const CartScreen({
    Key? key,
    required this.locationText,
  }) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> cartItems = [];
  String currentAddress = "";
  bool isLoading = true;

  final double deliveryPrice = 10.0;

  @override
  void initState() {
    super.initState();
    currentAddress = widget.locationText;
    loadCart();
  }

  Future<void> loadCart() async {
    final items = await CartStorage.getCartItems();

    if (!mounted) return;

    setState(() {
      cartItems = items;
      isLoading = false;
    });
  }

  double get subtotal {
    double total = 0.0;

    for (final item in cartItems) {
      final price = CartStorage.toDouble(item["price"]);
      final quantity = CartStorage.toInt(item["quantity"]);

      total += price * quantity;
    }

    return total;
  }

  double get total {
    if (cartItems.isEmpty) return 0.0;
    return subtotal + deliveryPrice;
  }

  String formatPrice(double value) {
    return value.toStringAsFixed(1);
  }

  Future<void> increaseQuantity(Map<String, dynamic> item) async {
    final id = CartStorage.toInt(item["id"]);
    final quantity = CartStorage.toInt(item["quantity"]);

    await CartStorage.updateQuantity(
      medicineId: id,
      quantity: quantity + 1,
    );

    await loadCart();
  }

  Future<void> decreaseQuantity(Map<String, dynamic> item) async {
    final id = CartStorage.toInt(item["id"]);
    final quantity = CartStorage.toInt(item["quantity"]);

    if (quantity <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("لو عايز تشيل المنتج اضغط على أيقونة الحذف")),
      );
      return;
    }

    await CartStorage.updateQuantity(
      medicineId: id,
      quantity: quantity - 1,
    );

    await loadCart();
  }

  Future<void> cancelOrderItem(Map<String, dynamic> item) async {
    final id = CartStorage.toInt(item["id"]);

    await CartStorage.removeFromCart(id);

    await loadCart();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم حذف المنتج من العربة")),
    );
  }

  void checkout() async {
    if (cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("العربة فارغة")),
      );
      return;
    }

    final orderItems = cartItems.map((item) {
      return {
        "medicineId": CartStorage.toInt(item["id"]),
        "quantity": CartStorage.toInt(item["quantity"]),
      };
    }).toList();

    print("ORDER ITEMS: $orderItems");
    print("SUBTOTAL: $subtotal");
    print("DELIVERY: $deliveryPrice");
    print("TOTAL: $total");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("جاهز لإنشاء الأوردر بعد ربط الميثود")),
    );
  }

  Widget buildCartItem(Map<String, dynamic> item) {
    final id = CartStorage.toInt(item["id"]);
    final name = item["name"]?.toString() ?? "منتج";
    final price = CartStorage.toDouble(item["price"]);
    final quantity = CartStorage.toInt(item["quantity"]);
    final imageUrl = item["imageUrl"]?.toString() ?? "";

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () {
              cancelOrderItem(item);
            },
            icon: Icon(
              Icons.delete_outline,
              color: Color(0xFF174B16),
              size: 28,
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "خصم %10",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                      ),
                    ),
                    SizedBox(width: 4),
                  ],
                ),

                SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${formatPrice(price)} جنيه",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),

                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            increaseQuantity(item);
                          },
                          child: CircleAvatar(
                            radius: 9,
                            backgroundColor: Color(0xFF21D98B),
                            child: Icon(
                              Icons.add,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        SizedBox(width: 9),

                        Text(
                          "$quantity",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        SizedBox(width: 9),

                        GestureDetector(
                          onTap: () {
                            decreaseQuantity(item);
                          },
                          child: CircleAvatar(
                            radius: 9,
                            backgroundColor: Colors.grey.shade300,
                            child: Icon(
                              Icons.remove,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 8),

          SizedBox(
            width: 62,
            height: 62,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.medication, size: 45);
                    },
                  )
                : Icon(Icons.medication, size: 45),
          ),
        ],
      ),
    );
  }

  Widget buildSummaryRow({
    required String title,
    required String value,
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          SizedBox(width: 4),
          Text(
            "جنيه",
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Spacer(),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyCartView() {
    return Expanded(
      child: Center(
        child: Text(
          "العربة فارغة",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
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
                        Icons.arrow_back_ios,
                        color: Colors.black,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "عربة التسوق",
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

                if (isLoading)
                  Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (cartItems.isEmpty)
                  emptyCartView()
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        return buildCartItem(cartItems[index]);
                      },
                    ),
                  ),

                Divider(thickness: 1),

                SizedBox(height: 20),

                buildSummaryRow(
                  title: "المجموع",
                  value: formatPrice(subtotal),
                ),
                buildSummaryRow(
                  title: "التوصيل",
                  value: formatPrice(deliveryPrice),
                ),
                buildSummaryRow(
                  title: "الإجمالي",
                  value: formatPrice(total),
                  bold: true,
                ),

                SizedBox(height: 30),

                Divider(thickness: 1),

                SizedBox(height: 25),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton(
                      onPressed: () async {
                        // هنا بنفتح صفحة العنوان وبنستنى النتيجة
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddressScreen()),
                        );

                        // لو النتيجة مش فاضية، بنحدث العنوان في الشاشة
                        if (result != null && result is String) {
                          setState(() {
                            currentAddress = result;
                          });
                        }
                      },
                      child: Text("تغيير العنوان", style: TextStyle(color: Colors.black)),
                    ),

                    Spacer(),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          "التوصيل الى",
                          style: TextStyle(
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 7),
                        SizedBox(
                          width: 230,
                          child: Text(
                            currentAddress,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF21D98B),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: checkout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF21D98B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      "اتمام الشراء",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}