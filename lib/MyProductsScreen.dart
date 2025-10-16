import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class MyProductsScreen extends StatefulWidget {
  final String username; // Pass farmer username

  MyProductsScreen({required this.username});

  @override
  _MyProductsScreenState createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  List<dynamic> _myProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchMyProducts();
  }

  Future<void> fetchMyProducts() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/my-products/${widget.username}'),
    );

    if (response.statusCode == 200) {
      setState(() {
        _myProducts = json.decode(response.body);
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
      print("❌ Failed to load my products");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("🧑‍🌾 My Products"),
        backgroundColor: Colors.green[800],
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : _myProducts.isEmpty
              ? Center(child: Text("You have not uploaded any products."))
              : ListView.builder(
                itemCount: _myProducts.length,
                itemBuilder: (context, index) {
                  final product = _myProducts[index];
                  return Card(
                    margin: EdgeInsets.all(12),
                    child: ListTile(
                      leading: Image.network(
                        "http://127.0.0.1:8000/images/${product['image'] ?? ''}",
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) =>
                                Icon(Icons.broken_image),
                      ),
                      title: Text(product['name']),
                      subtitle: Text(
                        "₹${product['price']} | ${product['quantity']} kg",
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
