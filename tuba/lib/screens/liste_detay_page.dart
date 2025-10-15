import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

class ListeDetayPage extends StatefulWidget {
  final String listid;

  const ListeDetayPage({super.key, required this.listid});

  @override
  State<ListeDetayPage> createState() => _ListeDetayPageState();
}

class _ListeDetayPageState extends State<ListeDetayPage> {
  List<String> ivkEskiList = []; // DB'den gelenler
  List<String> ivkYeniList = []; // Geçici olarak girilenler
  List<String> silinecekIvkList = []; // Silinmek istenen eski IVK'lar

  final TextEditingController _controller = TextEditingController();
  final FocusNode _keyboardFocusNode = FocusNode();
  final FocusNode _textfieldFocusNode = FocusNode();
  bool isVisible = false;

  final String baseUrl = 'http://10.34.160.10:5230/api/CekiListesi';

  @override
  void initState() {
    super.initState();
    fetchEskiIvkList();
    _textfieldFocusNode.requestFocus();
  }

  Future<void> fetchEskiIvkList() async {
    final response = await http.get(Uri.parse('$baseUrl/${widget.listid}/detay'));

    if (response.statusCode == 200) {
      setState(() {
        ivkEskiList = List<String>.from(jsonDecode(response.body));
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("IVK listesi yüklenemedi.")),
      );
    }
  }

  void _addToTempList(String ivkNo) {
    final trimmed = ivkNo.trim();
    if (trimmed.isEmpty) return;

    if (ivkEskiList.contains(trimmed) || ivkYeniList.contains(trimmed)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu IVK zaten listede mevcut!')),
      );
      return;
    }

    setState(() {
      ivkYeniList.add(trimmed);
      _controller.clear();
    });
  }

  Future<void> _saveAll() async {
    bool error = false;

    // Yeni IVK'ları kaydet
    if (ivkYeniList.isNotEmpty) {
      final response = await http.post(
        Uri.parse('$baseUrl/${widget.listid}/detay/bulk'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(ivkYeniList),
      );

      if (response.statusCode != 200) {
        error = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yeni IVK\'lar kaydedilemedi')),
        );
      }
    }

    // Silinecek eski IVK'ları sil
    for (String ivk in silinecekIvkList) {
      final response = await http.delete(
        Uri.parse('$baseUrl/${widget.listid}/detay/$ivk'),
      );

      if (response.statusCode != 200) {
        error = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('IVK "$ivk" silinemedi')),
        );
      }
    }

    if (!error) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tüm işlemler başarıyla tamamlandı')),
      );

      setState(() {
        ivkEskiList.removeWhere((ivk) => silinecekIvkList.contains(ivk));
        ivkYeniList.clear();
        silinecekIvkList.clear();
        _controller.clear();
      });
    }
  }

  void _toggleKeyboard() {
    setState(() {
      isVisible = !isVisible;
    });

    if (isVisible) {
      SystemChannels.textInput.invokeMethod('TextInput.show');
    } else {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    }
  }

  void _handleDelete(String ivkNo) async {
    if (ivkEskiList.contains(ivkNo)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Silme Onayı'),
          content: Text('Bu IVK "$ivkNo" sistemde kayıtlı. Silinsin mi?'),
          actions: [
            TextButton(child: const Text('Hayır'), onPressed: () => Navigator.pop(context, false)),
            TextButton(child: const Text('Evet'), onPressed: () => Navigator.pop(context, true)),
          ],
        ),
      );

      if (confirmed == true) {
        setState(() {
          silinecekIvkList.add(ivkNo);
          ivkEskiList.remove(ivkNo);
        });
      }
    } else {
      setState(() {
        ivkYeniList.remove(ivkNo);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _keyboardFocusNode.dispose();
    _textfieldFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tumIvklar = [...ivkEskiList, ...ivkYeniList];

    return Scaffold(
      appBar: AppBar(title: const Text('Liste Detayı')),
      body: Column(
        children: [
          const SizedBox(height: 20),
          KeyboardListener(
            focusNode: _keyboardFocusNode,
            onKeyEvent: (event) {
              if (event is KeyDownEvent) {
                final key = event.logicalKey.keyLabel;
                if (key.isNotEmpty && key != 'Enter') {
                  _controller.text += key;
                } else if (key == 'Enter') {
                  _addToTempList(_controller.text);
                }
              }
            },
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    focusNode: _textfieldFocusNode,
                    controller: _controller,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'IVK No',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _toggleKeyboard, child: const Text('123')),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: () => _controller.clear(), child: const Icon(Icons.clear)),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _saveAll, child: const Text('Kaydet')),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: tumIvklar.length,
              itemBuilder: (context, index) {
                final ivkNo = tumIvklar[index];
                final isYeni = ivkYeniList.contains(ivkNo);
                return ListTile(
                  title: Text(ivkNo),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _handleDelete(ivkNo),
                  ),
                  tileColor: isYeni ? Colors.green[100] : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}