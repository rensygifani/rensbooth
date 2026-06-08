// lib/model/photo_session_model.dart
part of 'model.dart';

class PhotoSessionModel extends Equatable {
  final String sessionId;
  final String? photoPath;
  final FrameModel? selectedFrame;
  final String filterName;
  final bool isMultiShot;
  final int totalShots;
  final DateTime createdAt;
  final bool isSaved;

  const PhotoSessionModel({
    required this.sessionId,
    this.photoPath,
    this.selectedFrame,
    required this.filterName,
    required this.isMultiShot,
    required this.totalShots,
    required this.createdAt,
    this.isSaved = false,
  });

  factory PhotoSessionModel.fromJson(Map<String, dynamic> json) =>
      PhotoSessionModel(
        sessionId:     json['session_id']    as String,
        photoPath:     json['photo_path']    as String?,
        selectedFrame: json['selected_frame'] != null
            ? FrameModel.fromJson(
                json['selected_frame'] as Map<String, dynamic>)
            : null,
        filterName:  json['filter_name']  as String? ?? 'Normal',
        isMultiShot: json['is_multi_shot'] as bool?   ?? false,
        totalShots:  json['total_shots']  as int?    ?? 1,
        createdAt:   DateTime.parse(json['created_at'] as String),
        isSaved:     json['is_saved']     as bool?   ?? false,
      );

  Map<String, dynamic> toJson() => {
        'session_id':    sessionId,
        'photo_path':    photoPath,
        'selected_frame': selectedFrame?.toJson(),
        'filter_name':   filterName,
        'is_multi_shot': isMultiShot,
        'total_shots':   totalShots,
        'created_at':    createdAt.toIso8601String(),
        'is_saved':      isSaved,
      };

  PhotoSessionModel copyWith({
    String? sessionId, String? photoPath, FrameModel? selectedFrame,
    String? filterName, bool? isMultiShot, int? totalShots,
    DateTime? createdAt, bool? isSaved,
  }) =>
      PhotoSessionModel(
        sessionId:     sessionId     ?? this.sessionId,
        photoPath:     photoPath     ?? this.photoPath,
        selectedFrame: selectedFrame ?? this.selectedFrame,
        filterName:    filterName    ?? this.filterName,
        isMultiShot:   isMultiShot   ?? this.isMultiShot,
        totalShots:    totalShots    ?? this.totalShots,
        createdAt:     createdAt     ?? this.createdAt,
        isSaved:       isSaved       ?? this.isSaved,
      );

  @override
  List<Object?> get props => [
        sessionId, photoPath, selectedFrame, filterName,
        isMultiShot, totalShots, createdAt, isSaved,
      ];
}
