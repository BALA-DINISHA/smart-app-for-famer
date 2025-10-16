import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Product {
  final int id; // 👈 Important!
  final String name;
  final String price;
  final String quantity;
  final String description;
  final String image;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.description,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'], // 👈 Must be included
      name: json['name'],
      price: json['price'].toString(),
      quantity: json['quantity'].toString(),
      description: json['description'] ?? '',
      image: json['image'] ?? '',
    );
  }
}

class ViewProductsScreen extends StatefulWidget {
  const ViewProductsScreen({super.key});

  @override
  State<ViewProductsScreen> createState() => _ViewProductsScreenState();
}

class _ViewProductsScreenState extends State<ViewProductsScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse("http://127.0.0.1:8000/products/$id"),
    );

    if (response.statusCode == 200) {
      setState(() {
        _products.removeWhere((product) => product.id == id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Product deleted successfully")));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to delete product")));
    }
  }

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8000/products'),
      );

      print("⚡ STATUS CODE: ${response.statusCode}");
      print("⚡ RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> productList = jsonDecode(response.body);
        print("✅ Products received: ${productList.length}");
        setState(() {
          _products =
              productList.map((json) => Product.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        print("❌ Server error: ${response.statusCode}");
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("🔥 FETCH ERROR: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("🛒 All Products"),
        backgroundColor: Colors.green[700],
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : _products.isEmpty
              ? Center(child: Text("No products available."))
              : ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];

                  return Card(
                    margin: EdgeInsets.all(12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              "http://127.0.0.1:8000/images/${product.image}",
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      Icon(Icons.broken_image),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "₹${product.price} | ${product.quantity} kg",
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.description ?? '',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder:
                                    (ctx) => AlertDialog(
                                      title: Text("Delete ${product.name}?"),
                                      content: Text(
                                        "Are you sure you want to delete this product?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: Text("Cancel"),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pop(ctx);
                                            deleteProduct(
                                              product.id,
                                            ); // 🔁 You’ll create this function
                                          },
                                          child: Text("Delete"),
                                        ),
                                      ],
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
