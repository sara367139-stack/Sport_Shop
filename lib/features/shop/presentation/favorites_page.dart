import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/firebase/firebase_error_mapper.dart';
import 'package:flutter_application_1/features/shop/data/shop_repository.dart';
import 'package:flutter_application_1/features/shop/presentation/product_details_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('سجّل الدخول أولًا.')));
    final repository = ShopRepository();
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: StreamBuilder<List<ShopProduct>>(
        stream: repository.watchFavorites(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(firebaseErrorMessage(snapshot.error!)));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final products = snapshot.data!;
          if (products.isEmpty) return const Center(child: Text('لا توجد منتجات مفضلة بعد.'));
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                tileColor: Colors.white,
                title: Text(product.title),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                leading: const Icon(Icons.favorite, color: Colors.redAccent),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => repository.setFavorite(userId: user.uid, product: product, isFavorite: false),
                ),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailsPage(product: product))),
              );
            },
          );
        },
      ),
    );
  }
}
