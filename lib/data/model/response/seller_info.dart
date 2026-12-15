import 'dart:convert';

class SellerModel {
  int? id;
  String? fName;
  String? lName;
  String? description;
  String? phone;
  String? image;
  String? email;
  String? gender;
  String? password;
  String? status;
  String? rememberToken;
  String? createdAt;
  String? updatedAt;
  String? bankName;
  String? branch;
  String? accountNo;
  String? holderName;
  String? ifscNo;
  String? authToken;
  double? salesCommissionPercentage;
  String? gst;
  String? panCard;
  String? aadharNumber;
  String? aadharFrontImage;
  String? aadharBackImage;
  String? shopName;
  int? productCount;
  int? serviceCount;
  int? ordersCount;
  String? wallet_maintain;
  int? sellerCategoryId;
  int? sellerSubCategoryId;
  List<int>? sellerSubCategoryIds;
  String? certificate;
  double? earning_wallet;
  Wallet? wallet;
  int? planStatus;
  int? planId;
  String? startDate;
  String? endDate;
  String? type;
  String? uniqueCode;
  String? address;
  String? city;
  String? area;
  String? state;
  String? zipCode;
  int? subscription;
  int? isSubscribed;
  List<String>? file;
  List<String>? pdf;
  List<Availability>? availability;
  List<SocialLink>? socialLinks;
  String? facebook;
  String? instagram;
  String? youtube;
  String? website;
  String? twitter;
  String? referralCode;
  ReferralInfo? referral;

  SellerModel(
      {this.id,
      this.fName,
      this.lName,
      this.description,
      this.phone,
      this.image,
      this.email,
      this.gender,
      this.password,
      this.status,
      this.rememberToken,
      this.createdAt,
      this.updatedAt,
      this.bankName,
      this.branch,
      this.accountNo,
      this.holderName,
      this.ifscNo,
      this.authToken,
      this.salesCommissionPercentage,
      this.gst,
      this.panCard,
      this.aadharNumber,
      this.aadharFrontImage,
      this.aadharBackImage,
      this.shopName,
      this.productCount,
      this.ordersCount,
      this.serviceCount,
      this.certificate,
      this.earning_wallet,
      this.wallet,
      this.planStatus,
      this.planId,
      this.startDate,
      this.endDate,
      this.type,
      this.uniqueCode,
      this.address,
      this.area,
      this.city,
      this.state,
      this.zipCode,
      this.sellerCategoryId,
      this.sellerSubCategoryId,
      this.sellerSubCategoryIds,
      this.subscription,
      this.isSubscribed,
      this.file,
      this.pdf,
      this.availability,
      this.socialLinks,
      this.facebook,
      this.instagram,
      this.youtube,
      this.website,
      this.twitter,
      this.referralCode,
      this.referral});

  String? get displayReferralCode =>
      referral?.referralCode ?? referralCode;

  bool get hasAvailabilityTimeSlot {
    final list = availability;
    if (list == null || list.isEmpty) return false;
    for (final slot in list) {
      final from = slot.from?.trim() ?? '';
      final to = slot.to?.trim() ?? '';
      if (slot.isFullTime || (from.isNotEmpty && to.isNotEmpty)) {
        return true;
      }
    }
    return false;
  }

