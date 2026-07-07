import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatBotScreen extends StatefulWidget {
  @override
  _ChatBotScreenState createState() => _ChatBotScreenState();
}

class _ChatBotScreenState extends State<ChatBotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      "text": "مرحباً بك في PharmaGo! كيف يمكنني مساعدتك اليوم؟ يمكنك استشارتي نصياً أو رفع صورة الروشتة لقراءتها وتحليلها.",
      "isUser": false,
    },
  ];

  bool _isLoading = false;
  final Dio _dio = Dio();
  final ImagePicker _picker = ImagePicker();
  bool _isLoggedInUser = false;
  final String _whatsappNumber = "201029897335"; // رقم مصر بدون أول 0

  @override
  void initState() {
    super.initState();
    _checkUserLogin();
  }

  Future<void> _checkUserLogin() async {
    final prefs = await SharedPreferences.getInstance();

    // عدّل أسماء المفاتيح لو أنت مخزن التوكن/الإيميل باسم مختلف
    final token = prefs.getString("token") ??
        prefs.getString("accessToken") ??
        prefs.getString("jwt");

    final email = prefs.getString("email") ??
        prefs.getString("userEmail");

    final role = (prefs.getString("role") ??
            prefs.getString("userRole") ??
            "")
        .toLowerCase()
        .trim();

    if (!mounted) return;

    setState(() {
      _isLoggedInUser =
          ((token != null && token.isNotEmpty) ||
          (email != null && email.isNotEmpty)) &&
          (role.isEmpty || role == "user" || role == "customer");
    });
  }

  Future<void> _openWhatsappChat() async {
    final message = Uri.encodeComponent("مرحباً، أحتاج مساعدة من PharmaGo");
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$_whatsappNumber?text=$message",
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(
        whatsappUrl,
        mode: LaunchMode.externalApplication,
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("لا يمكن فتح واتساب على هذا الجهاز"),
        ),
      );
    }
  }
  
  // 🌐 رابط Python Chatbot/OCR API
  // لو شغلت Python على 8000 خليه 8000.
  // لو أنت مشغل Python OCR API على 8080 رجّعه 8080.
  final String _baseUrl = "http://192.168.1.160:8000";


  // 💬 1. دالة إرسال الرسائل النصية المربوطة بمسار /ask
  // 💬 دالة إرسال الرسائل النصية المتوافقة تماماً مع ملف app.py الحالي
  // 💬 الدالة المحدثة بأعلى درجة أمان لقراءة الرد وعرضه على التابلت
 // 💬 الدالة النهائية لتنسيق وتحويل الكلمات الإنجليزية إلى شكل عربي منظم ومنسق
  Future<void> _sendTextMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"text": text, "isUser": true});
      _isLoading = true;
    });
    
    _messageController.clear();

    try {
      final response = await _dio.get(
        "$_baseUrl/ask", 
        queryParameters: {"query": text},
      );

      if (response.statusCode == 200) {
        String botReply = "";
        var data = response.data;

        // استخراج النص الأساسي للرد
        if (data is Map && data.containsKey('response')) {
          botReply = data['response'].toString();
        } else {
          botReply = data.toString();
        }

        // ✨ سحر التنسيق: استبدال الكلمات الإنجليزية بنصوص عربية شيك وإيموجيز
        botReply = botReply
            .replaceAll(RegExp(r'name_ar:\s*'), '🔹 **الاسم بالعامية:** ')
            .replaceAll(RegExp(r'name:\s*'), '💊 **الاسم التجاري:** ')
            .replaceAll(RegExp(r'price:\s*'), '💰 **السعر:** ')
            .replaceAll(RegExp(r'discounted_price:\s*'), '🏷️ **السعر بعد الخصم:** ')
            .replaceAll(RegExp(r'packaging:\s*'), '📦 **العبوة:** ')
            .replaceAll(RegExp(r'uses:\s*'), '💡 **دواعي الاستعمال:** ')
            .replaceAll(RegExp(r'side_effects:\s*'), '⚠️ **الأعراض الجانبية:** ')
            .replaceAll(RegExp(r'dosage:\s*'), '🕒 **الجرعة وطريقة الاستخدام:** ')
            .replaceAll(RegExp(r'concentration:\s*'), '🧪 **التركيز:** ')
            .replaceAll(RegExp(r'discount_percentage:\s*'), '📉 **نسبة الخصم:** ');

        // تنظيف الأقواس الزائدة لو ظهرت بسبب تحويل الـ JSON
        botReply = botReply
            .replaceAll('{', '')
            .replaceAll('}', '\n___________________\n')
            .replaceAll('null', 'غير متوفر')
            .replaceAll(', ', '\n');

        setState(() {
          _messages.add({"text": botReply.trim(), "isUser": false});
        });
      }
    } catch (e) {
      print("Flutter Chat Error: $e");
      setState(() {
        _messages.add({"text": "عذراً، حدث خطأ في معالجة الرد من الخادم.", "isUser": false});
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _extractMedicineName(dynamic item) {
    if (item is! Map) return item.toString();

    // لو OCR رجع matches من الداتابيز، ناخد أول نتيجة نظيفة
    if (item['matches'] is List && (item['matches'] as List).isNotEmpty) {
      final firstMatch = (item['matches'] as List).first;
      if (firstMatch is Map && firstMatch['name'] != null) {
        return firstMatch['name'].toString().trim();
      }
    }

    final value = item['corrected_name'] ??
        item['medicine_name'] ??
        item['name'] ??
        item['medicine'] ??
        item['ocr_text'];

    String name = (value ?? '').toString().trim();

    // تنظيف أي زوائد OCR بعد اسم الدواء
    name = name.replaceAll(RegExp(r'\s+tb\..*', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s+tab\..*', caseSensitive: false), '');
    name = name.replaceAll(RegExp(r'\s+#.*'), '');
    name = name.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

    return name;
  }

  String _formatMedicineDetails(dynamic data) {
    if (data == null) return "غير متوفر";

    if (data is Map && data.containsKey('response')) {
      return data['response'].toString();
    }

    if (data is List) {
      final buffer = StringBuffer();
      for (final drug in data) {
        if (drug is Map) {
          buffer.writeln("💊 الاسم: ${drug['name'] ?? 'غير متوفر'}");
          buffer.writeln("🇪🇬 الاسم بالعربي: ${drug['name_ar'] ?? 'غير متوفر'}");
          buffer.writeln("💰 السعر: ${drug['price'] ?? 'غير متوفر'}");
          buffer.writeln("📦 العبوة: ${drug['packaging'] ?? 'غير متوفر'}");
          buffer.writeln("💡 الاستخدام: ${drug['uses'] ?? 'غير متوفر'}");
          buffer.writeln("🕒 الجرعة: ${drug['dosage'] ?? 'غير متوفر'}");
          buffer.writeln("🧪 التركيز: ${drug['concentration'] ?? 'غير متوفر'}");
          buffer.writeln("___________________\n");
        } else {
          buffer.writeln(drug.toString());
        }
      }
      return buffer.toString().trim();
    }

    return data.toString();
  }

  String _formatMatchesList(List matches) {
    final buffer = StringBuffer();

    for (int i = 0; i < matches.length; i++) {
      final drug = matches[i];

      if (drug is Map) {
        buffer.writeln("💊 ${i + 1}. ${drug['name'] ?? 'غير متوفر'}");
        buffer.writeln("🇪🇬 الاسم بالعربي: ${drug['name_ar'] ?? 'غير متوفر'}");
        buffer.writeln("💰 السعر: ${drug['price'] ?? 'غير متوفر'} جنيه");
        buffer.writeln("📦 العبوة: ${drug['packaging'] ?? 'غير متوفر'}");
        buffer.writeln("💡 الاستخدام: ${drug['uses'] ?? 'غير متوفر'}");
        buffer.writeln("🕒 الجرعة: ${drug['dosage'] ?? 'غير متوفر'}");
        buffer.writeln("🧪 التركيز: ${drug['concentration'] ?? 'غير متوفر'}");
        buffer.writeln("-------------------------\n");
      }
    }

    return buffer.toString().trim();
  }

  Future<String> _getDrugDetailsFromDatabase(String medicineName) async {
    try {
      final response = await _dio.get(
        "$_baseUrl/ask",
        queryParameters: {"query": medicineName},
      );

      if (response.statusCode == 200) {
        return _formatMedicineDetails(response.data);
      }
    } catch (e) {
      print("Drug details error for $medicineName: $e");
    }

    return "لم يتم العثور على تفاصيل لهذا الدواء في قاعدة البيانات.";
  }

  // 📸 2. دالة إرسال صورة الروشتة وتحليلها
  Future<void> _sendPrescriptionImage(String filePath) async {
    setState(() {
      _messages.add({"text": "📸 جاري رفع وتحليل صورة الروشتة...", "isUser": true});
      _isLoading = true;
    });

    try {
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(
          filePath,
          filename: "prescription.jpg",
        ),
      });

      // نفس endpoint الموجود في ocr_api.py
      final response = await _dio.post(
        "$_baseUrl/ocr/prescription",
        data: formData,
      );

      if (response.statusCode == 200) {
        final data = response.data;

        final String rawText = (data['raw_text'] ?? '').toString();
        final List medicines = data['medicines'] ?? [];

        if (medicines.isEmpty) {
          setState(() {
            _messages.add({
              "text": "تمت قراءة الروشتة ولكن لم نكتشف أي أدوية واضحة.",
              "isUser": false,
            });
          });
        } else {
          StringBuffer replyBuffer = StringBuffer();
          replyBuffer.writeln("📄 النص المستخرج:");
          replyBuffer.writeln(rawText.isEmpty ? "غير متوفر" : rawText);
          replyBuffer.writeln("\n💊 عدد الأدوية المكتشفة: ${medicines.length}\n");
          replyBuffer.writeln("🧾 نتائج التحليل:\n");

          for (var item in medicines) {
            if (item is Map && item['type'] == 'multiple') {
              final ocrName = (item['ocr_text'] ?? '').toString();
              final matches = item['matches'];

              replyBuffer.writeln("🔹 الدواء المكتشف: ${_extractMedicineName(item)}");

              if (matches is List && matches.isNotEmpty) {
                replyBuffer.writeln("💡 تم العثور على ${matches.length} نتيجة محتملة:");
                replyBuffer.writeln(_formatMatchesList(matches));
              } else {
                replyBuffer.writeln("لم يتم العثور على تفاصيل مناسبة.");
              }

              replyBuffer.writeln("\n-------------------------\n");
              continue;
            }

            final medicineName = _extractMedicineName(item);

            if (medicineName.isEmpty) continue;

            replyBuffer.writeln("🔹 الدواء المكتشف: $medicineName");

            final details = await _getDrugDetailsFromDatabase(medicineName);
            replyBuffer.writeln("💡 التفاصيل:");
            replyBuffer.writeln(details);
            replyBuffer.writeln("\n-------------------------\n");
          }

          setState(() {
            _messages.add({
              "text": replyBuffer.toString().trim(),
              "isUser": false,
            });
          });
        }
      }
    } catch (e) {
      print("OCR Flutter Error: $e");
      setState(() {
        _messages.add({
          "text": "فشل الخادم في معالجة أو قراءة صورة الروشتة. تأكد أن Python OCR API شغال وأن الرابط صحيح.",
          "isUser": false,
        });
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // دالة التقاط الصورة من الكاميرا أو الاستوديو
  void _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      _sendPrescriptionImage(pickedFile.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: IconThemeData(color: Colors.green),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              child: ClipOval(child: Image.asset("images/ChatPT.png", fit: BoxFit.contain)),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("مساعد PharmaGo", style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(_isLoading ? "جاري المعالجة..." : "نشط الآن", style: TextStyle(color: _isLoading ? Colors.orange : Colors.green, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message["isUser"];
                return Align(
                  alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15),
                        bottomLeft: isUser ? Radius.circular(0) : Radius.circular(15),
                        bottomRight: isUser ? Radius.circular(15) : Radius.circular(0),
                      ),
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: Text(
                      message["text"],
                      style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 14),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) Padding(padding: const EdgeInsets.all(8.0), child: LinearProgressIndicator(color: Colors.green)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_isLoggedInUser)
                        IconButton(
                          icon: Icon(Icons.support_agent, color: Colors.green),
                          tooltip: "تواصل واتساب",
                          onPressed: _openWhatsappChat,
                        ),
                      IconButton(
                        icon: Icon(Icons.send, color: Colors.green),
                        onPressed: () => _sendTextMessage(_messageController.text),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(25)),
                      child: TextField(
                        controller: _messageController,
                        textDirection: TextDirection.rtl,
                        decoration: InputDecoration(
                          hintText: "اكتب رسالتك هنا...",
                          hintTextDirection: TextDirection.rtl,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.camera_alt_rounded, color: Colors.grey[600]),
                    onPressed: () => _pickImage(ImageSource.camera), // فتح الكاميرا فوراً
                  ),
                  IconButton(
                    icon: Icon(Icons.attach_file_rounded, color: Colors.grey[600]),
                    onPressed: () => _pickImage(ImageSource.gallery), // فتح معرض الصور لرفع مستند الروشتة
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}