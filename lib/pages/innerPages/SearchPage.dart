
// import 'package:finalproject/consts.dart';
// import 'package:finalproject/pages/innerPages/CartPage.dart';
// import 'package:finalproject/pages/innerPages/Categories/model.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'dart:async';
// import 'package:provider/provider.dart';

// class SearchPage extends StatefulWidget {
//   @override
//   _SearchPageState createState() => _SearchPageState();
// }

// class _SearchPageState extends State<SearchPage> {
//   TextEditingController _searchController = TextEditingController();
//   List<Product> _results = [];
//   Timer? _debounce;
//   List<Product> _allProducts = [];
//   bool _sortAscending = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadAllProducts();
//   }

//   Future<void> _loadAllProducts() async {
//     const url = 'https://pharmauthentication.runasp.net/api/Products/GetProducts';
//     try {
//       final response = await http.get(Uri.parse(url));
//       if (response.statusCode == 200) {
//         List<dynamic> data = json.decode(response.body);
//         setState(() {
//           _allProducts = data.map((item) => Product(
//             id: item['id'],
//             name: item['name']?.toString() ?? 'No Name',
//             price: double.tryParse(item['price']?.toString() ?? '0') ?? 0,
//             imageUrl: item['imageurl']?.toString() ?? '',
//           )).toList();
//         });
//       }
//     } catch (e) {
//       print("Error loading products: $e");
//     }
//   }

//   void _search(String query) {
//     if (_debounce?.isActive ?? false) _debounce?.cancel();
    
//     _debounce = Timer(const Duration(milliseconds: 500), () {
//       if (query.isEmpty) {
//         setState(() => _results = []);
//         return;
//       }

//       setState(() {
//         _results = _allProducts
//             .where((product) =>
//                 product.name.toLowerCase().contains(query.toLowerCase()))
//             .toList();
//         _sortProducts();
//       });
//     });
//   }

//   void _sortProducts() {
//     setState(() {
//       _results.sort((a, b) => _sortAscending
//           ? a.price.compareTo(b.price)
//           : b.price.compareTo(a.price));
//     });
//   }

