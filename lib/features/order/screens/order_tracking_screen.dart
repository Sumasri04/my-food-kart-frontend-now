import 'dart:async';
import 'dart:convert';
import 'dart:math' as Math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as latLng2;
import 'package:pretty_http_logger/pretty_http_logger.dart';
import 'package:sixam_mart/Model/live_track.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/features/chat/domain/models/conversation_model.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/features/order/widgets/track_details_view_widget.dart';
import 'package:sixam_mart/features/order/widgets/tracking_stepper_widget.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/marker_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String? orderID;
  final String? contactNumber;
  const OrderTrackingScreen(
      {super.key, required this.orderID, this.contactNumber});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final MapController _mapController = MapController();
  LiveTrack liveTrackLatLan = LiveTrack();
  List<Marker> _markersOSM = [];
  List<latLng2.LatLng> polylinePoints = [];
  bool _isLoading = true;
  Timer? _timer;
  Timer? _locationUpdateTimer;
  bool showChatPermission = true;
  bool isHovered = false;
  latLng2.LatLng? _previousDeliveryPosition;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startApiCall();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _locationUpdateTimer?.cancel();
    super.dispose();
  }

  void _loadData() async {
    await Get.find<OrderController>().trackOrder(widget.orderID, null, true,
        contactNumber: widget.contactNumber);

    OrderModel? track = Get.find<OrderController>().trackModel;

    if (track != null) {
      // start periodic location update after track is available
      _startLocationUpdate(track);
    }
  }

  void _startLocationUpdate(OrderModel track) {
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      updateDeliveryBoyApi(track);
    });
  }

  void _startApiCall() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      Get.find<OrderController>().timerTrackOrder(widget.orderID.toString(),
          contactNumber: widget.contactNumber);
    });
  }

  Future<String> estimateArrivalTime(
      latLng2.LatLng origin, latLng2.LatLng destination) async {
    try {
      final url = Uri.parse('https://router.project-osrm.org/route/v1/driving/'
          '${origin.longitude},${origin.latitude};'
          '${destination.longitude},${destination.latitude}'
          '?overview=false&steps=false');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final durationSec = data['routes'][0]['duration'];
          final minutes = (durationSec / 60).round();

          if (minutes < 60) {
            return "$minutes min";
          } else {
            final hours = (minutes / 60).floor();
            final mins = minutes % 60;
            return "$hours hr ${mins} min";
          }
        }
      }
      return "N/A";
    } catch (e) {
      return "N/A";
    }
  }

  void _loadPolyline(OrderModel track, latLng2.LatLng origin) async {
    latLng2.LatLng destination = latLng2.LatLng(
      double.parse(track.deliveryAddress!.latitude!),
      double.parse(track.deliveryAddress!.longitude!),
    );

    List<latLng2.LatLng> route = await getRouteCoordinates(origin, destination);

    if (route.isNotEmpty) {
      setState(() {
        polylinePoints = route;
      });
    }
  }

  Future<List<latLng2.LatLng>> getRouteCoordinates(
      latLng2.LatLng origin, latLng2.LatLng destination) async {
    try {
      final url = Uri.parse(
        'https://router.project-osrm.org/route/v1/driving/'
        '${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}'
        '?overview=full&geometries=geojson',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final coords = data['routes'][0]['geometry']['coordinates'] as List;
          return coords.map((c) => latLng2.LatLng(c[1], c[0])).toList();
        }
      }
      return [];
    } catch (e) {
      print('OSRM Polyline error: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'order_tracking'.tr),
      body: GetBuilder<OrderController>(builder: (orderController) {
        OrderModel? track = orderController.trackModel;

        if (track != null) {
          if (track.orderType != 'parcel') {
            if (track.store!.storeBusinessModel == 'commission') {
              showChatPermission = true;
            } else if (track.store!.storeSubscription != null &&
                track.store!.storeBusinessModel == 'subscription') {
              showChatPermission = track.store!.storeSubscription!.chat == 1;
            } else {
              showChatPermission = false;
            }
          } else {
            showChatPermission = AuthHelper.isLoggedIn();
          }
        }

        return track != null
            ? Stack(children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: latLng2.LatLng(
                      double.parse(track.deliveryAddress!.latitude!),
                      double.parse(track.deliveryAddress!.longitude!),
                    ),
                    initialZoom: 16,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: Get.isDarkMode
                          ? "https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png"
                          : "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(markers: _markersOSM),
                    if (polylinePoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: polylinePoints,
                            color: Colors.blue,
                            strokeWidth: 4,
                          ),
                        ],
                      ),
                  ],
                ),

                Positioned(
                  top: 20,
                  left: 20,
                  right: 20,
                  child: (track.orderStatus?.toLowerCase() == 'picked_up')
                      ? FutureBuilder<String>(
                          future: estimateArrivalTime(
                            latLng2.LatLng(
                              double.tryParse(liveTrackLatLan.location?.latitude
                                      ?.toString() ??
                                  '0')!,
                              double.tryParse(liveTrackLatLan
                                      .location?.longitude
                                      ?.toString() ??
                                  '0')!,
                            ),
                            latLng2.LatLng(
                              double.parse(track.deliveryAddress!.latitude!),
                              double.parse(track.deliveryAddress!.longitude!),
                            ),
                          ),
                          builder: (context, snapshot) {
                            final eta = snapshot.data ?? '...';
                            return Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.directions_bike,
                                      color: Colors.blue),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Arriving in $eta',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : TrackingStepperWidget(
                          status: track.orderStatus,
                          takeAway: track.orderType == 'take_away'),
                ),

                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: TrackDetailsViewWidget(
                      status: track.orderStatus,
                      track: track,
                      showChatPermission: showChatPermission,
                      callback: () async {
                        _timer?.cancel();
                        await Get.toNamed(RouteHelper.getChatRoute(
                          notificationBody: NotificationBodyModel(
                              deliverymanId: track.deliveryMan!.id,
                              orderId: int.parse(widget.orderID!)),
                          user: User(
                              id: track.deliveryMan!.id,
                              fName: track.deliveryMan!.fName,
                              lName: track.deliveryMan!.lName,
                              imageFullUrl: track.deliveryMan!.imageFullUrl),
                        ));
                        _startApiCall();
                      }),
                )
              ])
            : const Center(child: CircularProgressIndicator());
      }),
    );
  }

  /// 🛑 Update DeliveryBoy API → ab FlutterMap markers me
  Future<void> updateDeliveryBoyApi(OrderModel track) async {
    HttpWithMiddleware httpM = HttpWithMiddleware.build(middlewares: [
      HttpLogger(logLevel: LogLevel.BODY),
    ]);

    try {
      var url =
          "${AppConstants.baseUrl}${AppConstants.getLocationDeliveryBoy}${widget.orderID}";
      var response = await httpM.get(Uri.parse(url), headers: {
        'content-type': 'application/json',
        'accept': 'application/json',
      });

      Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      if (jsonResponse['status'] == true) {
        liveTrackLatLan = LiveTrack.fromJson(jsonResponse);

        double lat =
            double.tryParse(liveTrackLatLan.deliveryHistory?.latitude ?? '') ??
                0;
        double lng =
            double.tryParse(liveTrackLatLan.deliveryHistory?.longitude ?? '') ??
                0;

        if (lat == 0 && lng == 0) return;

        latLng2.LatLng currentLatLng = latLng2.LatLng(lat, lng);

        _markersOSM.removeWhere((m) => m.key == const ValueKey('delivery_boy'));
        _markersOSM.add(Marker(
          key: const ValueKey('delivery_boy'),
          point: currentLatLng,
          width: 40,
          height: 40,
          child: const Icon(Icons.delivery_dining, color: Colors.red, size: 40),
        ));

        _loadPolyline(track, currentLatLng);

        setState(() {});
        _previousDeliveryPosition = currentLatLng;
      }
    } catch (e) {
      debugPrint("Error in updateDeliveryBoyApi: $e");
    }
  }
}
