import 'package:flutter/material.dart';
import 'package:orchids/features/auth/login_screen.dart';
import 'package:orchids/features/orders/order_cancel.dart';
import 'package:orchids/features/catalog/catalog_screen.dart';
import 'package:orchids/features/home/homescreen.dart';
import 'package:orchids/features/product/product_screen.dart';
import 'package:orchids/features/section/section_screen.dart';

class MyRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case LoginScreen.routeName:
        return MaterialPageRoute(builder: (context) => LoginScreen());

      case HomeScreen.routeName:
        return MaterialPageRoute(builder: (context) => HomeScreen());

      case CatalogScreen.routeName:
        return MaterialPageRoute(builder: (context) => CatalogScreen());
      case ProductScreen.routeName:
        return MaterialPageRoute(builder: (context) => ProductScreen());
      case SectionScreen.routeName:
        return MaterialPageRoute(builder: (context) => SectionScreen());

      case OrderCancelScreen.routeName:
        return MaterialPageRoute(builder: (context) => OrderCancelScreen());
      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(
              child: Text("something went wrong"),
            ),
          ),
        );
    }
  }
}
