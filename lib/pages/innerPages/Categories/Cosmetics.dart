import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:finalproject/pages/innerPages/Categories/model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

class Cosmetics extends StatefulWidget {
  @override
  _CosmeticsState createState() => _CosmeticsState();
}

class _CosmeticsState extends State<Cosmetics> {
  List<CosmeticProduct> cosmeticProducts = [];
  bool isLoading = true;
  int _selectedIndex = 0; 

  @override
  void initState() {
    super.initState();
    _fetchCosmeticProducts('https://pharmauthentication.runasp.net/api/Products/GetallcosmeticsProducts');
  }

  Future<void> _fetchCosmeticProducts(String url) async {
    setState(() {
      isLoading = true;
    });

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      setState(() {
        cosmeticProducts = data.map((json) => CosmeticProduct.fromJson(json)).toList();
        isLoading = false;
      });
    } else {
      throw Exception('Failed to load cosmetic products');
    }
  }

  void _onCategorySelected(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        _fetchCosmeticProducts('https://pharmauthentication.runasp.net/api/Products/GetallcosmeticsProducts');
        break;
      case 1:
        _fetchCosmeticProducts('https://pharmauthentication.runasp.net/api/Products/GetzclasscosProducts');
        break;
      case 2:
        _fetchCosmeticProducts('https://pharmauthentication.runasp.net/api/Products/GetskincosProducts');
        break;
      case 3:
        _fetchCosmeticProducts('https://pharmauthentication.runasp.net/api/Products/GethaircosProducts');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Cosmetics',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Container(
        color: Colors.white, // خلفية الصفحة بيضاء
        child: Column(
          children: [
            // Category Buttons
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryButton('All', 0),
                    _buildCategoryButton('Z-class', 1),
                    _buildCategoryButton('Skin', 2),
                    _buildCategoryButton('Hair', 3),
                  ],
                ),
              ),
            ),
            // Products Grid
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : cosmeticProducts.isEmpty
                      ? Center(
                          child: Text(
                            'No cosmetic products available',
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
                              crossAxisCount: 2, // عدد الأعمدة في الشبكة
                              crossAxisSpacing: 16, // المسافة الأفقية بين العناصر
                              mainAxisSpacing: 16, // المسافة الرأسية بين العناصر
                              childAspectRatio: 0.7, // نسبة العرض إلى الارتفاع
                            ),
                            itemCount: cosmeticProducts.length,
                            itemBuilder: (context, index) {
                              final product = cosmeticProducts[index];
                              return CosmeticProductCard(product: product);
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
}class CosmeticProductCard extends StatelessWidget {
  final CosmeticProduct product;

  const CosmeticProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final bool isSoldOut = product.quantity == 0;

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
                  child: product.imageurl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                          child: ColorFiltered(
                            colorFilter: isSoldOut
                                ? ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken)
                                : ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                            child: Image.network(
                              product.imageurl!,
                              width: double.infinity,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.spa,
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
                                  cartProvider.addItem(CartItem(
                                    id: product.id,
                                    name: product.name,
                                    price: product.price,
                                    imageUrl: product.imageurl,
                                  ));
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
