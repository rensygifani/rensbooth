// lib/model/photo_session_model.dart
part of 'model.dart';

class PhotoSessionModel extends Equatable {
  final String sessionId;
  final FrameModel? selectedFrame;
  final String filterName;
  final bool isMultiShot;
  final int totalShots;
  final DateTime createdAt;
  final String? photoPath;   // path file JPG nyata di device
  final String? photoUrl;    // URL publik foto di Supabase Storage, dipakai untuk QR
  final bool isSaved;

  const PhotoSessionModel({
    required this.sessionId,
    required this.selectedFrame,
    required this.filterName,
    required this.isMultiShot,
    required this.totalShots,
    required this.createdAt,
    this.photoPath,
    this.photoUrl,
    this.isSaved = false,
  });

  PhotoSessionModel copyWith({
    String? sessionId,
    FrameModel? selectedFrame,
    String? filterName,
    bool? isMultiShot,
    int? totalShots,
    DateTime? createdAt,
    String? photoPath,
    String? photoUrl,
    bool? isSaved,
  }) {
    return PhotoSessionModel(
      sessionId:     sessionId     ?? this.sessionId,
      selectedFrame: selectedFrame ?? this.selectedFrame,
      filterName:    filterName    ?? this.filterName,
      isMultiShot:   isMultiShot   ?? this.isMultiShot,
      totalShots:    totalShots    ?? this.totalShots,
      createdAt:     createdAt     ?? this.createdAt,
      photoPath:     photoPath     ?? this.photoPath,
      photoUrl:      photoUrl      ?? this.photoUrl,
      isSaved:       isSaved       ?? this.isSaved,
    );
  }

  // JSON untuk persist ke SharedPreferences
  Map<String, dynamic> toJson() => {
    'sessionId':   sessionId,
    'filterName':  filterName,
    'isMultiShot': isMultiShot,
    'totalShots':  totalShots,
    'createdAt':   createdAt.toIso8601String(),
    'photoPath':   photoPath,
    'photoUrl':    photoUrl,
    'isSaved':     isSaved,
    'frame':       selectedFrame?.toJson(),
  };

  factory PhotoSessionModel.fromJson(Map<String, dynamic> json) {
    return PhotoSessionModel(
      sessionId:     json['sessionId']   as String? ?? '',
      filterName:    json['filterName']  as String? ?? 'Normal',
      isMultiShot:   json['isMultiShot'] as bool?   ?? false,
      totalShots:    json['totalShots']  as int?    ?? 1,
      createdAt:     json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      photoPath:     json['photoPath']   as String?,
      photoUrl:      json['photoUrl']    as String?,
      isSaved:       json['isSaved']     as bool?   ?? false,
      selectedFrame: json['frame'] != null
          ? FrameModel.fromJson(json['frame'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    sessionId, filterName, isMultiShot, totalShots,
    createdAt, photoPath, photoUrl, isSaved, selectedFrame,
  ];
}
