// To parse this JSON data, do
//
//     final student = studentFromJson(jsonString);

import 'dart:convert';

Student studentFromJson(String str) => Student.fromJson(json.decode(str));

String studentToJson(Student data) => json.encode(data.toJson());

class Student {
  int currentPage;
  List<Datum> data;
  String? firstPageUrl;
  int from;
  int lastPage;
  String? lastPageUrl;
  List<Link> links;
  String? nextPageUrl;
  String path;
  int perPage;
  String? prevPageUrl;
  int to;
  int total;

  Student({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.links,
    this.nextPageUrl,
    required this.path,
    required this.perPage,
    this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    List<Datum> dataList = List<Datum>.from(
      json["data"].map((x) => Datum.fromJson(x)),
    );
    // Assign displayIndex for 1-based listing
    for (int i = 0; i < dataList.length; i++) {
      dataList[i].displayIndex = i + 1;
    }
    return Student(
      currentPage: json["current_page"],
      data: dataList,
      firstPageUrl: json["first_page_url"]?.toString(),
      from: json["from"],
      lastPage: json["last_page"],
      lastPageUrl: json["last_page_url"]?.toString(),
      links: List<Link>.from(json["links"].map((x) => Link.fromJson(x))),
      nextPageUrl: json["next_page_url"]?.toString(),
      path: json["path"],
      perPage: json["per_page"],
      prevPageUrl: json["prev_page_url"]?.toString(),
      to: json["to"],
      total: json["total"],
    );
  }

  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "first_page_url": firstPageUrl,
    "from": from,
    "last_page": lastPage,
    "last_page_url": lastPageUrl,
    "links": List<dynamic>.from(links.map((x) => x.toJson())),
    "next_page_url": nextPageUrl,
    "path": path,
    "per_page": perPage,
    "prev_page_url": prevPageUrl,
    "to": to,
    "total": total,
  };
}

class Datum {
  int studentId;
  String name;
  String createdAt;
  String updatedAt;
  int? displayIndex; // for 1-based UI listing

  Datum({
    required this.studentId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.displayIndex,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    studentId: json["student_id"],
    name: json["name"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "student_id": studentId,
    "name": name,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}

class Link {
  String? url;
  String label;
  bool active;

  Link({this.url, required this.label, required this.active});

  factory Link.fromJson(Map<String, dynamic> json) => Link(
    url: json["url"].toString(),
    label: json["label"],
    active: json["active"],
  );

  Map<String, dynamic> toJson() => {
    "url": url,
    "label": label,
    "active": active,
  };
}
