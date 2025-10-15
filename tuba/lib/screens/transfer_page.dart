import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Klavyenin otomatik açılmasını engelleyen özel FocusNode
class NoKeyboardFocusNode extends FocusNode {
  @override
  bool consumeKeyboardToken() => false;
}

class TransferPage extends StatefulWidget {
  const TransferPage({super.key});

  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final Map<String, TextEditingController> _controllers = {
    'personel': TextEditingController(),
    'mal': TextEditingController(),
    'konum': TextEditingController(),
  };

  final Map<String, FocusNode> _focusNodes = {
    'personel': NoKeyboardFocusNode(),
    'mal': NoKeyboardFocusNode(),
    'konum': NoKeyboardFocusNode(),
  };

  FocusNode? _currentFocus;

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
          _changeFocus('mal');
        } else if (_currentFocus == _focusNodes['mal']) {
          _changeFocus('konum');
        } else if (_currentFocus == _focusNodes['konum']) {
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
        appBar: AppBar(title: const Text("Barcode Transfer")),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            _currentFocus = null;
            SystemChannels.textInput.invokeMethod('TextInput.hide');
            setState(() {});
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildRow('Personel', 'personel'),
                const SizedBox(height: 12),
                _buildRow('Mal', 'mal'),
                const SizedBox(height: 12),
                _buildRow('Konum', 'konum'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Boş alan kontrolü
                    if (_controllers['personel']!.text.trim().isEmpty ||
                        _controllers['mal']!.text.trim().isEmpty ||
                        _controllers['konum']!.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Lütfen tüm alanları doldurunuz."),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    debugPrint("Personel: ${_controllers['personel']!.text}");
                    debugPrint("Mal: ${_controllers['mal']!.text}");
                    debugPrint("Konum: ${_controllers['konum']!.text}");

                    for (var controller in _controllers.values) {
                      controller.clear();
                    }

                    FocusScope.of(context).requestFocus(_focusNodes['personel']);
                    _currentFocus = _focusNodes['personel'];
                    SystemChannels.textInput.invokeMethod('TextInput.hide');

                    setState(() {});
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      minimumSize: const Size(double.infinity, 50)),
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
            keyboardType:
            (field == 'mal') ? TextInputType.text : TextInputType.number,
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
