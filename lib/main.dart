import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() => runApp(const MyTripMapApp());

class MyTripMapApp extends StatelessWidget {
  const MyTripMapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MyTripMap', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  LatLng center = const LatLng(18.151, 74.577);
  final categories = <String>['CNG पंप','पेट्रोल पंप','हॉटेल / रेस्टॉरंट','सुपरमार्केट','किराणा दुकान','मेडिकल','हॉस्पिटल','सार्वजनिक टॉयलेट','ATM / बँक','मंदिर','गड-किल्ले','पर्यटनस्थळे','धबधबे / निसर्ग'];
  final enabled = <String>{};
  final trips = <String>[];
  @override
  void initState() { super.initState(); enabled.addAll(categories); _load(); }
  Future<void> _load() async { final p=await SharedPreferences.getInstance(); final c=p.getStringList('custom_categories')??[]; setState(() { for(final x in c){if(!categories.contains(x)) categories.add(x);} }); }
  Future<void> _save() async { final p=await SharedPreferences.getInstance(); await p.setStringList('custom_categories', categories.where((x)=>!['CNG पंप','पेट्रोल पंप','हॉटेल / रेस्टॉरंट','सुपरमार्केट','किराणा दुकान','मेडिकल','हॉस्पिटल','सार्वजनिक टॉयलेट','ATM / बँक','मंदिर','गड-किल्ले','पर्यटनस्थळे','धबधबे / निसर्ग'].contains(x)).toList()); }
  Future<void> _locate() async { var perm=await Geolocator.checkPermission(); if(perm==LocationPermission.denied) perm=await Geolocator.requestPermission(); if(perm==LocationPermission.denied||perm==LocationPermission.deniedForever)return; final p=await Geolocator.getCurrentPosition(); setState(()=>center=LatLng(p.latitude,p.longitude)); }
  Future<void> _addCategory() async { final c=TextEditingController(); final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('नवीन कॅटेगरी'),content:TextField(controller:c,decoration:const InputDecoration(hintText:'कॅटेगरीचे नाव')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('रद्द')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('जोडा'))])); if(ok==true&&c.text.trim().isNotEmpty){setState(()=>categories.add(c.text.trim())); await _save();} }
  Future<void> _addTrip() async { final a=TextEditingController(), b=TextEditingController(); final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('नवीन प्रवास'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:a,decoration:const InputDecoration(labelText:'सुरुवातीचे ठिकाण')),TextField(controller:b,decoration:const InputDecoration(labelText:'जाण्याचे ठिकाण'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('रद्द')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('जतन'))])); if(ok==true&&a.text.trim().isNotEmpty&&b.text.trim().isNotEmpty)setState(()=>trips.add('${a.text} → ${b.text}')); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar:AppBar(title:const Text('MyTripMap'),actions:[IconButton(onPressed:_locate,icon:const Icon(Icons.my_location))]),body:IndexedStack(index:tab,children:[_map(),_trips(),_categories()]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.map),label:'नकाशा'),NavigationDestination(icon:Icon(Icons.route),label:'माझे प्रवास'),NavigationDestination(icon:Icon(Icons.category),label:'कॅटेगरी') ]));
  Widget _map()=>Column(children:[Padding(padding:const EdgeInsets.all(10),child:TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ठिकाण शोधा',border:OutlineInputBorder()))),SizedBox(height:54,child:ListView(scrollDirection:Axis.horizontal,children:categories.map((c)=>Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:FilterChip(label:Text(c),selected:enabled.contains(c),onSelected:(v)=>setState(()=>v?enabled.add(c):enabled.remove(c)))).toList())),Expanded(child:FlutterMap(options:MapOptions(initialCenter:center,initialZoom:12),children:[TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.mytripmap.app'),MarkerLayer(markers:[Marker(point:center,width:44,height:44,child:const Icon(Icons.location_pin,color:Colors.red,size:40))])]))]);
  Widget _trips()=>ListView(padding:const EdgeInsets.all(16),children:[FilledButton.icon(onPressed:_addTrip,icon:const Icon(Icons.add),label:const Text('नवीन प्रवास जोडा')),for(final t in trips) ListTile(leading:const Icon(Icons.route),title:Text(t))]);
  Widget _categories()=>ListView(padding:const EdgeInsets.all(16),children:[FilledButton.icon(onPressed:_addCategory,icon:const Icon(Icons.add),label:const Text('नवीन कॅटेगरी जोडा')),for(final c in categories) ListTile(title:Text(c),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>categories.remove(c))))]);
}
