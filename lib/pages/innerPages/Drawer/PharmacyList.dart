import 'package:finalproject/consts.dart';
import 'package:finalproject/model/auth_repository.dart';
import 'package:finalproject/pages/innerPages/Drawer/ChatPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert'; 


class PharmacyService {
  final String apiUrl = 'https://pharmauthentication.runasp.net/api/pharmlist';


  Future<List<Pharmacy>> fetchPharmacies() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((data) => Pharmacy.fromJson(data)).toList();
      } else {
        throw Exception('Failed to load pharmacies');
      }
    } catch (e) {
      throw Exception('Failed to load pharmacies: $e');
    }
  }
}
class Pharmacy {
  final int id;
  final String name;
  final String openTime;
  final String closeTime;
  final String location;
  final bool pressureDevice;
  final bool sugarDevice;

  Pharmacy({
    required this.id,
    required this.name,
    required this.openTime,
    required this.closeTime,
    required this.location,
    required this.pressureDevice,
    required this.sugarDevice,
  });

  // Factory constructor to create Pharmacy from JSON
  factory Pharmacy.fromJson(Map<String, dynamic> json) {
    return Pharmacy(
      id: json['id'],
      name: json['pharmName'],
      openTime: json['openTime'],
      closeTime: json['closeTime'],
      location: json['location'],
      pressureDevice: json['pressuredevice'],
      sugarDevice: json['sugerdevice'],
    );
  }
}
class PharmacyList extends StatefulWidget {
  @override
  _PharmacyListState createState() => _PharmacyListState();
}

class _PharmacyListState extends State<PharmacyList> {
  late Future<List<Pharmacy>> pharmacies;

  @override
  void initState() {
    super.initState();
    pharmacies = PharmacyService().fetchPharmacies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // خلفية الصفحة بيضاء
      appBar: AppBar(
        title: Text(
          'Pharmacy List',
          style: TextStyle(
            color: Colors.white, // لون النص أبيض
          ),
        ),
        backgroundColor: AppColors.primary, // لون خلفية AppBar
        elevation: 4.0,
      ),
      body: FutureBuilder<List<Pharmacy>>(
        future: pharmacies,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            List<Pharmacy> pharmacyList = snapshot.data!;
            return ListView.builder(
              itemCount: pharmacyList.length,
              itemBuilder: (context, index) {
                Pharmacy pharmacy = pharmacyList[index];
                return PharmacyCard(
                  name: pharmacy.name,
                  location: pharmacy.location,
                  workingHours: '${pharmacy.openTime} to ${pharmacy.closeTime}',
                  hasPressureDevice: pharmacy.pressureDevice,
                  hasSugarDevice: pharmacy.sugarDevice,
                  imageUrl: 'assets/images/Pharmacy.png', // استخدام صورة محلية
                );
              },
            );
          } else {
            return Center(child: Text('No pharmacies found.'));
          }
        },
      ),
    );
  }
}class PharmacyCard extends StatelessWidget {
  final String name;
  final String location;
  final String workingHours;
  final bool hasPressureDevice;
  final bool hasSugarDevice;
  final String imageUrl;

  const PharmacyCard({
    required this.name,
    required this.location,
    required this.workingHours,
    required this.hasPressureDevice,
    required this.hasSugarDevice,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: AssetImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 10),
            Text(
              name,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Location: $location',
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Open: $workingHours',
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 14,
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  hasPressureDevice ? Icons.check_circle : Icons.cancel,
                  color: hasPressureDevice ? Colors.green : Colors.red,
                ),
                SizedBox(width: 5),
                Text(
                  'Pressure Device',
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14,
                  ),
                ),
                SizedBox(width: 10),
                Icon(
                  hasSugarDevice ? Icons.check_circle : Icons.cancel,
                  color: hasSugarDevice ? Colors.green : Colors.red,
                ),
                SizedBox(width: 5),
                Text(
                  'Sugar Device',
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  final token = await getToken();
                  if (token != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PharmacyChatScreen(
                          token: token,
                          pharmacyName:  name,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please login first')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF213555),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Chat With Us',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}