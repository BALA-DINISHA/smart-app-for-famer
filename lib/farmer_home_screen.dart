import 'package:flutter/material.dart';
import 'add_product_screen.dart';
import 'view_products_screen.dart';

class FarmerHomeScreen extends StatelessWidget {
  final String farmerName;

  const FarmerHomeScreen({super.key, this.farmerName = "👩‍🌾 Farmer"});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: Text("🌼 Welcome, $farmerName!"),
        backgroundColor: Colors.green[700],
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // 🧑‍🌾 Farmer Profile Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 6,
              color: Colors.green[100],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage('assets/logo.jpg'),
                    ),
                    SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          farmerName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Organic Grower",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green[900],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 25),

            // 🖼 Banner Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/martetswithorganic.jpg',
                height: 180,
                fit: BoxFit.cover,
              ),
            ),

            SizedBox(height: 30),

            // ➕ Add Product Button
            buildMainButton(
              context,
              icon: Icons.add_circle_outline,
              label: "Add Product",
              color: Colors.green[700]!,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddProductScreen()),
                );
              },
            ),

            SizedBox(height: 20),

            // 📋 View All Products
            buildMainButton(
              context,
              icon: Icons.view_list,
              label: "View All Products",
              color: Colors.green[600]!,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ViewProductsScreen()),
                );
              },
            ),

            SizedBox(height: 20),

            // 🔴 Logout
            buildMainButton(
              context,
              icon: Icons.logout,
              label: "Logout",
              color: Colors.redAccent,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            ElevatedButton(
  onPressed: () {
    Navigator.pushNamed(context, '/chatbot');
  },
  child: Text("Open AI Chatbot"),
),

          ],
        ),
      ),
    );
  }

  // 🔨 Custom reusable button
  Widget buildMainButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
        elevation: 5,
        shape: StadiumBorder(),
        shadowColor: color.withOpacity(0.4),
      ),
      
    );
  }
}
