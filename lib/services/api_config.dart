class ApiConfig {
  ApiConfig._();

  static const String host = 'api.openweathermap.org';
  static const String weatherPath = '/data/2.5/weather';
  static const String units = 'metric';
  static const String language = 'fr';
  static const String apiKey = '66e2dd79fc27ae4af5f68e8e87af4df4';

  static Uri weatherUri({required String city, String? apiKeyOverride}) {
    return Uri.https(host, weatherPath, <String, String>{
      'q': city,
      'appid': apiKeyOverride ?? apiKey,
      'units': units,
      'lang': language,
    });
  }
}
