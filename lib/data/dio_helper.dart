import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:rent_rest/data/base_url.dart';
import 'package:easy_localization/easy_localization.dart'; // to get current locale

class DioHelper {
  static late Dio dio;
  static String lang = 'en'; // default language

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: '${BaseUrl.base_url}/api/',
        receiveDataWhenStatusError: true,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );
  }

  // Call this whenever the locale changes
  static void setLanguage(String newLang) {
    lang = newLang;
  }

  static Options _options({
    String? token,
    String? contentType,
  }) {
    return Options(
      headers: {
        'lang': lang, // use the global lang
        'Accept': 'application/json',
        if (token != null) 'Authorization': token,
      },
      contentType: contentType,
    );
  }

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) {
    return dio.get(
      url,
      queryParameters: query,
      options: _options(token: token, contentType: Headers.jsonContentType),
    );
  }

  static Future<Response> postData({
    required String url,
    Map<String, dynamic>? query,
    required dynamic data,
    String? token,
  }) {
    final isForm = data is FormData;

    return dio.post(
      url,
      queryParameters: query,
      data: data,
      options: _options(
        token: token,
        contentType: isForm ? 'multipart/form-data' : Headers.jsonContentType,
      ),
    );
  }

  static Future<Response> putData({
    required String url,
    Map<String, dynamic>? query,
    required dynamic data,
    String? token,
  }) {
    final isForm = data is FormData;

    return dio.put(
      url,
      queryParameters: query,
      data: data,
      options: _options(
        token: token,
        contentType: isForm ? 'multipart/form-data' : Headers.jsonContentType,
      ),
    );
  }

  static Future<Response> deleteData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) {
    return dio.delete(
      url,
      queryParameters: query,
      options: _options(token: token, contentType: Headers.jsonContentType),
    );
  }
}

void onLocaleChanged(BuildContext context, Locale newLocale) {
  context.setLocale(newLocale); // change EasyLocalization locale
  DioHelper.setLanguage(newLocale.languageCode); // update DioHelper
}