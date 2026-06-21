import 'package:flutter/foundation.dart';
import 'package:meteo_app/models/weather_model.dart';
import 'package:meteo_app/services/weather_exception.dart';
import 'package:meteo_app/services/weather_service.dart';

enum WeatherStatus { initial, loading, success, error }

class WeatherController extends ChangeNotifier {
  WeatherController(this._service);

  final WeatherService _service;
  WeatherStatus _status = WeatherStatus.initial;
  WeatherModel? _weather;
  String _errorMessage = '';
  String _lastCity = '';
  final List<String> _searchHistory = <String>[];

  WeatherStatus get status => _status;
  WeatherModel? get weather => _weather;
  String get errorMessage => _errorMessage;
  List<String> get searchHistory => List.unmodifiable(_searchHistory);
  bool get isLoading => _status == WeatherStatus.loading;
  bool get hasData => _status == WeatherStatus.success && _weather != null;
  bool get hasError => _status == WeatherStatus.error;

  Future<void> fetchWeather(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) {
      _status = WeatherStatus.error;
      _errorMessage = 'Veuillez saisir le nom d’une ville.';
      notifyListeners();
      return;
    }

    _lastCity = normalizedCity;
    _status = WeatherStatus.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _weather = await _service.fetchWeather(normalizedCity);
      _addToHistory(_weather!.cityName);
      _status = WeatherStatus.success;
    } on WeatherException catch (error) {
      _errorMessage = error.message;
      _status = WeatherStatus.error;
    } catch (_) {
      _errorMessage = 'Une erreur inattendue est survenue.';
      _status = WeatherStatus.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> retry() async {
    if (_lastCity.isNotEmpty) {
      await fetchWeather(_lastCity);
    }
  }

  void _addToHistory(String city) {
    _searchHistory.removeWhere(
      (item) => item.toLowerCase() == city.toLowerCase(),
    );
    _searchHistory.insert(0, city);
    if (_searchHistory.length > 5) {
      _searchHistory.removeRange(5, _searchHistory.length);
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
