import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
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
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

// Example: Adjust ratio based on screen type
    double childAspectRatio = screenWidth > 600
        ? 1.2 // Tablet / large screen look
        : 0.78; // Mobile look
    ScrollController scrollController = ScrollController();

    return GetBuilder<SplashController>(builder: (splashController) {
      bool isPharmacy = splashController.module != null &&
          splashController.module!.moduleType.toString() ==
              AppConstants.pharmacy;
      bool isFood = splashController.module != null &&
          splashController.module!.moduleType.toString() == AppConstants.food;

      return GetBuilder<CategoryController>(builder: (categoryController) {
        return (categoryController.categoryList != null &&
                categoryController.categoryList!.isEmpty)
            ? const SizedBox()
            : isPharmacy
                ? PharmacyCategoryView(categoryController: categoryController)
                : isFood
                    ? FoodCategoryView(categoryController: categoryController)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 2 * 100 + Dimensions.paddingSizeDefault * 3, // 2 rows height + spacing
                            child: categoryController.categoryList != null
                                ? GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: const EdgeInsets.only(
                                        left: Dimensions.paddingSizeSmall,
                                        top: Dimensions.paddingSizeDefault),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 5,
                                mainAxisSpacing: Dimensions.paddingSizeDefault,
                                crossAxisSpacing: Dimensions.paddingSizeSmall,
                                childAspectRatio: childAspectRatio,  // ✅ Works perfectly
                              ),

                              itemCount: categoryController
                                                .categoryList!.length >
                                            10
                                        ? 10
                                        : categoryController
                                            .categoryList!.length,
                                    itemBuilder: (context, index) {
                                      final category = categoryController
                                          .categoryList![index];
                                      return InkWell(
                                        onTap: () {
                                          int selectedIndex = -1;
                                          if (index == 9 && categoryController.categoryList!.length > 10) {
                                            Get.bottomSheet(
                                              StatefulBuilder(
                                                builder: (context, setState) {

                                                  return Container(
                                                    height: MediaQuery.of(context).size.height * 0.7, // 70% screen height
                                                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(context).cardColor,
                                                      borderRadius: const BorderRadius.only(
                                                        topLeft: Radius.circular(20),
                                                        topRight: Radius.circular(20),
                                                      ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'all_categories'.tr,
                                                          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                                                        ),
                                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                                        Expanded(
                                                          child: GridView.builder(
                                                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                              crossAxisCount: 4,
                                                              mainAxisSpacing: Dimensions.paddingSizeSmall,
                                                              crossAxisSpacing: Dimensions.paddingSizeSmall,
                                                              childAspectRatio: 0.8,
                                                            ),
                                                            itemCount: categoryController.categoryList!.length,
                                                            itemBuilder: (context, i) {
                                                              final cat = categoryController.categoryList![i];
                                                              bool isSelected = selectedIndex == i;

                                                              return InkWell(
                                                                onTap: () {
                                                                  setState(() {
                                                                    selectedIndex = i; // Update selected index
                                                                  });
                                                                  // Navigate to category screen
                                                                  Get.toNamed(
                                                                    RouteHelper.getCategoryItemRoute(cat.id, cat.name!),
                                                                  );
                                                                },
                                                                child: Container(
                                                                  alignment: Alignment.center,
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                                    border: Border.all(
                                                                      color: isSelected
                                                                          ? Colors.purple.shade400
                                                                          : Colors.transparent,
                                                                      width: 1,
                                                                    ),
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    children: [
                                                                      ClipRRect(
                                                                        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                                        child: CustomImage(
                                                                          image: cat.imageFullUrl ?? '',
                                                                          height: 60,
                                                                          width: 60,
                                                                          fit: BoxFit.cover,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                                                                      Text(
                                                                        cat.name ?? '',
                                                                        style: robotoMedium.copyWith(
                                                                          fontSize: 11,
                                                                          color: isSelected
                                                                              ? Theme.of(context).primaryColor
                                                                              : Theme.of(context).textTheme.bodyMedium!.color,
                                                                        ),
                                                                        maxLines: 2,
                                                                        overflow: TextOverflow.ellipsis,
                                                                        textAlign: TextAlign.center,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                              isScrollControlled: true,
                                            );

                                          } else {
                                            // 👇 Normal category tap
                                            Get.toNamed(
                                              RouteHelper.getCategoryItemRoute(category.id, category.name!),
                                            );
                                          }
                                        },
                                        child: SizedBox(
                                          width: 80,
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 60,
                                                width: 60,
                                                child: Stack(
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                      child: CustomImage(
                                                        image: '${category.imageFullUrl}',
                                                        height: 60,
                                                        width: 60,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    if (index == 9 && categoryController.categoryList!.length > 10)
                                                      Positioned.fill(
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                            gradient: LinearGradient(
                                                              begin: Alignment.topCenter,
                                                              end: Alignment.bottomCenter,
                                                              colors: [
                                                                Theme.of(context).primaryColor.withValues(alpha: 0.4),
                                                                Theme.of(context).primaryColor.withValues(alpha: 0.6),
                                                                Theme.of(context).primaryColor.withValues(alpha: 0.4),
                                                              ],
                                                            ),
                                                          ),
                                                          child: Center(
                                                            child: Text(
                                                              '+${categoryController.categoryList!.length - 10}',
                                                              style: robotoMedium.copyWith(
                                                                  fontSize: Dimensions.fontSizeExtraLarge,
                                                                  color: Theme.of(context).cardColor),
                                                              textAlign: TextAlign.center,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                                              Text(
                                                (index == 9 && categoryController.categoryList!.length > 10)
                                                    ? 'see_all'.tr
                                                    : category.name!,
                                                style: robotoMedium.copyWith(
                                                    fontSize: 11,
                                                    color: (index == 9 && categoryController.categoryList!.length > 10)
                                                        ? Theme.of(context).primaryColor
                                                        : Theme.of(context).textTheme.bodyMedium!.color),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );

                                    },
                                  )
                                : CategoryShimmer(categoryController: categoryController),
                          ),


                        ],
                      );
      });
    });
  }
}

class PharmacyCategoryView extends StatelessWidget {
  final CategoryController categoryController;
  const PharmacyCategoryView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 160,
        child: categoryController.categoryList != null
            ? ListView.builder(
                controller: scrollController,
                physics: const BouncingScrollPhysics(),
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(
                    left: Dimensions.paddingSizeDefault,
                    top: Dimensions.paddingSizeDefault),
                itemCount: categoryController.categoryList!.length > 10
                    ? 10
                    : categoryController.categoryList!.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(
                        bottom: Dimensions.paddingSizeDefault,
                        right: Dimensions.paddingSizeSmall,
                        top: Dimensions.paddingSizeDefault),
                    child: InkWell(
                      onTap: () {
                        if (index == 9 &&
                            categoryController.categoryList!.length > 10) {
                          Get.toNamed(RouteHelper.getCategoryRoute());
                        } else {
                          Get.toNamed(RouteHelper.getCategoryItemRoute(
                            categoryController.categoryList![index].id,
                            categoryController.categoryList![index].name!,
                          ));
                        }
                      },
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusSmall),
                      child: Container(
                        width: 70,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(100),
                              topRight: Radius.circular(100)),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Theme.of(context)
                                  .primaryColor
                                  .withValues(alpha: 0.3),
                              Theme.of(context)
                                  .cardColor
                                  .withValues(alpha: 0.3),
                            ],
                          ),
                        ),
                        child: Column(children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(100),
                                    topRight: Radius.circular(100)),
                                child: CustomImage(
                                  image:
                                      '${categoryController.categoryList![index].imageFullUrl}',
                                  height: 60,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              (index == 9 &&
                                      categoryController.categoryList!.length >
                                          10)
                                  ? Positioned(
                                      right: 0,
                                      left: 0,
                                      top: 0,
                                      bottom: 0,
                                      child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(100),
                                                    topRight:
                                                        Radius.circular(100)),
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.4),
                                                Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.6),
                                                Theme.of(context)
                                                    .primaryColor
                                                    .withValues(alpha: 0.4),
                                              ],
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '+${categoryController.categoryList!.length - 10}',
                                              style: robotoMedium.copyWith(
                                                  fontSize: Dimensions
                                                      .fontSizeExtraLarge,
                                                  color: Theme.of(context)
                                                      .cardColor),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          )),
                                    )
                                  : const SizedBox(),
                            ],
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          Expanded(
                              child: Text(
                            (index == 9 &&
                                    categoryController.categoryList!.length >
                                        10)
                                ? 'see_all'.tr
                                : categoryController.categoryList![index].name!,
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: (index == 9 &&
                                        categoryController
                                                .categoryList!.length >
                                            10)
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          )),
                        ]),
                      ),
                    ),
                  );
                },
              )
            : PharmacyCategoryShimmer(categoryController: categoryController),
      ),
    ]);
  }
}

