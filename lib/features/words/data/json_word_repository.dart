import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/word.dart';
import '../domain/word_repository.dart';

class JsonWordRepository implements WordRepository {
  JsonWordRepository(this.bundle);
  final AssetBundle bundle;
  @override
  Future<List<Word>> loadWords() async {
    try {
      final decoded = jsonDecode(
        await bundle
            .loadString('assets/data/words.json', cache: false)
            .timeout(const Duration(seconds: 10)),
      );
      if (decoded is! List || decoded.isEmpty) {
        throw const FormatException(
          'Dosya boş olmayan bir kelime listesi olmalı.',
        );
      }
      final words = <Word>[];
      final ids = <String>{};
      for (var index = 0; index < decoded.length; index++) {
        try {
          final entry = decoded[index];
          if (entry is! Map<String, dynamic>) {
            throw const FormatException('Kayıt bir JSON nesnesi olmalı.');
          }
          final word = Word.fromJson(entry);
          if (!ids.add(word.id)) {
            throw FormatException('Tekrarlanan id: ${word.id}');
          }
          if (!AppConstants.levels.contains(word.level)) {
            throw FormatException('Desteklenmeyen seviye: ${word.level}');
          }
          words.add(word);
        } on FormatException catch (error) {
          throw FormatException('${index + 1}. kelime: ${error.message}');
        }
      }
      return List.unmodifiable(words);
    } on FormatException catch (error) {
      throw AppException(
        'Kelime dosyası okunamadı: ${error.message} / Invalid vocabulary file.',
      );
    } on TimeoutException {
      throw const AppException(
        'Kelime dosyası zamanında yüklenemedi. Tekrar deneyin. / Vocabulary loading timed out.',
      );
    } catch (_) {
      throw const AppException(
        'Kelime kütüphanesi yüklenemedi. / Could not load vocabulary.',
      );
    }
  }
}
