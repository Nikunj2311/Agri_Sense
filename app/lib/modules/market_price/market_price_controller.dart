import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MarketPriceController extends GetxController {
  final Dio _dio = Dio();
  
  // Replace with the exact API Key and preferred Resource ID
  static String get _apiKey => dotenv.env['MARKET_API_KEY'] ?? '';
  final String _resourceId = '9ef84268-d588-465a-a308-a864a43d0070'; 
  
  final query = ''.obs;
  final isLoading = false.obs;
  final results = <dynamic>[].obs;
  final errorMessage = ''.obs;

  // Analytics
  final averagePrice = 0.0.obs;
  final highestPrice = 0.0.obs;
  final lowestPrice = 0.0.obs;
  final highestState = ''.obs;
  final lowestState = ''.obs;
  
  // Graph Data: Map of State -> Average Price in that State
  final stateAverages = <String, double>{}.obs;


  void searchMarketPrice(String cropName) async {
    if (cropName.trim().isEmpty) {
      errorMessage.value = 'Please enter a crop name.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    results.clear();

    try {
      final url = 'https://api.data.gov.in/resource/$_resourceId';
      final response = await _dio.get(
        url,
        queryParameters: {
          'api-key': _apiKey,
          'format': 'json',
          'limit': 50,
          'filters[commodity]': cropName.trim(),
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data['records'] != null) {
          final List records = data['records'];
          if (records.isEmpty) {
            errorMessage.value = 'No market data found for "$cropName". Try another crop.';
          } else {
            results.assignAll(records);
            _calculateAnalytics(records);
          }
        } else {
          errorMessage.value = 'Invalid data received from government API.';
        }
      } else {
        errorMessage.value = 'Failed to fetch data (Status: ${response.statusCode})';
      }
    } catch (e) {
      errorMessage.value = 'Network error: Failed to fetch market prices.';
    } finally {
      isLoading.value = false;
    }
  }

  void _calculateAnalytics(List records) {
    double total = 0;
    double highest = 0;
    double lowest = double.infinity;
    String highState = '';
    String lowState = '';
    int count = 0;
    
    Map<String, List<double>> statePrices = {};

    for (var r in records) {
      final priceStr = r['modal_price']?.toString() ?? r['msp_rate']?.toString() ?? '0';
      final price = double.tryParse(priceStr) ?? 0.0;
      final state = r['state']?.toString() ?? 'Unknown';

      if (price > 0) {
        total += price;
        count++;

        if (price > highest) {
          highest = price;
          highState = state;
        }
        if (price < lowest) {
          lowest = price;
          lowState = state;
        }

        if (!statePrices.containsKey(state)) {
          statePrices[state] = [];
        }
        statePrices[state]!.add(price);
      }
    }

    if (count > 0) {
      averagePrice.value = total / count;
      highestPrice.value = highest;
      lowestPrice.value = lowest == double.infinity ? 0 : lowest;
      highestState.value = highState;
      lowestState.value = lowState;

      // Calculate state-wise average for the graph
      final Map<String, double> tempAverages = {};
      statePrices.forEach((key, values) {
        final stateAvg = values.reduce((a, b) => a + b) / values.length;
        tempAverages[key] = stateAvg;
      });
      stateAverages.value = tempAverages;
    } else {
      averagePrice.value = 0;
      highestPrice.value = 0;
      lowestPrice.value = 0;
      stateAverages.clear();
    }
  }

  void reset() {
    query.value = '';
    results.clear();
    errorMessage.value = '';
    averagePrice.value = 0;
    highestPrice.value = 0;
    lowestPrice.value = 0;
    stateAverages.clear();
  }
}
