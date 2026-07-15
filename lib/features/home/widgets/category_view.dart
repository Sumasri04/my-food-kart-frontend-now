import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/home/widgets/category_pop_up.dart';
import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:get/get.dart';

class CategoryView extends StatelessWidget {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(builder: (splashController) {
      bool isPharmacy = splashController.module != null && splashController.module!.moduleType.toString() == 'pharmacy';
      bool isFood = splashController.module != null && splashController.module!.moduleType.toString() == 'food';

      return GetBuilder<CategoryController>(builder: (categoryController) {
        return (categoryController.categoryList != null && categoryController.categoryList!.isEmpty)
            ? const SizedBox()
            : isPharmacy
            ? PharmacyCategoryView(categoryController: categoryController)
            : isFood
            ? FoodCategoryView(categoryController: categoryController)
            : DefaultCategoryView(categoryController: categoryController);
      });
    });
  }
}

// 🔥 DEFAULT CATEGORY VIEW WITH FILTERS
class DefaultCategoryView extends StatelessWidget {
  final CategoryController categoryController;
  const DefaultCategoryView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔥 FILTER BUTTONS ON TOP
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Row(
            children: [
              Text(
                'Filter:',
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              // All Button
              _buildFilterChip(context, categoryController, label: 'All', type: 'all'),
              const SizedBox(width: 8),

              // Veg Button
              _buildFilterChip(
                context,
                categoryController,
                label: 'Veg',
                type: 'veg',
                icon: Icons.circle,
                iconColor: Colors.green,
              ),
              const SizedBox(width: 8),

              // Non-Veg Button
              _buildFilterChip(
                context,
                categoryController,
                label: 'Non-Veg',
                type: 'non_veg',
                icon: Icons.circle,
                iconColor: Colors.red,
              ),
            ],
          ),
        ),

        // 🔥 SINGLE-LINE HORIZONTAL CAROUSEL
        SizedBox(
          height: 120,
          child: categoryController.categoryList != null
              ? ListView.builder(
            controller: scrollController,
            itemCount: categoryController.categoryList!.length,
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            physics: const BouncingScrollPhysics(),
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                child: InkWell(
                  onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                    categoryController.categoryList![index].id,
                    categoryController.categoryList![index].name!,
                  )),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: CustomImage(
                            image: '${categoryController.categoryList![index].imageFullUrl}',
                            height: 60,
                            width: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            categoryController.categoryList![index].name!,
                            style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          )
              : CategoryShimmer(categoryController: categoryController),
        ),
      ],
    );
  }

  // Filter Chip Widget
  Widget _buildFilterChip(
      BuildContext context,
      CategoryController categoryController, {
        required String label,
        required String type,
        IconData? icon,
        Color? iconColor,
      }) {
    final isSelected = categoryController.type == type;

    return InkWell(
      onTap: () {
        categoryController.setType(type);
        // You can add filtering logic here if needed
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).primaryColor
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).primaryColor
                : Theme.of(context).disabledColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 10, color: isSelected ? Colors.white : iconColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium!.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔥 PHARMACY CATEGORY VIEW WITH FILTERS
class PharmacyCategoryView extends StatelessWidget {
  final CategoryController categoryController;
  const PharmacyCategoryView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter Buttons
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Row(
            children: [
              Text('Filter:', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _buildFilterChip(context, categoryController, label: 'All', type: 'all'),
              const SizedBox(width: 8),
              _buildFilterChip(context, categoryController, label: 'Veg', type: 'veg', icon: Icons.circle, iconColor: Colors.green),
              const SizedBox(width: 8),
              _buildFilterChip(context, categoryController, label: 'Non-Veg', type: 'non_veg', icon: Icons.circle, iconColor: Colors.red),
            ],
          ),
        ),

        // Horizontal Carousel
        SizedBox(
          height: 140,
          child: categoryController.categoryList != null
              ? ListView.builder(
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            itemCount: categoryController.categoryList!.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                child: InkWell(
                  onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                    categoryController.categoryList![index].id,
                    categoryController.categoryList![index].name!,
                  )),
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                  child: Container(
                    width: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Theme.of(context).primaryColor.withValues(alpha: 0.1),
                          Theme.of(context).cardColor,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: CustomImage(
                            image: '${categoryController.categoryList![index].imageFullUrl}',
                            height: 70, width: 70, fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            categoryController.categoryList![index].name!,
                            style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          )
              : CategoryShimmer(categoryController: categoryController),
        ),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, CategoryController categoryController, {required String label, required String type, IconData? icon, Color? iconColor}) {
    final isSelected = categoryController.type == type;
    return InkWell(
      onTap: () => categoryController.setType(type),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 10, color: isSelected ? Colors.white : iconColor), const SizedBox(width: 4)],
            Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium!.color)),
          ],
        ),
      ),
    );
  }
}

// 🔥 FOOD CATEGORY VIEW WITH FILTERS
class FoodCategoryView extends StatelessWidget {
  final CategoryController categoryController;
  const FoodCategoryView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filter Buttons
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Row(
            children: [
              Text('Filter:', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              _buildFilterChip(context, categoryController, label: 'All', type: 'all'),
              const SizedBox(width: 8),
              _buildFilterChip(context, categoryController, label: 'Veg', type: 'veg', icon: Icons.circle, iconColor: Colors.green),
              const SizedBox(width: 8),
              _buildFilterChip(context, categoryController, label: 'Non-Veg', type: 'non_veg', icon: Icons.circle, iconColor: Colors.red),
            ],
          ),
        ),

        // Horizontal Carousel
        SizedBox(
          height: 120,
          child: categoryController.categoryList != null
              ? ListView.builder(
            controller: scrollController,
            physics: const BouncingScrollPhysics(),
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault,
              vertical: Dimensions.paddingSizeSmall,
            ),
            itemCount: categoryController.categoryList!.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
                child: InkWell(
                  onTap: () => Get.toNamed(RouteHelper.getCategoryItemRoute(
                    categoryController.categoryList![index].id,
                    categoryController.categoryList![index].name!,
                  )),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(40),
                          child: CustomImage(
                            image: '${categoryController.categoryList![index].imageFullUrl}',
                            height: 60, width: 60, fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            categoryController.categoryList![index].name!,
                            style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          )
              : CategoryShimmer(categoryController: categoryController),
        ),
      ],
    );
  }

  Widget _buildFilterChip(BuildContext context, CategoryController categoryController, {required String label, required String type, IconData? icon, Color? iconColor}) {
    final isSelected = categoryController.type == type;
    return InkWell(
      onTap: () => categoryController.setType(type),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.5), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 10, color: isSelected ? Colors.white : iconColor), const SizedBox(width: 4)],
            Text(label, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium!.color)),
          ],
        ),
      ),
    );
  }
}

// SHIMMER LOADER
class CategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const CategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 8,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      physics: const BouncingScrollPhysics(),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
          child: Shimmer(
            duration: const Duration(seconds: 2),
            enabled: categoryController.categoryList == null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 60, width: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
                const SizedBox(height: 8),
                Container(height: 10, width: 60, color: Colors.grey[300]),
              ],
            ),
          ),
        );
      },
    );
  }
}
