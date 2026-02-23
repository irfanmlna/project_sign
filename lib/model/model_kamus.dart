// To parse this JSON data, do
//
//     final modelKamus = modelKamusFromJson(jsonString);

import 'dart:convert';

ModelKamus modelKamusFromJson(String str) =>
    ModelKamus.fromJson(json.decode(str));

String ModelKamusToJson(ModelKamus data) => json.encode(data.toJson());

class ModelKamus {
  bool isSuccess;
  String message;
  List<Datum> data;

  ModelKamus({
    required this.isSuccess,
    required this.message,
    required this.data,
  });

  factory ModelKamus.fromJson(Map<String, dynamic> json) => ModelKamus(
        isSuccess: json["isSuccess"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "isSuccess": isSuccess,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
      };
}

class Datum {
  String id;
  String judul;
  String isiKamus;
  String gambarKamus;
  DateTime tglKamus;

  Datum({
    required this.id,
    required this.judul,
    required this.isiKamus,
    required this.gambarKamus,
    required this.tglKamus,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        judul: json["judul"],
        isiKamus: json["isi_kamus"],
        gambarKamus: json["gambar_kamus"],
        tglKamus: DateTime.parse(json["tgl_kamus"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "judul": judul,
        "isi_kamus": isiKamus,
        "gambar_kamus": gambarKamus,
        "tgl_kamus": tglKamus.toIso8601String(),
      };
}
