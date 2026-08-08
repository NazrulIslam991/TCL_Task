import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/resources/constant/color_manager.dart';
import '../../core/resources/constant/style_manager.dart';
import '../../core/routes/route_name.dart';
import '../../data/models/product_model.dart';

Widget productCardWidget(
  ThemeData theme,
  bool isDark,
  BuildContext context,
  ProductModel product,
) {
  return Container(
    decoration: BoxDecoration(
      color: theme.colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(20.r),
      border: isDark
          ? Border.all(color: Colors.white.withAlpha(40))
          : Border.all(color: Colors.grey.shade200),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(isDark ? 38 : 45),
          blurRadius: 16.r,
          offset: Offset(0, 7.h),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        splashColor: ColorManager.primary.withAlpha(20),
        onTap: () {
          Navigator.pushNamed(
            context,
            RouteName.productDetailsScreen,
            arguments: product.id,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF22242B)
                      : const Color(0xFF22242B).withAlpha(40),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20.r),
                  ),
                  child: Image.network(
                    product.thumbnail,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 38.r,
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      return Center(
                        child: SizedBox(
                          height: 24.r,
                          width: 24.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ColorManager.primary,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: EdgeInsets.fromLTRB(12.w, 11.h, 12.w, 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: boldF16W700(
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      product.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: regularF12W400(
                        color: isDark ? Colors.grey[500]! : Colors.grey[500]!,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16.r,
                          color: const Color(0xFFFFB800),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          '4.8',
                          style: semiBoldF14W600(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '(120)',
                          style: regularF12W400(
                            color: isDark
                                ? Colors.grey[600]!
                                : Colors.grey[500]!,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 7.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: boldF18W700(color: ColorManager.primary),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        InkWell(
                          borderRadius: BorderRadius.circular(10.r),
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              RouteName.productDetailsScreen,
                              arguments: product.id,
                            );
                          },
                          child: Container(
                            height: 34.r,
                            width: 34.r,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  ColorManager.primary,
                                  ColorManager.secondaryColor,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                              boxShadow: [
                                BoxShadow(
                                  color: ColorManager.primary.withAlpha(64),
                                  blurRadius: 8.r,
                                  offset: Offset(0, 4.h),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 20.r,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
