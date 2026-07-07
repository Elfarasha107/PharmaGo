import 'dart:convert';
import 'dart:math';
import 'ProductDetailsScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'cart.dart';

class ProductsScreen extends StatefulWidget {
  final String? initialCategory;
  final String? initialSearch;

  const ProductsScreen({
    Key? key,
    this.initialCategory,
    this.initialSearch,
  }) : super(key: key);

  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  int selectedIndex = -1;
String searchText = "";
final TextEditingController searchController = TextEditingController();

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> allMedicines = [];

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

  String locationText = "دلة، شارع جمال عبد الناصر";

  @override
  void initState() {
    super.initState();

    if (widget.initialSearch != null && widget.initialSearch!.trim().isNotEmpty) {
      selectedIndex = -1;
      searchText = widget.initialSearch!.trim();
      searchController.text = searchText;
    } else if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      final index = titles.indexOf(widget.initialCategory!);
      if (index != -1) {
        selectedIndex = index;
      }
    }

    fetchMedicines();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String apiCategoryName(String uiCategory) {
    if (uiCategory == "أدوية") {
      return "الأدوية";
    }

    if (uiCategory == "المستلزمات الطبيه") {
      return "المستلزمات الطبية";
    }

    if (uiCategory == "الفيتاميات والمكملات") {
      return "الفيتامينات والمكملات";
    }

    return uiCategory;
  }

  String normalizeText(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll("أ", "ا")
        .replaceAll("إ", "ا")
        .replaceAll("آ", "ا")
        .replaceAll("ة", "ه")
        .replaceAll("ى", "ي")
        .replaceAll(" ", "");
  }

  Future<void> fetchMedicines() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/medicines"),
      );

      print("GET MEDICINES STATUS: ${response.statusCode}");
      print("GET MEDICINES BODY: ${utf8.decode(response.bodyBytes)}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        final List data = decoded["medicineList"] ?? [];

        final loadedMedicines = data
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        loadedMedicines.shuffle(Random());

        setState(() {
          allMedicines = loadedMedicines;
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "فشل تحميل المنتجات";
        });
      }
    } catch (e) {
      print("GET MEDICINES ERROR: $e");

      setState(() {
        isLoading = false;
        errorMessage = "تأكد إن الباك شغال وإن رابط API صحيح";
      });
    }
  }

  List<Map<String, dynamic>> getFilteredMedicines() {
    List<Map<String, dynamic>> result = List.from(allMedicines);

    if (selectedIndex != -1) {
      final selectedTitle = titles[selectedIndex];
      final wantedCategory = apiCategoryName(selectedTitle);
      final wanted = normalizeText(wantedCategory);

      result = result.where((medicine) {
        final category = normalizeText(
          medicine["category"]?.toString() ?? "",
        );

        return category == wanted;
      }).toList();
    }

    if (searchText.trim().isNotEmpty) {
      final search = normalizeText(searchText);

      result = result.where((medicine) {
        final name = normalizeText(medicine["name"]?.toString() ?? "");
        final category = normalizeText(medicine["category"]?.toString() ?? "");

        return name.contains(search) || category.contains(search);
      }).toList();
    }

    return result;
  }

  String getName(Map<String, dynamic> medicine) {
    return medicine["name"]?.toString() ?? "منتج";
  }

  String getPrice(Map<String, dynamic> medicine) {
    final price = medicine["price"];

    if (price == null) {
      return "السعر غير متاح";
    }

    return "$price جنيه";
  }

  String getImageUrl(Map<String, dynamic> medicine) {
    return medicine["imageUrl"]?.toString() ?? "";
  }

  Widget buildProductCard(Map<String, dynamic> medicine) {
    final name = getName(medicine);
    final price = getPrice(medicine);
    final imageUrl = getImageUrl(medicine);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(
              medicine: medicine,
              locationText: locationText,
              categoryTitle: selectedIndex == -1 ? null : titles[selectedIndex],
            ),
          ),
        );
      },
  child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 10,
            left: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                SizedBox(height: 15),

                Expanded(
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.medication,
                              size: 65,
                              color: Colors.grey,
                            );
                          },
                        )
                      : Icon(
                          Icons.medication,
                          size: 65,
                          color: Colors.grey,
                        ),
                ),

                SizedBox(height: 8),

                Text(
                  name,
                  textAlign: TextAlign.right,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                SizedBox(height: 8),

                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    price,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),

                SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 38,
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
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      "أضف للعربة",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
   );
  }

  Widget buildCategoriesTabs() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12),
        itemCount: titles.length,
        itemBuilder: (context, index) {
          final selected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = index;
              });
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 5),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? Color(0xFF21D98B) : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  titles[index],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: selected ? Colors.white : Colors.black,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildProductsGrid() {
    final filteredMedicines = getFilteredMedicines();

    if (isLoading) {
      return Expanded(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorMessage != null) {
      return Expanded(
        child: Center(
          child: Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    if (filteredMedicines.isEmpty) {
      return Expanded(
        child: Center(
          child: Text("لا توجد منتجات في هذا القسم"),
        ),
      );
    }

    return Expanded(
      child: GridView.builder(
        padding: EdgeInsets.all(14),
        itemCount: filteredMedicines.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.62,
        ),
        itemBuilder: (context, index) {
          return buildProductCard(filteredMedicines[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = searchText.trim().isNotEmpty
        ? "نتائج البحث"
        : selectedIndex == -1
            ? "المنتجات"
            : titles[selectedIndex];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(left: 15),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreen(
                        locationText: locationText,
                      ),
                    ),
                  );
                },
                child: Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.black,
                ),
              ),
            ),
          ],
          title: Text(
            pageTitle,
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 21,
            ),
          ),
        ),
        body: Column(
          children: [
            SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: searchController,
                textAlign: TextAlign.right,
                onChanged: (value) {
                  setState(() {
                    searchText = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: "ابحث عن منتج...",
                  prefixIcon: Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[300],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            SizedBox(height: 12),

            buildCategoriesTabs(),

            SizedBox(height: 10),

            buildProductsGrid(),
          ],
        ),
      ),
    );
  }
}