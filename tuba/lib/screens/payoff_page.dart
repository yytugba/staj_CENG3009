import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api/api_service.dart';
import 'transfer_page.dart';
import 'sayim_page.dart';
import 'listeler_page.dart';
import 'api_service.dart'; // Burada api_service dosyanı import et

class NoKeyboardFocusNode extends FocusNode {
  @override
  bool consumeKeyboardToken() => false;
}

class PayOffPage extends StatefulWidget {
  const PayOffPage({super.key});

  @override
  State<PayOffPage> createState() => _PayOffPageState();
}

class _PayOffPageState extends State<PayOffPage> {
  final Map<String, TextEditingController> _controllers = {
    'personel': TextEditingController(),
    'makine': TextEditingController(),
    'mal': TextEditingController(),
  };

  final Map<String, FocusNode> _focusNodes = {
    'personel': NoKeyboardFocusNode(),
    'makine': NoKeyboardFocusNode(),
    'mal': NoKeyboardFocusNode(),
  };

  FocusNode? _currentFocus;

  final ApiService _apiService = ApiService(); // ApiService instance

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNodes['personel']);
      _currentFocus = _focusNodes['personel'];
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    for (var node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.tab) {
        if (_currentFocus == _focusNodes['personel']) {
          _changeFocus('makine');
        } else if (_currentFocus == _focusNodes['makine']) {
          _changeFocus('mal');
        } else if (_currentFocus == _focusNodes['mal']) {
          FocusScope.of(context).unfocus();
          _currentFocus = null;
        }
      } else {
        final character = event.character;
        if (character != null && character.isNotEmpty && _currentFocus != null) {
          final key = _focusNodes.entries
              .firstWhere((entry) => entry.value == _currentFocus)
              .key;
          final controller = _controllers[key]!;
          controller.text += character;
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: controller.text.length),
          );
          setState(() {});
        }
      }
    }
  }

  void _changeFocus(String field) {
    final node = _focusNodes[field]!;
    FocusScope.of(context).requestFocus(node);
    _currentFocus = node;
  }

  void _toggleKeyboard(String field) {
    final node = _focusNodes[field]!;
    FocusScope.of(context).requestFocus(node);
    _currentFocus = node;

    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    } else {
      SystemChannels.textInput.invokeMethod('TextInput.show');
    }
  }

  void _onFieldTap(String field) {
    final node = _focusNodes[field]!;
    FocusScope.of(context).requestFocus(node);
    _currentFocus = node;
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  void _clearField(String field) {
    _controllers[field]!.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Barcode Pay Off"),
          automaticallyImplyLeading: false,
          leading: PopupMenuButton<String>(
            iconSize: 36,
            icon: const Icon(Icons.menu),
            onSelected: (value) {
              if (value == 'transfer') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferPage()));
              } else if (value == 'sayim') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SayimPage()));
              } else if (value == 'ceki') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ListelerPage()));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'transfer', child: Text("Barcode Transfer")),
              const PopupMenuItem(value: 'sayim', child: Text("Barcode Sayım")),
              const PopupMenuItem(value: 'ceki', child: Text("Barcode Çeki")),
            ],
          ),
        ),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            _currentFocus = null;
            SystemChannels.textInput.invokeMethod('TextInput.hide');
            setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                _buildRow('Personel', 'personel'),
                const SizedBox(height: 12),
                _buildRow('Makine', 'makine'),
                const SizedBox(height: 12),
                _buildRow('Mal', 'mal'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final p = _controllers['personel']!.text.trim();
                    final m = _controllers['makine']!.text.trim();
                    final mal = _controllers['mal']!.text.trim();
                    final sayi = int.tryParse(p);
                    final sayi2 = int.tryParse(m);
                    if (p.isEmpty || m.isEmpty || mal.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Lütfen tüm alanları doldurunuz.")),
                      );
                      return;
                    }
                    if (sayi == null || sayi2 == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Lütfen Personel veya Makine kısmına sayısal değer giriniz")),
                      );
                      return;
                    }

                    final success = await _apiService.addBarcodePayOff(
                      personel: p,
                      makine: m,
                      mal: mal,
                    );

                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Kayıt başarıyla gönderildi.")),
                      );

                      for (var controller in _controllers.values) {
                        controller.clear();
                      }

                      FocusScope.of(context).requestFocus(_focusNodes['personel']);
                      _currentFocus = _focusNodes['personel'];
                      SystemChannels.textInput.invokeMethod('TextInput.hide');
                      setState(() {});
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("API'ye gönderme başarısız.")),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text("KAYDET", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String field) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controllers[field],
            focusNode: _focusNodes[field],
            readOnly: true,
            enableInteractiveSelection: false,
            onTap: () => _onFieldTap(field),
            keyboardType: (field == 'mal') ? TextInputType.text : TextInputType.number,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _toggleKeyboard(field),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            minimumSize: const Size(60, 48),
          ),
          child: const Text("123", style: TextStyle(color: Colors.white)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          onPressed: () => _clearField(field),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            minimumSize: const Size(60, 48),
          ),
          child: const Text("SİL", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
