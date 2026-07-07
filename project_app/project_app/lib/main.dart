import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'HomeScreen.dart';
import 'alarm.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'splash_screen.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);
  tz.initializeTimeZones(); // 🔥 مهم للإشعارات
  tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
  const AndroidInitializationSettings androidSettings =
     AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(
    android: androidSettings,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
       home: SplashScreen(nextScreen: StartScreen()),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();

  int currentPage = 0;
  bool isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
    onWillPop: () async {
      if (currentPage == 0) {
        return true;
      } else {
        _controller.previousPage(
          duration: Duration(milliseconds: 300),
          curve: Curves.ease,
        );
        return false;
      }
    },
    child: Scaffold(
      body: Stack(
        children: [

          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() {
                currentPage = index;
                isLastPage = index == 3;
              });
            },
            children: [

              /// الصفحة الأولى
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1ABC9C), Color(0xFF16A085)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(Icons.medication,
                            size: 60, color: Color(0xFF16A085)),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "PharmaGo",
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "صحتك بين يديك",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),

              buildPage(Icons.search, "اعثر على الدواء بسرعة",
                  "ابحث عن أي دواء واعثر عليه بالقرب منك", Colors.green),

              buildPage(Icons.location_on, "ابحث عن الصيدليات القريبة",
                  "اكتشف الصيدليات القريبة منك", Colors.teal),

              buildPage(Icons.local_shipping, "توصيل سريع",
                  "احصل على الأدوية بسرعة", Colors.purple),
            ],
          ),

          /// Skip (أسود)
          (currentPage == 0 || currentPage == 3)
              ? SizedBox()
              : Positioned(
                  top: 50,
                  left: 20,
                  child: TextButton(
                    onPressed: () async  {
                      SharedPreferences prefs = await SharedPreferences.getInstance();
                      await prefs.setBool("seenOnboarding", true);

                      Navigator.pushReplacement( // 🔥 مهم
                        context,
                        MaterialPageRoute(
                          builder: (context) => WelcomeScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "تخطى",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),

          /// Bottom
          Container(
            alignment: Alignment.bottomCenter,
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                SmoothPageIndicator(
                  controller: _controller,
                  count: 4,
                ),

                SizedBox(height: 20),

                currentPage == 0
                    ? SizedBox()
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (isLastPage) {
                              SharedPreferences prefs = await SharedPreferences.getInstance();
                              await prefs.setBool("seenOnboarding", true);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      WelcomeScreen(),
                                ),
                              );
                            } else {
                              _controller.nextPage(
                                duration: Duration(milliseconds: 300),
                                curve: Curves.ease,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                              isLastPage ? "ابدأ" : "التالى"),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget buildPage(
      IconData icon, String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 70, color: color),
          SizedBox(height: 30),
          Text(title,
              style:
                  TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 15),
          Text(desc,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}


class StartScreen extends StatefulWidget {
  @override
  _StartScreenState createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {

  @override
  void initState() {
    super.initState();
    checkUser();
  }

  void checkUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    bool isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
    bool seenOnboarding = prefs.getBool("seenOnboarding") ?? false;

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } else if (seenOnboarding) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WelcomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}