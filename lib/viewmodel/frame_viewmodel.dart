// lib/viewmodel/frame_viewmodel.dart

import 'package:flutter/foundation.dart';
import 'package:rensbooth/data/response/api_response.dart';
import 'package:rensbooth/model/model.dart';
import 'package:rensbooth/repository/frame_repository.dart';
import 'package:rensbooth/shared/shared.dart';

class FrameViewModel with ChangeNotifier {
 final _frameRepo = FrameRepository();

 ApiResponse<List<FrameModel>> frameList =
 ApiResponse.notStarted();
 FrameModel? selectedFrame;
 String selectedCategory = 'Semua';
 bool isLoadingCreate = false;
 String? errorMessage;

 bool get hasSelectedFrame => selectedFrame != null;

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

 // READ - all frames
 Future<void> getAllFrames() async {
 _setFrameList(ApiResponse.loading());
 try {
 final value = await _frameRepo.fetchAllFrames();
 _setFrameList(ApiResponse.completed(value));
 } catch (error) {
 _setFrameList(ApiResponse.error(error.toString()));
 }
 }

 // READ - filter by category
 Future<void> filterByCategory(String category) async {
 selectedCategory = category;
 selectedFrame = null;
 _setFrameList(ApiResponse.loading());
 try {
 final value = await _frameRepo.fetchByCategory(category);
 _setFrameList(ApiResponse.completed(value));
 } catch (error) {
 _setFrameList(ApiResponse.error(error.toString()));
 }
 }

 // CREATE - custom frame
 Future<bool> createCustomFrame({
 required String eventName,
 required String eventDate,
 required int colorIndex,
 required int templateIndex,
 String? templateAssetPath,
 List<FrameSlot>? templateSlots,
 Map<String, double>? textSlot,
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
 frameId: 'custom_${DateTime.now().millisecondsSinceEpoch}',
 name: Const.customTemplates[templateIndex]['name']!,
 category: 'Custom',
 emoji: Const.customTemplates[templateIndex]['icon']!,
 isCustom: true,
 eventName: eventName.trim(),
 eventDate: eventDate.trim(),
 borderColor: colorIndex.toString(),
 template: Const.customTemplates[templateIndex]['name'],
 // Kalau user pilih background PNG (Opsi B), field ini terisi dan
 // compositing akan memakai jalur image-based template.
 // Kalau tidak dipilih (null), fallback ke border-by-code lama.
 templateAssetPath: templateAssetPath,
 templateSlots: templateSlots,
 // textSlot null = pakai pita default otomatis di bawah (lihat
 // FrameDesignPreview / camera_viewmodel). Diisi hanya kalau
 // background ini sudah punya area kosong yang diukur presisi.
 textSlot: textSlot,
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

 // DELETE
 Future<void> deleteFrame(String frameId) async {
 await _frameRepo.deleteFrame(frameId);
 await filterByCategory(selectedCategory);
 }
}
