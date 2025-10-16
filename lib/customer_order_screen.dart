import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CustomerOrderScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  CustomerOrderScreen({required this.cartItems});

  @override
  _CustomerOrderScreenState createState() => _CustomerOrderScreenState();
}

class _CustomerOrderScreenState extends State<CustomerOrderScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();

  bool _isPlacingOrder = false;

  double get total => widget.cartItems.fold(
    0,
    (sum, item) => sum + double.parse(item['price'].toString()),
  );

  Future<void> placeOrder() async {
    setState(() => _isPlacingOrder = true);

    final order = {
      "customer_name": _nameController.text,
      "address": _addressController.text,
      "phone": _phoneController.text,
      "location": _locationController.text,
      "items": widget.cartItems,
      "total_amount": total,
    };

    final response = await http.post(
      Uri.parse("http://127.0.0.1:8000/place-order/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(order),
    );

    setState(() => _isPlacingOrder = false);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("✅ Order ID: ${data['order_id']}")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Order failed")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Place Your Order", style: GoogleFonts.poppins()),
        backgroundColor: Colors.green[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Your Name"),
            ),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(labelText: "Address"),
            ),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: "Phone Number"),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: _locationController,
              decoration: InputDecoration(labelText: "Nearby Location (Area)"),
            ),
            SizedBox(height: 20),
            Text("🛒 Cart Summary", style: GoogleFonts.poppins(fontSize: 18)),
            ...widget.cartItems.map(
              (item) => ListTile(
                title: Text(item['name']),
                subtitle: Text("₹${item['price']} | ${item['quantity']} kg"),
              ),
            ),
            Divider(),
            Text(
              "Total: ₹${total.toStringAsFixed(2)}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isPlacingOrder ? null : placeOrder,
              child:
                  _isPlacingOrder
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text("Place Order"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
