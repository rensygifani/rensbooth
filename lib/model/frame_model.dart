// lib/model/frame_model.dart
part of 'model.dart';

/// Posisi & ukuran satu "lubang foto" di dalam template gambar (PNG),
/// dalam satuan piksel relatif terhadap kanvas template 1080x1440.
/// Dipakai untuk sistem template berbasis gambar (background + dekorasi
/// sudah jadi bagian template, foto dimasukkan ke slot ini) - berbeda
/// dari sistem border-by-code yang sudah ada sebelumnya (foto penuh,
/// border digambar di tepinya lewat kode).
class FrameSlot extends Equatable {
 final double x;
 final double y;
 final double width;
 final double height;

 const FrameSlot({
 required this.x,
 required this.y,
 required this.width,
 required this.height,
 });

 Map<String, dynamic> toJson() =>
 {'x': x, 'y': y, 'width': width, 'height': height};

 factory FrameSlot.fromJson(Map<String, dynamic> json) => FrameSlot(
 x: (json['x'] as num?)?.toDouble() ?? 0,
 y: (json['y'] as num?)?.toDouble() ?? 0,
 width: (json['width'] as num?)?.toDouble() ?? 0,
 height: (json['height'] as num?)?.toDouble() ?? 0,
 );

 @override
 List<Object?> get props => [x, y, width, height];
}

class FrameModel extends Equatable {
 final String frameId;
 final String name;
 final String category;
 final String emoji;
 final bool isCustom;
 final String? eventName;
 final String? eventDate;
 final String? borderColor; // index ke Const.frameColors
 final String? template;

 // ── Khusus sistem template berbasis gambar (image-based template) ────
 // Kalau templateAssetPath null, frame ini memakai sistem LAMA
 // (border-by-code) yang sudah ada - tidak ada perubahan perilaku.
 // Kalau terisi, frame ini memakai sistem BARU: template PNG (sudah
 // punya background + dekorasi sendiri) dengan satu/beberapa lubang
 // transparan tempat foto dimasukkan, sesuai koordinat di templateSlots.
 final String? templateAssetPath;
 final List<FrameSlot>? templateSlots;

 // Area kosong khusus untuk teks nama acara & tanggal, dalam piksel
 // canvas asli template ({'x','y','w','h'}) - HANYA dipakai kalau
 // desainnya sudah diukur presisi (lihat FrameDesignPreview). Kalau
 // null, sistem otomatis pakai pita default di bagian bawah supaya
 // fitur nama+tanggal (US-02) tetap berfungsi untuk desain PNG apa pun,
 // walau belum diukur secara khusus.
 final Map<String, double>? textSlot;

 const FrameModel({
 required this.frameId,
 required this.name,
 required this.category,
 required this.emoji,
 this.isCustom = false,
 this.eventName,
 this.eventDate,
 this.borderColor,
 this.template,
 this.templateAssetPath,
 this.templateSlots,
 this.textSlot,
 });

 FrameModel copyWith({
 String? frameId,
 String? name,
 String? category,
 String? emoji,
 bool? isCustom,
 String? eventName,
 String? eventDate,
 String? borderColor,
 String? template,
 String? templateAssetPath,
 List<FrameSlot>? templateSlots,
 Map<String, double>? textSlot,
 }) {
 return FrameModel(
 frameId: frameId ?? this.frameId,
 name: name ?? this.name,
 category: category ?? this.category,
 emoji: emoji ?? this.emoji,
 isCustom: isCustom ?? this.isCustom,
 eventName: eventName ?? this.eventName,
 eventDate: eventDate ?? this.eventDate,
 borderColor: borderColor ?? this.borderColor,
 template: template ?? this.template,
 templateAssetPath: templateAssetPath ?? this.templateAssetPath,
 templateSlots: templateSlots ?? this.templateSlots,
 textSlot: textSlot ?? this.textSlot,
 );
 }

 /// True kalau frame ini memakai sistem template gambar baru (bukan
 /// border-by-code lama). Dipakai di compositing untuk memilih jalur
 /// proses yang tepat.
 bool get hasImageTemplate =>
 templateAssetPath != null && templateAssetPath!.isNotEmpty;

 Map<String, dynamic> toJson() => {
 'frameId': frameId,
 'name': name,
 'category': category,
 'emoji': emoji,
 'isCustom': isCustom,
 'eventName': eventName,
 'eventDate': eventDate,
 'borderColor': borderColor,
 'template': template,
 'templateAssetPath': templateAssetPath,
 'templateSlots': templateSlots?.map((s) => s.toJson()).toList(),
 'textSlot': textSlot,
 };

 factory FrameModel.fromJson(Map<String, dynamic> json) {
 return FrameModel(
 frameId: json['frameId'] as String? ?? '',
 name: json['name'] as String? ?? '',
 category: json['category'] as String? ?? '',
 emoji: json['emoji'] as String? ?? '📷',
 isCustom: json['isCustom'] as bool? ?? false,
 eventName: json['eventName'] as String?,
 eventDate: json['eventDate'] as String?,
 borderColor: json['borderColor'] as String?,
 template: json['template'] as String?,
 templateAssetPath: json['templateAssetPath'] as String?,
 templateSlots: (json['templateSlots'] as List?)
 ?.map((e) => FrameSlot.fromJson(e as Map<String, dynamic>))
 .toList(),
 textSlot: (json['textSlot'] as Map?)?.map(
 (k, v) => MapEntry(k as String, (v as num).toDouble())),
 );
 }

 @override
 List<Object?> get props => [
 frameId, name, category, emoji,
 isCustom, eventName, eventDate, borderColor, template,
 templateAssetPath, templateSlots, textSlot,
 ];
}
