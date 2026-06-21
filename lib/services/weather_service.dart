import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:meteo_app/models/weather_model.dart';
import 'package:meteo_app/services/api_config.dart';
import 'package:meteo_app/services/weather_exception.dart';

class WeatherService {
  WeatherService({String? apiKey, http.Client? client})
    : _apiKey = apiKey ?? ApiConfig.apiKey,
      _client = client ?? http.Client();

  final String _apiKey;
  final http.Client _client;

  Future<WeatherModel> fetchWeather(String city) async {
    if (_apiKey.trim().isEmpty) {
      throw const WeatherException(
        'Clé API absente. Lancez l’application avec OPENWEATHER_API_KEY.',
      );
    }

    final uri = ApiConfig.weatherUri(city: city, apiKeyOverride: _apiKey);

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 12));

      switch (response.statusCode) {
        case 200:
          return WeatherModel.fromJson(
            jsonDecode(response.body) as Map<String, dynamic>,
          );
        case 401:
          throw const WeatherException(
            'Clé API invalide. Vérifiez votre configuration.',
          );
        case 404:
          throw WeatherException(
            'Ville « $city » introuvable. Vérifiez l’orthographe.',
          );
        case 429:
          throw const WeatherException(
            'Limite de requêtes atteinte. Réessayez plus tard.',
          );
        default:
          throw WeatherException('Erreur serveur (${response.statusCode}).');
      }
    } on WeatherException {
      rethrow;
    } on SocketException {
      throw const WeatherException(
        'Connexion impossible. Vérifiez votre accès à Internet.',
      );
    } on FormatException {
      throw const WeatherException('Réponse météo invalide reçue du serveur.');
    } catch (_) {
      throw const WeatherException(
        'Une erreur réseau est survenue. Réessayez.',
      );
    }
  }

  void dispose() => _client.close();
}
