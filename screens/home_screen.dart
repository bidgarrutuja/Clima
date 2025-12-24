import 'dart:convert';

import 'package:clima/screens/screen1.dart';
import 'package:clima/services/location.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    if(mounted){
      super.initState();
      getLocation();
    }
  }

  void getLocation() async {
    Location location = Location();
    await location.getCurrentLocation();
    double lat = location.latitude;
    double lon =location.longitude;
    var apikey = "7d22e67e6955ad40ab29d67d762a72e3";
    var apiurl="https://api.openweathermap.org/data/2.5/weather?lat={lat}&lon={lon}&appid=7d22e67e6955ad40ab29d67d762a72e3";
    var url = Uri.https('api.openweathermap.org','/data/2.5/weather',{'lat': lat.toString(),'lon':lon.toString(),'appid':apikey});
    print(url);
   var response = await http.get(url);
   if(response.statusCode==200){
    var data =jsonDecode(response.body);
    print(data);
    Navigator.push(context, MaterialPageRoute(builder:(_)=> Screen1()));
   }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SpinKitDoubleBounce(
          color: Colors.grey, 
          size: 50,
        )
      ),
    );
  }
}
