import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'liste_detay_page.dart';

class ListelerPage extends StatefulWidget {
  const ListelerPage({super.key});

  @override
  State<ListelerPage> createState() => _ListelerPageState();
}

class _ListelerPageState extends State<ListelerPage> {
  late Future<List<Map<String, String>>> cekilisteleri;
  final String baseUrl = 'http://10.34.160.10:5230/api/CekiListesi';

  List<Map<String, String>> _tumListeler = [];

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _aramaController = TextEditingController();
  final FocusNode _aramaFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    cekilisteleri = fetchCekiListeleri();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    _aramaFocusNode.dispose();
    super.dispose();
  }

  Future<List<Map<String, String>>> fetchCekiListeleri() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      final listeler = data.map<Map<String, String>>((item) {
        return {
          'listid': item['listid'].toString(),
        };
      }).toList();

      _tumListeler = listeler;
      return listeler;
    } else {
      throw Exception('Çeki listeleri yüklenemedi');
    }
  }

  void _scrollToList(String listid) {
    final index = _tumListeler.indexWhere((item) => item['listid'] == listid);

    if (index != -1) {
      _scrollController.animateTo(
        index * 80.0, // Yaklaşık liste elemanı yüksekliği
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );

      // Detay sayfasına yönlendir
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ListeDetayPage(listid: listid),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bu liste numarasına ulaşılamıyor"),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showKeyboard() {
    FocusScope.of(context).requestFocus(_aramaFocusNode);
    SystemChannels.textInput.invokeMethod('TextInput.show');
  }

  void _hideKeyboard() {
    FocusScope.of(context).unfocus();
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Çeki Listeleri')),
      body: FutureBuilder<List<Map<String, String>>>(
        future: cekilisteleri,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Hiç çeki listesi bulunamadı.'));
          }

          final listeler = snapshot.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        focusNode: _aramaFocusNode,
                        controller: _aramaController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Liste numarası girin veya barkod okutun',
                          border: OutlineInputBorder(),
                        ),
                        onTap: () {
                          // Tıklayınca focus açılacak ve klavye açık kalacak
                          _showKeyboard();
                        },
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty) {
                            _scrollToList(value.trim());
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _showKeyboard,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        minimumSize: const Size(60, 48),
                      ),
                      child: const Text(
                        '123',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _aramaController.clear();
                        _hideKeyboard();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        minimumSize: const Size(60, 48),
                      ),
                      child: const Icon(Icons.clear, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: listeler.length,
                  itemBuilder: (context, index) {
                    final liste = listeler[index];
                    return Card(
                      child: ListTile(
                        title: Text('${liste['listid']}'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ListeDetayPage(listid: liste['listid']!),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
