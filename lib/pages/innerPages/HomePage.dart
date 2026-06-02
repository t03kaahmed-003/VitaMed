

import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:finalproject/pages/innerPages/ChatBot.dart';
import 'package:finalproject/pages/innerPages/Drawer/Profile.dart';
import 'package:finalproject/pages/innerPages/Drawer/settings.dart';
import 'package:flutter/material.dart';
import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/Categories/Babies.dart';
import 'package:finalproject/pages/innerPages/Categories/BodyCare.dart';
import 'package:finalproject/pages/innerPages/Categories/Medicals.dart';
import 'package:finalproject/pages/innerPages/Categories/Drugs.dart';
import 'package:finalproject/pages/innerPages/Categories/Cosmetics.dart';
import 'package:finalproject/pages/innerPages/Drawer/PharmacyList.dart';
import 'package:finalproject/pages/innerPages/SearchPage.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';



class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0; // Index for Bottom Navigation Bar

  // List of pages for Bottom Navigation Bar
  final List<Widget> _pages = [
    HomeContent(), // Home Page Content
    CartPage(), // Cart Page
    ChatBot(), // Chat Page
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'VitaMed',
          style: TextStyle(color: Colors.white), // لون النص أبيض
        ),
        backgroundColor: const Color.fromARGB(255, 30, 42, 94),
        elevation: 4.0,
      ),
      drawer: Drawer(
        child: Container(
          color: Colors.white, // لون خلفية الـ Drawer أبيض
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(
                  color: Color(0xFF213555), // لون خلفية الـ DrawerHeader كحلي
                ),
                child: Text(
                  ' VitaMed',
                  style: TextStyle(
                    color: Colors.white, // لون النص أبيض
                    fontSize: 24,
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.local_pharmacy, color: Color(0xFF213555)), // لون الأيقونة كحلي
                title: Text(
                  'Pharmacy List',
                  style: TextStyle(color: Color(0xFF213555)), // لون النص كحلي
                ),
                onTap: () {
                  Navigator.pop(context); // Close the drawer
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => PharmacyList()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.person, color: Color(0xFF213555)), // لون الأيقونة كحلي
                title: Text(
                  'Profile',
                  style: TextStyle(color: Color(0xFF213555)), // لون النص كحلي
                ),
                onTap: () {
                  Navigator.pop(context);  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) =>ProfilePage()),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.notifications, color: Color(0xFF213555)), // لون الأيقونة كحلي
                title: Text(
                  'Notifications',
                  style: TextStyle(color: Color(0xFF213555)), // لون النص كحلي
                ),
                onTap: () {
                  Navigator.pop(context); // Close the drawer
                  // Navigate to Notifications Page
                },
              ),
              ListTile(
                leading: Icon(Icons.settings, color: Color(0xFF213555)), // لون الأيقونة كحلي
                title: Text(
                  'Settings',
                  style: TextStyle(color: Color(0xFF213555)), // لون النص كحلي
                ),
                onTap: () {
                  Navigator.pop(context); // Close the drawer
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsPage2()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: _pages[_selectedIndex], // Display the selected page
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Color(0xFF213555), // Selected item color
        unselectedItemColor: Color(0xFF757575),
        backgroundColor:  const Color.fromARGB(255, 255, 255, 255) , // Unselected item color
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          SalomonBottomBarItem(
            icon: Icon(Icons.home),
            title: Text("Home"),
            selectedColor: Color(0xFF213555),
          ),
          SalomonBottomBarItem(
            icon: Icon(Icons.shopping_cart),
            title: Text("Cart"),
            selectedColor: Color(0xFF213555),
          ),
          SalomonBottomBarItem(
            icon: Icon(Icons.chat),
            title: Text("Chat"),
            selectedColor: Color(0xFF213555),
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white, // Set background to white
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SearchPage()),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: AppColors.primary),
                      SizedBox(width: 10),
                      Text(
                        'Search for medicine...',
                        style: TextStyle(
                          color: Color(0xFFB3B3B3),
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                          letterSpacing: -0.50,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Big Image Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              width: double.infinity,
              height: 154,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(
                  image: AssetImage("assets/images/Home_page.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Categories Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Categories',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CategoryButton(
                      image: "assets/images/Drugs.jpg",
                      label: "Drugs",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Drugs()),
                        );
                      },
                    ),
                    CategoryButton(
                      image: "assets/images/Cosmetics.jpg",
                      label: "Cosmetics",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Cosmetics()),
                        );
                      },
                    ),
                    CategoryButton(
                      image: "assets/images/body.jpg",
                      label: "Body Care",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => BodyCare()),
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    CategoryButton(
                      image: "assets/images/Baby.jpg",
                      label: "Babies",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Babies()),
                        );
                      },
                    ),
                    CategoryButton(
                      image: "assets/images/Medicals.jpg",
                      label: "Medicals",
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Medicals()),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Medical Question Section
Padding(
  padding: const EdgeInsets.all(16.0),
  child: Container(
    width: double.infinity,
    height: 123,
    decoration: BoxDecoration(
      color: Color(0xFF00BBE1), // Light blue background
      borderRadius: BorderRadius.circular(20),
    ),
    child: Stack(
      children: [
        // Text at the top
        Positioned(
          left: 16,
          top: 16,
          child: Text(
            'Do you have\na medical question?',
            style: TextStyle(
              color: Color(0xFF213555), // Dark blue text color
              fontSize: 24,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              height: 0.83,
              letterSpacing: -0.50,
            ),
          ),
        ),
        // Centered Button
        Positioned(
          left: 0,
          right: 0,
          bottom: 16, // Adjust this value to center vertically
          child: Center(
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChatBot()),
                );
              },
              highlightColor: Color(0xFF213555), // Dark blue highlight color
              splashColor: Color(0xFF213555), // Dark blue splash color
              child: Container(
                width: 160, // Increased width
                height: 40, // Increased height
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color:  const Color.fromARGB(255, 30, 42, 94), // White background
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Color(0xFF213555), width: 1), // Dark blue border
                ),
                child: Center(
                  child: Text(
                    'Ask Now',
                    style: TextStyle(
                      color: Color.fromARGB(255, 255, 255, 255), // Dark blue text color
                      fontSize: 16, // Increased font size
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
),
        ],
        ),
      ),
    );
  }
}

class CategoryButton extends StatelessWidget {
  final String image;
  final String label;
  final VoidCallback onPressed;

  const CategoryButton({
    required this.image,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: AssetImage(image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}


