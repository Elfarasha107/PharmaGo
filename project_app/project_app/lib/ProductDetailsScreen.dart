import 'package:flutter/material.dart';
import 'cart.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> medicine;
  final String locationText;
  final String? categoryTitle;

  const ProductDetailsScreen({
    Key? key,
    required this.medicine,
    required this.locationText,
    this.categoryTitle,
  }) : super(key: key);

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;

  String get name {
    return widget.medicine["name"]?.toString() ?? "منتج";
  }

  String get description {
    final desc = widget.medicine["description"]?.toString() ?? "";

    if (desc.trim().isEmpty) {
      return "هذا المنتج متوفر في PharmaGo، ويمكن إضافته إلى العربة وطلبه بسهولة.";
    }

    return desc;
  }

  String get imageUrl {
    return widget.medicine["imageUrl"]?.toString() ?? "";
  }

  double get price {
    final value = widget.medicine["price"];

    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0.0;
  }

  String get pageTitle {
    if (widget.categoryTitle != null && widget.categoryTitle!.trim().isNotEmpty) {
      return widget.categoryTitle!;
    }

    final category = widget.medicine["category"]?.toString() ?? "";

    if (category.trim().isEmpty) {
      return "تفاصيل المنتج";
    }

    return category;
  }

  void increaseQuantity() {
    setState(() {
      quantity++;
    });
  }

  void decreaseQuantity() {
    if (quantity <= 1) {
      return;
    }

    setState(() {
      quantity--;
    });
  }

  Future<void> addProductToCart() async {
    await CartStorage.addToCart(
      widget.medicine,
      quantity: quantity,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تمت إضافة المنتج إلى العربة")),
    );
  }

  void goToCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartScreen(
          locationText: widget.locationText,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: goToCart,
                      icon: Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.black,
                        size: 30,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        pageTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.black,
                      ),
                    ),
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

                      Center(
                        child: SizedBox(
                          height: 235,
                          child: imageUrl.isNotEmpty
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.medication,
                                      size: 110,
                                      color: Colors.grey,
                                    );
                                  },
                                )
                              : Icon(
                                  Icons.medication,
                                  size: 110,
                                  color: Colors.grey,
                                ),
                        ),
                      ),

                      SizedBox(height: 25),

                      Text(
                        name,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                          color: Colors.black,
                        ),
                      ),

                      SizedBox(height: 18),

                      Row(
                        children: [
                          Text(
                            "جنيه",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(width: 6),
                          Text(
                            price.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 35),

                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: Colors.black87,
                            size: 23,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "يبعد عنك 3.2 كم",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 18),

                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: Colors.black87,
                            size: 23,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "التوصيل خلال 1-3 ساعة",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 25),

                      Divider(thickness: 1),

                      SizedBox(height: 12),

                      Row(
                        children: [
                          Text(
                            "الكمية",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Spacer(),

                          GestureDetector(
                            onTap: increaseQuantity,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: Color(0xFF21D98B),
                              child: Icon(
                                Icons.add,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          SizedBox(width: 35),

                          Text(
                            "$quantity",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          SizedBox(width: 35),

                          GestureDetector(
                            onTap: decreaseQuantity,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: quantity > 1
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade300,
                              child: Icon(
                                Icons.remove,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      Divider(thickness: 1),

                      SizedBox(height: 25),

                      Text(
                        "تفاصيل المنتج",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 15),

                      Text(
                        description,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.7,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: addProductToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF21D98B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: Text(
                      "اضف للعربة",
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