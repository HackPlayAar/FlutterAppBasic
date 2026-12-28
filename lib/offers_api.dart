import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Offer {
  const Offer({
    required this.brand,
    required this.title,
    required this.description,
    this.category = '',
  });

  final String brand;
  final String title;
  final String description;
  final String category;

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
    brand: json['brand'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String? ?? '',
  );
}

Future<List<Offer>> fetchOffers() async {
  const baseUrl = String.fromEnvironment(
    'OFFERS_API_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:8000' : '',
  );
  if (baseUrl.isEmpty) throw StateError('OFFERS_API_URL is missing.');

  final offersUri = Uri.parse(baseUrl).resolve('/offers');
  final timeout = offersUri.host.endsWith('.onrender.com')
      ? const Duration(seconds: 90)
      : const Duration(seconds: 10);
  final response = await http.get(offersUri).timeout(timeout);
  if (response.statusCode != 200) {
    throw StateError('Offers API returned HTTP ${response.statusCode}.');
  }

  final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
  return [for (final row in rows) Offer.fromJson(row as Map<String, dynamic>)];
}
