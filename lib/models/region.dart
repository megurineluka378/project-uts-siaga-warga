class Village {
  final String name;
  final String code;
  Village({required this.name, required this.code});
  factory Village.fromJson(Map<String, dynamic> j) =>
      Village(name: j['name'] as String, code: j['code'] as String);
}

class District {
  final String name;
  final List<Village> villages;
  District({required this.name, required this.villages});
  factory District.fromJson(Map<String, dynamic> j) => District(
        name: j['name'] as String,
        villages: (j['villages'] as List)
            .map((e) => Village.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class City {
  final String name;
  final List<District> districts;
  City({required this.name, required this.districts});
  factory City.fromJson(Map<String, dynamic> j) => City(
        name: j['name'] as String,
        districts: (j['districts'] as List)
            .map((e) => District.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class Province {
  final String name;
  final List<City> cities;
  Province({required this.name, required this.cities});
  factory Province.fromJson(Map<String, dynamic> j) => Province(
        name: j['name'] as String,
        cities: (j['cities'] as List)
            .map((e) => City.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SelectedRegion {
  final String code;
  final String name;
  SelectedRegion({required this.code, required this.name});
}
