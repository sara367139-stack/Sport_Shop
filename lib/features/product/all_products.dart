import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/firebase/firebase_error_mapper.dart';
import 'package:flutter_application_1/features/shop/data/shop_repository.dart';
import 'package:flutter_application_1/features/shop/presentation/cart_page.dart';
import 'package:flutter_application_1/features/shop/presentation/favorites_page.dart';
import 'package:flutter_application_1/features/shop/presentation/product_details_page.dart';

const _fallbackProducts = <ShopProduct>[
  ShopProduct(id: 'soccer-ball', title: 'Pro Soccer Ball', description: 'FIFA approved match ball', price: 29.99, imageUrl: 'assets/images/soccer_ball.jpeg', category: 'Balls'),
  ShopProduct(id: 'running-shoes', title: 'Running Shoes', description: 'Lightweight running shoes', price: 89.99, imageUrl: 'assets/images/running_shoes.jpeg', category: 'Shoes'),
  ShopProduct(id: 'classic-jersey', title: 'Classic Jersey', description: 'Breathable basketball jersey', price: 45, imageUrl: 'assets/images/classic_jersey.jpeg', category: 'Jerseys'),
  ShopProduct(id: 'gym-bag', title: 'Gym Duffle Bag', description: 'Water-resistant training bag', price: 35.50, imageUrl: 'assets/images/gym_bag.jpeg', category: 'Accessories'),
  ShopProduct(id: 'tennis-racket', title: 'Pro Tennis Racket', description: 'Carbon fiber tennis racket', price: 120, imageUrl: 'assets/images/tennis_racket.jpeg', category: 'Accessories'),
  ShopProduct(id: 'yoga-mat', title: 'Yoga Mat', description: 'Non-slip eco friendly mat', price: 22, imageUrl: 'assets/images/yoga_mat.jpeg', category: 'Accessories'),
];

class AllProducts extends StatelessWidget {
  const AllProducts({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ShopRepository();
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Products'),
        actions: [
          IconButton(icon: const Icon(Icons.favorite_border), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesPage()))),
          IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()))),
        ],
      ),
      body: StreamBuilder<List<ShopProduct>>(
        stream: repository.watchProducts(),
        builder: (context, snapshot) {
          final products = snapshot.hasData && snapshot.data!.isNotEmpty ? snapshot.data! : _fallbackProducts;
          return Column(children: [
            if (snapshot.hasError) Padding(padding: const EdgeInsets.all(8), child: Text('يتم عرض المنتجات المحلية مؤقتًا: ${firebaseErrorMessage(snapshot.error!)}')),
            Expanded(child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) => _ProductTile(product: products[index]),
            )),
          ]);
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final ShopProduct product;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(borderRadius: BorderRadius.circular(12), child: _image()),
        title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.description?.isNotEmpty == true)
              Text(product.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.deepOrange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_shopping_cart),
          onPressed: user == null ? null : () => _addToCart(context, user.uid),
        ),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailsPage(product: product))),
      ),
    );
  }

  Widget _image() => product.imageUrl.startsWith('assets/')
      ? Image.asset(product.imageUrl, width: 88, height: 88, fit: BoxFit.cover)
      : Image.network(product.imageUrl, width: 88, height: 88, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 88, height: 88, child: Icon(Icons.image_not_supported_outlined)));

  Future<void> _addToCart(BuildContext context, String userId) async {
    try {
      await ShopRepository().addToCart(userId: userId, product: product);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت الإضافة إلى السلة.')));
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(firebaseErrorMessage(error))));
    }
  }
}
