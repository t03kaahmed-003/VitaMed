

import 'package:finalproject/pages/Authentcation/LoginScreen.dart';
import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:finalproject/pages/innerPages/Drawer/Profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:finalproject/model/auth_cubit.dart';
import 'package:finalproject/model/auth_repository.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:provider/provider.dart'; // Add this import for CartProvider


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Gemini.init(apiKey: GEMINI_API_KEY);

  runApp(
    MultiProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthCubit(AuthRepository()),
        ),
        ChangeNotifierProvider(
          create: (context) => CartProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => OrderProvider(),
        ),
        ChangeNotifierProvider(
          create: (context) => UserProfileProvider(),
        ),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: LoginScreen(),
    );
  }
}