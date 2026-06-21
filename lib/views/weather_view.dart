import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:meteo_app/controllers/weather_controller.dart';
import 'package:meteo_app/models/weather_model.dart';
import 'package:meteo_app/utils/weather_utils.dart';
import 'package:meteo_app/widgets/weather_widgets.dart';
import 'package:provider/provider.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  WeatherController? _weatherController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<WeatherController>();
    if (!identical(controller, _weatherController)) {
      _weatherController?.removeListener(_onWeatherChanged);
      _weatherController = controller..addListener(_onWeatherChanged);
    }
  }

  void _onWeatherChanged() {
    if (_weatherController?.status == WeatherStatus.success) {
      _fadeController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _weatherController?.removeListener(_onWeatherChanged);
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherController>(
      builder: (context, controller, _) {
        final colors = WeatherUtils.getGradientColors(
          controller.weather?.iconCode ?? '01d',
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            systemNavigationBarColor: colors.last,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarDividerColor: colors.last,
          ),
          child: Scaffold(
            backgroundColor: colors.last,
            body: SizedBox.expand(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: colors,
                  ),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(Icons.wb_sunny_outlined),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Application Météo',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Actualiser',
                                  onPressed: controller.hasData
                                      ? () => controller.fetchWeather(
                                          controller.weather!.cityName,
                                        )
                                      : null,
                                  icon: const Icon(Icons.refresh),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            WeatherSearchBar(
                              controller: _searchController,
                              onSearch: controller.fetchWeather,
                              suggestions: controller.searchHistory,
                              isLoading: controller.isLoading,
                            ),
                            const SizedBox(height: 22),
                            switch (controller.status) {
                              WeatherStatus.initial =>
                                const WeatherInitialWidget(),
                              WeatherStatus.loading =>
                                const WeatherLoadingWidget(),
                              WeatherStatus.error => WeatherErrorWidget(
                                message: controller.errorMessage,
                                onRetry: controller.retry,
                              ),
                              WeatherStatus.success => FadeTransition(
                                opacity: _fadeAnimation,
                                child: _WeatherDataView(
                                  weather: controller.weather!,
                                ),
                              ),
                            },
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeatherDataView extends StatelessWidget {
  const _WeatherDataView({required this.weather});

  final WeatherModel weather;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _GlassPanel(
          child: Column(
            children: <Widget>[
              Text(
                '📍 ${weather.cityName}, ${weather.country}',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                WeatherUtils.capitalize(
                  WeatherUtils.formatDate(DateTime.now()),
                ),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    WeatherUtils.getWeatherEmoji(weather.iconCode),
                    style: const TextStyle(fontSize: 62),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    WeatherUtils.formatTemp(weather.temperature),
                    style: const TextStyle(
                      fontSize: 58,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
              Text(
                WeatherUtils.capitalize(weather.description),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Ressenti ${WeatherUtils.formatTemp(weather.feelsLike)}  •  '
                'Min ${WeatherUtils.formatTemp(weather.tempMin)}  •  '
                'Max ${WeatherUtils.formatTemp(weather.tempMax)}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.42,
          children: <Widget>[
            WeatherDetailCard(
              icon: Icons.water_drop_outlined,
              label: 'Humidité',
              value: '${weather.humidity} %',
              iconColor: const Color(0xFF9EDCFF),
            ),
            WeatherDetailCard(
              icon: Icons.air,
              label: 'Vent',
              value:
                  '${weather.windSpeed.toStringAsFixed(1)} m/s ${WeatherUtils.windDirection(weather.windDegree)}',
              iconColor: const Color(0xFFB8F2D0),
            ),
            WeatherDetailCard(
              icon: Icons.speed,
              label: 'Pression',
              value: '${weather.pressure} hPa',
              iconColor: const Color(0xFFE8B4FF),
            ),
            WeatherDetailCard(
              icon: Icons.visibility_outlined,
              label: 'Visibilité',
              value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
              iconColor: const Color(0xFFFFE48A),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _GlassPanel(
          child: Row(
            children: <Widget>[
              Expanded(
                child: _SunTime(
                  icon: Icons.wb_sunny_outlined,
                  label: 'Lever',
                  value: WeatherUtils.formatTime(weather.sunrise),
                ),
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white.withValues(alpha: 0.25),
              ),
              Expanded(
                child: _SunTime(
                  icon: Icons.nightlight_outlined,
                  label: 'Coucher',
                  value: WeatherUtils.formatTime(weather.sunset),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: child,
    );
  }
}

class _SunTime extends StatelessWidget {
  const _SunTime({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: const Color(0xFFFFD56A)),
        const SizedBox(height: 6),
        Text(label),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
