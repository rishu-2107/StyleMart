import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddProductScreen extends StatefulWidget {
  final ScrollController scrollController;

  const AddProductScreen({super.key, required this.scrollController});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _detailsController = TextEditingController();
  final _priceController = TextEditingController();

  File? _selectedImage;
  bool _isSubmitting = false;

  final ImagePicker _picker = ImagePicker();
  final String cloudName = 'dgp3m1fei';
  final String uploadPreset = 'rishu__2107';

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      debugPrint('Image pick error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to pick image')),
      );
    }
  }

  Future<String?> _uploadImageToCloudinary(File imageFile) async {
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

      var request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(responseBody);
        return data['secure_url']; // Cloudinary image URL
      } else {
        debugPrint('Cloudinary upload failed: $responseBody');
        return null;
      }
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }

  Future<void> _submitProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image')));
      return;
    }

    setState(() => _isSubmitting = true);

    // 1. Upload image to Cloudinary
    final imageUrl = await _uploadImageToCloudinary(_selectedImage!);

    if (imageUrl == null) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image upload failed')));
      return;
    }

    // 2. Save product data with Cloudinary URL in Firebase Realtime Database
    final user = FirebaseAuth.instance.currentUser;
    final productId = DateTime.now().millisecondsSinceEpoch.toString();

    final ref = FirebaseDatabase.instance.ref().child('products').child(productId);

    await ref.set({
      'name': _nameController.text.trim(),
      'details': _detailsController.text.trim(),
      'price': double.tryParse(_priceController.text.trim()) ?? 0,
      'image': imageUrl,
      'ownerId': user?.uid ?? 'anonymous',
    });


    setState(() {
      _isSubmitting = false;
      _selectedImage = null;
    });
    _formKey.currentState!.reset();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product added successfully')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const Text(
              "Add New Product",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
            ),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: _pickImage,
              child: _selectedImage == null
                  ? Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.deepPurple, width: 2),
                ),
                child: const Center(
                  child: Icon(Icons.add_a_photo, size: 50, color: Colors.deepPurple),
                ),
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _selectedImage!,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_important),
              ),
              validator: (val) => val == null || val.isEmpty ? 'Enter product name' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _detailsController,
              decoration: const InputDecoration(
                labelText: 'Details',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.details),
              ),
              maxLines: 3,
              validator: (val) => val == null || val.isEmpty ? 'Enter product details' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Price (₹)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
              keyboardType: TextInputType.number,
              validator: (val) => val == null || val.isEmpty ? 'Enter price' : null,
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Add Product', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
