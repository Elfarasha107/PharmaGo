import 'package:flutter/material.dart';
import 'api_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    setState(() => isLoading = true);

    final result = await ApiService.adminGetUsers();

    if (!mounted) return;

    setState(() {
      users = result;
      isLoading = false;
    });
  }

  Future<void> deleteUser(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("حذف المستخدم", textAlign: TextAlign.right),
        content: Text("هل أنت متأكد من حذف هذا الحساب؟", textAlign: TextAlign.right),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text("حذف", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await ApiService.deleteUser(id: id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result["message"] ?? "تم تنفيذ العملية")),
    );

    if (result["success"] == true) {
      loadUsers();
    }
  }

  Widget userCard(Map<String, dynamic> user) {
    final id = int.tryParse(user["id"].toString()) ?? 0;
    final name = user["name"]?.toString() ?? "بدون اسم";
    final email = user["email"]?.toString() ?? "";
    final phone = user["phone"]?.toString() ?? "";
    final role = user["role"]?.toString() ?? "";

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => deleteUser(id),
            icon: Icon(Icons.delete_outline, color: Colors.red),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (email.isNotEmpty) Text(email, style: TextStyle(color: Colors.grey[700])),
                if (phone.isNotEmpty) Text(phone, style: TextStyle(color: Colors.grey[700])),
                Text(role, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: Color(0xFFEAFBF3),
            child: Icon(Icons.person_outline, color: Color(0xFF21D98B)),
          ),
        ],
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
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 15),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                    Expanded(
                      child: Text(
                        "إدارة المستخدمين",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      onPressed: loadUsers,
                      icon: Icon(Icons.refresh),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: isLoading
                      ? Center(child: CircularProgressIndicator(color: Color(0xFF21D98B)))
                      : users.isEmpty
                          ? Center(child: Text("لا يوجد مستخدمين"))
                          : ListView.builder(
                              itemCount: users.length,
                              itemBuilder: (_, index) => userCard(users[index]),
                            ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
