import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'HomeScreen.dart';
import 'DiscoverScreen.dart';
import 'profilescreen.dart';
import 'cart.dart';

enum AlarmRepeatType {
  once,
  daily,
}

extension AlarmRepeatTypeExtension on AlarmRepeatType {
  DateTimeComponents? get component {
    switch (this) {
      case AlarmRepeatType.once:
        return null;
      case AlarmRepeatType.daily:
        return DateTimeComponents.time;
    }
  }
}

class AlarmNotificationService {
  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static const String channelId = 'medicine_alarm_custom_sound_v1';
  static const String channelName = 'Medicine Alarm Custom Sound';

  static Future<void> init() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation("Africa/Cairo"));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(settings);

    await requestPermissions();

    _initialized = true;
  }

  static Future<void> requestPermissions() async {
    if (!Platform.isAndroid) return;

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  static NotificationDetails notificationDetails() {
    final Int64List vibrationPattern =
        Int64List.fromList([0, 1000, 500, 1000, 500, 1000]);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Medicine reminder notifications with custom sound',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,

      // اسم ملف الصوت من غير .mp3
      sound: const RawResourceAndroidNotificationSound('my_alarm_sound'),

      enableVibration: true,
      vibrationPattern: vibrationPattern,
      category: AndroidNotificationCategory.alarm,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );

    return NotificationDetails(android: androidDetails);
  }

  static Future<void> scheduleAlarm({
    required int id,
    required String medicineName,
    required String dose,
    required DateTime date,
    required TimeOfDay time,
    required AlarmRepeatType repeatType,
  }) async {
    await init();

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (!scheduled.isAfter(now)) {
      if (repeatType == AlarmRepeatType.daily) {
        while (!scheduled.isAfter(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
      } else {
        throw Exception("مينفعش تختار وقت قديم");
      }
    }

    await cancelAlarm(id);

    try {
      await notifications.zonedSchedule(
        id,
        'تذكير بالدواء 💊',
        'حان وقت تناول $medicineName - $dose',
        scheduled,
        notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeatType.component,
        payload: medicineName,
      );
    } on PlatformException catch (e) {
      throw Exception(
        "لازم تفعل Alarms & reminders من إعدادات التطبيق. ${e.message ?? ""}",
      );
    }
  }

  static Future<void> cancelAlarm(int id) async {
    await notifications.cancel(id);
  }
}

class MedicineAlarm {
  final int id;
  final String medicineName;
  final String dose;
  final DateTime date;
  final TimeOfDay time;
  final String repeat;

  MedicineAlarm({
    required this.id,
    required this.medicineName,
    required this.dose,
    required this.date,
    required this.time,
    required this.repeat,
  });

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "medicineName": medicineName,
      "dose": dose,
      "date": date.toIso8601String(),
      "hour": time.hour,
      "minute": time.minute,
      "repeat": repeat,
    };
  }

  factory MedicineAlarm.fromJson(Map<String, dynamic> json) {
    return MedicineAlarm(
      id: json["id"],
      medicineName: json["medicineName"],
      dose: json["dose"],
      date: DateTime.parse(json["date"]),
      time: TimeOfDay(
        hour: json["hour"],
        minute: json["minute"],
      ),
      repeat: json["repeat"],
    );
  }
}

class AlarmScreen extends StatefulWidget {
  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  DateTime today = DateTime.now();
  DateTime selectedDate = DateTime.now();

  List<MedicineAlarm> alarms = [];

  final TextEditingController medicineController = TextEditingController();
  final TextEditingController doseController = TextEditingController();

  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedRepeat = "مرة واحدة";

  final List<String> repeatOptions = [
    "مرة واحدة",
    "يوميًا",
    "كل 8 ساعات",
    "كل 12 ساعة",
  ];

