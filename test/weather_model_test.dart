import 'package:flutter_test/flutter_test.dart';
import 'package:meteo_app/models/weather_model.dart';

void main() {
  test('WeatherModel parse une réponse OpenWeather', () {
    final model = WeatherModel.fromJson(<String, dynamic>{
      'name': 'Paris',
      'visibility': 10000,
      'main': <String, dynamic>{
        'temp': 17,
        'feels_like': 16.4,
        'temp_min': 15,
        'temp_max': 18,
        'humidity': 50,
        'pressure': 1023,
      },
      'sys': <String, dynamic>{
        'country': 'FR',
        'sunrise': 1712550000,
        'sunset': 1712598000,
      },
      'wind': <String, dynamic>{'speed': 2.1, 'deg': 45},
      'weather': <Map<String, dynamic>>[
        <String, dynamic>{'description': 'ciel dégagé', 'icon': '01d'},
      ],
    });

    expect(model.cityName, 'Paris');
    expect(model.temperature, 17.0);
    expect(model.windSpeed, 2.1);
    expect(model.iconCode, '01d');
  });
}
