import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  int coffeeCount = 0;
  bool isDarkMode = false;
  String userName = '';
  List<String> favoriteDrinks = [];

  // Counter
  void incrementCoffee() {
    coffeeCount++;
    notifyListeners();
  }

  void decrementCoffee() {
    if (coffeeCount > 0) {
      coffeeCount--;
      notifyListeners();
    }
  }

  // Theme Toggle
  void toggleTheme() {
    isDarkMode = !isDarkMode;
    notifyListeners();
  }

  // User Name
  void setUserName(String name) {
    userName = name;
    notifyListeners();
  }

  // Favorite Drinks
  void addDrink(String drink) {
    favoriteDrinks.add(drink);
    notifyListeners();
  }

  void removeDrink(int index) {
    favoriteDrinks.removeAt(index);
    notifyListeners();
  }
}
