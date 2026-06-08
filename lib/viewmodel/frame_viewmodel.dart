// lib/viewmodel/frame_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:rensbooth/data/response/api_response.dart';
import 'package:rensbooth/data/response/status.dart';
import 'package:rensbooth/model/model.dart';
import 'package:rensbooth/repository/frame_repository.dart';
import 'package:rensbooth/shared/shared.dart';

class FrameViewModel with ChangeNotifier {
  final _frameRepo = FrameRepository();

  // State
  ApiResponse<List<FrameModel>> frameList = ApiResponse.loading();
  FrameModel? selectedFrame;
  String selectedCategory = 'Semua';
  bool isLoadingCreate = false;
  String? errorMessage;

  bool get hasSelectedFrame => selectedFrame != null;

  // SET STATE helpers
  void _setFrameList(ApiResponse<List<FrameModel>> response) {
    frameList = response;
    notifyListeners();
  }

  void selectFrame(FrameModel frame) {
    selectedFrame = frame;
    errorMessage = null;
    notifyListeners();
  }

  void clearSelection() {
    selectedFrame = null;
    notifyListeners();
  }

  // READ — semua frame
  Future<void> getAllFrames() async {
    _setFrameList(ApiResponse.loading());
    _frameRepo.fetchAllFrames().then((value) {
      _setFrameList(ApiResponse.completed(value));
    }).onError((error, stackTrace) {
      _setFrameList(ApiResponse.error(error.toString()));
    });
  }

  // READ — filter kategori
  Future<void> filterByCategory(String category) async {
    selectedCategory = category;
    selectedFrame = null;
    _setFrameList(ApiResponse.loading());
    _frameRepo.fetchByCategory(category).then((value) {
      _setFrameList(ApiResponse.completed(value));
    }).onError((error, stackTrace) {
      _setFrameList(ApiResponse.error(error.toString()));
    });
  }

  // CREATE — custom frame
  Future<bool> createCustomFrame({
    required String eventName,
    required String eventDate,
    required int colorIndex,
    required int templateIndex,
  }) async {
    if (eventName.trim().isEmpty) {
      errorMessage = 'Nama acara tidak boleh kosong';
      notifyListeners();
      return false;
    }
    if (eventDate.trim().isEmpty) {
      errorMessage = 'Tanggal tidak boleh kosong';
      notifyListeners();
      return false;
    }

    isLoadingCreate = true;
    errorMessage = null;
    notifyListeners();

    final newFrame = FrameModel(
      frameId:     'custom_${DateTime.now().millisecondsSinceEpoch}',
      name:        Const.customTemplates[templateIndex]['name']!,
      category:    'Custom',
      emoji:       Const.customTemplates[templateIndex]['icon']!,
      isCustom:    true,
      eventName:   eventName.trim(),
      eventDate:   eventDate.trim(),
      borderColor: colorIndex.toString(),
      template:    Const.customTemplates[templateIndex]['name'],
    );

    try {
      final result = await _frameRepo.createCustomFrame(newFrame);
      selectedFrame = result;
      isLoadingCreate = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      isLoadingCreate = false;
      notifyListeners();
      return false;
    }
  }

  // DELETE
  Future<void> deleteFrame(String frameId) async {
    await _frameRepo.deleteFrame(frameId);
    await filterByCategory(selectedCategory);
  }

  // UPDATE
  Future<void> updateFrame(FrameModel frame) async {
    try {
      await _frameRepo.updateFrame(frame);
      await filterByCategory(selectedCategory);
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }
}
