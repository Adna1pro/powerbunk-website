import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;
import 'package:http/http.dart' as http;
import 'package:powerbunkhost/services/google_api.dart';

class PlaceSuggestion {
  const PlaceSuggestion(this.placeId, this.primary, this.secondary);
  final String placeId;
  final String primary;
  final String secondary;
}

class PlaceAddress {
  const PlaceAddress(this.title, this.subtitle);
  final String title;
  final String subtitle;
}

/// Google Places (New) + Geocoding over REST.
/// Later this can be swapped for calls to your own backend.
class PlacesService {
  static const Duration _timeout = GoogleApi.timeout;

  /// One token per search session (typing + the final pick) keeps billing per session.
  String newSession() {
    final r = Random.secure();
    return List.generate(32, (_) => r.nextInt(16).toRadixString(16)).join();
  }

  Future<List<PlaceSuggestion>> autocomplete(
      String input, {
        required String session,
        LatLng? near,
      }) async {
    final res = await http
        .post(
      Uri.parse('https://places.googleapis.com/v1/places:autocomplete'),
      headers: GoogleApi.headers(
        json: true,
        fieldMask: 'suggestions.placePrediction.placeId,'
            'suggestions.placePrediction.structuredFormat',
      ),
      body: jsonEncode({
        'input': input,
        'sessionToken': session,
        'includedRegionCodes': ['in'],
        if (near != null)
          'locationBias': {
            'circle': {
              'center': {
                'latitude': near.latitude,
                'longitude': near.longitude,
              },
              'radius': 30000.0,
            },
          },
      }),
    )
        .timeout(_timeout);
    if (res.statusCode != 200) {
      GoogleApi.log('Autocomplete', res.statusCode, res.body);
      throw Exception('Autocomplete ${res.statusCode}');
    }
    final List list = (jsonDecode(res.body)['suggestions'] as List?) ?? [];
    return list
        .map((e) => e['placePrediction'])
        .where((p) => p != null)
        .map<PlaceSuggestion>((p) => PlaceSuggestion(
      p['placeId'] as String,
      (p['structuredFormat']?['mainText']?['text'] ?? '') as String,
      (p['structuredFormat']?['secondaryText']?['text'] ?? '')
      as String,
    ))
        .toList();
  }

  Future<LatLng> placeLatLng(String placeId, String session) async {
    final res = await http
        .get(
      Uri.https('places.googleapis.com', '/v1/places/$placeId',
          {'sessionToken': session}),
      headers: GoogleApi.headers(fieldMask: 'location'),
    )
        .timeout(_timeout);
    if (res.statusCode != 200) {
      GoogleApi.log('Place Details', res.statusCode, res.body);
      throw Exception('Place ${res.statusCode}');
    }
    final loc = jsonDecode(res.body)['location'] as Map;
    return LatLng(
      (loc['latitude'] as num).toDouble(),
      (loc['longitude'] as num).toDouble(),
    );
  }

  Future<PlaceAddress> reverseGeocode(LatLng p) async {
    final res = await http
        .get(
      Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '${p.latitude},${p.longitude}',
        'language': 'en',
        'key': GoogleApi.key,
      }),
      headers: GoogleApi.headers(),
    )
        .timeout(_timeout);
    final body = jsonDecode(res.body) as Map;
    if (res.statusCode != 200 || body['status'] != 'OK') {
      GoogleApi.log('Geocoding', res.statusCode, res.body);
      throw Exception('Geocode ${body['status']}');
    }
    final List results = body['results'] as List;
    final Map r = results.firstWhere(
          (x) => !((x['types'] as List).contains('plus_code')),
      orElse: () => results.first,
    ) as Map;
    final parts = (r['formatted_address'] as String)
        .split(', ')
        .where((s) => s != 'India')
        .toList();
    if (parts.length >= 4) {
      return PlaceAddress(parts.take(2).join(', '), parts.skip(2).join(', '));
    }
    if (parts.length >= 2) {
      return PlaceAddress(parts.first, parts.skip(1).join(', '));
    }
    return PlaceAddress(parts.join(', '), '');
  }

  /// Neighbourhood name for the charger's auto-name, e.g. "Besant Nagar".
  /// Returns '' if Google can't tell (the caller then uses a fallback).
  Future<String> localityOf(LatLng p) async {
    try {
      final res = await http
          .get(
        Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
          'latlng': '${p.latitude},${p.longitude}',
          'language': 'en',
          'key': GoogleApi.key,
        }),
        // This call had no app headers before: that was a bug.
        headers: GoogleApi.headers(),
      )
          .timeout(_timeout);
      final body = jsonDecode(res.body) as Map;
      if (res.statusCode != 200 || body['status'] != 'OK') {
        GoogleApi.log('Geocoding (locality)', res.statusCode, res.body);
        return '';
      }
      // Most specific first.
      const wanted = [
        'sublocality_level_1',
        'sublocality',
        'neighborhood',
        'locality',
      ];
      final List results = body['results'] as List;
      for (final type in wanted) {
        for (final r in results) {
          for (final c in (r['address_components'] as List)) {
            if ((c['types'] as List).contains(type)) {
              return c['long_name'] as String;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('localityOf failed: $e');
    }
    return '';
  }
}