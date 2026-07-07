import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ApiService {
  static Map<String, String> get headers => {
        "Content-Type": "application/json",
      };

  static bool _isSuccess(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey("statusCode")) {
          final code = data["statusCode"];
          return code == 200 || code == 201;
        }
      } catch (_) {}
      return true;
    }
    return false;
  }

  static String getMessage(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map) {
        return data["message"]?.toString() ??
            data["error"]?.toString() ??
            "حدث خطأ";
      }
    } catch (_) {}
    return "حدث خطأ في الاتصال بالسيرفر";
  }

  static Future<bool> sendOtp(String phone) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/otp/send"),
      headers: headers,
      body: jsonEncode({"phone": phone}),
    );

    print("SEND OTP STATUS: ${response.statusCode}");
    print("SEND OTP BODY: ${response.body}");

    return _isSuccess(response);
  }

  static Future<bool> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/otp/verify"),
      headers: headers,
      body: jsonEncode({
        "phone": phone,
        "otp": otp,
      }),
    );

    print("VERIFY OTP STATUS: ${response.statusCode}");
    print("VERIFY OTP BODY: ${response.body}");

    return _isSuccess(response);
  }

  static Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/users/register"),
      headers: headers,
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
        "phone": phone,
        "gender": gender,
        "role": role,
      }),
    );

    print("REGISTER STATUS: ${response.statusCode}");
    print("REGISTER BODY: ${response.body}");

    return response.statusCode == 201 || response.statusCode == 200;

  }

  static Future<Map<String, dynamic>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    final String value = emailOrPhone.trim();

    final Map<String, dynamic> body = {
      "password": password,
    };

    if (value.contains("@")) {
      body["email"] = value;
    } else {
      body["phone"] = value;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/users/login"),
      headers: headers,
      body: jsonEncode(body),
    );

    print("LOGIN STATUS: ${response.statusCode}");
    print("LOGIN BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200) {
      return {
        "success": true,
        "data": data,
        "message": "تم تسجيل الدخول بنجاح",
      };
    }

    return {
      "success": false,
      "data": data,
      "message": data["errorMessage"] ??
          data["message"] ??
          data["error"] ??
          "الإيميل/الهاتف أو كلمة المرور غير صحيحة",
    };
  }

  static Future<bool> checkPhoneExists(String phone) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users/check-phone?phone=$phone"),
      headers: headers,
    );

    print("CHECK PHONE STATUS: ${response.statusCode}");
    print("CHECK PHONE BODY: ${response.body}");

    try {
      final data = jsonDecode(response.body);
      return data["successMessage"]?.toString() == "true";
    } catch (_) {
      return false;
    }
  }

  static Future<bool> checkEmailExists(String email) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users/check-email?email=$email"),
      headers: headers,
    );

    print("CHECK EMAIL STATUS: ${response.statusCode}");
    print("CHECK EMAIL BODY: ${response.body}");

    try {
      final data = jsonDecode(response.body);
      return data["successMessage"]?.toString() == "true";
    } catch (_) {
      return false;
    }
  }

  static Future<bool> checkAccountExists(String value) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users/check-account?value=$value"),
      headers: headers,
    );

    print("CHECK ACCOUNT STATUS: ${response.statusCode}");
    print("CHECK ACCOUNT BODY: ${response.body}");

    try {
      final data = jsonDecode(response.body);
      return data["successMessage"]?.toString() == "true";
    } catch (_) {
      return false;
    }
  }

  static Future<bool> checkIdentifierExists(String identifier) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users/check-identifier?identifier=$identifier"),
      headers: headers,
    );

    print("CHECK IDENTIFIER STATUS: ${response.statusCode}");
    print("CHECK IDENTIFIER BODY: ${response.body}");

    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String identifier,
    required String newPassword,
  }) async {
    final bool isEmail = identifier.contains("@");

    final Map<String, dynamic> body = {
      "password": newPassword,
    };

    if (isEmail) {
      body["email"] = identifier;
    } else {
      body["phone"] = identifier;
    }

    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/users/reset-password"),
      headers: headers,
      body: jsonEncode(body),
    );

    print("RESET PASSWORD STATUS: ${response.statusCode}");
    print("RESET PASSWORD BODY: ${response.body}");

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["errorMessage"] ?? data["error"] ?? "فشل تغيير كلمة المرور",
    };
  }

  static Future<Map<String, dynamic>> updateUserName({
    required int id,
    required String name,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/users/$id/name"),
      headers: headers,
      body: name,
    );

    print("UPDATE NAME STATUS: ${response.statusCode}");
    print("UPDATE NAME BODY: ${response.body}");

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["errorMessage"] ?? data["error"] ?? "فشل تغيير الاسم",
    };
  }

  static Future<Map<String, dynamic>> updateUserGender({
    required int id,
    required String gender,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/users/$id/gender"),
      headers: headers,
      body: gender,
    );

    print("UPDATE GENDER STATUS: ${response.statusCode}");
    print("UPDATE GENDER BODY: ${response.body}");

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["errorMessage"] ?? data["error"] ?? "فشل تغيير النوع",
    };
  }

  static Future<Map<String, dynamic>> updateUserPhone({
    required int id,
    required String phone,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/users/$id"),
      headers: headers,
      body: phone,
    );

    print("UPDATE PHONE STATUS: ${response.statusCode}");
    print("UPDATE PHONE BODY: ${response.body}");

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["errorMessage"] ?? data["error"] ?? "فشل تغيير رقم الهاتف",
    };
  }

  static Future<Map<String, dynamic>> changeEmail({
    required int id,
    required String newEmail,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/users/$id/email"),
      headers: headers,
      body: newEmail,
    );

    print("CHANGE EMAIL STATUS: ${response.statusCode}");
    print("CHANGE EMAIL BODY: ${response.body}");

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["errorMessage"] ?? data["error"] ?? "فشل تغيير البريد الإلكتروني",
    };
  }

  static Future<Map<String, String>> authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";

     print("TOKEN USED: $token");

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  static Future<Map<String, dynamic>> deleteUser({
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/users/$id"),
      headers: await authHeaders(),
    );

    print("DELETE USER STATUS: ${response.statusCode}");
    print("DELETE USER BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200) {
      return {
        "success": true,
        "data": data,
        "message": "تم حذف الحساب بنجاح",
      };
    }

    return {
      "success": false,
      "data": data,
      "message": data["errorMessage"] ??
          data["error"] ??
          "فشل حذف الحساب",
    };
  }

  static Future<Map<String, dynamic>> addRating({
    required int userId,
    required int stars,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/ratings/add"),
      headers: await authHeaders(),
      body: jsonEncode({
        "userId": userId,
        "stars": stars,
      }),
    );
    
    print("ADD RATING URL: ${ApiConfig.baseUrl}/ratings/add");
    print("ADD RATING STATUS: ${response.statusCode}");
    print("ADD RATING BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200) {
      return {
        "success": true,
        "data": data,
        "message": "شكراً على تقييمك",
      };
    }

    return {
      "success": false,
      "data": data,
      "message": data["errorMessage"] ??
          data["error"] ??
          data["message"] ??
          "فشل إرسال التقييم",
    };
  }

  /////////////////////////////////////////////////////
  
  static Future<bool> checkPharmacyPhoneExists({
    required String phone,
  }) async {
    final url = Uri.parse(
      "${ApiConfig.baseUrl}/pharmacies/check-phone?phone=${Uri.encodeQueryComponent(phone)}",
    );

    final response = await http.get(
      url,
      headers: headers,
    );

    print("CHECK PHARMACY PHONE STATUS: ${response.statusCode}");
    print("CHECK PHARMACY PHONE BODY: ${response.body}");

    try {
      final data = jsonDecode(response.body);

      return data["successMessage"]?.toString() == "true";
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> createPharmacy({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    required String phone,
    required bool deliverySupport,
    required int ownerId,
  }) async {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("${ApiConfig.baseUrl}/pharmacies"),
    );

    request.fields["name"] = name;
    request.fields["address"] = address;
    request.fields["latitude"] = latitude.toString();
    request.fields["longitude"] = longitude.toString();
    request.fields["phone"] = phone;
    request.fields["deliverySupport"] = deliverySupport.toString();
    request.fields["ownerId"] = ownerId.toString();

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print("CREATE PHARMACY STATUS: ${response.statusCode}");
    print("CREATE PHARMACY BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        "success": true,
        "data": data,
        "pharmacy": data["pharmacy"],
        "message": data["successMessage"] ?? "تم إنشاء الصيدلية بنجاح",
      };
    }

    return {
      "success": false,
      "data": data,
      "pharmacy": null,
      "message": data["errorMessage"] ??
          data["message"] ??
          "فشل إنشاء الصيدلية",
    };
  }

  static Future<List<Map<String, dynamic>>> getPharmaciesByOwner({
    required int ownerId,
  }) async {
    final url = Uri.parse("${ApiConfig.baseUrl}/pharmacies/owner/$ownerId");

    final response = await http.get(url);

    print("GET OWNER PHARMACIES STATUS: ${response.statusCode}");
    print("GET OWNER PHARMACIES BODY: ${response.body}");

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);

        final List pharmacies = data["pharmacyList"] ??
            data["pharmacies"] ??
            data["data"] ??
            [];

        return pharmacies
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (e) {
        print("PARSE OWNER PHARMACIES ERROR: $e");
        return [];
      }
    }

    return [];
  }

  static Future<List<Map<String, dynamic>>> getAllMedicinesForInventory() async {
  final response = await http.get(
    Uri.parse("${ApiConfig.baseUrl}/medicines"),
  );

  print("GET ALL MEDICINES STATUS: ${response.statusCode}");
  print("GET ALL MEDICINES BODY: ${response.body}");

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    final List list = data["medicineList"] ?? [];

    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  return [];
}

  static Future<Map<int, int>> getPharmacyInventory({
    required int pharmacyId,
  }) async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/inventory/pharmacy/$pharmacyId"),
    );

    print("GET PHARMACY INVENTORY STATUS: ${response.statusCode}");
    print("GET PHARMACY INVENTORY BODY: ${response.body}");

    Map<int, int> result = {};

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);

        final List list = data["pharmacyInventory"] ?? [];

        for (var item in list) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);

            final medicineId =
                int.tryParse(map["medicineId"].toString()) ?? 0;

            final quantity =
                int.tryParse(map["quantity"].toString()) ?? 0;

            if (medicineId != 0) {
              result[medicineId] = quantity;
            }
          }
        }
      } catch (e) {
        print("PARSE PHARMACY INVENTORY ERROR: $e");
      }
    }

    return result;
  }

  static Future<Map<String, dynamic>> savePharmacyInventory({
    required int pharmacyId,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/inventory/pharmacy/$pharmacyId/save"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "items": items,
      }),
    );

    print("SAVE PHARMACY INVENTORY STATUS: ${response.statusCode}");
    print("SAVE PHARMACY INVENTORY BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        "success": true,
        "data": data,
        "message": data["successMessage"] ?? "تم حفظ المخزن",
      };
    }

    return {
      "success": false,
      "data": data,
      "message": data["errorMessage"] ??
          data["message"] ??
          "فشل حفظ المخزن",
    };
  }

  static Future<List<Map<String, dynamic>>> adminGetUsers() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users"),
      headers: await authHeaders(),
    );

    print("ADMIN GET USERS STATUS: ${response.statusCode}");
    print("ADMIN GET USERS BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List list = data["userList"] ??
          data["users"] ??
          data["data"] ??
          [];

      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return [];
  }

  static Future<List<Map<String, dynamic>>> adminGetMedicines() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/medicines"),
      headers: await authHeaders(),
    );

    print("ADMIN GET MEDICINES STATUS: ${response.statusCode}");
    print("ADMIN GET MEDICINES BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List list = data["medicineList"] ?? [];

      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return [];
  }

  static Future<Map<String, dynamic>> adminUpdateMedicine({
    required int id,
    required String name,
    required String category,
    required double price,
    required String description,
  }) async {
    final response = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/medicines/$id"),
      headers: await authHeaders(),
      body: jsonEncode({
        "name": name,
        "category": category,
        "price": price,
        "description": description,
      }),
    );

    print("ADMIN UPDATE MEDICINE STATUS: ${response.statusCode}");
    print("ADMIN UPDATE MEDICINE BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["successMessage"] ??
          data["errorMessage"] ??
          data["message"] ??
          "تم تنفيذ العملية",
    };
  }

  static Future<Map<String, dynamic>> adminDeleteMedicine({
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/medicines/$id"),
      headers: await authHeaders(),
    );

    print("ADMIN DELETE MEDICINE STATUS: ${response.statusCode}");
    print("ADMIN DELETE MEDICINE BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["successMessage"] ??
          data["errorMessage"] ??
          data["message"] ??
          "تم تنفيذ العملية",
    };
  }

  static Future<List<Map<String, dynamic>>> adminGetPharmacies() async {
    final response = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/pharmacies"),
      headers: await authHeaders(),
    );

    print("ADMIN GET PHARMACIES STATUS: ${response.statusCode}");
    print("ADMIN GET PHARMACIES BODY: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List list = data["pharmacyList"] ??
          data["inventoryDtoList"] ??
          data["pharmacies"] ??
          data["data"] ??
          [];

      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return [];
  }

  static Future<Map<String, dynamic>> adminDeletePharmacy({
    required int id,
  }) async {
    final response = await http.delete(
      Uri.parse("${ApiConfig.baseUrl}/pharmacies/$id"),
      headers: await authHeaders(),
    );

    print("ADMIN DELETE PHARMACY STATUS: ${response.statusCode}");
    print("ADMIN DELETE PHARMACY BODY: ${response.body}");

    Map<String, dynamic> data = {};

    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    return {
      "success": response.statusCode == 200,
      "data": data,
      "message": data["successMessage"] ??
          data["errorMessage"] ??
          data["message"] ??
          "تم تنفيذ العملية",
    };
  }

}