class FoodCategoryView extends StatelessWidget {
  final CategoryController categoryController;
  const FoodCategoryView({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    return Stack(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 2 * 120,
          child: categoryController.categoryList != null
              ? GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: Dimensions.paddingSizeDefault,
                    crossAxisSpacing: Dimensions.paddingSizeExtraSmall,
                    childAspectRatio: 0.7, // height-width ratio adjust karo
                  ),
                  itemCount: categoryController.categoryList!.length > 10
                      ? 10
                      : categoryController.categoryList!.length,
                  itemBuilder: (context, index) {
                    final category = categoryController.categoryList![index];
                    final isSeeAll = index == 9 &&
                        categoryController.categoryList!.length > 10;

                    return InkWell(
                      onTap: () {
                        int selectedIndex = -1;
                        if (isSeeAll) {
                          Get.bottomSheet(
                            StatefulBuilder(
                              builder: (context, setState) {

                                return Container(
                                  height: MediaQuery.of(context).size.height * 0.6,
                                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(20),
                                      topRight: Radius.circular(20),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'all_categories'.tr,
                                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                                      ),
                                      const SizedBox(height: Dimensions.paddingSizeLarge),
                                      Expanded(
                                        child: GridView.builder(
                                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 4,
                                            mainAxisSpacing: Dimensions.paddingSizeSmall,
                                            crossAxisSpacing: Dimensions.paddingSizeSmall,
                                            childAspectRatio: 0.8,
                                          ),
                                          itemCount: categoryController.categoryList!.length,
                                          itemBuilder: (context, i) {
                                            final cat = categoryController.categoryList![i];
                                            bool isSelected = selectedIndex == i;

                                            return InkWell(
                                              onTap: () {
                                                setState(() {
                                                  selectedIndex = i; // update selected index on tap
                                                });
                                                print("skskdskdjsdkskdj....$selectedIndex");
                                                // navigate after tap
                                                Get.toNamed(
                                                  RouteHelper.getCategoryItemRoute(cat.id, cat.name!),
                                                );
                                              },
                                              child: Container(
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                  border: Border.all(
                                                    color: isSelected
                                                        ?Colors.purple.shade400
                                                        : Colors.transparent,
                                                    width: 1,
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                                                      child: CustomImage(
                                                        image: cat.imageFullUrl ?? '',
                                                        height: 60,
                                                        width: 60,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                                                    Text(
                                                      cat.name ?? '',
                                                      style: robotoMedium.copyWith(
                                                        fontSize: 11,
                                                        color: isSelected
                                                            ? Theme.of(context).primaryColor
                                                            : Theme.of(context).textTheme.bodyMedium!.color,
                                                      ),
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      textAlign: TextAlign.center,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            isScrollControlled: true,
                          );

                        } else {
                          // 👇 Normal category tap
                          Get.toNamed(
                            RouteHelper.getCategoryItemRoute(category.id, category.name ?? ''),
                          );
                        }
                      },

                      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.all(Radius.circular(10)),
                                child: Container(
                                  color: Colors.grey.shade100,
                                  child: CustomImage(
                                    image: category.imageFullUrl ?? '',
                                    height: 60,
                                    width: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              if (isSeeAll)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(10)),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Theme.of(context)
                                              .primaryColor
                                              .withValues(alpha: 0.4),
                                          Theme.of(context)
                                              .primaryColor
                                              .withValues(alpha: 0.6),
                                          Theme.of(context)
                                              .primaryColor
                                              .withValues(alpha: 0.4),
                                        ],
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '+${categoryController.categoryList!.length - 10}',
                                        style: robotoMedium.copyWith(
                                          fontSize:
                                              Dimensions.fontSizeExtraLarge,
                                          color: Theme.of(context).cardColor,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Text(
                              isSeeAll ? 'see_all'.tr : (category.name ?? ''),
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: isSeeAll
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )
              : FoodCategoryShimmer(categoryController: categoryController),
        ),
      ]),
    ]);
  }
}

class CategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const CategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: 10, // 2 rows * 5 columns
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5, // ek row me 5 shimmer boxes
        mainAxisSpacing: Dimensions.paddingSizeDefault,
        crossAxisSpacing: Dimensions.paddingSizeDefault,
        childAspectRatio: 0.5,
      ),
      itemBuilder: (context, index) {
        return Shimmer(
          duration: const Duration(seconds: 2),
          enabled: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Category image shimmer
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              // Category name shimmer
              Container(
                height: 10,
                width: 50,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FoodCategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const FoodCategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              bottom: Dimensions.paddingSizeDefault,
              left: Dimensions.paddingSizeDefault,
              top: Dimensions.paddingSizeDefault),
          child: SizedBox(
            width: 60,
            child: Column(children: [
              ClipOval(
                child: Shimmer(
                  child: Container(
                      height: 60,
                      width: double.infinity,
                      margin: const EdgeInsets.only(
                          bottom: Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).shadowColor,
                      )),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Expanded(
                child: Shimmer(
                  child: Container(
                    height: 10,
                    width: 50,
                    color: Theme.of(context).shadowColor,
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class PharmacyCategoryShimmer extends StatelessWidget {
  final CategoryController categoryController;
  const PharmacyCategoryShimmer({super.key, required this.categoryController});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      scrollDirection: Axis.horizontal,
      padding:
          const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
      itemCount: 8,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(
              bottom: Dimensions.paddingSizeDefault,
              left: Dimensions.paddingSizeDefault,
              top: Dimensions.paddingSizeDefault),
          child: Shimmer(
            duration: const Duration(seconds: 2),
            enabled: true,
            child: Container(
              width: 70,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(100),
                    topRight: Radius.circular(100)),
              ),
              child: Column(children: [
                Container(
                    height: 60,
                    width: double.infinity,
                    margin: const EdgeInsets.only(
                        bottom: Dimensions.paddingSizeSmall),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(100),
                          topRight: Radius.circular(100)),
                      color: Colors.grey[300],
                    )),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Container(
                    height: 10,
                    width: 50,
                    color: Colors.grey[300],
                  ),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
