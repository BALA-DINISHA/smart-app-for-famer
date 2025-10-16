import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  
  File? _selectedFile;
  Uint8List? _webImage;

  Future<void> pickFile() async {
    print("PickFile tapped ✅");

    final result = await FilePicker.platform.pickFiles(type: FileType.image);

    if (result != null) {
      if (kIsWeb) {
        setState(() {
          _webImage = result.files.first.bytes;
        });
        print("Image picked (Web)");
      } else {
        setState(() {
          _selectedFile = File(result.files.single.path!);
        });
        print("Image picked: ${_selectedFile!.path}");
      }
    } else {
      print("No image selected ❌");
    }
  }

void submitProduct() async {
  final name = _nameController.text;
  final price = _priceController.text;
  final quantity = _quantityController.text;

  if (!kIsWeb && _selectedFile == null || kIsWeb && _webImage == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please upload an image")),
    );
    return;
  }

  var uri = Uri.parse("http://127.0.0.1:8000/upload-product/");
  var request = http.MultipartRequest('POST', uri);
  request.fields['name'] = name;
  request.fields['price'] = price;
  request.fields['quantity'] = quantity;
  request.fields['farmer_username'] = "demo123"; // ✅ Use actual logged-in username

  if (kIsWeb) {
    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        _webImage!,
        filename: 'upload.png',
        contentType: MediaType('image', 'png'),
      ),
    );
  } else {
    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        _selectedFile!.path,
        contentType: MediaType('image', 'jpeg'),
      ),
    );
  }

  var response = await request.send();
  if (response.statusCode == 200) {
    print("✅ Upload success");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Product uploaded successfully")),
    );
  } else {
    print("❌ Upload failed: ${response.statusCode}");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Upload failed: ${response.statusCode}")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📦 Add Product"),
        backgroundColor: Colors.green[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: pickFile,
              icon: const Icon(Icons.upload_file),
              label: const Text("Browse and Upload Image"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
              ),
            ),
            const SizedBox(height: 20),
            if (kIsWeb && _webImage != null)
              Image.memory(_webImage!, height: 180)
            else if (_selectedFile != null)
              Image.file(_selectedFile!, height: 180),

            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price (₹)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: "Quantity (kg)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: submitProduct,
              child: const Text("Submit Product"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[800],
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 15,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: pickFile,
        child: const Icon(Icons.upload),
      ),
    );
  }
}
