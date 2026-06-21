import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeatherUtils {
  WeatherUtils._();

  static List<Color> getGradientColors(String iconCode) {
    if (iconCode.endsWith('n')) {
      return const <Color>[Color(0xFF071A3D), Color(0xFF183B68)];
    }
    if (iconCode.startsWith('01')) {
      return const <Color>[Color(0xFF2196F3), Color(0xFF82CCFF)];
    }
    if (iconCode.startsWith('09') || iconCode.startsWith('10')) {
      return const <Color>[Color(0xFF27496D), Color(0xFF5682A3)];
    }
    if (iconCode.startsWith('11')) {
      return const <Color>[Color(0xFF232526), Color(0xFF414345)];
    }
    if (iconCode.startsWith('13')) {
      return const <Color>[Color(0xFF7F9EAA), Color(0xFFE3F2F7)];
    }
    return const <Color>[Color(0xFF536976), Color(0xFF8DA7B6)];
  }

  static String getWeatherEmoji(String iconCode) {
    if (iconCode.endsWith('n')) return '🌙';
    if (iconCode.startsWith('01')) return '☀️';
    if (iconCode.startsWith('02')) return '🌤️';
    if (iconCode.startsWith('03') || iconCode.startsWith('04')) return '☁️';
    if (iconCode.startsWith('09') || iconCode.startsWith('10')) return '🌧️';
    if (iconCode.startsWith('11')) return '⛈️';
    if (iconCode.startsWith('13')) return '❄️';
    return '🌫️';
  }

  static String formatTemp(double temp) => '${temp.round()}°C';
  static String formatTime(DateTime dateTime) =>
      DateFormat.Hm('fr_FR').format(dateTime);
  static String formatDate(DateTime dateTime) =>
      DateFormat('EEEE d MMMM y', 'fr_FR').format(dateTime);

  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  static String windDirection(int degree) {
    const directions = <String>['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
    return directions[((degree % 360) / 45).round() % 8];
  }
}
