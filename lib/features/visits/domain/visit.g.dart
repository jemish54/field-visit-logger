// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'visit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Visit _$VisitFromJson(Map<String, dynamic> json) => _Visit(
  id: json['id'] as String,
  shopName: json['shopName'] as String,
  outcome: $enumDecode(_$OutcomeEnumMap, json['outcome']),
  note: json['note'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$VisitToJson(_Visit instance) => <String, dynamic>{
  'id': instance.id,
  'shopName': instance.shopName,
  'outcome': _$OutcomeEnumMap[instance.outcome]!,
  'note': instance.note,
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$OutcomeEnumMap = {
  Outcome.order: 'order',
  Outcome.followUp: 'followUp',
  Outcome.noSale: 'noSale',
  Outcome.closed: 'closed',
};
