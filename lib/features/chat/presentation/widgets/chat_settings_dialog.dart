import 'package:flutter/material.dart';

import '../../data/chat_service.dart';

class ChatSettingsDialog extends StatefulWidget {
  const ChatSettingsDialog({
    super.key,
    required this.initialAddress,
    required this.initialCorrections,
    required this.turkish,
    required this.onSave,
  });

  final String initialAddress;
  final bool initialCorrections, turkish;
  final Future<void> Function(String address, bool corrections) onSave;

  @override
  State<ChatSettingsDialog> createState() => _ChatSettingsDialogState();
}

class _ChatSettingsDialogState extends State<ChatSettingsDialog> {
  late final _address = TextEditingController(text: widget.initialAddress);
  late bool _corrections = widget.initialCorrections;
  bool _saving = false;
  String? _error;

  String t(String tr, String en) => widget.turkish ? tr : en;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final address = _address.text.trim();
    try {
      ChatService.endpoint(address);
    } on ChatFailure {
      setState(() {
        _error = t(
          'Geçerli bir http:// veya https:// adresi yaz.',
          'Enter a valid http:// or https:// address.',
        );
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(address, _corrections);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t('Ayarlar kaydedilemedi.', 'Could not save settings.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(t('Sohbet ayarları', 'Chat settings')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t(
                'Bilgisayarın ve telefonun aynı Wi-Fi ağına bağlı olsun. Telefonda bilgisayarının yerel IP adresini kullan.',
                'Keep your computer and phone on the same Wi-Fi. On a phone, use your computer’s local IP address.',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _address,
              enabled: !_saving,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: t('Sunucu adresi', 'Server address'),
                hintText: 'http://192.168.1.10:8765',
                errorText: _error,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t('Cümlelerimi düzelt', 'Correct my sentences')),
              value: _corrections,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _corrections = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(t('Vazgeç', 'Cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(t('Kaydet', 'Save')),
        ),
      ],
    );
  }
}
