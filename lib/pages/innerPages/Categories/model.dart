import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';





// تعديل موديل Product لإضافة quantity
class Product {
  final int id;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity; // جديد

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 0, // قيمة افتراضية لو مش موجودة
  });
}


class MedicalProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;
  final int quantity; // إضافة الخاصية

  MedicalProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
    required this.quantity, // تعديل الكونستركتور
  });

  factory MedicalProduct.fromJson(Map<String, dynamic> json) {
    return MedicalProduct(
      id: json['id'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      imageurl: json['imageurl'],
      quantity: json['quantity'] ?? 0, // لو الكمية مش موجودة خليها 0 افتراضياً
    );
  }
}


class BabyProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;

  BabyProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
  });

  factory BabyProduct.fromJson(Map<String, dynamic> json) {
    return BabyProduct(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      imageurl: json['imageurl'],
    );
  }
}

class CosmeticProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;
  final int quantity; // إضافة حقل الكمية

  CosmeticProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
    required this.quantity,
  });

  factory CosmeticProduct.fromJson(Map<String, dynamic> json) {
    return CosmeticProduct(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      imageurl: json['imageurl'],
      quantity: json['quantity'],
    );
  }
}


class BodyCareProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;

  BodyCareProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
  });

  factory BodyCareProduct.fromJson(Map<String, dynamic> json) {
    return BodyCareProduct(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      imageurl: json['imageurl'],
    );
  }

  get quantity => null;
}

class DrugProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;
  final int quantity; // إضافة حقل الكمية

  DrugProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
    required this.quantity, // إضافة الكمية كحقل مطلوب
  });

  factory DrugProduct.fromJson(Map<String, dynamic> json) {
    return DrugProduct(
      id: json['id'],
      name: json['name'],
      price: json['price'].toDouble(),
      imageurl: json['imageurl'],
      quantity: json['quantity'], // إضافة الكمية من الـ JSON
    );
  }
}

class UserProvider with ChangeNotifier {
  String? _firstName;
  String? _lastName;
  String? _email;
  bool _isLoggedIn = false;

  String? get firstName => _firstName;
  String? get lastName => _lastName;
  String? get email => _email;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> register(String firstName, String lastName, String email) async {
    _firstName = firstName;
    _lastName = lastName;
    _email = email;
    _isLoggedIn = true;

    // حفظ البيانات في SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('firstName', firstName);
    prefs.setString('lastName', lastName);
    prefs.setString('email', email);
    prefs.setBool('isLoggedIn', true);

    notifyListeners();
  }

  Future<void> login(String email) async {
    _email = email;
    _isLoggedIn = true;

    // حفظ حالة تسجيل الدخول في SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isLoggedIn', true);
    prefs.setString('email', email);

    notifyListeners();
  }

  Future<void> logout() async {
    _firstName = null;
    _lastName = null;
    _email = null;
    _isLoggedIn = false;

    // حذف البيانات من SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('firstName');
    prefs.remove('lastName');
    prefs.remove('email');
    prefs.remove('isLoggedIn');

    notifyListeners();
  }

  Future<void> loadUserData() async {
    // جلب البيانات من SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _firstName = prefs.getString('firstName');
    _lastName = prefs.getString('lastName');
    _email = prefs.getString('email');
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    notifyListeners();
  }
}


Future<Position> _getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied.');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permissions are permanently denied.');
  }

  return await Geolocator.getCurrentPosition();
}


Future<String> _getAddressFromCoordinates(double lat, double lon) async {
  try {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
    if (placemarks.isNotEmpty) {
      Placemark place = placemarks[0];
      return "${place.locality}, ${place.country}"; // المدينة والبلد
    }
    return "Unknown Location";
  } catch (e) {
    throw Exception('Failed to get address: $e');
  }
}

