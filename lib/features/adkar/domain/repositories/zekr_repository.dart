import '../entities/zekr.dart';

/// Contract for interacting with Zekr data.
abstract class ZekrRepository {
  /// Returns all default and user-created Adkars.
  Future<List<Zekr>> getAllZekrs();

  /// Returns Adkars that contain the search query in text, description or reference.
  Future<List<Zekr>> searchZekrs(String query);

  /// Persists a user-created Zekr. Built-in Adkars cannot be added via this method.
  Future<void> addZekr(Zekr newZekr);

  /// Deletes a user-created Zekr by ID. Does nothing if the Zekr is built-in.
  Future<void> deleteZekr(String id);
}