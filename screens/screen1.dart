import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'screen2.dart';

class Screen1 extends StatefulWidget {
  const Screen1({super.key});

  @override
  State<Screen1> createState() => _Screen1State();
}

class _Screen1State extends State<Screen1> {
  final String apikey = "7d22e67e6955ad40ab29d67d762a72e3";

  String cityName = "Loading...";
  String currentWeather = "";
  String tempInCel = "--";
  String emoji = "⏳";

  @override
  void initState() {
    super.initState();
    getCurrentLocationWeather(); // Load weather on app start
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('images/screen1.jpeg'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// TOP BUTTONS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.near_me, color: Colors.white, size: 30),
                    onPressed: getCurrentLocationWeather, // Refresh with GPS
                  ),
                  IconButton(
                    icon: const Icon(Icons.location_on, color: Colors.white, size: 30),
                    onPressed: () async {
                      var city = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const Screen2()),
                      );

                      if (city != null && city.isNotEmpty) {
                        var data = await getWeatherDataFromCity(city);
                        updateUI(data);
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 40),

              /// CITY NAME
              Text(
                cityName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              /// TEMPERATURE
              Text(
                "$tempInCel °C",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 50,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              /// WEATHER + EMOJI
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 70)),
                  const SizedBox(width: 20),
                  Text(
                    currentWeather,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// GET CURRENT LOCATION WEATHER
  Future<void> getCurrentLocationWeather() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    var data = await getWeatherFromLocation(
      position.latitude,
      position.longitude,
    );

    updateUI(data);
  }

  /// WEATHER FROM LAT/LON
  Future<dynamic> getWeatherFromLocation(double lat, double lon) async {
    var url = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'lat': lat.toString(),
        'lon': lon.toString(),
        'appid': apikey,
        'units': 'metric',
      },
    );

    var response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  /// WEATHER FROM CITY
  Future<dynamic> getWeatherDataFromCity(String city) async {
    var url = Uri.https(
      'api.openweathermap.org',
      '/data/2.5/weather',
      {
        'q': city,
        'appid': apikey,
        'units': 'metric',
      },
    );

    var response = await http.get(url);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  /// UPDATE UI
  void updateUI(dynamic weatherData) {
    if (weatherData == null) return;

    int id = weatherData['weather'][0]['id'];

    if (id < 300) {
      emoji = "🌩️";
    } else if (id < 600) {
      emoji = "🌧️";
    } else if (id < 700) {
      emoji = "❄️";
    } else if (id == 800) {
      emoji = "☀️";
    } else {
      emoji = "☁️";
    }

    setState(() {
      cityName = weatherData['name'];
      tempInCel = weatherData['main']['temp'].round().toString();
      currentWeather = weatherData['weather'][0]['main'];
    });
  }
}