//   void _toggleSort() {
//     setState(() {
//       _sortAscending = !_sortAscending;
//       _sortProducts();
//     });
//   }

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Search',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         backgroundColor: AppColors.primary,
//         actions: [       
//              IconButton(
//             icon: Icon(
//               _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
//               color: Colors.white, 
//             ),
//             onPressed: _toggleSort,
//             tooltip: _sortAscending ? 'Sort High to Low' : 'Sort Low to High',
//           ),
//         ],
//       ),
//       body: Container(
//         color: Colors.white,
//         child: Column(
//           children: [
//             // Search Bar
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: AppColors.primary),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.search, color: AppColors.primary),
//                     SizedBox(width: 10),
//                     Expanded(
//                       child: TextField(
//                         controller: _searchController,
//                         decoration: InputDecoration(
//                           hintText: 'Search for medicine...',
//                           hintStyle: TextStyle(
//                             color: Color(0xFFB3B3B3),
//                             fontSize: 16,
//                             fontFamily: 'Poppins',
//                             fontWeight: FontWeight.w500,
//                             height: 1.25,
//                             letterSpacing: -0.50,
//                           ),
//                           border: InputBorder.none,
//                         ),
//                         onChanged: _search,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             // Search Results
//             Expanded(
//               child: _results.isEmpty
//                   ? Center(
//                       child: Text(
//                         _searchController.text.isEmpty
//                             ? 'Search for products'
//                             : 'No products found',
//                         style: TextStyle(fontSize: 18),
//                       ),
//                     )
//                   : ListView.builder(
//                       itemCount: _results.length,
//                       itemBuilder: (context, index) {
//                         final product = _results[index];
//                         return Card(
//                           margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           elevation: 0,
//                           child: Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white, 
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.withOpacity(0.2),
//                                   spreadRadius: 2,
//                                   blurRadius: 5,
//                                   offset: Offset(0, 2),
//                                 ),
//                               ],
//                               border: Border.all(
//                                 color: AppColors.primary.withOpacity(0.2), 
//                                 width: 1,
//                               ),
//                             ),
//                           child: ListTile(
//                             leading: _buildProductImage(product.imageUrl),
//                             title: Text(product.name),
//                             subtitle: Text('Price: ${product.price} LE'),
//                             trailing: IconButton(
//                               icon: Icon(Icons.add_shopping_cart),
//                               onPressed: () {
//                                 Provider.of<CartProvider>(context, listen: false).addItem(
//                                   CartItem(
//                                     id: product.id,
//                                     name: product.name,
//                                     price: product.price,
//                                     imageUrl: product.imageUrl,
//                                   ),
//                                 );
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Added to cart')),
//                                 );
//                               },
//                             ),
//                           ),
//                         ));
//                       },
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildProductImage(String imageUrl) {
//     if (imageUrl.isNotEmpty) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(8),
//         child: Image.network(
//           imageUrl,
//           width: 50,
//           height: 50,
//           fit: BoxFit.cover,
//           errorBuilder: (context, error, stackTrace) {
//             return _buildPlaceholderImage();
//           },
//         ),
//       );
//     } else {
//       return _buildPlaceholderImage();
//     }
//   }

//   Widget _buildPlaceholderImage() {
//     return Container(
//       width: 50,
//       height: 50,
//       decoration: BoxDecoration(
//         color: Colors.grey[300],
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Icon(
//         Icons.image,
//         color: Colors.grey[600],
//       ),
//     );
//   }
// }


import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:finalproject/pages/innerPages/Categories/model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:provider/provider.dart';


class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  TextEditingController _searchController = TextEditingController();
  List<Product> _results = [];
  Timer? _debounce;
  List<Product> _allProducts = [];
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _loadAllProducts();
  }

  Future<void> _loadAllProducts() async {
    const url = 'https://pharmauthentication.runasp.net/api/Products/GetProducts';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        setState(() {
          _allProducts = data.map((item) => Product(
                id: item['id'],
                name: item['name']?.toString() ?? 'No Name',
                price: double.tryParse(item['price']?.toString() ?? '0') ?? 0,
                imageUrl: item['imageurl']?.toString() ?? '',
                quantity: item['quantity'] ?? 0, // هنا جبت الكمية من الـ API
              )).toList();
        });
      }
    } catch (e) {
      print("Error loading products: $e");
    }
  }

  void _search(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.isEmpty) {
        setState(() => _results = []);
        return;
      }

      setState(() {
        _results = _allProducts
            .where((product) =>
                product.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _sortProducts();
      });
    });
  }

  void _sortProducts() {
    setState(() {
      _results.sort((a, b) => _sortAscending
          ? a.price.compareTo(b.price)
          : b.price.compareTo(a.price));
    });
  }

  void _toggleSort() {
    setState(() {
      _sortAscending = !_sortAscending;
      _sortProducts();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Search',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: Icon(
              _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
              color: Colors.white,
            ),
            onPressed: _toggleSort,
            tooltip: _sortAscending ? 'Sort High to Low' : 'Sort Low to High',
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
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
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search for medicine...',
                          hintStyle: TextStyle(
                            color: Color(0xFFB3B3B3),
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                            letterSpacing: -0.50,
                          ),
                          border: InputBorder.none,
                        ),
                        onChanged: _search,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Search Results
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'Search for products'
                            : 'No products found',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final product = _results[index];
                        return Card(
                          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                  offset: Offset(0, 2),
                                ),
                              ],
                              border: Border.all(
                                color: AppColors.primary.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: ListTile(
                              leading: _buildProductImage(product.imageUrl),
                              title: Text(product.name),
                              subtitle: Text('Price: ${product.price} LE'),
                              trailing: product.quantity == 0
                                  ? ElevatedButton(
                                      onPressed: null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.grey,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: Text('Notify Me'),
                                    )
                                  : IconButton(
                                      icon: Icon(Icons.add_shopping_cart),
                                      onPressed: () {
                                        Provider.of<CartProvider>(context, listen: false)
                                            .addItem(
                                          CartItem(
                                            id: product.id,
                                            name: product.name,
                                            price: product.price,
                                            imageUrl: product.imageUrl,
                                          ),
                                        );
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Added to cart')),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl) {
    if (imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholderImage();
          },
        ),
      );
    } else {
      return _buildPlaceholderImage();
    }
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image,
        color: Colors.grey[600],
      ),
    );
  }
}
