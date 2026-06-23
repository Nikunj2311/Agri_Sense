// lib/core/utils/app_routes.dart

import 'package:get/get.dart';
import '../../modules/home/home_view.dart';
import '../../modules/disease_detection/disease_view.dart';
import '../../modules/disease_detection/disease_result_view.dart';
import '../../modules/yield_prediction/yield_view.dart';
import '../../modules/yield_prediction/yield_result_view.dart';
import '../../modules/history/history_view.dart';
import '../../modules/weather/weather_view.dart';
import '../../modules/market_price/market_price_view.dart';
import '../../modules/rx_doctor/rx_view.dart';
import '../../modules/scheme_match/scheme_view.dart'; // Added import for SchemeView
import '../../modules/hsi/hsi_view.dart';
import '../../modules/hsi/hsi_result_view.dart';

import '../../modules/home/home_binding.dart';
import '../../modules/disease_detection/disease_binding.dart';
import '../../modules/yield_prediction/yield_binding.dart';
import '../../modules/history/history_binding.dart';
import '../../modules/weather/weather_binding.dart';
import '../../modules/market_price/market_price_binding.dart';
import '../../modules/rx_doctor/rx_binding.dart';
import '../../modules/scheme_match/scheme_binding.dart'; // Added import for SchemeBinding
import '../../modules/hsi/hsi_binding.dart';

class AppRoutes {
  static const home = '/';
  static const disease = '/detect';
  static const diseaseResult = '/disease-result';
  static const yield_ = '/predict';
  static const yieldResult = '/yield-result';
  static const history = '/history';
  static const weather = '/weather';
  static const String marketPrice = '/market-price';
  static const String rxDoctor = '/rx-doctor';
  static const String scheme = '/scheme-match'; // Added route for Scheme
  static const String hsi = '/hsi';
  static const String hsiResult = '/hsi-result';
  static const String signIn = '/sign-in';

  static final pages = [
    GetPage(
      name: home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: disease,
      page: () => const DiseaseView(),
      binding: DiseaseBinding(),
    ),
    GetPage(
      name: diseaseResult,
      page: () => const DiseaseResultView(),
      binding: DiseaseBinding(),
    ),
    GetPage(
      name: yield_,
      page: () => const YieldView(),
      binding: YieldBinding(),
    ),
    GetPage(
      name: yieldResult,
      page: () => const YieldResultView(),
      binding: YieldBinding(),
    ),
    GetPage(
      name: history,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: weather,
      page: () => const WeatherView(),
      binding: WeatherBinding(),
    ),
    GetPage(
      name: marketPrice,
      page: () => const MarketPriceView(),
      binding: MarketPriceBinding(),
    ),
    GetPage(
      name: rxDoctor,
      page: () => const RxView(),
      binding: RxBinding(),
    ),
    GetPage(
      name: scheme,
      page: () => const SchemeView(),
      binding: SchemeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: hsi,
      page: () => const HsiView(),
      binding: HsiBinding(),
    ),
    GetPage(
      name: hsiResult,
      page: () => const HsiResultView(),
      binding: HsiBinding(),
    ),
    // GetPage(
    //   name: signIn,
    //   page: () => const SignInView(),
    //   binding: SignInBinding(),
    //   transition: Transition.rightToLeft,
    // ),
  ];
}
