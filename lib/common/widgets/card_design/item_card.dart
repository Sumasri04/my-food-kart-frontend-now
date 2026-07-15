import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/discount_tag.dart';
import 'package:sixam_mart/common/widgets/hover/on_hover.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/organic_tag.dart';

class ItemCard extends StatefulWidget {
  final Item item;
  final bool isPopularItem;
  final bool isFood;
  final bool isShop;
  final bool isPopularItemCart;
  final int? index;
  const ItemCard({super.key, required this.item, this.isPopularItem = false, required this.isFood, required this.isShop, this.isPopularItemCart = false, this.index});

  @override
  State<ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<ItemCard> with TickerProviderStateMixin {
  late AnimationController _cardAnimationController;
  late AnimationController _priceAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _strikethroughAnimation;
  late Animation<double> _offerPriceSlideAnimation;
  late Animation<double> _offerPriceScaleAnimation;
  late Animation<double> _offerPriceFadeAnimation;

  @override
  void initState() {
    super.initState();

    // Card entrance animation
    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardAnimationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _slideAnimation = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _cardAnimationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );

    // Price animation controller
    _priceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Strikethrough animation (0.0 to 1.0)
    _strikethroughAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _priceAnimationController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
      ),
    );

    // Offer price slides down from original position
    _offerPriceSlideAnimation = Tween<double>(begin: -10.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _priceAnimationController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );

    // Offer price scales up
    _offerPriceScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _priceAnimationController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack),
      ),
    );

    // Offer price fades in
    _offerPriceFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _priceAnimationController,
        curve: const Interval(0.3, 0.7, curve: Curves.easeIn),
      ),
    );

    // Start animations with stagger
    Future.delayed(Duration(milliseconds: (widget.index ?? 0) * 80), () {
      if (mounted) {
        _cardAnimationController.forward();
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) _priceAnimationController.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _cardAnimationController.dispose();
    _priceAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double? discount = widget.item.storeDiscount == 0 ? widget.item.discount : widget.item.storeDiscount;
    String? discountType = widget.item.storeDiscount == 0 ? widget.item.discountType : 'percent';

    return AnimatedBuilder(
      animation: _cardAnimationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: OnHover(
        isItem: true,
        child: Stack(children: [
          Container(
            width: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: CustomInkWell(
              onTap: () => Get.find<ItemController>().navigateToItemPage(widget.item, context),
              radius: Dimensions.radiusLarge,
              child: TextHover(
                  builder: (isHovered) {
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      Expanded(
                        flex: 6,
                        child: Stack(children: [
                          Padding(
                            padding: EdgeInsets.only(top: widget.isPopularItem ? Dimensions.paddingSizeExtraSmall : 0, left: widget.isPopularItem ? Dimensions.paddingSizeExtraSmall : 0, right: widget.isPopularItem ? Dimensions.paddingSizeExtraSmall : 0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(Dimensions.radiusLarge),
                                topRight: const Radius.circular(Dimensions.radiusLarge),
                                bottomLeft: Radius.circular(widget.isPopularItem ? Dimensions.radiusLarge : 0),
                                bottomRight: Radius.circular(widget.isPopularItem ? Dimensions.radiusLarge : 0),
                              ),
                              child: CustomImage(
                                isHovered: isHovered,
                                placeholder: Images.placeholder,
                                image: '${widget.item.imageFullUrl}',
                                fit: BoxFit.cover, width: double.infinity, height: double.infinity,
                              ),
                            ),
                          ),

                          AddFavouriteView(item: widget.item),

                          widget.item.isStoreHalalActive! && widget.item.isHalalItem! ? const Positioned(
                            top: 40, right: 15,
                            child: CustomAssetImageWidget(
                              Images.halalTag,
                              height: 20, width: 20,
                            ),
                          ) : const SizedBox(),

                          DiscountTag(
                            discount: discount,
                            discountType: discountType,
                            freeDelivery: false,
                          ),

                          OrganicTag(item: widget.item, placeInImage: false),

                          (widget.item.stock != null && widget.item.stock! < 0) ? Positioned(
                            bottom: 10, left : 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.5),
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(Dimensions.radiusLarge),
                                  bottomRight: Radius.circular(Dimensions.radiusLarge),
                                ),
                              ),
                              child: Text('out_of_stock'.tr, style: robotoRegular.copyWith(color: Theme.of(context).cardColor, fontSize: Dimensions.fontSizeSmall)),
                            ),
                          ) : const SizedBox(),

                          widget.isShop ? const SizedBox() : Positioned(
                            bottom: 10, right: 20,
                            child: CartCountView(
                              item: widget.item,
                              index: widget.index,
                            ),
                          ),

                          Get.find<ItemController>().isAvailable(widget.item) ? const SizedBox() : NotAvailableWidget(radius: Dimensions.radiusLarge, isAllSideRound: widget.isPopularItem),

                        ]),
                      ),

                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Stack(clipBehavior: Clip.none, children: [

                            Column(
                                crossAxisAlignment: widget.isPopularItem ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Store/Item Name Section
                                  Column(
                                    crossAxisAlignment: widget.isPopularItem ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                                    children: [
                                      (widget.isFood || widget.isShop)
                                          ? Text(
                                        widget.item.storeName ?? '',
                                        style: robotoRegular.copyWith(
                                          color: Theme.of(context).disabledColor,
                                          fontSize: Dimensions.fontSizeExtraSmall,
                                          letterSpacing: 0.3,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                          : Text(
                                        widget.item.name ?? '',
                                        style: robotoBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          letterSpacing: 0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),

                                      const SizedBox(height: 4),

                                      (widget.isFood || widget.isShop) ? Text(
                                        widget.item.name ?? '',
                                        style: robotoBold.copyWith(
                                          fontSize: Dimensions.fontSizeDefault,
                                          letterSpacing: 0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ) : widget.item.ratingCount! > 0 ? Row(
                                          mainAxisAlignment: widget.isPopularItem ? MainAxisAlignment.center : MainAxisAlignment.start,
                                          children: [
                                            Icon(Icons.star, size: 14, color: Theme.of(context).primaryColor),
                                            const SizedBox(width: 4),
                                            Text(
                                              widget.item.avgRating!.toStringAsFixed(1),
                                              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "(${widget.item.ratingCount})",
                                              style: robotoRegular.copyWith(
                                                fontSize: Dimensions.fontSizeSmall,
                                                color: Theme.of(context).disabledColor,
                                              ),
                                            ),
                                          ]
                                      ) : const SizedBox(),
                                    ],
                                  ),

                                  // Rating/Unit Section
                                  (widget.isFood || widget.isShop) ? widget.item.ratingCount! > 0 ? Row(
                                      mainAxisAlignment: widget.isPopularItem ? MainAxisAlignment.center : MainAxisAlignment.start,
                                      children: [
                                        Icon(Icons.star, size: 14, color: Theme.of(context).primaryColor),
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.item.avgRating!.toStringAsFixed(1),
                                          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "(${widget.item.ratingCount})",
                                          style: robotoRegular.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                            color: Theme.of(context).disabledColor,
                                          ),
                                        ),
                                      ]
                                  ) : const SizedBox() : (Get.find<SplashController>().configModel!.moduleConfig!.module!.unit! && widget.item.unitType != null) ? Text(
                                    '(${widget.item.unitType ?? ''})',
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeExtraSmall,
                                      color: Theme.of(context).hintColor,
                                    ),
                                  ) : const SizedBox(),

                                  const SizedBox(height: 8),

                                  // 🔥 ANIMATED PRICING - Offer price emerges from original
                                  AnimatedBuilder(
                                    animation: _priceAnimationController,
                                    builder: (context, child) {
                                      return Row(
                                        mainAxisAlignment: widget.isPopularItem ? MainAxisAlignment.center : MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          // Original Price with animated strikethrough
                                          if (discount != null && discount > 0)
                                            Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                Text(
                                                  PriceConverter.convertPrice(Get.find<ItemController>().getStartingPrice(widget.item)),
                                                  style: robotoRegular.copyWith(
                                                    fontSize: Dimensions.fontSizeSmall,
                                                    color: Theme.of(context).disabledColor,
                                                  ),
                                                  textDirection: TextDirection.ltr,
                                                ),
                                                // Animated strikethrough line
                                                Positioned.fill(
                                                  child: Align(
                                                    alignment: Alignment.center,
                                                    child: FractionallySizedBox(
                                                      widthFactor: _strikethroughAnimation.value,
                                                      child: Container(
                                                        height: 2,
                                                        decoration: BoxDecoration(
                                                          color: Colors.red.shade400,
                                                          borderRadius: BorderRadius.circular(1),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                          if (discount != null && discount > 0)
                                            const SizedBox(width: 8),

                                          // Offer Price with slide, scale, and fade animation
                                          Flexible(
                                            child: Transform.translate(
                                              offset: Offset(0, _offerPriceSlideAnimation.value),
                                              child: Transform.scale(
                                                scale: _offerPriceScaleAnimation.value,
                                                child: Opacity(
                                                  opacity: _offerPriceFadeAnimation.value,
                                                  child: Text(
                                                    PriceConverter.convertPrice(
                                                      Get.find<ItemController>().getStartingPrice(widget.item),
                                                      discount: discount,
                                                      discountType: discountType,
                                                    ),
                                                    textDirection: TextDirection.ltr,
                                                    style: robotoBold.copyWith(
                                                      fontSize: Dimensions.fontSizeLarge,
                                                      color: Colors.black87,
                                                      fontWeight: FontWeight.w700,
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ]),

                            widget.isShop ? Positioned(
                              bottom: -12, right: -12,
                              child: CartCountView(
                                item: widget.item,
                                index: widget.index,
                                child: Container(
                                  height: 35, width: 38,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(Dimensions.radiusLarge),
                                      bottomRight: Radius.circular(Dimensions.radiusLarge),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context).primaryColor.withOpacity(0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],

                                  ),
                                  child: Icon(widget.isPopularItemCart ? Icons.add_shopping_cart : Icons.add, color: Theme.of(context).cardColor, size: 18),
                                ),
                              ),
                            ) : const SizedBox(),
                          ]),
                        ),
                      ),
                    ]);
                  }
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
