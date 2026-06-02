import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

// تعديل موديل BabyProduct لإضافة quantity
class BabyProduct {
  final int id;
  final String name;
  final double price;
  final String? imageurl;
  final int quantity; // جديد

  BabyProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageurl,
    this.quantity = 0, // قيمة افتراضية لو مش موجودة
  });

  factory BabyProduct.fromJson(Map<String, dynamic> json) {
    return BabyProduct(
      id: json['id'],
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      imageurl: json['imageurl'],
      quantity: json['quantity'] ?? 0,
    );
  }
}

class Babies extends StatefulWidget {
  @override
  _BabiesState createState() => _BabiesState();
}

class _BabiesState extends State<Babies> {
  List<BabyProduct> babyProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBabyProducts();
  }

  Future<void> fetchBabyProducts() async {
    final response = await http.get(
      Uri.parse('https://pharmauthentication.runasp.net/api/Products/GetbabiesProducts'),
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      setState(() {
        babyProducts = data.map((json) => BabyProduct.fromJson(json)).toList();
        isLoading = false;
      });
    } else {
      throw Exception('Failed to load baby products');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Babies',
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
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : babyProducts.isEmpty
                ? Center(
                    child: Text(
                      'No baby products available',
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
                      itemCount: babyProducts.length,
                      itemBuilder: (context, index) {
                        final product = babyProducts[index];
                        return BabyProductCard(product: product);
                      },
                    ),
                  ),
      ),
    );
  }
}
class BabyProductCard extends StatelessWidget {
  final BabyProduct product;

  const BabyProductCard({required this.product});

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
        color: isSoldOut ? Colors.grey[300] : Colors.grey[200], // لون أغمق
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
                                    Icons.child_care,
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
                            Icons.child_care,
                            size: 50,
                            color: Color(0xFF213555),
                          ),
                        ),
                ),
                if (isSoldOut)
                  Positioned.fill(
                    child: Container(    decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5), // تغطية كاملة بخلفية سوداء شفافة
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
                                  // TODO: ابعتي notification من هنا في المستقبل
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
