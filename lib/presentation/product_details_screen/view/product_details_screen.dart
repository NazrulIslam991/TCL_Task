// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// import '../../home/viewmodel/product_viewmodel.dart';
//
// class ProductDetailsScreen extends ConsumerWidget {
//   final int productId;
//
//   const ProductDetailsScreen({super.key, required this.productId});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final productDetailsAsync = ref.watch(productDetailsProvider(productId));
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Product Details')),
//       body: productDetailsAsync.when(
//         data: (product) => Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Center(
//                 child: Image.network(
//                   product.thumbnail,
//                   height: 200,
//                   fit: BoxFit.cover,
//                   errorBuilder: (context, error, stackTrace) =>
//                       const Icon(Icons.error, size: 100),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 product.title,
//                 style: const TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 '\$${product.price.toStringAsFixed(2)}',
//                 style: const TextStyle(
//                   fontSize: 18,
//                   color: Colors.green,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               const Text(
//                 'Description',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 product.description,
//                 style: const TextStyle(fontSize: 14, color: Colors.grey),
//               ),
//             ],
//           ),
//         ),
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, stack) => Center(child: Text('Error: $error')),
//       ),
//     );
//   }
// }
