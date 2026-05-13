import 'dart:async';
import 'package:flutter/material.dart';
import '../models/card_model.dart';

class GameProvider extends ChangeNotifier {
  static const List<String> _emojis = [
    '🐱', '🦓', '🐶', '🐸',
    '🦊', '🐼', '🐨', '🦁',
    '🐯', '🦋',
  ];

  List<CardModel> cards = [];
  int? firstFlippedIndex;
  int? secondFlippedIndex;
  bool isChecking = false;
  int moves = 0;
  int matchedPairs = 0;
  bool gameWon = false;

  GameProvider() { _initGame(); }

  void _initGame() {
    final doubled = [..._emojis, ..._emojis];
    doubled.shuffle();
    cards = List.generate(doubled.length, (i) => CardModel(id: i, emoji: doubled[i]));
    firstFlippedIndex = null;
    secondFlippedIndex = null;
    isChecking = false;
    moves = 0;
    matchedPairs = 0;
    gameWon = false;
    notifyListeners();
  }

  void restart() => _initGame();

  void flipCard(int index) {
    if (isChecking) return;
    if (cards[index].isFlipped) return;
    if (cards[index].isMatched) return;
    cards[index] = cards[index].copyWith(isFlipped: true);
    notifyListeners();
    if (firstFlippedIndex == null) {
      firstFlippedIndex = index;
    } else {
      secondFlippedIndex = index;
      moves++;
      isChecking = true;
      notifyListeners();
      _checkMatch();
    }
  }

  void _checkMatch() {
    final a = firstFlippedIndex!;
    final b = secondFlippedIndex!;
    if (cards[a].emoji == cards[b].emoji) {
      cards[a] = cards[a].copyWith(isMatched: true);
      cards[b] = cards[b].copyWith(isMatched: true);
      matchedPairs++;
      firstFlippedIndex = null;
      secondFlippedIndex = null;
      isChecking = false;
      if (matchedPairs == _emojis.length) gameWon = true;
      notifyListeners();
    } else {
      Timer(const Duration(milliseconds: 900), () {
        cards[a] = cards[a].copyWith(isFlipped: false);
        cards[b] = cards[b].copyWith(isFlipped: false);
        firstFlippedIndex = null;
        secondFlippedIndex = null;
        isChecking = false;
        notifyListeners();
      });
    }
  }
}
