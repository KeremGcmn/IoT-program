import 'package:flutter/material.dart';

// Oda tipi enum'u
enum RoomType {
  babyRoom('Bebek Odası', Icons.child_care),
  kitchen('Mutfak', Icons.kitchen),
  bedroom('Yatak Odası', Icons.bed);

  final String label;
  final IconData icon;
  const RoomType(this.label, this.icon);
}

// Oda tipine göre önerilen değerler
class RoomPresets {
  static Map<RoomType, Map<String, double>> presets = {
    RoomType.babyRoom: {
      'temperature': 21.0,
      'humidity': 55.0,
      'mq135': 500.0,
      'ldr': 800.0,
    },
    RoomType.kitchen: {
      'temperature': 19.0,
      'humidity': 45.0,
      'mq135': 800.0,
      'ldr': 1000.0,
    },
    RoomType.bedroom: {
      'temperature': 18.0,
      'humidity': 50.0,
      'mq135': 600.0,
      'ldr': 600.0,
    },
  };
}
