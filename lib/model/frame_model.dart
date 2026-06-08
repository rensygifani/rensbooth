// lib/model/frame_model.dart
part of 'model.dart';

class FrameModel extends Equatable {
  final String frameId;
  final String name;
  final String category;
  final String emoji;
  final bool isCustom;
  final String? eventName;
  final String? eventDate;
  final String? borderColor;
  final String? template;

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
  });

  factory FrameModel.fromJson(Map<String, dynamic> json) => FrameModel(
        frameId:     json['frame_id']     as String,
        name:        json['name']         as String,
        category:    json['category']     as String,
        emoji:       json['emoji']        as String,
        isCustom:    json['is_custom']    as bool?   ?? false,
        eventName:   json['event_name']   as String?,
        eventDate:   json['event_date']   as String?,
        borderColor: json['border_color'] as String?,
        template:    json['template']     as String?,
      );

  Map<String, dynamic> toJson() => {
        'frame_id':     frameId,
        'name':         name,
        'category':     category,
        'emoji':        emoji,
        'is_custom':    isCustom,
        'event_name':   eventName,
        'event_date':   eventDate,
        'border_color': borderColor,
        'template':     template,
      };

  FrameModel copyWith({
    String? frameId, String? name, String? category, String? emoji,
    bool? isCustom, String? eventName, String? eventDate,
    String? borderColor, String? template,
  }) =>
      FrameModel(
        frameId:     frameId     ?? this.frameId,
        name:        name        ?? this.name,
        category:    category    ?? this.category,
        emoji:       emoji       ?? this.emoji,
        isCustom:    isCustom    ?? this.isCustom,
        eventName:   eventName   ?? this.eventName,
        eventDate:   eventDate   ?? this.eventDate,
        borderColor: borderColor ?? this.borderColor,
        template:    template    ?? this.template,
      );

  @override
  List<Object?> get props => [
        frameId, name, category, emoji, isCustom,
        eventName, eventDate, borderColor, template,
      ];
}
