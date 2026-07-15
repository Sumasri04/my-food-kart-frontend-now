import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/item_bottom_sheet.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';

class SearchScreenData extends StatefulWidget {
  const SearchScreenData({super.key});

  @override
  State<SearchScreenData> createState() => _SearchScreenDataState();
}

class _SearchScreenDataState extends State<SearchScreenData> {
  TextEditingController searchController = TextEditingController();
  bool isLoading = false;

  List<dynamic> categories = [];
  List<dynamic> items = [];
  List<dynamic> stores = [];

  Timer? _debounce;

  Future<void> fetchSearchData(String query) async {
    if (query.isEmpty) {
      setState(() {
        categories = [];
        items = [];
        stores = [];
      });
      return;
    }

    setState(() => isLoading = true);

    final locationController = Get.find<LocationController>();

    final url =
    Uri.parse("${AppConstants.baseUrl}/api/v1/global-search?name=$query");

    final headers = {
      "zoneId": "2",
      "longitude": locationController.position.longitude.toString(),
      "latitude": locationController.position.latitude.toString(),
    };

    print("🔎 API URL: $url");

    try {
      final response = await http.get(url, headers: headers);
      print("📡 Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("✅ Response Data: ${response.body}");

        setState(() {
          categories = data["categories"] ?? [];
          items = data["items"] ?? [];
          stores = data["stores"] ?? [];
          isLoading = false;
        });
      } else {
        print("❌ Error: ${response.body}");
        setState(() {
          categories = [];
          items = [];
          stores = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print("⚠️ Exception: $e");
      setState(() => isLoading = false);
    }
  }

  void routeByType(Map<String, dynamic> data, String type) {
    if (type == "category") {
      final catId = int.tryParse(data['id'].toString()) ?? 0;
      final catName = data['name'] ?? '';
      Get.toNamed(RouteHelper.getCategoryItemRoute(catId, catName));
    } else if (type == "item") {
      // ✅ Safe parsing for search API
      final item = Item(
        id: data['id'] ?? 0,
        name: data['name'] ?? '',
        imageFullUrl: data['image'] ?? '',
        price: (data['price'] != null) ? (data['price'] as num).toDouble() : 0.0,
        discount: (data['discount'] != null) ? (data['discount'] as num).toDouble() : 0.0,
        avgRating: (data['avg_rating'] != null) ? (data['avg_rating'] as num).toDouble() : 0.0,
        storeId: data['store_id'] ?? 0,
        storeName: data['store_name'] ?? '',
        categoryId: data['category_id'] ?? 0,
        moduleId: data['module_id'] ?? 0,
        moduleType: data['module_type'] ?? '',
      );


      if (ResponsiveHelper.isMobile(context)) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (con) => Container(
            height: 500,
            child: ItemBottomSheet(
              item: item,
              inStorePage: true,
              isCampaign: false,
            ),
          ),
        );
      }
    } else if (type == "store") {
      final storeId = int.tryParse(data['id'].toString()) ?? 0;
      Get.toNamed(RouteHelper.getStoreRoute(
        id: storeId,
        page: 'global-search',
      ));
    }
  }



  Widget buildSection(String title, List<dynamic> data, String type) {
    if (data.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final item = data[index];

            if (type == "category") {
              return ListTile(
                leading: const Icon(Icons.category),
                title: Text(item["name"] ?? ""),
                subtitle: Text("Products: ${item["products_count"] ?? 0}"),
                onTap: () => routeByType(item, "category"),
              );
            } else if (type == "item") {
              return ListTile(
                leading: const Icon(Icons.shopping_bag),
                title: Text(item["name"] ?? ""),
                subtitle: Text(
                  "Price: ₹${item["price"] ?? '-'} | Store: ${item["store_name"] ?? '-'}",
                ),
                onTap: () => routeByType(item, "item"),
              );
            } else if (type == "store") {
              final distance = item["distance"];
              final distanceStr = distance != null
                  ? (double.tryParse(distance.toString())?.toStringAsFixed(1) ?? "-")
                  : "-";
              return ListTile(
                leading: const Icon(Icons.store),
                title: Text(item["name"] ?? ""),
                subtitle: Text(
                  "Delivery: ${item["delivery_time"] ?? '-'} | Distance: $distanceStr m",
                ),
                onTap: () => routeByType(item, "store"),
              );
            }
            return const SizedBox();
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Global Search"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search items, stores, categories...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) {
                if (_debounce?.isActive ?? false) _debounce!.cancel();
                _debounce = Timer(const Duration(milliseconds: 500), () {
                  fetchSearchData(value.trim());
                });
              },
            ),
            const SizedBox(height: 16),
            if (isLoading) const CircularProgressIndicator(),
            if (!isLoading)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      buildSection("Categories", categories, "category"),
                      buildSection("Items", items, "item"),
                      buildSection("Stores", stores, "store"),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
