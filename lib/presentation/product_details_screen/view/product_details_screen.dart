import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcl_task/core/resources/constant/style_manager.dart';

import '../../../core/resources/constant/color_manager.dart';
import '../../home/viewmodel/product_viewmodel.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(productProvider.notifier)
          .getProductDetails(widget.productId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final product = productState.productDetails;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Product Details',
          style: boldF20W700(
            color: isDark ? ColorManager.white : ColorManager.blackColor,
          ),
        ),
      ),
      body: productState.isLoading
          ? Center(
              child: CircularProgressIndicator(color: ColorManager.primary),
            )
          : productState.errorMessage != null
          ? errorView(productState.errorMessage!, isDark, theme)
          : product == null
          ? notFoundView(isDark, theme)
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// product image
                  productImageBanner(product, isDark, theme),

                  Transform.translate(
                    offset: Offset(0, -24.h),
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(28.r),
                          topRight: Radius.circular(28.r),
                        ),
                        border: isDark
                            ? Border.all(color: Colors.white.withAlpha(40))
                            : Border.all(color: Colors.grey.shade200),
                      ),
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Title
                          Text(
                            product.title,
                            style: boldF20W700(
                              color: isDark
                                  ? ColorManager.white
                                  : ColorManager.blackColor,
                            ),
                          ),
                          SizedBox(height: 14.h),

                          /// Price & Rating Section
                          priceRatingRow(product, isDark),
                          SizedBox(height: 18.h),

                          /// Tags
                          if (product.tags.isNotEmpty) ...[
                            tagsWrap(product, isDark),
                            SizedBox(height: 18.h),
                          ],

                          Divider(
                            color: isDark ? Colors.grey[800] : Colors.grey[200],
                            thickness: 1.2,
                          ),
                          SizedBox(height: 16.h),

                          /// Description Section
                          sectionTitle('Description'),
                          SizedBox(height: 8.h),
                          Text(
                            product.description,
                            style: regularF14W400(color: Colors.grey),
                          ),
                          SizedBox(height: 24.h),

                          /// Specifications Grid Box
                          sectionTitle('Specifications'),
                          SizedBox(height: 10.h),
                          specificationsBox(product, isDark, theme),
                          SizedBox(height: 24.h),

                          /// Customer Reviews Section
                          if (product.reviews.isNotEmpty) ...[
                            sectionTitle(
                              'Customer Reviews (${product.reviews.length})',
                            ),
                            SizedBox(height: 12.h),
                            reviewsList(product, isDark),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget productImageBanner(dynamic product, bool isDark, ThemeData theme) {
    return Stack(
      children: [
        Container(
          height: 310.h,
          width: double.infinity,
          color: isDark ? Colors.grey[900] : Colors.grey[100],
          child: Image.network(
            product.thumbnail,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Center(
              child: Icon(Icons.error_outline, size: 50.r, color: Colors.grey),
            ),
          ),
        ),
        // Category Badge
        Positioned(
          top: 16.h,
          left: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              product.category.toUpperCase(),
              style: semiBoldF14W600(
                color: Colors.white,
              ).copyWith(fontSize: 10.sp, letterSpacing: 0.5),
            ),
          ),
        ),
        // Discount Badge
        if (product.discountPercentage > 0)
          Positioned(
            top: 16.h,
            right: 16.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '${product.discountPercentage}% OFF',
                style: boldF20W700(
                  color: Colors.white,
                ).copyWith(fontSize: 11.sp),
              ),
            ),
          ),
      ],
    );
  }

  Widget priceRatingRow(dynamic product, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: boldF24W800(color: Colors.green),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: Colors.amber.withAlpha(50),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber[800], size: 18.r),
              SizedBox(width: 4.w),
              Text(
                product.rating.toString(),
                style: semiBoldF14W600(
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget tagsWrap(dynamic product, bool isDark) {
    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: product.tags
          .map<Widget>(
            (tag) => Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: ColorManager.primary.withAlpha(80),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                tag,
                style: semiBoldF14W600(color: ColorManager.primary),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: boldF20W700(
        color: Theme.of(context).brightness == Brightness.dark
            ? ColorManager.white
            : ColorManager.blackColor,
      ).copyWith(fontSize: 16.sp),
    );
  }

  Widget specificationsBox(dynamic product, bool isDark, ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.withOpacity(0.15),
        ),
      ),
      child: Column(
        children: [
          specRow('SKU', product.sku),
          specRow('Stock Left', '${product.stock} items'),
          specRow('Weight', '${product.weight}g'),
          specRow(
            'Dimensions',
            '${product.dimensions.width} x ${product.dimensions.height} x ${product.dimensions.depth} cm',
          ),
          specRow('Warranty', product.warrantyInformation),
          specRow('Shipping', product.shippingInformation),
        ],
      ),
    );
  }

  Widget specRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: regularF14W400(
              color: Colors.grey,
            ).copyWith(fontSize: 12.5.sp),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: semiBoldF14W600(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black87,
              ).copyWith(fontSize: 12.5.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget reviewsList(dynamic product, bool isDark) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: product.reviews.length,
      itemBuilder: (context, index) {
        final review = product.reviews[index];
        return Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(12.r),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.grey[50],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    review.reviewerName,
                    style: semiBoldF14W600(
                      color: isDark ? Colors.white : Colors.black87,
                    ).copyWith(fontSize: 13.sp),
                  ),
                  Row(
                    children: List.generate(
                      review.rating,
                      (index) => Icon(
                        Icons.star_rounded,
                        size: 14.r,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Text(
                review.comment,
                style: regularF14W400(
                  color: Colors.grey,
                ).copyWith(fontSize: 12.5.sp),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget errorView(String message, bool isDark, ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.r, color: Colors.red),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: regularF14W400(
                color: Colors.grey,
              ).copyWith(fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget notFoundView(bool isDark, ThemeData theme) {
    return Center(
      child: Text(
        'Product details not found',
        style: regularF14W400(color: Colors.grey).copyWith(fontSize: 14.sp),
      ),
    );
  }
}
