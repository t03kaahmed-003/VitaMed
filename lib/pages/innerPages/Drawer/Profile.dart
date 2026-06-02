

// import 'package:finalproject/model/auth_repository.dart';
// import 'package:finalproject/pages/innerPages/CartPage.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:provider/provider.dart';
// import 'package:geolocator/geolocator.dart'; // للحصول على الموقع
// import 'package:geocoding/geocoding.dart'; // لتحويل الإحداثيات إلى عنوان

// class UserProfileProvider with ChangeNotifier {
//   Map<String, dynamic> _userDetails = {
//     "firstname": "",
//     "lastname": "",
//     "email": "",
//     "location": "Ismailia",
//   };

//   Map<String, dynamic> get userDetails => _userDetails;

//   Future<void> fetchUserProfile() async {
//     final token = await getToken(); 
//     if (token == null) {
//       throw Exception('No token found');
//     }

//     final response = await http.get(
//       Uri.parse('https://pharmauthentication.runasp.net/api/UserProfile/profile'),
//       headers: {
//         'Authorization': 'Bearer $token', 
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);
//       _userDetails = {
//         "firstname": data['userDetails']['firstname'] ?? "",
//         "lastname": data['userDetails']['lastname'] ?? "",
//         "email": data['userDetails']['email'] ?? "",
//         "location": data['userDetails']['location'] ?? "Ismailia",
//       };
//       notifyListeners();
//     } else {
//       throw Exception('Failed to load user profile');
//     }
//   }

//   Future<void> updateUserProfile(String firstname, String lastname) async {
//     final token = await getToken(); // استرجاع الـ Token
//     if (token == null) {
//       throw Exception('No token found');
//     }

//     final response = await http.put(
//       Uri.parse('https://pharmauthentication.runasp.net/api/UserProfile/profile'),
//       headers: {
//         'Authorization': 'Bearer $token',
//         'Content-Type': 'application/json',
//       },
//       body: jsonEncode({
//         'firstname': firstname,
//         'lastname': lastname,
//       }),
//     );

//     if (response.statusCode == 200) {
//       _userDetails['firstname'] = firstname;
//       _userDetails['lastname'] = lastname;
//       notifyListeners(); // إشعار الواجهة بالتحديث
//     } else {
//       throw Exception('Failed to update profile');
//     }
//   }

//   Future<void> updateLocation(String location) async {
//     _userDetails['location'] = location;
//     notifyListeners(); // إشعار الواجهة بالتحديث
//   }
// }

// class ProfilePage extends StatelessWidget {
//   // دالة للحصول على الموقع الحالي
//   Future<void> _updateLocation(BuildContext context) async {
//     final userProfileProvider = Provider.of<UserProfileProvider>(context, listen: false);

//     try {
//       // التحقق من إذن الوصول إلى الموقع
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         throw Exception('Location services are disabled.');
//       }

//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           throw Exception('Location permissions are denied.');
//         }
//       }

//       if (permission == LocationPermission.deniedForever) {
//         throw Exception('Location permissions are permanently denied.');
//       }

//       // الحصول على الموقع الحالي
//       Position position = await Geolocator.getCurrentPosition();
//       double lat = position.latitude;
//       double lon = position.longitude;

//       // تحويل الإحداثيات إلى عنوان
//       List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         String address = "${place.locality}, ${place.country}"; // المدينة والبلد

//         // تحديث الموقع في الـ Provider
//         userProfileProvider.updateLocation(address);
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to update location: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userProfileProvider = Provider.of<UserProfileProvider>(context);
//     final orderProvider = Provider.of<OrderProvider>(context);

//     // جلب بيانات المستخدم عند فتح الصفحة
//     Future.delayed(Duration.zero, () {
//       userProfileProvider.fetchUserProfile();
//     });

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: Text(
//           "Profile",
//           style: TextStyle(color: Colors.white),
//         ),
//         backgroundColor: const Color.fromARGB(255, 30, 42, 94),
//         iconTheme: IconThemeData(color: Colors.white),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header Section
//             Center(
//               child: Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 50,
//                     backgroundImage: NetworkImage("https://via.placeholder.com/150"),
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     "${userProfileProvider.userDetails['firstname']} ${userProfileProvider.userDetails['lastname']}",
//                     style: TextStyle(
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     userProfileProvider.userDetails['email'],
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 24),

//             // User Details Section
//             Text(
//               "User Details",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[800],
//               ),
//             ),
//             SizedBox(height: 16),
//             _buildDetailRow(Icons.person, "First Name", userProfileProvider.userDetails['firstname']),
//             _buildDetailRow(Icons.person, "Last Name", userProfileProvider.userDetails['lastname']),
//             _buildDetailRow(Icons.email, "Email", userProfileProvider.userDetails['email']),
//             _buildDetailRow(Icons.location_on, "Location", userProfileProvider.userDetails['location']),
//             SizedBox(height: 16),

//             // زر لتحديث الموقع
//             Center(
//               child: ElevatedButton(
//                 onPressed: () => _updateLocation(context),
//                 child: Text("Update Location"),
//               ),
//             ),
//             SizedBox(height: 24),