  SellerModel.fromJson(Map<String, dynamic> json) {
    id = _parseInt(json['id']);
    sellerCategoryId = _parseInt(json['seller_category_id']);
    sellerSubCategoryId = _parseInt(json['seller_sub_category_id']);
    sellerSubCategoryIds = _parseIntList(json['seller_sub_category_id']);
    fName = json['f_name']?.toString();
    lName = json['l_name']?.toString();
    description = json['description']?.toString();
    phone = json['phone']?.toString();
    image = json['image']?.toString();
    email = json['email']?.toString();
    gender = json['gender']?.toString();
    password = json['password']?.toString();
    status = json['status']?.toString();
    rememberToken = json['remember_token']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
    bankName = json['bank_name']?.toString();
    branch = json['branch']?.toString();
    accountNo = json['account_no']?.toString();
    holderName = json['holder_name']?.toString();
    ifscNo = (json['ifsc_no'] ?? json['ifsc_code'])?.toString();
    authToken = json['auth_token']?.toString();
    wallet_maintain = json['minimum_wallet_maintain']?.toString();
    certificate = json['certificate']?.toString();
    earning_wallet = _parseDouble(json['earning_wallet']) ?? 0;
    if (json['sales_commission_percentage'] != null) {
      salesCommissionPercentage =
          _parseDouble(json['sales_commission_percentage']);
    }
    if (json['gst'] != null) {
      gst = json['gst']?.toString();
    }
    panCard = (json['pan_card'] ?? json['pan'] ?? json['pan_number'])
        ?.toString();
    aadharNumber = (json['aadhar_num'] ??
            json['aadhar_number'] ??
            json['aadhaar_number'] ??
            json['aadhar'])
        ?.toString();
    aadharFrontImage = (json['aadhar_front_img'] ??
            json['aadhar_front'] ??
            json['aadhaar_front'] ??
            json['aadharfront'])
        ?.toString();
    aadharBackImage = (json['aadhar_back_img'] ??
            json['aadhar_back'] ??
            json['aadhaar_back'] ??
            json['aadharback'])
        ?.toString();
    if (aadharFrontImage != null &&
        (aadharFrontImage!.isEmpty ||
            aadharFrontImage!.toLowerCase() == 'null' ||
            aadharFrontImage!.toLowerCase() == 'def.png')) {
      aadharFrontImage = null;
    }
    if (aadharBackImage != null &&
        (aadharBackImage!.isEmpty ||
            aadharBackImage!.toLowerCase() == 'null' ||
            aadharBackImage!.toLowerCase() == 'def.png')) {
      aadharBackImage = null;
    }
    shopName =
        (json['shop_name'] ?? json['business_name'])?.toString();
    if (json['shop'] is Map) {
      final shop = Map<String, dynamic>.from(json['shop'] as Map);
      shopName ??= shop['name']?.toString();
      if ((image == null || image!.isEmpty) && shop['image'] != null) {
        image = shop['image']?.toString();
      }
    }
    productCount = _parseInt(json['product_count']);
    ordersCount = _parseInt(json['orders_count']);
    serviceCount = _parseInt(json['service_count']);
    type = json['type']?.toString();
    uniqueCode = json['unique_code']?.toString();
    wallet = json['wallet'] != null ? Wallet.fromJson(json['wallet']) : null;
    planStatus = _parseInt(json['plan_status']);
    planId = _parseInt(json['plan_id']);
    startDate = json['start_date']?.toString();
    endDate = json['end_date']?.toString();
    address = json['address']?.toString();
    zipCode = json['zipcode']?.toString();
    area = json['area']?.toString();
    city = json['city']?.toString();
    state = json['state']?.toString();
    subscription = _parseInt(json['subscription']);
    isSubscribed = _parseInt(json['is_subscribed']);
    if (json['file'] != null) {
      if (json['file'] is String) {
        file = List<String>.from(jsonDecode(json['file']));
      } else if (json['file'] is List) {
        file = List<String>.from(json['file']);
      }
    }
    if (json['pdf'] != null) {
      if (json['pdf'] is String) {
        pdf = List<String>.from(jsonDecode(json['pdf']));
      } else if (json['pdf'] is List) {
        pdf = List<String>.from(json['pdf']);
      }
    }
    if (json['availability'] != null) {
      availability = <Availability>[];
      dynamic raw = json['availability'];
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          raw = jsonDecode(raw);
        } catch (_) {
          raw = null;
        }
      }
      if (raw is List) {
        for (final v in raw) {
          if (v is Map<String, dynamic>) {
            availability!.add(Availability.fromJson(v));
          } else if (v is Map) {
            availability!.add(
              Availability.fromJson(Map<String, dynamic>.from(v)),
            );
          } else if (v is String) {
            try {
              final decoded = jsonDecode(v);
              if (decoded is Map<String, dynamic>) {
                availability!.add(Availability.fromJson(decoded));
              } else if (decoded is Map) {
                availability!.add(
                  Availability.fromJson(Map<String, dynamic>.from(decoded)),
                );
              }
            } catch (_) {}
          }
        }
      }
    }
    if (json['social_links'] != null) {
      socialLinks = <SocialLink>[];
      for (final v in json['social_links']) {
        if (v is Map) {
          socialLinks!.add(
            SocialLink.fromJson(Map<String, dynamic>.from(v)),
          );
        }
      }
    }
    facebook = json['facebook']?.toString();
    instagram = json['instagram']?.toString();
    youtube = json['youtube']?.toString();
    website = json['website']?.toString();
    twitter = json['twitter']?.toString();
    _mergeTopLevelSocialLinks();
    referralCode = json['referral_code']?.toString();
    referral = json['referral'] != null
        ? ReferralInfo.fromJson(json['referral'])
        : null;
  }

  void _mergeTopLevelSocialLinks() {
    socialLinks ??= <SocialLink>[];

    void upsert(String name, String? url) {
      final value = url?.trim() ?? '';
      if (value.isEmpty || value.toLowerCase() == 'null') return;
      final existingIndex = socialLinks!.indexWhere(
        (e) => (e.name ?? '').toLowerCase() == name,
      );
      if (existingIndex >= 0) {
        if ((socialLinks![existingIndex].link ?? '').trim().isEmpty) {
          socialLinks![existingIndex].link = value;
        }
      } else {
        socialLinks!.add(SocialLink(name: name, link: value));
      }
    }

    upsert('facebook', facebook);
    upsert('instagram', instagram);
    upsert('youtube', youtube);
    upsert('website', website);
    upsert('twitter', twitter);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['seller_category_id'] = sellerCategoryId;
    data['seller_sub_category_id'] = sellerSubCategoryIds != null &&
            sellerSubCategoryIds!.isNotEmpty
        ? sellerSubCategoryIds!.join(',')
        : sellerSubCategoryId;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['description'] = description;
    data['phone'] = phone;
    data['earning_wallet'] = earning_wallet;
    data['image'] = image;
    data['email'] = email;
    data['gender'] = gender;
    data['certificate'] = certificate;
    data['wallet_maintain'] = wallet_maintain;
    data['email'] = email;
    data['password'] = password;
    data['status'] = status;
    data['remember_token'] = rememberToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['bank_name'] = bankName;
    data['branch'] = branch;
    data['account_no'] = accountNo;
    data['holder_name'] = holderName;
    data['ifsc_no'] = ifscNo;
    data['auth_token'] = authToken;
    data['sales_commission_percentage'] = salesCommissionPercentage;
    data['gst'] = gst;
    data['pan_card'] = panCard;
    data['aadhar'] = aadharNumber;
    data['product_count'] = productCount;
    data['orders_count'] = ordersCount;
    data['address'] = address;
    data['zipcode'] = zipCode;
    data['area'] = area;
    data['city'] = city;
    data['state'] = state;
    data['type'] = type;
    data['unique_code'] = uniqueCode;
    if (wallet != null) {
      data['wallet'] = wallet!.toJson();
    }
    data['plan_status'] = this.planStatus;
    data['plan_id'] = this.planId;
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    data['subscription'] = this.subscription;
    data['is_subscribed'] = this.isSubscribed;
    data['file'] = file;
    data['pdf'] = pdf;
    if (this.availability != null) {
      data['availability'] = this.availability!.map((v) => v.toJson()).toList();
    }
    if (socialLinks != null) {
      data['social_links'] = socialLinks!.map((v) => v.toJson()).toList();
    }
    data['referral_code'] = referralCode;
    if (referral != null) {
      data['referral'] = referral!.toJson();
    }

    return data;
  }
}

