import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'weather_event.dart';
import 'weather_state.dart';
import 'weather_model.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  WeatherBloc() : super(WeatherInitial()) {
    on<FetchWeather>(_onFetchWeather);
  }

  Future<void> _onFetchWeather(
      FetchWeather event, Emitter<WeatherState> emit) async {
    emit(WeatherLoading());

    try {
      final url = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=${event.cityName}&appid=ВАШ_API_KEY&units=metric&lang=ru');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final weather = Weather.fromJson(json.decode(response.body));
        emit(WeatherLoaded(weather));
      } else if (response.statusCode == 404) {
        emit(const WeatherError("Город не найден"));
      } else {
        emit(WeatherError("Ошибка: ${response.statusCode}"));
      }
    } catch (e) {
      emit(WeatherError("Ошибка: $e"));
    }
  }
}
