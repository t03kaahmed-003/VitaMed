import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

// موديل DrugProduct شبيه بـ BabyProduct لكن بدون quantity (لو موجود ممكن تضيفه)
class DrugProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;

  DrugProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
  });

  factory DrugProduct.fromJson(Map<String, dynamic> json) {
    return DrugProduct(
      id: json['id'],
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      imageurl: json['imageurl'],
    );
  }
  
  get quantity => null;
}

class Drugs extends StatefulWidget {
  @override
  _DrugsState createState() => _DrugsState();
}

class _DrugsState extends State<Drugs> {
  List<DrugProduct> drugProducts = [];
  bool isLoading = true;
  int _selectedIndex = 0; 

  @override
  void initState() {
    super.initState();
    _fetchDrugProducts('https://pharmauthentication.runasp.net/api/Products/GetalldrugsProducts');
  }

  Future<void> _fetchDrugProducts(String url) async {
    setState(() {
      isLoading = true;
    });

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      setState(() {
        drugProducts = data.map((json) => DrugProduct.fromJson(json)).toList();
        isLoading = false;
      });
    } else {
      throw Exception('Failed to load drug products');
    }
  }

  void _onCategorySelected(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        _fetchDrugProducts('https://pharmauthentication.runasp.net/api/Products/GetalldrugsProducts');
        break;
      case 1:
        _fetchDrugProducts('https://pharmauthentication.runasp.net/api/Products/GetcapsdrugsProducts');
        break;
      case 2:
        _fetchDrugProducts('https://pharmauthentication.runasp.net/api/Products/GetsyrdrugsProducts');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Drugs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            // أزرار الأقسام
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryButton('All', 0),
                    _buildCategoryButton('Caps', 1),
                    _buildCategoryButton('Syr', 2),
                  ],
                ),
              ),
            ),
            // شبكة عرض المنتجات
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : drugProducts.isEmpty
                      ? Center(
                          child: Text(
                            'No drug products available',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 16,
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: GridView.builder(
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.7,
                            ),
                            itemCount: drugProducts.length,
                            itemBuilder: (context, index) {
                              final product = drugProducts[index];
                              return DrugProductCard(product: product);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(String text, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ElevatedButton(
        onPressed: () => _onCategorySelected(index),
        style: ElevatedButton.styleFrom(
          backgroundColor: _selectedIndex == index ? AppColors.accent : Colors.grey[300],
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: _selectedIndex == index ? Colors.white : AppColors.textDark,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
class DrugProductCard extends StatelessWidget {
  final DrugProduct product;

  const DrugProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final isSoldOut = product.quantity == 0;

    return SizedBox(
      height: 220,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: isSoldOut ? Colors.grey[300] : Colors.grey[200],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: product.imageurl != null && product.imageurl!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          child: ColorFiltered(
                            colorFilter: isSoldOut
                                ? ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken)
                                : ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                            child: Image.network(
                              product.imageurl!,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    Icons.medical_services,
                                    size: 50,
                                    color: Color(0xFF213555),
                                  ),
                                );
                              },
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.medical_services,
                            size: 50,
                            color: Color(0xFF213555),
                          ),
                        ),
                ),
                if (isSoldOut)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Sold Out',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${product.price} LE',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF213555),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        isSoldOut
                            ? IconButton(
                                icon: Icon(
                                  Icons.notifications_none,
                                  color: Colors.grey,
                                  size: 28,
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('You will be notified when available')),
                                  );
                                },
                              )
                            : IconButton(
                                icon: Icon(
                                  Icons.add_circle,
                                  color: Color(0xFF213555),
                                  size: 30,
                                ),
                                onPressed: () {
                                  cartProvider.addItem(
                                    CartItem(
                                      id: product.id,
                                      name: product.name,
                                      price: product.price,
                                      imageUrl: product.imageurl,
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Added to cart')),
                                  );
                                },
                              ),
                      ],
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
