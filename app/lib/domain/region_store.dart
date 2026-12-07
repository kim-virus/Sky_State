abstract interface class RegionStore {
  Future<String?> readId();
  Future<void> writeId(String id);
}
