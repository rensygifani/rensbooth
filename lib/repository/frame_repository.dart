// lib/repository/frame_repository.dart

import 'package:rensbooth/data/app_exception.dart';
import 'package:rensbooth/model/model.dart';

class FrameRepository {
  final List<FrameModel> _localFrames = const [
    FrameModel(frameId: 'min01', name: 'Minimalis 01', category: 'Minimalis', emoji: '⬜'),
    FrameModel(frameId: 'min02', name: 'Minimalis 02', category: 'Minimalis', emoji: '◻️'),
    FrameModel(frameId: 'min03', name: 'Minimalis 03', category: 'Minimalis', emoji: '🔲'),
    FrameModel(frameId: 'vnt01', name: 'Vintage 01',   category: 'Vintage',   emoji: '🎞️'),
    FrameModel(frameId: 'vnt02', name: 'Vintage 02',   category: 'Vintage',   emoji: '📷'),
    FrameModel(frameId: 'aes01', name: 'Aesthetic 01', category: 'Aesthetic', emoji: '🌸'),
    FrameModel(frameId: 'aes02', name: 'Aesthetic 02', category: 'Aesthetic', emoji: '🌷'),
    FrameModel(frameId: 'bdy01', name: 'Birthday 01',  category: 'Birthday',  emoji: '🎂'),
    FrameModel(frameId: 'bdy02', name: 'Birthday 02',  category: 'Birthday',  emoji: '🎉'),
    FrameModel(frameId: 'wed01', name: 'Wedding 01',   category: 'Wedding',   emoji: '💍'),
    FrameModel(frameId: 'wed02', name: 'Wedding 02',   category: 'Wedding',   emoji: '💒'),
    FrameModel(frameId: 'grd01', name: 'Graduation 01',category: 'Graduation',emoji: '🎓'),
    FrameModel(frameId: 'grd02', name: 'Graduation 02',category: 'Graduation',emoji: '📜'),
    FrameModel(frameId: 'prt01', name: 'Party 01',     category: 'Party',     emoji: '🎊'),
    FrameModel(frameId: 'prt02', name: 'Party 02',     category: 'Party',     emoji: '🥳'),
  ];

  final List<FrameModel> _customFrames = [];

  // READ — semua frame
  Future<List<FrameModel>> fetchAllFrames() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return [..._localFrames, ..._customFrames];
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // READ — filter kategori
  Future<List<FrameModel>> fetchByCategory(String category) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      final all = [..._localFrames, ..._customFrames];
      return category == 'Semua'
          ? all
          : all.where((f) => f.category == category).toList();
    } catch (e) {
      throw FetchDataException(e.toString());
    }
  }

  // CREATE
  Future<FrameModel> createCustomFrame(FrameModel frame) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      final newFrame = frame.copyWith(isCustom: true);
      _customFrames.add(newFrame);
      return newFrame;
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  // UPDATE
  Future<FrameModel> updateFrame(FrameModel frame) async {
    try {
      final index = _customFrames.indexWhere((f) => f.frameId == frame.frameId);
      if (index == -1) throw BadRequestException('Frame tidak ditemukan');
      _customFrames[index] = frame;
      return frame;
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }

  // DELETE
  Future<void> deleteFrame(String frameId) async {
    try {
      _customFrames.removeWhere((f) => f.frameId == frameId);
    } catch (e) {
      throw BadRequestException(e.toString());
    }
  }
}
