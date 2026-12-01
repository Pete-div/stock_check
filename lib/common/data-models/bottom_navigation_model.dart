import 'package:flutter/material.dart';

class BottomNavigationModel {
  String title;
  String? stringIcon;
  String? activeStringIcon;
  Widget screen;

  BottomNavigationModel({
    required this.title,
    this.stringIcon,
    this.activeStringIcon,
    required this.screen,
  });
}
