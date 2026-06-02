// import 'package:finalproject/model/auth_repository.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// import 'package:provider/provider.dart';

// class CartItem {
//   final int id;
//   final String name;
//   final double price;
//   final String? imageUrl;
//   int quantity;

//   CartItem({
//     required this.id,
//     required this.name,
//     required this.price,
//     this.imageUrl,
//     this.quantity = 1,
//   });
// }

// class CartProvider with ChangeNotifier {
//   List<CartItem> _items = [];

//   List<CartItem> get items => _items;

//   void addItem(CartItem item) {
//     final existingItemIndex = _items.indexWhere((i) => i.id == item.id);
//     if (existingItemIndex >= 0) {
//       _items[existingItemIndex].quantity++;
//     } else {
//       _items.add(item);
//     }
//     notifyListeners();
//   }

//   void removeItem(int id) {
//     _items.removeWhere((item) => item.id == id);
//     notifyListeners();
//   }

//   void increaseQuantity(int id) {
//     final item = _items.firstWhere((item) => item.id == id);
//     item.quantity++;
//     notifyListeners();
//   }

//   void decreaseQuantity(int id) {
//     final item = _items.firstWhere((item) => item.id == id);
//     if (item.quantity > 1) {
//       item.quantity--;
//     } else {
//       _items.removeWhere((item) => item.id == id);
//     }
//     notifyListeners();
//   }

// double get totalAmount {
//   double total = _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
//   print('Total Amount: $total');
//   return total;
// }


// Future<void> checkout() async {
//   final String _apiUrl = "https://pharmauthentication.runasp.net/api/OrderProducts";

//   final token = await getToken(); 

//   if (token == null) {
//     throw Exception("Authentication token not found");
//   }

//   final Map<String, dynamic> newOrder = {
//     "Location": "ismailia",
//     "Products": _items.map((item) => {
//       "ProductId": item.id,
//       "Quantity": item.quantity,
//     }).toList(),
//   };

//   final response = await http.post(
//     Uri.parse(_apiUrl),
//     headers: {
//       "Content-Type": "application/json",
//       "Authorization": "Bearer $token", 
//     },
//     body: json.encode(newOrder),
//   );

//   print('Status Code: ${response.statusCode}');
//   print('Response Body: ${response.body}');

//   if (response.statusCode == 200) {
//     _items.clear();
//     notifyListeners();
//   } else {
//     throw Exception("Failed to checkout");
//   }
// }

// }




// class OrderProvider with ChangeNotifier {
//   List<Map<String, dynamic>> _orders = [];

//   List<Map<String, dynamic>> get orders => _orders;

//   void addOrder(Map<String, dynamic> newOrder) {
//     _orders.add(newOrder);
//     notifyListeners();
//   }
// }

// class CartPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final cartProvider = Provider.of<CartProvider>(context);
//     final orderProvider = Provider.of<OrderProvider>(context, listen: false);

//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Shopping Cart'),
//         backgroundColor: Color(0xFF00BBE1),
//       ),
//       body: Container(
//         color: Colors.white,
//         child: cartProvider.items.isEmpty
//             ? Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.shopping_cart_outlined,
//                       size: 80,
//                       color: Colors.grey,
//                     ),
//                     SizedBox(height: 16),
//                     Text(
//                       'Your cart is empty',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ),
//               )
//             : Column(
//                 children: [
//                   Expanded(
//                     child: ListView.builder(
//                       itemCount: cartProvider.items.length,
//                       itemBuilder: (context, index) {
//                         final item = cartProvider.items[index];
//                         return CartProductCard(item: item);
//                       },
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Total Price:',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.grey[800],
//                           ),
//                         ),
//                         Text(
//                           '${cartProvider.totalAmount.toStringAsFixed(2)} LE',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Color(0xFF00BBE1),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Color(0xFF00BBE1),
//                         minimumSize: Size(double.infinity, 50),
//                       ),
//                       onPressed: () async {
//                         try {
//                           // خزّن المنتجات قبل التفريغ
//                           final productsSnapshot = [...cartProvider.items];

//                           showDialog(
//                             context: context,
//                             barrierDismissible: false,
//                             builder: (context) => Center(child: CircularProgressIndicator()),
//                           );

//                           // تنفيذ عملية الدفع
//                           await cartProvider.checkout();

//                           Navigator.of(context).pop();

//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(content: Text("Order placed successfully!")),
//                           );

//                           // إضافة الطلب إلى OrderProvider
//                           orderProvider.addOrder({
//                             "orderId": DateTime.now().millisecondsSinceEpoch,
//                             "totalPrice": cartProvider.totalAmount,
//                             "products": productsSnapshot.map((item) => {
//                               "name": item.name,
//                               "price": item.price,
//                             }).toList(),
//                           });
//                         } catch (e) {
//                           Navigator.of(context).pop();
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(content: Text("Failed to place order: $e")),
//                           );
//                         }
//                       },
//                       child: Text(
//                         'CHECKOUT',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }


// class CartProductCard extends StatelessWidget {
//   final CartItem item;

//   const CartProductCard({required this.item});