//             // Order History Section
//             Text(
//               "Order History",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[800],
//               ),
//             ),
//             SizedBox(height: 16),
//             orderProvider.orders.isEmpty
//                 ? Center(
//                     child: Text(
//                       "No orders yet",
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   )
//                 : ListView.builder(
//                     shrinkWrap: true,
//                     physics: NeverScrollableScrollPhysics(),
//                     itemCount: orderProvider.orders.length,
//                     itemBuilder: (context, index) {
//                       final order = orderProvider.orders[index];
//                       return Card(
//                         margin: EdgeInsets.symmetric(vertical: 8),
//                         elevation: 2,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Padding(
//                           padding: EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 "Order ID: ${order['orderId']}",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.grey[800],
//                                 ),
//                               ),
//                               SizedBox(height: 8),
//                               Text(
//                                 "Total Price: \$${order['totalPrice']}",
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: Colors.grey[600],
//                                 ),
//                               ),
//                               SizedBox(height: 8),
//                               Text(
//                                 "Products:",
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.grey[800],
//                                 ),
//                               ),
//                               ...order['products'].map<Widget>((product) {
//                                 return Text(
//                                   "- ${product['name']} (\$${product['price']})",
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.grey[600],
//                                   ),
//                                 );
//                               }).toList(),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//           ],
//         ),
//       ),
//     );
//   }

//   // دالة لبناء صف تفاصيل
//   Widget _buildDetailRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         children: [
//           Icon(icon, color: Color(0xFF00BBE1)),
//           SizedBox(width: 16),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.grey[600],
//                 ),
//               ),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.grey[800],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:finalproject/model/auth_repository.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class UserProfileProvider with ChangeNotifier {
  Map<String, dynamic> _userDetails = {
    "firstname": "",
    "lastname": "",
    "email": "",
    "location": "Ismailia",
  };

  Map<String, dynamic> get userDetails => _userDetails;

  Future<void> fetchUserProfile() async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.get(
      Uri.parse('https://pharmauthentication.runasp.net/api/UserProfile/profile'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      _userDetails = {
        "firstname": data['userDetails']['firstname'] ?? "",
        "lastname": data['userDetails']['lastname'] ?? "",
        "email": data['userDetails']['email'] ?? "",
        "location": data['userDetails']['location'] ?? "Ismailia",
      };
      notifyListeners();
    } else {
      throw Exception('Failed to load user profile');
    }
  }

  Future<void> updateUserProfile(String firstname, String lastname) async {
    final token = await getToken();
    if (token == null) throw Exception('No token found');

    final response = await http.put(
      Uri.parse('https://pharmauthentication.runasp.net/api/UserProfile/profile'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'firstname': firstname,
        'lastname': lastname,
      }),
    );

    if (response.statusCode == 200) {
      _userDetails['firstname'] = firstname;
      _userDetails['lastname'] = lastname;
      notifyListeners();
    } else {
      throw Exception('Failed to update profile');
    }
  }

  Future<void> updateLocation(String location) async {
    _userDetails['location'] = location;
    notifyListeners();
  }
}

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    final userProfileProvider =
        Provider.of<UserProfileProvider>(context, listen: false);
    userProfileProvider.fetchUserProfile();
  }

  Future<void> _updateLocation(BuildContext context) async {
    final userProfileProvider =
        Provider.of<UserProfileProvider>(context, listen: false);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are disabled.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied)
          throw Exception('Location permissions are denied.');
      }

      if (permission == LocationPermission.deniedForever)
        throw Exception('Location permissions are permanently denied.');

      Position position = await Geolocator.getCurrentPosition();
      List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        String address =
            "${placemarks.first.locality}, ${placemarks.first.country}";
        await userProfileProvider.updateLocation(address);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update location: $e')),
      );
    }
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Color(0xFF00BBE1)),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              Text(value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800])),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProfileProvider = Provider.of<UserProfileProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Profile", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 30, 42, 94),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        NetworkImage("https://via.placeholder.com/150"),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "${userProfileProvider.userDetails['firstname']} ${userProfileProvider.userDetails['lastname']}",
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800]),
                  ),
                  SizedBox(height: 8),
                  Text(
                    userProfileProvider.userDetails['email'],
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            // Details
            Text("User Details",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800])),
            SizedBox(height: 16),
            _buildDetailRow(Icons.person, "First Name",
                userProfileProvider.userDetails['firstname']),
            _buildDetailRow(Icons.person, "Last Name",
                userProfileProvider.userDetails['lastname']),
            _buildDetailRow(Icons.email, "Email",
                userProfileProvider.userDetails['email']),
            _buildDetailRow(Icons.location_on, "Location",
                userProfileProvider.userDetails['location']),
            SizedBox(height: 16),

            // Location button
            Center(
              child: ElevatedButton(
                onPressed: () => _updateLocation(context),
                child: Text("Update Location"),
              ),
            ),
            SizedBox(height: 24),

            // Order History
            Text("Order History",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800])),
            SizedBox(height: 16),
            orderProvider.orders.isEmpty
                ? Center(
                    child: Text(
                      "No orders yet",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: orderProvider.orders.length,
                    itemBuilder: (context, index) {
                      final order = orderProvider.orders[index];
                      return Card(
                        margin: EdgeInsets.symmetric(vertical: 8),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Order ID: ${order['orderId']}",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[800])),
                              SizedBox(height: 8),
                              Text("Total Price: \$${order['totalPrice']}",
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey[600])),
                              SizedBox(height: 8),
                              Text("Products:",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[800])),
                              ...order['products'].map<Widget>((product) {
                                return Text(
                                  "- ${product['name']} (\$${product['price']})",
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey[600]),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
