import 'package:flutter/foundation.dart';

class WeatherService {
  // Using a mock or a free API for demonstration
  // In a real app, you would use OpenWeatherMap or similar
  
  Future<Map<String, dynamic>> getDestinationWeather(String destination) async {
    try {
      // For demo purposes, we return a simulated response
      // In production, you would call:
      // final response = await http.get(Uri.parse('https://api.weatherapi.com/v1/current.json?key=YOUR_KEY&q=$destination'));
      
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
      
      final city = destination.split(',').first.trim();
      
      // Basic logic to vary weather based on city name for demo
      if (city.toLowerCase().contains('bangalore')) {
        return {
          'temp': 24,
          'condition': 'Cloudy',
          'icon': 'cloudy',
          'high': 26,
          'low': 19,
          'traffic': 'Light',
          'event': 'Tech Summit in Whitefield (Expect local delays)'
        };
      } else if (city.toLowerCase().contains('mumbai')) {
        return {
          'temp': 30,
          'condition': 'Humid',
          'icon': 'sunny',
          'high': 32,
          'low': 25,
          'traffic': 'Heavy',
          'event': 'Cricket Match at Wankhede'
        };
      }
      
      return {
        'temp': 28,
        'condition': 'Sunny',
        'icon': 'sunny',
        'high': 30,
        'low': 22,
        'traffic': 'Moderate',
        'event': 'None'
      };
    } catch (e) {
      debugPrint('Error fetching weather: $e');
      return {
        'temp': 25,
        'condition': 'Clear',
        'icon': 'sunny',
        'high': 27,
        'low': 20
      };
    }
  }
}
