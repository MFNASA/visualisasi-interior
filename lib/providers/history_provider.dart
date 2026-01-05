import 'package:flutter/material.dart';

class HistoryProvider with ChangeNotifier {
  final List<String> _history = [];

  List<String> get history => _history;

  void addImage(String path) {
    _history.add(path);
    notifyListeners();
  }
}
