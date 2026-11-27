// import 'package:flutter/material.dart';

import 'dart:io';

void main() {
  var order = [];
  print(
    "Добро пожаловать в пиццерию! Сделайте заказ, выбрав пиццу, размер и добавки.",
  );

  void addMenu() {
    Map<String, int> menu = {
      "1. Ветчина и грибы": 1750,
      "2. Сырная": 1500,
      "3. Охотничья": 1880,
      "4. Ветчина и сыр": 2000,
    };
    for (var entry in menu.entries) {
      print('${entry.key}: ${entry.value} тг.');
    }

    stdout.write("Введите номер позиции для заказа:    ");

    int? number = int.parse(stdin.readLineSync()!) - 1;
    if (number < 0 || number >= menu.length) {
      print("Неверный номер позиции. Пожалуйста, выберите корректный номер.");
      addMenu(); // Рекурсивно вызываем функцию для повторного выбора
    } else {
      order.add(menu.entries.elementAt(number));
      print(
        "Вы выбрали: пицца №${menu.entries.elementAt(number).key} за ${menu.entries.elementAt(number).value} тг.",
      );
    }
    print("Вывожу forEach");
    menu.forEach((key, value) => print('Key is $key and value is $value'));
    print("Вывожу where, где значение больше 1800");
    print(menu.values.where((value) => value > 1800).toList());
  }

  void addSize() {
    Map<String, int> size = {
      "1. 25cm (S)": 0,
      "2. 30cm (M)": 600,
      "3. 35cm (L)": 1200,
    };
    for (var entry in size.entries) {
      print('${entry.key}: ${entry.value} тг.');
    }
    stdout.write("Выберите размер пиццы:    ");
    int? number = int.parse(stdin.readLineSync()!) - 1;
    if (number < 0 || number >= size.length) {
      print("Неверный номер размера. Пожалуйста, выберите корректный номер.");
      addSize(); // Рекурсивно вызываем функцию для повторного выбора
    } else {
      order.add(size.entries.elementAt(number));
      print(
        "Вы выбрали: размер пиццы №${size.entries.elementAt(number).key} за ${size.entries.elementAt(number).value} тг.",
      );
    }
  }

  void addSupp() {
    Map<String, int> supplements = {
      "1. Моцарелла": 450,
      "2. Халапеньо": 250,
      "3. Шаминьоны": 300,
    };
    for (var entry in supplements.entries) {
      print('${entry.key}: ${entry.value} тг.');
    }
    stdout.write("Выберите добавку:    ");
    int? number = int.parse(stdin.readLineSync()!) - 1;
    if (number < 0 || number >= supplements.length) {
      print("Неверный номер добавки. Пожалуйста, выберите корректный номер.");
      addSupp(); // Рекурсивно вызываем функцию для повторного выбора
    } else {
      print(
        "Вы выбрали: добавка №${supplements.entries.elementAt(number).key} за ${supplements.entries.elementAt(number).value} тг.",
      );
      order.add(supplements.entries.elementAt(number));
    }
  }

  // print (order);
  // print('Заказ на данный момент: ${order[0].value}');

  // print('Заказ на данный момент: ${order}');

  addMenu();
  addSize();
  addSupp();
  print('Заказ: $order');

  void changeOrder() {
    stdout.write("Хотите изменить заказ? (Y/N):    ");
    String? answer = stdin.readLineSync();
    if (answer == "Y" || answer == "y") {
      stdout.write(
        "Что вы хотите изменить? (1 - пицца, 2 - размер, 3 - добавка):    ",
      );
      int? choice = int.parse(stdin.readLineSync()!);
      if (choice < 1 || choice > 3) {
        print("Неверный выбор. Пожалуйста, выберите корректный вариант.");
        changeOrder(); // Рекурсивно вызываем функцию для повторного выбора
      } else if (choice == 1) {
        addMenu();
      } else if (choice == 2) {
        addSize();
      } else if (choice == 3) {
        addSupp();
      }
    } else {
      print("Спасибо за заказ!");
    }
  }

  changeOrder();

  final CheckCard = () {
    stdout.write('У вас есть скидочная карта? (Y/N):    ');
    String? cardAnswer = stdin.readLineSync();
    if (cardAnswer == "Y" || cardAnswer == "y") {
      print('Вы получаете 10% скидку на общий чек.');
    } else {
      print('Вы не получаете скидку на общий чек.');
    }
  };
  dynamic sum = 0;
  stdout.write('У вас есть скидочная карта? (Y/N):    ');
  String? cardAnswer = stdin.readLineSync();
  for (var item in order) {
    sum += item.value;
  }
  if (cardAnswer == "Y" || cardAnswer == "y") {
    print('Вы получаете 10% скидку на общий чек.');
    sum = sum * 0.9;
  } else {
    print('Вы не получаете скидку на общий чек.');
  }

  print('-------------------------------');
  print('ВАШ ЧЕК:');
  for (var item in order) {
    print('${item.key}: ${item.value} тг.');
  }
  print('-------------------------------');

  print('Общая сумма заказа: ${sum} тг.');
  print('-------------------------------');

  print('Спасибо за заказ! Приятного аппетита!');
}
