import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/firebase/firebase_error_mapper.dart';
import 'package:flutter_application_1/features/shop/data/shop_repository.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('سجّل الدخول أولًا.')));
    final repository = ShopRepository();
    return Scaffold(
      appBar: AppBar(title: const Text('سلة التسوق')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: repository.watchCart(user.uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text(firebaseErrorMessage(snapshot.error!)));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final items = snapshot.data!;
          if (items.isEmpty) return const Center(child: Text('سلتك فارغة.'));
          final total = items.fold<double>(0, (sum, item) => sum + ((item['price'] as num?)?.toDouble() ?? 0) * ((item['quantity'] as num?)?.toInt() ?? 0));
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final quantity = (item['quantity'] as num?)?.toInt() ?? 1;
                    return Card(
                      child: ListTile(
                        title: Text(item['title'] as String? ?? ''),
                        subtitle: Text('\$${((item['price'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}'),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(onPressed: () => repository.setCartQuantity(userId: user.uid, productId: item['id'] as String, quantity: quantity - 1), icon: const Icon(Icons.remove_circle_outline)),
                          Text('$quantity'),
                          IconButton(onPressed: () => repository.setCartQuantity(userId: user.uid, productId: item['id'] as String, quantity: quantity + 1), icon: const Icon(Icons.add_circle_outline)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(child: Text('الإجمالي: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  ElevatedButton(onPressed: () => _checkout(context, repository, user.uid, items), child: const Text('تأكيد الطلب')),
                ]),
              )),
            ],
          );
        },
      ),
    );
  }

  Future<void> _checkout(BuildContext context, ShopRepository repository, String userId, List<Map<String, dynamic>> items) async {
    try {
      await repository.checkout(userId, items);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إنشاء طلبك.')));
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(firebaseErrorMessage(error))));
    }
  }
}
