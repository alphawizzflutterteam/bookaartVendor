class ReferralHistoryModel {
  String? referralCode;
  double? totalReferralBonusEarned;
  int? referredVendorsCount;
  List<ReferredVendor> referredVendors;
  List<ReferralTransaction> transactions;

  ReferralHistoryModel({
    this.referralCode,
    this.totalReferralBonusEarned,
    this.referredVendorsCount,
    this.referredVendors = const [],
    this.transactions = const [],
  });

  factory ReferralHistoryModel.fromJson(Map<String, dynamic> json) {
    final List<ReferredVendor> vendors = [];
    if (json['referred_vendors'] is List) {
      for (final item in json['referred_vendors']) {
        if (item is Map<String, dynamic>) {
          vendors.add(ReferredVendor.fromJson(item));
        }
      }
    }

    final List<ReferralTransaction> txns = [];
    if (json['transactions'] is List) {
      for (final item in json['transactions']) {
        if (item is Map<String, dynamic>) {
          txns.add(ReferralTransaction.fromJson(item));
        }
      }
    }

    return ReferralHistoryModel(
      referralCode: json['referral_code']?.toString(),
      totalReferralBonusEarned: _toDouble(json['total_referral_bonus_earned']),
      referredVendorsCount: _toInt(json['referred_vendors_count']),
      referredVendors: vendors,
      transactions: txns,
    );
  }
}

class ReferredVendor {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? shopName;
  String? status;
  int? isSubscribed;
  double? bonusEarned;
  String? registeredAt;

  ReferredVendor({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.shopName,
    this.status,
    this.isSubscribed,
    this.bonusEarned,
    this.registeredAt,
  });

  factory ReferredVendor.fromJson(Map<String, dynamic> json) {
    return ReferredVendor(
      id: _toInt(json['id']),
      name: json['name']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      shopName: json['shop_name']?.toString(),
      status: json['status']?.toString(),
      isSubscribed: _toInt(json['is_subscribed']),
      bonusEarned: _toDouble(json['bonus_earned']),
      registeredAt: json['registered_at']?.toString(),
    );
  }
}

class ReferralTransaction {
  int? id;
  double? amount;
  String? type;
  String? transaction;
  String? remark;
  int? referredSellerId;
  String? referredVendorName;
  String? referredVendorPhone;
  String? referredShopName;
  String? createdAt;

  ReferralTransaction({
    this.id,
    this.amount,
    this.type,
    this.transaction,
    this.remark,
    this.referredSellerId,
    this.referredVendorName,
    this.referredVendorPhone,
    this.referredShopName,
    this.createdAt,
  });

  factory ReferralTransaction.fromJson(Map<String, dynamic> json) {
    return ReferralTransaction(
      id: _toInt(json['id']),
      amount: _toDouble(json['amount']),
      type: json['type']?.toString(),
      transaction: json['transaction']?.toString(),
      remark: json['remark']?.toString(),
      referredSellerId: _toInt(json['referred_seller_id']),
      referredVendorName: json['referred_vendor_name']?.toString(),
      referredVendorPhone: json['referred_vendor_phone']?.toString(),
      referredShopName: json['referred_shop_name']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}
