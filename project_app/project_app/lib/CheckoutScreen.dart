import 'package:flutter/material.dart';

class CheckoutScreen extends StatefulWidget {

  final String address;

  CheckoutScreen({required this.address});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {

  String selectedDelivery = "موبايل";
  String selectedPayment = "الدفع عند الاستلام";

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

          /// 🔙 رجوع
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),

          title: Text(
            "تأكيد الشراء",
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

              SizedBox(height: 20),

              /// 📍 العنوان
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "العنوان",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 10),

              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Icon(Icons.location_on_outlined),

                    SizedBox(width: 5),

                    Text(
                      widget.address,
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 35),

              /// 🚚 طريقة التوصيل
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "طريقة التوصيل",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 15),

              Row(
                children: [

                  /// 📞 موبايل
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDelivery = "موبايل";
                        });
                      },

                      child: Container(
                        height: 55,

                        decoration: BoxDecoration(
                          color: selectedDelivery == "موبايل"
                              ? Colors.green
                              : Colors.white,

                          borderRadius: BorderRadius.circular(10),

                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "موبايل",

                            style: TextStyle(
                              color: selectedDelivery == "موبايل"
                                  ? Colors.white
                                  : Colors.black,

                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(width: 15),

                  /// 📱 واتساب
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDelivery = "واتساب";
                        });
                      },

                      child: Container(
                        height: 55,

                        decoration: BoxDecoration(
                          color: selectedDelivery == "واتساب"
                              ? Colors.green
                              : Colors.white,

                          borderRadius: BorderRadius.circular(10),

                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),

                        child: Center(
                          child: Text(
                            "واتساب",

                            style: TextStyle(
                              color: selectedDelivery == "واتساب"
                                  ? Colors.white
                                  : Colors.black,

                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 35),

              /// 💳 طريقة الدفع
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "طريقة الدفع",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(height: 15),

              /// 💵 الدفع عند الاستلام
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedPayment = "الدفع عند الاستلام";
                  });
                },

                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  height: 60,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),

                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  child: Row(
                    children: [

                      Icon(
                        Icons.check_circle,
                        color: selectedPayment == "الدفع عند الاستلام"
                            ? Colors.green
                            : Colors.grey,
                      ),

                      Spacer(),

                      Text(
                        "الدفع عند الاستلام",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 15),

              /// 💳 الكروت والمحافظ
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedPayment = "الكروت والمحافظ";
                  });
                },

                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  height: 60,

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),

                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  child: Row(
                    children: [

                      Icon(
                        Icons.check_circle,
                        color: selectedPayment == "الكروت والمحافظ"
                            ? Colors.green
                            : Colors.grey,
                      ),

                      Spacer(),

                      Text(
                        "الكروت والمحافظ",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 30),

              Divider(),

              SizedBox(height: 20),

              /// 💰 البيانات
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [

                    Text("المجموع"),

                    SizedBox(height: 10),

                    Text("التوصيل"),

                    SizedBox(height: 10),

                    Text(
                      "الإجمالي",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),

              Spacer(),

              /// ✅ تأكيد الطلب
              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton(
                  onPressed: () {},

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  child: Text(
                    "تأكيد الطلب",
                    style: TextStyle(
                      fontSize: 20,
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