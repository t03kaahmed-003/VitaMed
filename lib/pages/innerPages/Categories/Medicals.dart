import 'package:finalproject/consts.dart';
import 'package:finalproject/pages/innerPages/CartPage.dart';
import 'package:finalproject/pages/innerPages/Categories/model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:provider/provider.dart';

class Medicals extends StatefulWidget {
  @override
  _MedicalsState createState() => _MedicalsState();
}

class _MedicalsState extends State<Medicals> {
  List<MedicalProduct> medicalProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMedicalProducts();
  }

  Future<void> fetchMedicalProducts() async {
    final response = await http.get(
      Uri.parse('https://pharmauthentication.runasp.net/api/Products/GetmedicalProducts'),
    );

    if (response.statusCode == 200) {
      List<dynamic> data = json.decode(response.body);
      setState(() {
        medicalProducts = data.map((json) => MedicalProduct.fromJson(json)).toList();
        isLoading = false;
      });
    } else {
      throw Exception('Failed to load medical products');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Medicals',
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
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : medicalProducts.isEmpty
                ? Center(
                    child: Text(
                      'No medical products available',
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
                      itemCount: medicalProducts.length,
                      itemBuilder: (context, index) {
                        final product = medicalProducts[index];
                        return MedicalProductCard(product: product);
                      },
                    ),
                  ),
      ),
    );
  }
}class MedicalProductCard extends StatelessWidget {
  final MedicalProduct product;

  const MedicalProductCard({required this.product});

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
