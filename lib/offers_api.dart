import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Offer {
  const Offer({
    required this.id,
    required this.offerKey,
    required this.brand,
    required this.title,
    required this.description,
    required this.category,
    this.expiresOn,
  });

  final int id;
  final String offerKey;
  final String brand;
  final String title;
  final String description;
  final String category;
  final String? expiresOn;

  factory Offer.fromJson(
    Map<String, dynamic> json,
  ) {
    return Offer(
      id: json['id'] as int,
      offerKey: json['offer_key'] as String,
      brand: json['brand'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      expiresOn: json['expires_on'] as String?,
    );
  }
}

Future<List<Offer>> fetchOffers() async {
  const baseUrl = String.fromEnvironment(
    'OFFERS_API_URL',
    defaultValue: kDebugMode
        ? 'http://10.0.2.2:8000'
        : '',
  );

  if (baseUrl.isEmpty) {
    throw StateError('OFFERS_API_URL is missing');
  }

  final uri = Uri.parse(baseUrl).resolve('/offers');

  final response = await http
      .get(uri)
      .timeout(
        const Duration(seconds: 90),
      );

  if (response.statusCode != 200) {
    throw Exception(
      'Offers API error: ${response.statusCode}',
    );
  }

  final data = jsonDecode(
    utf8.decode(response.bodyBytes),
  ) as List<dynamic>;

  return [
    for (final row in data)
      Offer.fromJson(
        row as Map<String, dynamic>,
      ),
  ];
}