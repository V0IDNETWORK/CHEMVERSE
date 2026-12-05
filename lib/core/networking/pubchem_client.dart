import 'package:dio/dio.dart';

/// Narrow, typed entry point for optional PubChem reference-data refreshes.
/// The offline seed dataset remains authoritative for core offline workflows.
class PubChemClient {
  PubChemClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://pubchem.ncbi.nlm.nih.gov/rest/pug/',
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
                headers: const {'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<Map<String, Object?>> fetchPeriodicTable() async {
    // Keep the path relative: a leading slash would discard `/rest/pug/` from
    // Dio's base URL and accidentally call the wrong PubChem endpoint.
    final response = await _dio.get<Object?>('periodictable/JSON');
    final data = response.data;
    if (data is! Map<String, Object?> || data['Table'] is! Map<String, Object?>) {
      throw const FormatException(
        'PubChem returned an unexpected periodic-table payload.',
      );
    }
    return data;
  }
}
