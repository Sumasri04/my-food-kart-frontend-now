import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/common/models/transaction_model.dart';
import 'package:sixam_mart/features/wallet/domain/models/wallet_filter_body_model.dart';
import 'package:sixam_mart/features/wallet/domain/models/fund_bonus_model.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:universal_html/html.dart' as html;
import 'package:sixam_mart/features/wallet/domain/services/wallet_service_interface.dart';

class WalletController extends GetxController implements GetxService {
  final WalletServiceInterface walletServiceInterface;
  WalletController({required this.walletServiceInterface});
  List<Map<String, dynamic>>? _promoWalletHistoryList;
  List<Map<String, dynamic>>? get promoWalletHistoryList => _promoWalletHistoryList;

  List<Transaction>? _transactionList;
  List<Transaction>? get transactionList => _transactionList;
  
  List<String> _offsetList = [];
  
  int _offset = 1;
  int get offset => _offset;
  
  int? _pageSize;
  int? get popularPageSize => _pageSize;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  String? _digitalPaymentName;
  String? get digitalPaymentName => _digitalPaymentName;
  
  bool _amountEmpty = true;
  bool get amountEmpty => _amountEmpty;
  
  List<FundBonusModel>? _fundBonusList;
  List<FundBonusModel>? get fundBonusList => _fundBonusList;
  
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;
  
  String _type = 'all';
  String get type => _type;
  
  List<WalletFilterBodyModel> _walletFilterList = [];
  List<WalletFilterBodyModel> get walletFilterList => _walletFilterList;

  void setWalletFilerType(String type, {bool isUpdate = true}) {
    _type = type;
    if(isUpdate) {
      update();
    }
  }

  void insertFilterList(){
    _walletFilterList = [];
    for(int i=0; i < AppConstants.walletTransactionSortingList.length; i++){
      _walletFilterList.add(WalletFilterBodyModel.fromJson(AppConstants.walletTransactionSortingList[i]));
    }
  }

  void changeDigitalPaymentName(String name, {bool isUpdate = true}){
    _digitalPaymentName = name;
    if(isUpdate) {
      update();
    }
  }

  void isTextFieldEmpty(String value, {bool isUpdate = true}){
    _amountEmpty = value.isNotEmpty;
    if(isUpdate) {
      update();
    }
  }

  void setOffset(int offset) {
    _offset = offset;
  }

  void showBottomLoader() {
    _isLoading = true;
    update();
  }

  Future<void> getWalletTransactionList(String offset, bool reload, String walletType) async {
    if(offset == '1' || reload) {
      _offsetList = [];
      _offset = 1;
      _transactionList = null;
      if(reload) {
        update();
      }

    }
    if (!_offsetList.contains(offset)) {
      _offsetList.add(offset);
      TransactionModel? transactionModel = await walletServiceInterface.getWalletTransactionList(offset, walletType);

      if (transactionModel != null) {
        if (offset == '1') {
          _transactionList = [];
        }
        _transactionList!.addAll(transactionModel.data!);
        _pageSize = transactionModel.totalSize;

        _isLoading = false;
        update();
      }
    } else {
      if(isLoading) {
        _isLoading = false;
        update();
      }
    }
  }

  Future<void> addFundToWallet(double amount, String paymentMethod) async {
    _isLoading = true;
    update();
    Response response = await walletServiceInterface.addFundToWallet(amount, paymentMethod);
    if (response.statusCode == 200) {
      String redirectUrl = response.body['redirect_link'];
      Get.back();
      if(GetPlatform.isWeb) {

        html.window.open(redirectUrl,"_self");
      } else{
        Get.toNamed(RouteHelper.getPaymentRoute('0', 0, '', 0, false, '', addFundUrl: redirectUrl, guestId: ''));
      }
    }
    _isLoading = false;
    update();
  }

  Future<void> getWalletBonusList({bool isUpdate = true}) async {
    _isLoading = true;
    if(isUpdate) {
      update();
    }

    List<FundBonusModel>? bonuses = await walletServiceInterface.getWalletBonusList();
    if (bonuses != null) {
      _fundBonusList = [];
      _fundBonusList!.addAll(bonuses);

      _isLoading = false;
      update();
    }
  }

  void setCurrentIndex(int index, bool notify) {
    _currentIndex = index;
    if(notify) {
      update();
    }
  }

  void setWalletAccessToken(String accessToken){
    walletServiceInterface.setWalletAccessToken(accessToken);
  }

  String getWalletAccessToken (){
    return walletServiceInterface.getWalletAccessToken();
  }
  double promoWalletBalance = 0.0;
String description ="";
  Future<void> getPromoWalletBalance() async {
    try {
      final response = await ApiClient(
        appBaseUrl: AppConstants.baseUrl,
        sharedPreferences: await SharedPreferences.getInstance(),
      ).getData(AppConstants.promoWalletBalance);

      if (response.statusCode == 200 && response.body['data'] != null && response.body['data']['promo_wallet_balance'] != null) {
        promoWalletBalance = double.parse(response.body['data']['promo_wallet_balance'].toString());
        print("010101010101001010101010$promoWalletBalance");
        update(); // update UI
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching promo wallet balance: $e');
    }
  }

  Future<void> getPromoWalletHistory() async {
    try {
      final response = await ApiClient(
        appBaseUrl: AppConstants.baseUrl,
        sharedPreferences: await SharedPreferences.getInstance(),
      ).getData(AppConstants.promoWalletHistory);

      if (kDebugMode) {
        print('Promo Wallet History Response: ${response.body}');
      }

      if (response.statusCode == 200 && response.body['data'] != null) {
        // Use 'transactions' instead of 'history_list'
        _promoWalletHistoryList = List<Map<String, dynamic>>.from(
            response.body['data']['transactions'] ?? []
        );

        if (kDebugMode) {
          print('Parsed Promo Wallet History List: $_promoWalletHistoryList');
        }

        update();
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching promo wallet history: $e');
    }
  }





}
