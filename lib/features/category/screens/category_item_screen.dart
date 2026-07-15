import 'package:flutter/foundation.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/cart_widget.dart';
import 'package:sixam_mart/common/widgets/item_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/web_menu_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryItemScreen extends StatefulWidget {
  final String? categoryID;
  final String categoryName;
  const CategoryItemScreen({super.key, required this.categoryID, required this.categoryName});

  @override
  CategoryItemScreenState createState() => CategoryItemScreenState();
}

class CategoryItemScreenState extends State<CategoryItemScreen> with TickerProviderStateMixin {
  final ScrollController scrollController = ScrollController();
  final ScrollController storeScrollController = ScrollController();
  TabController? _tabController;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);
    Get.find<CategoryController>().getSubCategoryList(widget.categoryID);

    // 🔥 Initialize with 'all' type to show all items
    Get.find<CategoryController>().getCategoryStoreList(
      widget.categoryID, 1, 'all', false,
    );

    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent
          && Get.find<CategoryController>().categoryItemList != null
          && !Get.find<CategoryController>().isLoading) {
        int pageSize = (Get.find<CategoryController>().pageSize! / 10).ceil();
        if (Get.find<CategoryController>().offset < pageSize) {
          if (kDebugMode) {
            print('end of the page');
          }
          Get.find<CategoryController>().showBottomLoader();
          Get.find<CategoryController>().getCategoryItemList(
            Get.find<CategoryController>().subCategoryIndex == 0 ? widget.categoryID
                : Get.find<CategoryController>().subCategoryList![Get.find<CategoryController>().subCategoryIndex].id.toString(),
            Get.find<CategoryController>().offset+1, Get.find<CategoryController>().type, false,
          );
        }
      }
    });

    storeScrollController.addListener(() {
      if (storeScrollController.position.pixels == storeScrollController.position.maxScrollExtent
          && Get.find<CategoryController>().categoryStoreList != null
          && !Get.find<CategoryController>().isLoading) {
        int pageSize = (Get.find<CategoryController>().restPageSize! / 10).ceil();
        if (Get.find<CategoryController>().offset < pageSize) {
          if (kDebugMode) {
            print('end of the page');
          }
          Get.find<CategoryController>().showBottomLoader();
          Get.find<CategoryController>().getCategoryStoreList(
            Get.find<CategoryController>().subCategoryIndex == 0 ? widget.categoryID
                : Get.find<CategoryController>().subCategoryList![Get.find<CategoryController>().subCategoryIndex].id.toString(),
            Get.find<CategoryController>().offset+1, Get.find<CategoryController>().type, false,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    storeScrollController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(builder: (catController) {
      List<Item>? item;
      List<Store>? stores;

      if(catController.isSearching ? catController.searchItemList != null : catController.categoryItemList != null) {
        item = [];
        if (catController.isSearching) {
          item.addAll(catController.searchItemList!);
        } else {
          item.addAll(catController.categoryItemList!);
        }
      }

      if(catController.isSearching ? catController.searchStoreList != null : catController.categoryStoreList != null) {
        stores = [];
        if (catController.isSearching) {
          stores.addAll(catController.searchStoreList!);
        } else {
          stores.addAll(catController.categoryStoreList!);
        }
      }

      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) async {
          if(catController.isSearching) {
            catController.toggleSearch();
          }else {
            return;
          }
        },
        child: Scaffold(
          appBar: (ResponsiveHelper.isDesktop(context) ? const WebMenuBar() : AppBar(
            backgroundColor: Theme.of(context).cardColor,
            surfaceTintColor: Theme.of(context).cardColor,
            shadowColor: Theme.of(context).disabledColor.withValues(alpha: 0.5),
            elevation: 2,
            title: catController.isSearching ? SizedBox(
              height: 45,
              child: TextField(
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      borderSide: BorderSide(color: Theme.of(context).disabledColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      borderSide: BorderSide(color: Theme.of(context).disabledColor),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () => catController.toggleSearch(),
                      icon: Icon(
                        catController.isSearching ? Icons.close_sharp : Icons.search,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                  ),
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge),
                  onSubmitted: (String query) {
                    catController.searchData(
                      query, catController.subCategoryIndex == 0 ? widget.categoryID
                        : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
                      catController.type,
                    );
                  }
              ),
            ) : Text(widget.categoryName, style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge!.color,
            )),
            centerTitle: false,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              color: Theme.of(context).textTheme.bodyLarge!.color,
              onPressed: () {
                if(catController.isSearching) {
                  catController.toggleSearch();
                }else {
                  Get.back();
                }
              },
            ),
            actions: [
              !catController.isSearching ? IconButton(
                onPressed: () => catController.toggleSearch(),
                icon: Icon(
                  catController.isSearching ? Icons.close_sharp : Icons.search,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ) : const SizedBox(),

              IconButton(
                onPressed: () => Get.toNamed(RouteHelper.getCartRoute()),
                icon: CartWidget(color: Theme.of(context).textTheme.bodyLarge!.color, size: 25),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
            ],
          )),
          endDrawer: const MenuDrawer(),
          endDrawerEnableOpenDragGesture: false,

          body: Column(
            children: [
              // 🔥 FILTER BUTTONS - Small chips without images
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                  vertical: Dimensions.paddingSizeSmall,
                ),
                color: Theme.of(context).cardColor,
                child: Row(
                  children: [
                    Text(
                      'Filter:',
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),

                    // All Button
                    _buildSmallFilterChip(
                      context,
                      catController,
                      label: 'All',
                      type: 'all',
                    ),
                    const SizedBox(width: 8),

                    // Veg Button
                    _buildSmallFilterChip(
                      context,
                      catController,
                      label: 'Veg',
                      type: 'veg',
                      icon: Icons.circle,
                      iconColor: Colors.green,
                    ),
                    const SizedBox(width: 8),

                    // Non-Veg Button
                    _buildSmallFilterChip(
                      context,
                      catController,
                      label: 'Non-Veg',
                      type: 'non_veg',
                      icon: Icons.circle,
                      iconColor: Colors.red,
                    ),
                  ],
                ),
              ),

              // 🔥 SUBCATEGORY HORIZONTAL CAROUSEL - Single Line
              if (catController.subCategoryList != null &&
                  !catController.isSearching &&
                  catController.subCategoryList!.isNotEmpty)
                Container(
                  color: Theme.of(context).cardColor.withValues(alpha: 0.5),
                  padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                          vertical: Dimensions.paddingSizeExtraSmall,
                        ),
                        child: Text(
                          'Categories',
                          style: robotoBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                        ),
                      ),

                      // 🔥 Single-line horizontal scroll
                      SizedBox(
                        height: 50,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                          itemCount: catController.subCategoryList!.length,
                          itemBuilder: (context, index) {
                            final isSelected = index == catController.subCategoryIndex;
                            return GestureDetector(
                              onTap: () {
                                catController.setSubCategoryIndex(index, widget.categoryID);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeDefault,
                                  vertical: Dimensions.paddingSizeSmall,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context).disabledColor.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                  boxShadow: isSelected ? [
                                    BoxShadow(
                                      color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ] : [],
                                ),
                                child: Center(
                                  child: Text(
                                    catController.subCategoryList![index].name!,
                                    style: isSelected
                                        ? robotoBold.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: Colors.white,
                                    )
                                        : robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeDefault,
                                      color: Theme.of(context).textTheme.bodyMedium!.color,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                    ],
                  ),
                ),

              // Tab Bar
              Container(
                color: Theme.of(context).cardColor,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: Theme.of(context).primaryColor,
                  indicatorWeight: 3,
                  labelColor: Theme.of(context).primaryColor,
                  unselectedLabelColor: Theme.of(context).disabledColor,
                  unselectedLabelStyle: robotoRegular.copyWith(
                    color: Theme.of(context).disabledColor,
                    fontSize: Dimensions.fontSizeSmall,
                  ),
                  labelStyle: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).primaryColor,
                  ),
                  tabs: [
                    Tab(text: 'item'.tr),
                    Tab(text: Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText!
                        ? 'restaurants'.tr
                        : 'stores'.tr),
                  ],
                ),
              ),

              // Tab Bar View
              Expanded(
                child: NotificationListener(
                  onNotification: (dynamic scrollNotification) {
                    if (scrollNotification is ScrollEndNotification) {
                      if((_tabController!.index == 1 && !catController.isStore) ||
                          _tabController!.index == 0 && catController.isStore) {
                        catController.setRestaurant(_tabController!.index == 1);
                        if(catController.isSearching) {
                          catController.searchData(
                            catController.searchText,
                            catController.subCategoryIndex == 0
                                ? widget.categoryID
                                : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
                            catController.type,
                          );
                        } else {
                          if(_tabController!.index == 1) {
                            catController.getCategoryStoreList(
                              catController.subCategoryIndex == 0
                                  ? widget.categoryID
                                  : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
                              1,
                              catController.type,
                              false,
                            );
                          } else {
                            catController.getCategoryItemList(
                              catController.subCategoryIndex == 0
                                  ? widget.categoryID
                                  : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
                              1,
                              catController.type,
                              false,
                            );
                          }
                        }
                      }
                    }
                    return false;
                  },
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      SingleChildScrollView(
                        controller: scrollController,
                        child: ItemsView(
                          isStore: false,
                          items: item,
                          stores: null,
                          noDataText: 'no_category_item_found'.tr,
                        ),
                      ),
                      SingleChildScrollView(
                        controller: storeScrollController,
                        child: ItemsView(
                          isStore: true,
                          items: null,
                          stores: stores,
                          noDataText: Get.find<SplashController>().configModel!.moduleConfig!.module!.showRestaurantText!
                              ? 'no_category_restaurant_found'.tr
                              : 'no_category_store_found'.tr,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Loading Indicator
              if (catController.isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  // 🔥 Small Filter Chip Widget (No Images)
  Widget _buildSmallFilterChip(
      BuildContext context,
      CategoryController catController, {
        required String label,
        required String type,
        IconData? icon,
        Color? iconColor,
      }) {
    final isSelected = catController.type == type;

    return InkWell(
      onTap: () {
        // Apply filter using GetX controller (no setState needed)
        catController.setType(type);

        if (catController.isSearching) {
          catController.searchData(
            catController.searchText,
            catController.subCategoryIndex == 0
                ? widget.categoryID
                : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
            type,
          );
        } else {
          if (catController.isStore) {
            catController.getCategoryStoreList(
              catController.subCategoryIndex == 0
                  ? widget.categoryID
                  : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
              1,
              type,
              true,
            );
          } else {
            catController.getCategoryItemList(
              catController.subCategoryIndex == 0
                  ? widget.categoryID
                  : catController.subCategoryList![catController.subCategoryIndex].id.toString(),
              1,
              type,
              true,
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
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
              Icon(
                icon,
                size: 10,
                color: isSelected ? Colors.white : iconColor,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyMedium!.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