class ReferralInfo {
  String? referralCode;
  int? referredCount;
  double? totalBonusEarned;
  double? walletBalance;
  double? totalWithdrawn;

  ReferralInfo({
    this.referralCode,
    this.referredCount,
    this.totalBonusEarned,
    this.walletBalance,
    this.totalWithdrawn,
  });

  ReferralInfo.fromJson(Map<String, dynamic> json) {
    referralCode = json['referral_code']?.toString();
    referredCount = _parseInt(json['referred_count']);
    totalBonusEarned = _parseDouble(json['total_bonus_earned']);
    walletBalance = _parseDouble(json['wallet_balance']);
    totalWithdrawn = _parseDouble(json['total_withdrawn']);
  }

  Map<String, dynamic> toJson() {
    return {
      'referral_code': referralCode,
      'referred_count': referredCount,
      'total_bonus_earned': totalBonusEarned,
      'wallet_balance': walletBalance,
      'total_withdrawn': totalWithdrawn,
    };
  }
}

int? _parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is List && value.isNotEmpty) {
    return _parseInt(value.first);
  }
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return null;
  // Supports multi ids like "12,15,18"
  final first = text.split(RegExp(r'[,|]')).first.trim();
  return int.tryParse(first);
}

List<int> _parseIntList(dynamic value) {
  if (value == null) return [];
  if (value is int) return [value];
  if (value is double) return [value.toInt()];
  if (value is List) {
    return value.map(_parseInt).whereType<int>().toList();
  }
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return [];
  return text
      .split(RegExp(r'[,|]'))
      .map((e) => int.tryParse(e.trim()))
      .whereType<int>()
      .toList();
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

class SocialLink {
  int? id;
  String? name;
  String? link;
  String? icon;
  int? activeStatus;
  int? status;
  String? createdAt;
  String? updatedAt;

  SocialLink({
    this.id,
    this.name,
    this.link,
    this.icon,
    this.activeStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  SocialLink.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    link = json['link'];
    icon = json['icon'];
    activeStatus = json['active_status'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['link'] = link;
    data['icon'] = icon;
    data['active_status'] = activeStatus;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Availability {
  String? date;
  String? from;
  String? to;
  bool isFullTime = false;

  Availability({this.date, this.from, this.to, this.isFullTime = false});

  Availability.fromJson(Map<String, dynamic> json) {
    date = (json['date'] ?? json['day'])?.toString();
    from = json['from']?.toString();
    to = json['to']?.toString();
    final full = json['full_time'] ?? json['is_full_time'] ?? json['fullTime'];
    isFullTime = full == true ||
        full == 1 ||
        full?.toString().toLowerCase() == 'true' ||
        full?.toString() == '1';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['date'] = date;
    data['from'] = from;
    data['to'] = to;
    if (isFullTime) data['full_time'] = true;
    return data;
  }
}

class Wallet {
  int? id;
  double? totalEarning;
  double? withdrawn;
  String? createdAt;
  String? updatedAt;
  String? minimum_wallet;
  double? commissionGiven;
  double? pendingWithdraw;
  double? deliveryChargeEarned;
  double? collectedCash;
  double? totalTaxCollected;

  Wallet(
      {this.id,
      this.totalEarning,
      this.withdrawn,
      this.createdAt,
      this.updatedAt,
      this.commissionGiven,
      this.pendingWithdraw,
      this.deliveryChargeEarned,
      this.collectedCash,
      this.totalTaxCollected});

  Wallet.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    totalEarning = json['total_earning'].toDouble();
    withdrawn = json['withdrawn'].toDouble();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    minimum_wallet = json['minimum_wallet'].toString();
    commissionGiven = json['commission_given'].toDouble();
    pendingWithdraw = json['pending_withdraw'].toDouble();
    deliveryChargeEarned = json['delivery_charge_earned'].toDouble();
    collectedCash = json['collected_cash'].toDouble();
    totalTaxCollected = json['total_tax_collected'].toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['total_earning'] = totalEarning;
    data['withdrawn'] = withdrawn;
    data['created_at'] = createdAt;
    data['minimum_wallet'] = minimum_wallet;
    data['updated_at'] = updatedAt;
    data['commission_given'] = commissionGiven;
    data['pending_withdraw'] = pendingWithdraw;
    data['delivery_charge_earned'] = deliveryChargeEarned;
    data['collected_cash'] = collectedCash;
    data['total_tax_collected'] = totalTaxCollected;
    return data;
  }
}
