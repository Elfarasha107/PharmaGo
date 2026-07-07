import 'package:flutter/material.dart';

class AddressScreen extends StatefulWidget {
  @override
  _AddressScreenState createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {

  String selectedType = "المنزل";
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,

          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),

          title: Text(
            "عنوان جديد",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [

              /// 🏠 نوع العنوان
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "نوع العنوان",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 15),

              Row(
                children: [

                  /// 🏠 المنزل
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedType = "المنزل";
                        });
                      },

                      child: Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: selectedType == "المنزل"
                              ? Colors.green
                              : Colors.white,

                          borderRadius: BorderRadius.circular(10),

                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "المنزل",
                            style: TextStyle(
                              color: selectedType == "المنزل"
                                  ? Colors.white
                                  : Colors.black,

                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 15),

                  /// 💼 العمل
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedType = "العمل";
                        });
                      },

                      child: Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: selectedType == "العمل"
                              ? Colors.green
                              : Colors.white,

                          borderRadius: BorderRadius.circular(10),

                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "العمل",
                            style: TextStyle(
                              color: selectedType == "العمل"
                                  ? Colors.white
                                  : Colors.black,

                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 30),

              /// 🏙 المدينة
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "المدينة",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 10),

              TextField(
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: "ادخل اسم المدينة (دلة)",
                  filled: true,
                  fillColor: Colors.grey[200],

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 25),

              /// 🛣 اسم الشارع
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "اسم الشارع",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 10),

              TextField(
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: "ادخل اسم الشارع (شارع النصر)",
                  filled: true,
                  fillColor: Colors.grey[200],

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 25),

              /// 🏢 تفاصيل المبنى
              Row(
                children: [

                  Expanded(
                    child: Column(
                      children: [

                        Text(
                          "رقم المبنى",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        TextField(
                          textAlign: TextAlign.center,

                          decoration: InputDecoration(
                            hintText: "مبنى 25",
                            filled: true,
                            fillColor: Colors.grey[200],

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      children: [

                        Text(
                          "رقم الدور",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        TextField(
                          textAlign: TextAlign.center,

                          decoration: InputDecoration(
                            hintText: "دور 3",
                            filled: true,
                            fillColor: Colors.grey[200],

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      children: [

                        Text(
                          "رقم الشقة",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 10),

                        TextField(
                          textAlign: TextAlign.center,

                          decoration: InputDecoration(
                            hintText: "شقة 6",
                            filled: true,
                            fillColor: Colors.grey[200],

                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              Spacer(),

              /// ➕ إضافة العنوان
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    String fullAddress = "${_cityController.text} - ${_streetController.text}";
                    Navigator.pop(context, fullAddress);
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: Text(
                    "إضافة العنوان",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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