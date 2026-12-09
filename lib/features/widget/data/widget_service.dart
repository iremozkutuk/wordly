import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../../../core/constants/app_constants.dart';
import '../../learning/domain/learning_state.dart';

class WidgetService {
  Future<void> sync(LearningState state) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    await HomeWidget.setAppGroupId(AppConstants.appGroup);
    // One atomic payload prevents level/catalog mismatches during extension reads.
    await HomeWidget.saveWidgetData<String>(
      AppConstants.catalogKey,
      jsonEncode({
        'version': 1,
        'level': state.level,
        'words': state.words.map((w) => w.toJson()).toList(),
      }),
    );
    await HomeWidget.updateWidget(iOSName: AppConstants.widgetKind);
  }
}
