import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:project_demo/model/product_model.dart';
import 'package:project_demo/viewmodel/image_view_model.dart';
import 'package:project_demo/viewmodel/product_view_model.dart';

class AddProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddProductScreen({super.key, this.product});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;

  // Image picker
  final ImagePicker picker = ImagePicker();

  File? selectedImage;
  String existingImageUrl = '';

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.product?.name ?? '');
    descriptionController =
        TextEditingController(text: widget.product?.description ?? '');
    priceController = TextEditingController(
      text: widget.product != null ? widget.product!.price.toString() : '',
    );
    existingImageUrl = widget.product?.imageUrl ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    super.dispose();
  }

  // PICK IMAGE FROM GALLERY
  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to select image: $e'),
        ),
      );
    }
  }

  // REMOVE SELECTED IMAGE
  void removeImage() {
    setState(() {
      selectedImage = null;
      existingImageUrl = '';
    });
  }

  // SAVE OR UPDATE PRODUCT
  Future<void> saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final productVM = context.read<ProductViewModel>();
    final imageVM = context.read<ImageViewModel>();

    String imageUrl = existingImageUrl;

    // Upload newly selected image to Cloudinary
    if (selectedImage != null) {
      final uploadedUrl = await imageVM.uploadImage(selectedImage!.path);

      if (!mounted) return;

      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              imageVM.error ?? 'Failed to upload image to Cloudinary',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      imageUrl = uploadedUrl;
    }

    final product = ProductModel(
      id: widget.product?.id ?? '',
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      price: double.parse(priceController.text.trim()),
      imageUrl: imageUrl,
    );

    final success = isEditing
        ? await productVM.editProduct(product)
        : await productVM.addProduct(product);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Product updated successfully!'
                : 'Product added successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            productVM.error ??
                (isEditing
                    ? 'Failed to update product'
                    : 'Failed to add product'),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildImagePreview() {
    if (selectedImage != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          selectedImage!,
          width: double.infinity,
          height: 180,
          fit: BoxFit.cover,
        ),
      );
    }

    if (existingImageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: existingImageUrl.startsWith('http')
            ? CachedNetworkImage(
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                imageUrl: existingImageUrl,
                placeholder: (context, url) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              )
            : Image.file(
                File(existingImageUrl),
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _emptyImagePlaceholder();
                },
              ),
      );
    }

    return _emptyImagePlaceholder();
  }

  Widget _emptyImagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate_outlined,
          size: 45,
          color: Colors.grey,
        ),
        SizedBox(height: 10),
        Text(
          'Tap to select product image',
          style: TextStyle(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
      ),
      body: Consumer2<ProductViewModel, ImageViewModel>(
        builder: (context, productVM, imageVM, child) {
          final isBusy = productVM.loading || imageVM.loading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Product Details',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isEditing
                        ? 'Update the details of your product.'
                        : 'Enter the details of your new product.',
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 25),

                  // PRODUCT IMAGE
                  const Text(
                    'Product Image',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: isBusy ? null : pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey.shade400,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _buildImagePreview(),
                    ),
                  ),

                  if (selectedImage != null || existingImageUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: isBusy ? null : removeImage,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Remove Image',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // PRODUCT NAME
                  const Text(
                    'Product Name',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      hintText: 'Enter product name',
                      prefixIcon: Icon(
                        Icons.shopping_bag_outlined,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter product name';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // DESCRIPTION
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextFormField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Enter product description',
                      prefixIcon: Icon(
                        Icons.description_outlined,
                      ),
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter description';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // PRICE
                  const Text(
                    'Price',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextFormField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter product price',
                      prefixIcon: Icon(Icons.currency_rupee),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter price';
                      }

                      final price = double.tryParse(value.trim());

                      if (price == null || price < 0) {
                        return 'Please enter a valid price';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isBusy ? null : saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                      ),
                      child: isBusy
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : Text(
                              isEditing ? 'Update Product' : 'Save Product',
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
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
