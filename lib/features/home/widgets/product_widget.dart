
import 'package:flutter/material.dart';

class ProductModel {
  final String title;
  final String price;
  final String imagePath;

  const ProductModel({
    required this.title,
    required this.price,
    required this.imagePath,
  });
}
class ProductGridWidget extends StatelessWidget {
  const ProductGridWidget({super.key});

  final List<ProductModel> products = const [
    ProductModel(
      title: 'Pro Soccer Ball',
      price: '\$29.99',
      imagePath: 'assets/images/soccer_ball.jpeg',
    ),
    ProductModel(
      title: 'Runner X1',
      price: '\$89.99',
      imagePath: 'assets/images/running_shoes.jpeg',
    ),
    ProductModel(
      title: 'Classic Jersey',
      price: '\$45.00',
      imagePath: 'assets/images/classic_jersey.jpeg',
    ),
    ProductModel(
      title: 'Gym Duffle Bag',
      price: '\$35.50',
      imagePath: 'assets/images/gym_bag.jpeg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 700
                ? 3
                : 2;
        final itemWidth =
            (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;
        final itemHeight = (itemWidth * 1.35).clamp(250.0, 340.0);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: itemHeight,
          ),
          itemBuilder: (context, index) => ProductCardWidget(
            product: products[index],
          ),
        );
      },
    );
  }
}
class ProductCardWidget extends StatelessWidget {
  const ProductCardWidget({
    super.key,
    required this.product,
  });

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Image.asset(
                    product.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade100,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 50,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 18,
                    child: Icon(
                      Icons.favorite_border,
                      color: Colors.orange.shade800,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Product Information
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Product Title
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Product Price
                  Text(
                    product.price,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange.shade800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Add To Cart Button
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xfff0f4fd),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: Color(0xff1d5ce5),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Add',
                            style: TextStyle(
                              color: Color(0xff1d5ce5),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
            ),
          ),
        ],
      ),
    );
  }
}

