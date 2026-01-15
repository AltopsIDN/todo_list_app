import 'package:flutter/material.dart';

class Helper {

  static const NEED_REFRESH = true;

  static void showSnackBar(BuildContext context, String message, {Color color = Colors.red}){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: color,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 150,
            right: 16,
            left: 16,
          ),
      )
    );
  }
}