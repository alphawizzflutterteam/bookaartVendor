import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/custom_text_feild.dart';

class CustomEditDialog extends StatefulWidget {
  final int? type;
  const CustomEditDialog({Key? key, this.type}) : super(key: key);

  @override
  CustomEditDialogState createState() => CustomEditDialogState();
}

class CustomEditDialogState extends State<CustomEditDialog> {
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _holderNameController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();

  final FocusNode _holderNameNode = FocusNode();
  final FocusNode _bankNameNode = FocusNode();
  final FocusNode _branchNode = FocusNode();
  final FocusNode _accountNode = FocusNode();
  final FocusNode _ifscNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final profile = Provider.of<ProfileProvider>(context, listen: false);
      _prefillBankDetails(profile);
      if (mounted) setState(() {});
    });
  }

  void _prefillBankDetails(ProfileProvider profile) {
    final seller = profile.userInfoModel;
    if (seller == null) return;

    _holderNameController.text = seller.holderName?.trim() ?? '';
    _bankNameController.text = seller.bankName?.trim() ?? '';
    _branchController.text = seller.branch?.trim() ?? '';
    _accountController.text = seller.accountNo?.trim() ?? '';
    _ifscController.text = seller.ifscNo?.trim() ?? '';
  }

  bool get _hasSavedBankDetails {
    final seller =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
    if (seller == null) return false;
    return (seller.holderName?.trim().isNotEmpty ?? false) &&
        (seller.bankName?.trim().isNotEmpty ?? false) &&
        (seller.branch?.trim().isNotEmpty ?? false) &&
        (seller.accountNo?.trim().isNotEmpty ?? false) &&
        (seller.ifscNo?.trim().isNotEmpty ?? false);
  }

  String? _validateBankForm() {
    final holderName = _holderNameController.text.trim();
    final bankName = _bankNameController.text.trim();
    final branch = _branchController.text.trim();
    final account = _accountController.text.trim();
    final ifsc = _ifscController.text.trim().toUpperCase();

    if (holderName.isEmpty) {
      return getTranslated('enter_holder_name', context) ?? 'Enter Holder Name';
    }
    if (holderName.length < 3) {
      return getTranslated('invalid_holder_name', context) ??
          'Enter a valid account holder name';
    }
    if (bankName.isEmpty) {
      return getTranslated('enter_bank_name', context) ?? 'Enter Bank Name';
    }
    if (bankName.length < 3) {
      return getTranslated('invalid_bank_name', context) ??
          'Enter a valid bank name';
    }
    if (branch.isEmpty) {
      return getTranslated('enter_branch_name', context) ?? 'Enter Branch Name';
    }
    if (account.isEmpty) {
      return getTranslated('enter_account_no', context) ??
          'Enter Account Number';
    }
    if (!RegExp(r'^\d{9,18}$').hasMatch(account)) {
      return getTranslated('invalid_account_no', context) ??
          'Account number must be 9–18 digits';
    }
    if (ifsc.isEmpty) {
      return getTranslated('enter_ifsc_no', context) ?? 'Enter IFSC Number';
    }
    if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(ifsc)) {
      return getTranslated('invalid_ifsc_no', context) ??
          'Enter a valid IFSC code (e.g. SBIN0001234)';
    }
    return null;
  }

  String? _validateAmount(ProfileProvider withdraw) {
    final balanceText = _balanceController.text.trim();
    if (balanceText.isEmpty) {
      return getTranslated('enter_balance', context) ?? 'Enter balance';
    }

    final amount = double.tryParse(balanceText);
    if (amount == null) {
      return getTranslated('enter_valid_amount', context) ??
          'Enter a valid amount';
    }
    if (amount <= 1) {
      return getTranslated('minimum_amount', context) ??
          'Minimum amount is more than 1';
    }

    final totalEarning = withdraw.userInfoModel?.wallet?.totalEarning ?? 0;
    if (amount > totalEarning) {
      return getTranslated('insufficient_balance', context) ??
          'Insufficient Balance';
    }

    final maintain = double.tryParse(
          withdraw.userInfoModel?.wallet_maintain?.toString() ?? '0',
        ) ??
        0;
    if ((totalEarning - amount) < maintain) {
      return getTranslated('maintain_minimum_balance', context)
              ?.replaceAll('{amount}', maintain.toStringAsFixed(0)) ??
          'Maintain minimum balance of ₹${maintain.toStringAsFixed(0)}';
    }
    return null;
  }

  Future<void> _submitWithdraw(ProfileProvider withdraw) async {
    final bankError = _validateBankForm();
    if (bankError != null) {
      showCustomSnackBar(bankError, context, isToaster: true);
      return;
    }

    final amountError = _validateAmount(withdraw);
    if (amountError != null) {
      showCustomSnackBar(amountError, context, isToaster: true);
      return;
    }

    await withdraw.updateBalance(
      holderName: _holderNameController.text.trim(),
      bankName: _bankNameController.text.trim(),
      branch: _branchController.text.trim(),
      accountNo: _accountController.text.trim(),
      ifscCode: _ifscController.text.trim().toUpperCase(),
      amount: _balanceController.text.trim(),
      context: context,
    );
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _holderNameController.dispose();
    _bankNameController.dispose();
    _branchController.dispose();
    _accountController.dispose();
    _ifscController.dispose();
    _holderNameNode.dispose();
    _bankNameNode.dispose();
    _branchNode.dispose();
    _accountNode.dispose();
    _ifscNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maintain = Provider.of<ProfileProvider>(context, listen: false)
            .userInfoModel
            ?.wallet_maintain
            ?.toString() ??
        '0';
    final symbol = Provider.of<SplashProvider>(context, listen: false)
            .myCurrency
            ?.symbol ??
        '₹';

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: ColorResources.getBottomSheetColor(context),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.keyboard_arrow_down),
                ),
                const SizedBox(height: 8),
                Text(
                  getTranslated('withdraw', context) ?? 'Withdraw',
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  getTranslated('bank_details', context) ?? 'Bank Details',
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                if (_hasSavedBankDetails)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      getTranslated('using_saved_bank_details', context) ??
                          'Using your saved bank details. You can edit if needed.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                _label(
                    getTranslated('holder_name', context) ?? 'A/C Holder Name'),
                CustomTextField(
                  border: true,
                  hintText: getTranslated('holder_name_hint', context) ??
                      'Ex: John Doe',
                  controller: _holderNameController,
                  focusNode: _holderNameNode,
                  nextNode: _bankNameNode,
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.name,
                ),
                const SizedBox(height: 12),
                _label(getTranslated('bank_name', context) ?? 'Bank Name'),
                CustomTextField(
                  border: true,
                  hintText: getTranslated('bank_name_hint', context) ??
                      'Ex: City Bank',
                  controller: _bankNameController,
                  focusNode: _bankNameNode,
                  nextNode: _branchNode,
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.text,
                ),
                const SizedBox(height: 12),
                _label(getTranslated('branch_name', context) ?? 'Branch Name'),
                CustomTextField(
                  border: true,
                  hintText: getTranslated('branch_name_hint', context) ??
                      'Ex: Main Branch',
                  controller: _branchController,
                  focusNode: _branchNode,
                  nextNode: _accountNode,
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.text,
                ),
                const SizedBox(height: 12),
                _label(getTranslated('account_no', context) ?? 'A/C No.'),
                CustomTextField(
                  border: true,
                  hintText: getTranslated('account_no_hint', context) ??
                      'Ex: 1234567890',
                  controller: _accountController,
                  focusNode: _accountNode,
                  nextNode: _ifscNode,
                  textInputAction: TextInputAction.next,
                  textInputType: TextInputType.number,
                  isAmount: true,
                  maxSize: 18,
                ),
                const SizedBox(height: 12),
                _label(getTranslated('ifsc_no', context) ?? 'IFSC No.'),
                CustomTextField(
                  border: true,
                  hintText: getTranslated('ifsc_no_hint', context) ??
                      'Ex: SBIN0001234',
                  controller: _ifscController,
                  focusNode: _ifscNode,
                  textInputAction: TextInputAction.done,
                  textInputType: TextInputType.text,
                  capitalization: TextCapitalization.characters,
                  maxSize: 11,
                ),
                const SizedBox(height: 16),
                Text(
                  getTranslated('maintain_minimum_balance', context)
                          ?.replaceAll('{amount}', maintain) ??
                      'Maintain minimum balance is $maintain',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: Dimensions.fontSizeDefault,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Text(
                  getTranslated('enter_Amount', context) ?? 'Enter Amount',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: Dimensions.fontSizeDefault,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      symbol,
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeExtraLargeTwenty,
                      ),
                    ),
                    IntrinsicWidth(
                      child: TextField(
                        controller: _balanceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}'),
                          ),
                        ],
                        textInputAction: TextInputAction.done,
                        textAlign: TextAlign.center,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: 'Enter Amount',
                        ),
                      ),
                    ),
                  ],
                ),
                Image.asset(Images.inputLine),
                const SizedBox(height: 24),
                Consumer<ProfileProvider>(builder: (context, withdraw, _) {
                  if (withdraw.isLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                      ),
                    );
                  }
                  return InkWell(
                    onTap: () => _submitWithdraw(withdraw),
                    child: Card(
                      color: Theme.of(context).primaryColor,
                      child: SizedBox(
                        height: 44,
                        width: double.infinity,
                        child: Center(
                          child: Text(
                            getTranslated('withdraw', context) ?? 'Withdraw',
                            style: const TextStyle(
                              fontSize: Dimensions.fontSizeLarge,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: titilliumRegular.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: ColorResources.getHintColor(context),
          ),
        ),
      ),
    );
  }
}
