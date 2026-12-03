class LogEntity {
  int? id;
  String? data;

  LogEntity({
    required this.id,
    required this.data,
  });

  LogEntity.fromMap(data) {
    id = data["id"];
    this.data = data["data"];
  }

  static List<LogEntity> fromList(data) {
    if (data is! List) throw Exception("The data variable is not a list");

    List<LogEntity> list = [];

    for (var item in data) {
      list.add(LogEntity.fromMap(item));
    }

    return list;
  }
}
