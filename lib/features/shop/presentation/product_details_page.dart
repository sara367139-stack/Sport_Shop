import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/firebase/firebase_error_mapper.dart';
import 'package:flutter_application_1/features/shop/data/shop_repository.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.product});

  final ShopProduct product;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final repository = ShopRepository();
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _ProductImage(product: product, height: 300),
            ),
            const SizedBox(height: 20),
            Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
            if (product.category != null) ...[
              const SizedBox(height: 8),
              Chip(label: Text(product.category!)),
            ],
            const SizedBox(height: 16),
            Text(product.description?.isNotEmpty == true
                ? product.description!
                : 'منتج رياضي عالي الجودة مناسب لتدريباتك اليومية.'),
            const SizedBox(height: 28),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: user == null
                      ? null
                      : () => _run(context, () => repository.setFavorite(
                            userId: user.uid,
                            product: product,
                            isFavorite: true,
                          )),
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('مفضلة'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: user == null
                        ? null
                        : () => _run(context, () => repository.addToCart(
                              userId: user.uid,
                              product: product,
                            )),
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('أضف للسلة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحفظ بنجاح.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(firebaseErrorMessage(error))));
      }
    }
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.product, required this.height});
  final ShopProduct product;
  final double height;

  @override
  Widget build(BuildContext context) {
    final image = product.imageUrl;
    final fallback = Container(
      height: height,
      color: Colors.grey.shade200,
      child: const Icon(Icons.image_not_supported_outlined, size: 52),
    );
    if (image.startsWith('assets/')) {
      return Image.asset(image, height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
    }
    return Image.network(image, height: height, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
  }
}