//   @override
//   Widget build(BuildContext context) {
//     final cartProvider = Provider.of<CartProvider>(context);

//     return Card(
//       margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       elevation: 4,
//       color: Colors.grey[200],
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             Container(
//               width: 80,
//               height: 80,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(8),
//                 image: item.imageUrl != null
//                     ? DecorationImage(
//                         image: NetworkImage(item.imageUrl!),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: item.imageUrl == null
//                   ? Icon(Icons.shopping_cart, size: 40, color: Colors.grey[800])
//                   : null,
//             ),
//             SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     item.name,
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     '${item.price} LE',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Color(0xFF00BBE1),
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Row(
//               children: [
//                 IconButton(
//                   icon: Icon(Icons.remove, color: Color(0xFF00BBE1)),
//                   onPressed: () {
//                     cartProvider.decreaseQuantity(item.id);
//                   },
//                 ),
//                 Text(
//                   '${item.quantity}',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.grey[800],
//                   ),
//                 ),
//                 IconButton(
//                   icon: Icon(Icons.add, color: Color(0xFF00BBE1)),
//                   onPressed: () {
//                     cartProvider.increaseQuantity(item.id);
//                   },
//                 ),
//               ],
//             ),
//             IconButton(
//               icon: Icon(Icons.delete, color: Colors.red),
//               onPressed: () {
//                 cartProvider.removeItem(item.id);
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:finalproject/model/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

class CartItem {
  final int id;
  final String name;
  final double price;
  final String? imageUrl;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.quantity = 1,
  });
}

class CartProvider with ChangeNotifier {
  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addItem(CartItem item) {
    final existingItemIndex = _items.indexWhere((i) => i.id == item.id);
    if (existingItemIndex >= 0) {
      _items[existingItemIndex].quantity++;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(int id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void increaseQuantity(int id) {
    final item = _items.firstWhere((item) => item.id == id);
    item.quantity++;
    notifyListeners();
  }

  void decreaseQuantity(int id) {
    final item = _items.firstWhere((item) => item.id == id);
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.removeWhere((item) => item.id == id);
    }
    notifyListeners();
  }

  double get totalAmount {
    double total = _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
    print('Total Amount: $total');
    return total;
  }

  Future<void> checkout() async {
    final String _apiUrl = "https://pharmauthentication.runasp.net/api/OrderProducts";

    final token = await getToken();

    if (token == null) {
      throw Exception("Authentication token not found");
    }

    final Map<String, dynamic> newOrder = {
      "Location": "ismailia",
      "Products": _items.map((item) => {
        "ProductId": item.id,
        "Quantity": item.quantity,
      }).toList(),
    };

    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: json.encode(newOrder),
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      _items.clear();
      notifyListeners();
    } else {
      throw Exception("Failed to checkout");
    }
  }
}

class OrderProvider with ChangeNotifier {
  List<Map<String, dynamic>> _orders = [];

  List<Map<String, dynamic>> get orders => _orders;

  void addOrder(Map<String, dynamic> newOrder) {
    _orders.add(newOrder);
    notifyListeners();
  }
}

class CartPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text('Shopping Cart'),
        backgroundColor: Color(0xFF00BBE1),
      ),
      body: Container(
        color: Colors.white,
        child: cartProvider.items.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartProvider.items.length,
                      itemBuilder: (context, index) {
                        final item = cartProvider.items[index];
                        return CartProductCard(item: item);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Price:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        Text(
                          '${cartProvider.totalAmount.toStringAsFixed(2)} LE',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00BBE1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF00BBE1),
                        minimumSize: Size(double.infinity, 50),
                      ),
                      onPressed: () async {
                        try {
                          final productsSnapshot = [...cartProvider.items];
                          final totalBeforeCheckout = cartProvider.totalAmount;

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => Center(child: CircularProgressIndicator()),
                          );

                          await cartProvider.checkout();

                          Navigator.of(context).pop();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Order placed successfully!")),
                          );

                          orderProvider.addOrder({
                            "orderId": DateTime.now().millisecondsSinceEpoch,
                            "totalPrice": totalBeforeCheckout,
                            "products": productsSnapshot.map((item) => {
                              "name": item.name,
                              "price": item.price,
                            }).toList(),
                          });
                        } catch (e) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Failed to place order: $e")),
                          );
                        }
                      },
                      child: Text(
                        'CHECKOUT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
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

class CartProductCard extends StatelessWidget {
  final CartItem item;

  const CartProductCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      color: Colors.grey[200],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: item.imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(item.imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: item.imageUrl == null
                  ? Icon(Icons.shopping_cart, size: 40, color: Colors.grey[800])
                  : null,
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${item.price} LE',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF00BBE1),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.remove, color: Color(0xFF00BBE1)),
                  onPressed: () {
                    cartProvider.decreaseQuantity(item.id);
                  },
                ),
                Text(
                  '${item.quantity}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[800],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add, color: Color(0xFF00BBE1)),
                  onPressed: () {
                    cartProvider.increaseQuantity(item.id);
                  },
                ),
              ],
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                cartProvider.removeItem(item.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
