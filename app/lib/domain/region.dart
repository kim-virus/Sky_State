class Region {
  const Region(
    this.id,
    this.name,
    this.latitude,
    this.longitude, {
    this.englishName = '',
    this.aliases = const [],
  });
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String englishName;
  final List<String> aliases;

  static const defaults = [
    Region('seoul', '서울', 37.5665, 126.9780, englishName: 'Seoul'),
    Region('busan', '부산', 35.1796, 129.0756, englishName: 'Busan'),
    Region('jeju', '제주', 33.4996, 126.5312, englishName: 'Jeju'),
  ];
}
