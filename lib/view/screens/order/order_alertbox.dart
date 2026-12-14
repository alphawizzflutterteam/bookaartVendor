import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/navigator_service.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';

import 'order_service.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key}) : super(key: key);

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool isNewOrderArrived = false;
  StreamSubscription<bool>? _orderSub;

  @override
  void initState() {
    super.initState();
    _orderSub = OrderService(context).orderCheckStream.listen((isNewOrder) {
      if (!mounted) return;
      setState(() => isNewOrderArrived = isNewOrder);

      if (!isNewOrder) return;

      final dialogContext =
          AppNavigator.context ?? navigatorKey.currentContext;
      if (dialogContext == null) return;

      showDialog(
        context: dialogContext,
        builder: (BuildContext ctx) {
          return AlertDialog(
            title: Text(
              getTranslated('new_order_arrived', ctx) ?? 'New Order Arrived',
            ),
            content: Text(
              getTranslated('new_order_message', ctx) ??
                  'You have a new order!',
            ),
            actions: <Widget>[
              TextButton(
                child: Text(getTranslated('ok', ctx) ?? 'OK'),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          );
        },
      );
    });
  }

  @override
  void dispose() {
    _orderSub?.cancel();
    super.dispose();
  }

  void closeDialog() {
    setState(() => isNewOrderArrived = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          getTranslated('new_order_arrived', context) ??
              'New Order Notification',
        ),
      ),
      body: Center(
        child: isNewOrderArrived
            ? AlertDialog(
                title: Text(
                  getTranslated('new_order_arrived', context) ??
                      'New Order Arrived',
                ),
                content: Text(
                  getTranslated('new_order_message', context) ??
                      'You have a new order!',
                ),
                actions: <Widget>[
                  TextButton(
                    child: Text(getTranslated('close', context) ?? 'Close'),
                    onPressed: closeDialog,
                  ),
                ],
              )
            : Text(
                getTranslated('no_new_order', context) ??
                    'No new order right now',
                style: const TextStyle(fontSize: 18),
              ),
      ),
    );
  }
}
