import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'customer_order_screen.dart';

class CustomerViewScreen extends StatefulWidget {
  @override
  _CustomerViewScreenState createState() => _CustomerViewScreenState();
}

class _CustomerViewScreenState extends State<CustomerViewScreen> {
  List<dynamic> _products = [];
  List<Map<String, dynamic>> _cart = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/products'),
    );

    if (response.statusCode == 200) {
      setState(() {
        _products = json.decode(response.body);
        _loading = false;
      });
    } else {
      print("Failed to load products ❌");
      setState(() => _loading = false);
    }
  }

  void addToCart(Map<String, dynamic> product) {
    setState(() => _cart.add(product));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Added to cart: ${product['name']}")),
    );
  }

  void openCartScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CartScreen(cartItems: _cart)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF9FBE7),
      appBar: AppBar(
        title: Text("Local Farmers Market", style: GoogleFonts.poppins()),
        backgroundColor: Colors.green[800],
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: openCartScreen,
              ),
              if (_cart.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      _cart.length.toString(),
                      style: TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body:
          _loading
              ? Center(child: CircularProgressIndicator())
              : _products.isEmpty
              ? Center(
                child: Text(
                  "No products found",
                  style: GoogleFonts.poppins(fontSize: 18),
                ),
              )
              : ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 400),
                    curve: Curves.easeIn,
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 6,
                      margin: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                "http://127.0.0.1:8000/images/${product['image'] ?? ''}",
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                        Icon(Icons.broken_image),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product['name'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    "₹${product['price']} | ${product['quantity']} kg",
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add_shopping_cart,
                                color: Colors.green[700],
                              ),
                              onPressed: () => addToCart(product),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}

class CartScreen extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;

  CartScreen({required this.cartItems});

  @override
  Widget build(BuildContext context) {
    double total = cartItems.fold(
      0,
      (sum, item) => sum + double.parse(item['price'].toString()),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text("Your Cart", style: GoogleFonts.poppins()),
        backgroundColor: Colors.green[800],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child:
                  cartItems.isEmpty
                      ? Center(
                        child: Text(
                          "Cart is empty",
                          style: GoogleFonts.poppins(),
                        ),
                      )
                      : ListView.builder(
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final product = cartItems[index];
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading:
                                  product['image'] != null
                                      ? Image.network(
                                        "http://127.0.0.1:8000/images/${product['image']}",
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      )
                                      : Icon(Icons.image),
                              title: Text(
                                product['name'],
                                style: GoogleFonts.poppins(),
                              ),
                              subtitle: Text(
                                "₹${product['price']} | ${product['quantity']} kg",
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                            ),
                          );
                        },
                      ),
            ),
            Text(
              "Total: ₹${total.toStringAsFixed(2)}",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => CustomerOrderScreen(
                          cartItems: cartItems,
                        ), // ✅ PASS REAL CART
                  ),
                );
              },
              child: Text(
                "Place Order",
                style: GoogleFonts.poppins(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
