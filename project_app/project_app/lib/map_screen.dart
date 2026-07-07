import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  LatLng? currentLocation;
  List<Marker> pharmacyMarkers = [];

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  /// 📍 تحديد الموقع
  Future<void> getLocation() async {

    bool serviceEnabled;
    LocationPermission permission;

    // تأكد إن GPS شغال
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("افتح الـ GPS");
      return;
    }

    // طلب الصلاحيات
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      print("المستخدم رافض الصلاحيات");
      return;
    }

    // جلب الموقع
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    currentLocation = LatLng(30.0444, 31.2357);

    await getPharmacies();

    setState(() {});
  }

  /// 💊 جلب الصيدليات
  Future<void> getPharmacies() async {
    final url = Uri.parse("https://overpass-api.de/api/interpreter");

    final query = """
    [out:json];
    node["amenity"="pharmacy"]
    (around:2000,${currentLocation!.latitude},${currentLocation!.longitude});
    out;
    """;

    final response = await http.post(url, body: query);
    final data = json.decode(response.body);

    pharmacyMarkers = data['elements'].map<Marker>((e) {
      return Marker(
        point: LatLng(e['lat'], e['lon']),
        width: 40,
        height: 40,
        child: Icon(Icons.local_pharmacy, color: Colors.red),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {

    if (currentLocation == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context); // 🔙 يرجع لـ Discover
        return false;
      },
      child: Scaffold(

        appBar: AppBar(
          title: Text("الخريطة"),
          centerTitle: true,
        ),

        body: Stack(
          children: [

            /// 🗺️ الخريطة
            FlutterMap(
              options: MapOptions(
                initialCenter: currentLocation!,
                initialZoom: 15,
              ),
              children: [

                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),

                /// 📍 الماركرز
                MarkerLayer(
                  markers: [
                    Marker(
                      point: currentLocation!,
                      width: 50,
                      height: 50,
                      child: Icon(Icons.my_location,
                          color: Colors.blue, size: 35),
                    ),
                    ...pharmacyMarkers,
                  ],
                ),
              ],
            ),

            /// 🎯 زرار يرجع للموقع
            Positioned(
              right: 20,
              bottom: 20,
              child: GestureDetector(
                onTap: () {
                  setState(() {});
                },
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.my_location),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}