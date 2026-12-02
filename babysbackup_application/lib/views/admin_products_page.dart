import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../controllers/admin_controller.dart';
import '../controllers/product_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class AdminProductsPage extends StatelessWidget {
  const AdminProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pc = Get.find<ProductController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Products', style: TextStyle(fontWeight: FontWeight.bold))),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.pink,
        foregroundColor: Colors.white,
        onPressed: () => Get.to(() => const AddProductPage()),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: GradientBg(
        child: Obx(() => RefreshIndicator(
              onRefresh: pc.fetch,
              child: pc.products.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 140),
                      Center(child: Text('No products. Tap "Add product".')),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                      itemCount: pc.products.length,
                      itemBuilder: (_, i) {
                        final p = pc.products[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration:
                              BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(width: 72, height: 72, child: ProductImage(path: p.image, height: 72)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold, color: AppColors.text)),
                                    Text(p.category,
                                        style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                                    Text(money(p.price),
                                        style: const TextStyle(
                                            color: AppColors.pink, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.pink),
                                onPressed: () => Get.defaultDialog(
                                  title: 'Delete product?',
                                  middleText: 'Delete "${p.name}" from the shop?',
                                  textConfirm: 'Delete',
                                  textCancel: 'Cancel',
                                  confirmTextColor: Colors.white,
                                  buttonColor: AppColors.pink,
                                  onConfirm: () async {
                                    Get.back();
                                    await pc.delete(p.id);
                                    Get.find<AdminController>().fetchStats();
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            )),
      ),
    );
  }
}

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _desc = TextEditingController();
  String _category = 'Strollers';
  XFile? _image;
  bool _saving = false;

  static const categories = [
    'Strollers',
    'Bathing Stations',
    'Receiving Sets',
    'Car Seats',
    'Feeding Chairs',
    'Electric Cars',
  ];

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _image = img);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _price.text.trim().isEmpty || _desc.text.trim().isEmpty) {
      Get.snackbar('Oops', 'Fill in all the fields');
      return;
    }
    setState(() => _saving = true);
    final ok = await Get.find<ProductController>().add(
      name: _name.text.trim(),
      category: _category,
      price: _price.text.trim(),
      description: _desc.text.trim(),
      image: _image,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Get.find<AdminController>().fetchStats();
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              GestureDetector(
                onTap: _pick,
                child: Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.softPink, width: 2),
                  ),
                  child: _image == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, size: 44, color: AppColors.pink),
                            SizedBox(height: 6),
                            Text('Tap to choose a picture', style: TextStyle(color: AppColors.text)),
                          ],
                        )
                      : Center(child: Text('Selected: ${_image!.name}', style: const TextStyle(color: AppColors.text))),
                ),
              ),
              const SizedBox(height: 16),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Product name')),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Price (KES)'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _desc,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description and how it works'),
              ),
              const SizedBox(height: 22),
              PrimaryButton(text: 'Save product', loading: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
