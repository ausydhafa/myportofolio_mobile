// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Education _$EducationFromJson(Map<String, dynamic> json) => Education(
  id: json['id'] as String?,
  school: json['school'] as String,
  year: (json['year'] as num).toInt(),
  level: json['level'] as String,
  educationImageUrl: json['education_image_url'] as String? ?? '',
  starCount: (json['star_count'] as num?)?.toInt() ?? 0,
  isStarred: json['is_starred'] as bool? ?? false,
);

Map<String, dynamic> _$EducationToJson(Education instance) => <String, dynamic>{
  'school': instance.school,
  'year': instance.year,
  'level': instance.level,
  'education_image_url': instance.educationImageUrl,
};
