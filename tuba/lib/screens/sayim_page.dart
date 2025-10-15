import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NoKeyboardFocusNode extends FocusNode {
  @override
  bool consumeKeyboardToken() => false;
}

class SayimPage extends StatefulWidget {
  const SayimPage({super.key});

  @override
  State<SayimPage> createState() => _SayimPageState();
}

class _SayimPageState extends State<SayimPage> {
  final TextEditingController paketController = TextEditingController();
  final FocusNode paketFocusNode = NoKeyboardFocusNode();
  FocusNode? currentFocus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(paketFocusNode);
      currentFocus = paketFocusNode;
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    });
  }

  @override
  void dispose() {
    paketController.dispose();
    paketFocusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final character = event.character;
      if (character != null && character.isNotEmpty && currentFocus != null) {
        paketController.text += character;
        paketController.selection = TextSelection.fromPosition(
          TextPosition(offset: paketController.text.length),
        );
        setState(() {});
      }
    }
  }

  void _toggleKeyboard() {
    FocusScope.of(context).requestFocus(paketFocusNode);
    currentFocus = paketFocusNode;

    if (MediaQuery.of(context).viewInsets.bottom > 0) {
      SystemChannels.textInput.invokeMethod('TextInput.hide');
    } else {
      SystemChannels.textInput.invokeMethod('TextInput.show');
    }
  }

  void _onFieldTap() {
    FocusScope.of(context).requestFocus(paketFocusNode);
    currentFocus = paketFocusNode;
    SystemChannels.textInput.invokeMethod('TextInput.hide');
  }

  void _clearField() {
    paketController.clear();
    setState(() {});
  }

  void _onKaydet() {
    if (paketController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Lütfen paket numarasını giriniz."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    debugPrint("Paket Numarası: ${paketController.text}");
    paketController.clear();
    FocusScope.of(context).requestFocus(paketFocusNode);
    currentFocus = paketFocusNode;
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: AppBar(title: const Text("Barcode Sayım")),
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            currentFocus = null;
            SystemChannels.textInput.invokeMethod('TextInput.hide');
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: paketController,
                        focusNode: paketFocusNode,
                        readOnly: true,
                        enableInteractiveSelection: false,
                        onTap: _onFieldTap,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Paket Numarası",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _toggleKeyboard,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        minimumSize: const Size(60, 48),
                      ),
                      child: const Text("123", style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _clearField,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        minimumSize: const Size(60, 48),
                      ),
                      child: const Text("SİL", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _onKaydet,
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
}
