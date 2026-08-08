import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tcl_task/core/resources/constant/color_manager.dart';
import 'package:tcl_task/core/resources/constant/style_manager.dart';

import '../../widgets/product_card_widget.dart';
import '../viewmodel/product_viewmodel.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(productProvider.notifier).getProducts(isRefresh: true),
    );

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 250) {
      ref.read(productProvider.notifier).getProducts();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productState = ref.watch(productProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Products',
          style: boldF20W700(
            color: isDark ? ColorManager.white : ColorManager.blackColor,
          ),
        ),

        /// search section
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(72.h),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
            child: searchFieldWidget(theme, isDark),
          ),
        ),
      ),

      /// body section
      body: RefreshIndicator(
        color: theme.colorScheme.secondary,
        backgroundColor: isDark ? ColorManager.black300 : Colors.white,
        onRefresh: () async {
          _searchController.clear();
          await ref.read(productProvider.notifier).getProducts(isRefresh: true);
          if (mounted) {
            setState(() {});
          }
        },
        child: productState.isLoading && productState.products.isEmpty
            /// Loading State
            ? Center(
                child: CircularProgressIndicator(color: ColorManager.primary),
              )
            : productState.errorMessage != null && productState.products.isEmpty
            /// 2. Error State
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.65,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(30.r),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 90.r,
                              width: 90.r,
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withAlpha(10),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.cloud_off_rounded,
                                size: 42.r,
                                color: Colors.redAccent,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              'Something went wrong',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              productState.errorMessage!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton.icon(
                              onPressed: () {
                                ref
                                    .read(productProvider.notifier)
                                    .getProducts(isRefresh: true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorManager.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 12.h,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              icon: Icon(Icons.refresh_rounded, size: 19.r),
                              label: const Text(
                                'Try Again',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : productState.products.isEmpty
            /// Empty State
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.65,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(30.r),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 100.r,
                              width: 100.r,
                              decoration: BoxDecoration(
                                color: ColorManager.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.search_off_rounded,
                                size: 48.r,
                                color: ColorManager.primary,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              'No products found',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Try searching with a different keyword.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark
                                    ? Colors.grey[500]
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            /// Success State
            : ListView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 30.h),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Popular Products',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${productState.products.length} products available',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? Colors.grey[500]
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 7.h,
                        ),
                        decoration: BoxDecoration(
                          color: ColorManager.primary.withAlpha(50),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.tune_rounded,
                              size: 16.r,
                              color: ColorManager.primary,
                            ),
                            SizedBox(width: 5.w),
                            Text(
                              'Filter',
                              style: TextStyle(
                                color: ColorManager.primary,
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),

                  /// Product grid view builder
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: productState.products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14.w,
                      mainAxisSpacing: 16.h,
                      childAspectRatio: 0.68,
                    ),
                    itemBuilder: (context, index) {
                      final product = productState.products[index];

                      return productCardWidget(theme, isDark, context, product);
                    },
                  ),
                  if (productState.isLoadMore)
                    Padding(
                      padding: EdgeInsets.only(top: 25.h, bottom: 10.h),
                      child: Center(
                        child: Container(
                          height: 40.r,
                          width: 40.r,
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(20),
                                blurRadius: 10.r,
                              ),
                            ],
                          ),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: ColorManager.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  /// ************************* search bar ********************************
  Widget searchFieldWidget(ThemeData theme, bool isDark) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16.r),
        border: isDark
            ? Border.all(color: Colors.white.withAlpha(40))
            : Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          style: regularF14W400(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Search products...',
            hintStyle: regularF14W400(
              color: isDark ? Colors.grey[500]! : Colors.grey[400]!,
            ),
            prefixIcon: Padding(
              padding: EdgeInsets.only(left: 14.w, right: 8.w),
              child: Icon(
                Icons.search_rounded,
                size: 22.r,
                color: isDark ? Colors.grey[400] : Colors.grey[500],
              ),
            ),
            prefixIconConstraints: BoxConstraints(minWidth: 46.w),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    splashRadius: 20.r,
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                      ref
                          .read(productProvider.notifier)
                          .getProducts(isRefresh: true);
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18.r,
                      color: isDark ? Colors.grey[400] : Colors.grey[500],
                    ),
                  )
                : null,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 14.h,
            ),
          ),
          onChanged: (_) {
            setState(() {});
          },
          onSubmitted: (query) {
            ref.read(productProvider.notifier).searchProducts(query.trim());
          },
        ),
      ),
    );
  }
}
