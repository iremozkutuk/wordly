import 'package:flutter/material.dart';
import 'package:wordly/app/theme/text_styles.dart';

class ChatStorageNotice extends StatelessWidget {
  const ChatStorageNotice({
    super.key,
    required this.loadFailed,
    required this.turkish,
    required this.onRetry,
  });

  final bool loadFailed, turkish;
  final VoidCallback? onRetry;

  String t(String tr, String en) => turkish ? tr : en;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loadFailed
              ? t(
                  'Sohbet geçmişi açılamadı. Tekrar deneyebilirsin.',
                  'Could not load chat history. Please retry.',
                )
              : t(
                  'Son değişiklikler kaydedilemedi. Yeniden kaydetmeyi dene.',
                  'The latest changes could not be saved. Please retry.',
                ),
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 13,
            fontFamily: AppTextStyles.pageTitle.fontFamily,
          ),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.save_outlined, size: 17),
          label: Text(t('Yeniden dene', 'Try again')),
        ),
      ],
    ),
  );
}

class ChatConnectionNotice extends StatelessWidget {
  const ChatConnectionNotice({
    super.key,
    required this.errorCode,
    required this.turkish,
    required this.onRetry,
    required this.onSettings,
  });

  final String errorCode;
  final bool turkish;
  final VoidCallback onRetry, onSettings;

  String t(String tr, String en) => turkish ? tr : en;

  String _message(String code) => switch (code) {
    'interrupted' => t(
      'Son mesajın yanıtı tamamlanmamış. Tekrar deneyebilirsin.',
      'The last reply was interrupted. You can retry.',
    ),
    'unsaved' => t(
      'Mesajını kaydetmek için tekrar dene.',
      'Retry saving your message.',
    ),
    'address' => t(
      'Sohbet ayarlarından sunucu adresini kontrol et.',
      'Check the server address in chat settings.',
    ),
    'model_missing' => t(
      'Dil modeli bulunamadı. Bilgisayarda modeli indirip tekrar dene.',
      'The language model is missing. Download it on your computer and retry.',
    ),
    'busy' => t(
      'Asistan şu an meşgul. Biraz sonra tekrar dene.',
      'The assistant is busy. Please retry shortly.',
    ),
    'timeout' => t(
      'Yanıt biraz uzun sürdü. Tekrar deneyebilirsin.',
      'The response took too long. You can retry.',
    ),
    'response' => t(
      'Geçerli bir yanıt alınamadı. Tekrar dene.',
      'No valid response was received. Please retry.',
    ),
    'model_unavailable' => t(
      'Bilgisayarda Ollama’nın açık olduğundan emin ol.',
      'Make sure Ollama is running on your computer.',
    ),
    _ => t(
      'Asistana bağlanılamadı. Python servisini, Wi-Fi bağlantısını ve sohbet ayarlarındaki adresi kontrol et.',
      'Could not connect. Check the Python service, Wi-Fi, and the address in chat settings.',
    ),
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _message(errorCode),
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 13,
            fontFamily: AppTextStyles.pageTitle.fontFamily,
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 17),
              label: Text(t('Tekrar dene', 'Retry')),
            ),
            TextButton(
              onPressed: onSettings,
              child: Text(t('Bağlantı ayarları', 'Connection settings')),
            ),
          ],
        ),
      ],
    ),
  );
}
