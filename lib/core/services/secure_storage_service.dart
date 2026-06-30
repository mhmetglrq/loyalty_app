class SecureStorageService {
  SecureStorageService._();

  static final SecureStorageService instance = SecureStorageService._();

  final Map<String, String> _storage = <String, String>{};

  Future<void> write({required String key, required String value}) async {
    _storage[key] = value;
  }

  Future<String?> read({required String key}) async {
    return _storage[key];
  }

  Future<bool> containsKey({required String key}) async {
    return _storage.containsKey(key);
  }

  Future<void> delete({required String key}) async {
    _storage.remove(key);
  }

  Future<void> clear() async {
    _storage.clear();
  }
}
