import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'http://10.34.10.243:90/api';

  // 🔹 PayOff veri gönderme
  Future<bool> addBarcodePayOff({
    required String personel,
    required String makine,
    required String mal,
  }) async {
    final url = Uri.parse('$baseUrl/AbasWeb/AddBarcodePayOff');

    final body = jsonEncode({
      "Personel": personel,
      "Makine": makine,
      "KangalNo": mal,
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print("Hata Kodu: ${response.statusCode}");
        print("Cevap: ${response.body}");
        return false;
      }
    } catch (e) {
      print("API HATASI: $e");
      return false;
    }
  }

  // 🔹 Çeki listelerini getir
  Future<List<String>> fetchCekiListeleri() async {
    final response = await http.get(Uri.parse('$baseUrl/cekilistesi'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => e['listid'].toString()).toList();
    } else {
      throw Exception('Çeki listeleri alınamadı!');
    }
  }

  // 🔹 Liste detaylarını getir
  Future<List<CekiListesiDetay>> fetchCekiListesiDetay(String listid) async {
    final response = await http.get(Uri.parse('$baseUrl/cekilistesi/detay/$listid'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CekiListesiDetay.fromJson(json)).toList();
    } else {
      throw Exception('Liste detayları alınamadı!');
    }
  }
}

// 🔸 CekiListesiDetay modeli
class CekiListesiDetay {
  final String? listid;
  final String? ivkNo;
  final String? malNo;
  final double? paketKilo;

  CekiListesiDetay({
    this.listid,
    this.ivkNo,
    this.malNo,
    this.paketKilo,
  });

  factory CekiListesiDetay.fromJson(Map<String, dynamic> json) {
    return CekiListesiDetay(
      listid: json['listid']?.toString(),
      ivkNo: json['ivkNo'],
      malNo: json['malNo'],
      paketKilo: json['paketKilo'] != null
          ? (json['paketKilo'] as num).toDouble()
          : null,
    );
  }
}
