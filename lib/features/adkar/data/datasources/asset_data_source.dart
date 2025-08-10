import 'dart:convert';

import '../models/zekr_model.dart';

/// A data source that loads the default Adkars from a JSON asset.
class AssetDataSource {
  /// Function that returns the JSON string. In production this should
  /// call `rootBundle.loadString('assets/adkars.json')`.
  final Future<String> Function() loadJsonString;

  AssetDataSource(this.loadJsonString);

  /// Loads and parses the default Adkars from the asset file.
  Future<List<ZekrModel>> loadDefaultZekrs() async {
    final jsonString = await loadJsonString();
    final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => ZekrModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}