  @override
  void initState() {
    super.initState();

    today = cleanDate(DateTime.now());
    selectedDate = today;

    AlarmNotificationService.init();
    loadAlarms();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      askNotificationPermission();
    });
  }

  @override
  void dispose() {
    medicineController.dispose();
    doseController.dispose();
    super.dispose();
  }

  DateTime cleanDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? "ص" : "م";
    return "$hour:$minute $period";
  }

  List<DateTime> getVisibleDays() {
    return List.generate(30, (index) {
      return today.add(Duration(days: index));
    });
  }

  List<MedicineAlarm> getAlarmsForSelectedDay() {
    return alarms.where((alarm) {
      final alarmDate = cleanDate(alarm.date);
      final selected = cleanDate(selectedDate);

      if (alarm.repeat == "مرة واحدة") {
        return isSameDay(alarmDate, selected);
      }

      return selected.isAtSameMomentAs(alarmDate) || selected.isAfter(alarmDate);
    }).toList();
  }

  bool isPastOneTimeAlarm() {
    if (selectedRepeat != "مرة واحدة") return false;

    final DateTime alarmDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    return !alarmDateTime.isAfter(DateTime.now());
  }

  Future<void> askNotificationPermission() async {
    if (!Platform.isAndroid) return;

    await Future.delayed(Duration(milliseconds: 500));

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text("تشغيل إشعارات المنبه"),
            content: Text(
              "لكي يعمل منبه الدواء ويظهر لك تنبيه في الوقت المحدد، يجب السماح للتطبيق بإرسال الإشعارات.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("لاحقًا"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);

                  await AlarmNotificationService.requestPermissions();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "تم طلب صلاحيات الإشعارات، يمكنك الآن تجربة المنبه",
                      ),
                    ),
                  );
                },
                child: Text("السماح"),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> saveAlarms() async {
    final prefs = await SharedPreferences.getInstance();

    final List<String> data = alarms.map((alarm) {
      return jsonEncode(alarm.toJson());
    }).toList();

    await prefs.setStringList("medicine_alarms", data);
  }

  Future<void> loadAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> data = prefs.getStringList("medicine_alarms") ?? [];

    final loaded = data.map((item) {
      return MedicineAlarm.fromJson(jsonDecode(item));
    }).toList();

    final nowToday = cleanDate(DateTime.now());

    loaded.removeWhere((alarm) {
      return alarm.repeat == "مرة واحدة" &&
          cleanDate(alarm.date).isBefore(nowToday);
    });

    setState(() {
      today = nowToday;
      selectedDate = nowToday;
      alarms = loaded;
    });

    await saveAlarms();
  }

  tz.TZDateTime getFirstScheduleTime(MedicineAlarm alarm) {
    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      alarm.date.year,
      alarm.date.month,
      alarm.date.day,
      alarm.time.hour,
      alarm.time.minute,
    );

    while (!scheduled.isAfter(now)) {
      if (alarm.repeat == "يوميًا") {
        scheduled = scheduled.add(Duration(days: 1));
      } else if (alarm.repeat == "كل 8 ساعات") {
        scheduled = scheduled.add(Duration(hours: 8));
      } else if (alarm.repeat == "كل 12 ساعة") {
        scheduled = scheduled.add(Duration(hours: 12));
      } else {
        break;
      }
    }

    return scheduled;
  }

  Future<void> cancelAlarmNotifications(int alarmId) async {
    for (int i = 0; i < 40; i++) {
      await AlarmNotificationService.cancelAlarm(alarmId + i);
    }
  }

  Future<void> scheduleAlarmNotification(MedicineAlarm alarm) async {
    await cancelAlarmNotifications(alarm.id);

    final firstTime = getFirstScheduleTime(alarm);

    if (alarm.repeat == "يوميًا") {
      await AlarmNotificationService.scheduleAlarm(
        id: alarm.id,
        medicineName: alarm.medicineName,
        dose: alarm.dose,
        date: firstTime,
        time: TimeOfDay.fromDateTime(firstTime),
        repeatType: AlarmRepeatType.daily,
      );
    } else if (alarm.repeat == "كل 8 ساعات" ||
        alarm.repeat == "كل 12 ساعة") {
      final int hours = alarm.repeat == "كل 8 ساعات" ? 8 : 12;

      for (int i = 0; i < 20; i++) {
        final DateTime nextTime = firstTime.add(
          Duration(hours: hours * i),
        );

        await AlarmNotificationService.scheduleAlarm(
          id: alarm.id + i,
          medicineName: alarm.medicineName,
          dose: alarm.dose,
          date: nextTime,
          time: TimeOfDay.fromDateTime(nextTime),
          repeatType: AlarmRepeatType.once,
        );
      }
    } else {
      await AlarmNotificationService.scheduleAlarm(
        id: alarm.id,
        medicineName: alarm.medicineName,
        dose: alarm.dose,
        date: firstTime,
        time: TimeOfDay.fromDateTime(firstTime),
        repeatType: AlarmRepeatType.once,
      );
    }
  }

  Future<void> pickAlarmTime(StateSetter setModalState) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (picked != null) {
      setModalState(() {
        selectedTime = picked;
      });
    }
  }

  void clearForm() {
    medicineController.clear();
    doseController.clear();
    selectedTime = TimeOfDay.now();
    selectedRepeat = "مرة واحدة";
  }

  void openAlarmSheet({MedicineAlarm? oldAlarm}) {
    final bool isEdit = oldAlarm != null;

    if (isEdit) {
      medicineController.text = oldAlarm.medicineName;
      doseController.text = oldAlarm.dose;
      selectedDate = cleanDate(oldAlarm.date);
      selectedTime = oldAlarm.time;
      selectedRepeat = oldAlarm.repeat;
    } else {
      clearForm();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      SizedBox(height: 20),

                      Text(
                        isEdit ? "تعديل المنبه" : "إضافة منبه دواء",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 20),

                      TextField(
                        controller: medicineController,
                        decoration: InputDecoration(
                          labelText: "اسم الدواء",
                          prefixIcon: Icon(Icons.medication),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),

                      SizedBox(height: 15),

                      TextField(
                        controller: doseController,
                        decoration: InputDecoration(
                          labelText: "الجرعة",
                          hintText: "مثال: قرص واحد بعد الأكل",
                          prefixIcon: Icon(Icons.local_hospital),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),

                      SizedBox(height: 15),

                      GestureDetector(
                        onTap: () => pickAlarmTime(setModalState),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.access_time, color: Colors.green),
                              SizedBox(width: 10),
                              Text(
                                "الوقت: ${formatTime(selectedTime)}",
                                style: TextStyle(fontSize: 16),
                              ),
                              Spacer(),
                              Icon(Icons.edit, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 15),

                      DropdownButtonFormField<String>(
                        value: selectedRepeat,
                        decoration: InputDecoration(
                          labelText: "التكرار",
                          prefixIcon: Icon(Icons.repeat),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        items: repeatOptions.map((repeat) {
                          return DropdownMenuItem(
                            value: repeat,
                            child: Text(repeat),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setModalState(() {
                            selectedRepeat = value!;
                          });
                        },
                      ),

                      SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () async {
                            if (medicineController.text.trim().isEmpty ||
                                doseController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "من فضلك ادخل اسم الدواء والجرعة",
                                  ),
                                ),
                              );
                              return;
                            }

                            if (isPastOneTimeAlarm()) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "مينفعش تختار وقت قديم. اختار وقت بعد دلوقتي",
                                  ),
                                ),
                              );
                              return;
                            }

                            final MedicineAlarm newAlarm = MedicineAlarm(
                              id: isEdit
                                  ? oldAlarm.id
                                  : DateTime.now().millisecondsSinceEpoch ~/
                                      1000,
                              medicineName: medicineController.text.trim(),
                              dose: doseController.text.trim(),
                              date: selectedDate,
                              time: selectedTime,
                              repeat: selectedRepeat,
                            );

                            try {
                              await scheduleAlarmNotification(newAlarm);

                              setState(() {
                                if (isEdit) {
                                  final index = alarms.indexWhere(
                                    (a) => a.id == oldAlarm.id,
                                  );
                                  if (index != -1) {
                                    alarms[index] = newAlarm;
                                  }
                                } else {
                                  alarms.add(newAlarm);
                                }
                              });

                              await saveAlarms();

                              if (!mounted) return;

                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEdit
                                        ? "تم تعديل المنبه"
                                        : "تم إضافة المنبه",
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    e.toString().replaceAll("Exception:", ""),
                                  ),
                                ),
                              );
                            }
                          },
                          child: Text(
                            isEdit ? "حفظ التعديل" : "حفظ المنبه",
                            style: TextStyle(
                              fontSize: 17,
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
          },
        );
      },
    );
  }

  void deleteAlarm(MedicineAlarm alarm) async {
    setState(() {
      alarms.removeWhere((a) => a.id == alarm.id);
    });

    await cancelAlarmNotifications(alarm.id);
    await saveAlarms();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("تم حذف المنبه")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleDays = getVisibleDays();
    final selectedDayAlarms = getAlarmsForSelectedDay();

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProfileScreen()),
          );
        } else if (details.primaryVelocity! < 0) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CartScreen(locationText: ""),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Color(0xFFF5F5F5),

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.shopping_cart, color: Colors.black),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CartScreen(locationText: ""),
                      ),
                    );
                  },
                ),
              ),
              Text(
                "منبه الدواء",
                style: TextStyle(color: Colors.black),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward, color: Colors.black),
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => HomeScreen()),
                      (route) => false,
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.calendar_today, size: 20),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      intl.DateFormat.yMMMM('ar').format(selectedDate),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 10),

            Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                height: 90,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: visibleDays.length,
                  itemBuilder: (context, index) {
                    final day = visibleDays[index];
                    final isSelected = isSameDay(day, selectedDate);

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDate = day;
                        });
                      },
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 200),
                        width: 70,
                        margin:
                            EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.green : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "${day.day}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color:
                                    isSelected ? Colors.white : Colors.black,
                              ),
                            ),

                            SizedBox(height: 4),

                            Text(
                              intl.DateFormat.E('ar').format(day),
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            SizedBox(height: 20),

            Expanded(
              child: selectedDayAlarms.isEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.alarm, size: 60, color: Colors.green),
                        SizedBox(height: 10),
                        Text(
                          "لا يحتوي هذا اليوم\nعلى أي تنبيهات",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      itemCount: selectedDayAlarms.length,
                      itemBuilder: (context, index) {
                        final alarm = selectedDayAlarms[index];

                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  Icons.medication,
                                  color: Colors.green,
                                  size: 30,
                                ),
                              ),

                              SizedBox(width: 12),

                              Expanded(
                                child: Directionality(
                                  textDirection: TextDirection.rtl,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        alarm.medicineName,
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        alarm.dose,
                                        style: TextStyle(
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time,
                                            size: 16,
                                            color: Colors.green,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            formatTime(alarm.time),
                                            style: TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(
                                            Icons.repeat,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                          SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              alarm.repeat,
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              IconButton(
                                icon: Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () {
                                  openAlarmSheet(oldAlarm: alarm);
                                },
                              ),

                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => deleteAlarm(alarm),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.green,
          onPressed: () {
            openAlarmSheet();
          },
          child: Icon(Icons.add),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

        bottomNavigationBar: SafeArea(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            padding: EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildNav(Icons.person, "حسابي", false, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProfileScreen()),
                  );
                }),

                buildNav(Icons.alarm, "منبه", true, () {}),

                buildNav(Icons.shopping_cart, "العربة", false, () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CartScreen(locationText: ""),
                    ),
                  );
                }),

                buildNav(Icons.search, "اكتشف", false, () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => DiscoverScreen()),
                  );
                }),

                buildNav(Icons.home, "الرئيسية", false, () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => HomeScreen()),
                    (route) => false,
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildNav(
    IconData icon,
    String text,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? Colors.green : Colors.grey),
          Text(
            text,
            style: TextStyle(
              color: active ? Colors.green : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}