// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mou.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Mou {

 String get id; String get partnerId; String get partnerName; PartnerType get partnerType; String get organisation; DateTime get startDate; DateTime get endDate; DateTime get createdAt; String? get eventId; String get eventTitle; List<String> get deliverables; List<String> get ourObligations; List<String> get partnerObligations; List<String> get terms; MouStatus get status; DateTime? get signedAt;
/// Create a copy of Mou
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MouCopyWith<Mou> get copyWith => _$MouCopyWithImpl<Mou>(this as Mou, _$identity);

  /// Serializes this Mou to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Mou;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Mou&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.partnerId, _this.partnerId) || other.partnerId == _this.partnerId)&&(identical(other.partnerName, _this.partnerName) || other.partnerName == _this.partnerName)&&(identical(other.partnerType, _this.partnerType) || other.partnerType == _this.partnerType)&&(identical(other.organisation, _this.organisation) || other.organisation == _this.organisation)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.eventTitle, _this.eventTitle) || other.eventTitle == _this.eventTitle)&&const DeepCollectionEquality().equals(other.deliverables, _this.deliverables)&&const DeepCollectionEquality().equals(other.ourObligations, _this.ourObligations)&&const DeepCollectionEquality().equals(other.partnerObligations, _this.partnerObligations)&&const DeepCollectionEquality().equals(other.terms, _this.terms)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.signedAt, _this.signedAt) || other.signedAt == _this.signedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Mou;
  return Object.hash(runtimeType,_this.id,_this.partnerId,_this.partnerName,_this.partnerType,_this.organisation,_this.startDate,_this.endDate,_this.createdAt,_this.eventId,_this.eventTitle,const DeepCollectionEquality().hash(_this.deliverables),const DeepCollectionEquality().hash(_this.ourObligations),const DeepCollectionEquality().hash(_this.partnerObligations),const DeepCollectionEquality().hash(_this.terms),_this.status,_this.signedAt);
}

@override
String toString() {
  final _this = this as Mou;
  return 'Mou(id: ${_this.id}, partnerId: ${_this.partnerId}, partnerName: ${_this.partnerName}, partnerType: ${_this.partnerType}, organisation: ${_this.organisation}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, createdAt: ${_this.createdAt}, eventId: ${_this.eventId}, eventTitle: ${_this.eventTitle}, deliverables: ${_this.deliverables}, ourObligations: ${_this.ourObligations}, partnerObligations: ${_this.partnerObligations}, terms: ${_this.terms}, status: ${_this.status}, signedAt: ${_this.signedAt})';
}


}

/// @nodoc
abstract mixin class $MouCopyWith<$Res>  {
  factory $MouCopyWith(Mou value, $Res Function(Mou) _then) = _$MouCopyWithImpl;
@useResult
$Res call({
 String id, String partnerId, String partnerName, PartnerType partnerType, String organisation, DateTime startDate, DateTime endDate, DateTime createdAt, String? eventId, String eventTitle, List<String> deliverables, List<String> ourObligations, List<String> partnerObligations, List<String> terms, MouStatus status, DateTime? signedAt
});




}
/// @nodoc
class _$MouCopyWithImpl<$Res>
    implements $MouCopyWith<$Res> {
  _$MouCopyWithImpl(this._self, this._then);

  final Mou _self;
  final $Res Function(Mou) _then;

/// Create a copy of Mou
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? partnerId = null,Object? partnerName = null,Object? partnerType = null,Object? organisation = null,Object? startDate = null,Object? endDate = null,Object? createdAt = null,Object? eventId = freezed,Object? eventTitle = null,Object? deliverables = null,Object? ourObligations = null,Object? partnerObligations = null,Object? terms = null,Object? status = null,Object? signedAt = freezed,}) {
  return _then(Mou(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,partnerName: null == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String,partnerType: null == partnerType ? _self.partnerType : partnerType // ignore: cast_nullable_to_non_nullable
as PartnerType,organisation: null == organisation ? _self.organisation : organisation // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventTitle: null == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String,deliverables: null == deliverables ? _self.deliverables : deliverables // ignore: cast_nullable_to_non_nullable
as List<String>,ourObligations: null == ourObligations ? _self.ourObligations : ourObligations // ignore: cast_nullable_to_non_nullable
as List<String>,partnerObligations: null == partnerObligations ? _self.partnerObligations : partnerObligations // ignore: cast_nullable_to_non_nullable
as List<String>,terms: null == terms ? _self.terms : terms // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MouStatus,signedAt: freezed == signedAt ? _self.signedAt : signedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Mou].
extension MouPatterns on Mou {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Mou value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Mou() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Mou value)  $default,){
final _that = this;
switch (_that) {
case _Mou():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Mou value)?  $default,){
final _that = this;
switch (_that) {
case _Mou() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String partnerId,  String partnerName,  PartnerType partnerType,  String organisation,  DateTime startDate,  DateTime endDate,  DateTime createdAt,  String? eventId,  String eventTitle,  List<String> deliverables,  List<String> ourObligations,  List<String> partnerObligations,  List<String> terms,  MouStatus status,  DateTime? signedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Mou() when $default != null:
return $default(_that.id,_that.partnerId,_that.partnerName,_that.partnerType,_that.organisation,_that.startDate,_that.endDate,_that.createdAt,_that.eventId,_that.eventTitle,_that.deliverables,_that.ourObligations,_that.partnerObligations,_that.terms,_that.status,_that.signedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String partnerId,  String partnerName,  PartnerType partnerType,  String organisation,  DateTime startDate,  DateTime endDate,  DateTime createdAt,  String? eventId,  String eventTitle,  List<String> deliverables,  List<String> ourObligations,  List<String> partnerObligations,  List<String> terms,  MouStatus status,  DateTime? signedAt)  $default,) {final _that = this;
switch (_that) {
case _Mou():
return $default(_that.id,_that.partnerId,_that.partnerName,_that.partnerType,_that.organisation,_that.startDate,_that.endDate,_that.createdAt,_that.eventId,_that.eventTitle,_that.deliverables,_that.ourObligations,_that.partnerObligations,_that.terms,_that.status,_that.signedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String partnerId,  String partnerName,  PartnerType partnerType,  String organisation,  DateTime startDate,  DateTime endDate,  DateTime createdAt,  String? eventId,  String eventTitle,  List<String> deliverables,  List<String> ourObligations,  List<String> partnerObligations,  List<String> terms,  MouStatus status,  DateTime? signedAt)?  $default,) {final _that = this;
switch (_that) {
case _Mou() when $default != null:
return $default(_that.id,_that.partnerId,_that.partnerName,_that.partnerType,_that.organisation,_that.startDate,_that.endDate,_that.createdAt,_that.eventId,_that.eventTitle,_that.deliverables,_that.ourObligations,_that.partnerObligations,_that.terms,_that.status,_that.signedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()
@EpochConverter()
class _Mou implements Mou {
  const _Mou({required this.id, required this.partnerId, required this.partnerName, required this.partnerType, required this.organisation, required this.startDate, required this.endDate, required this.createdAt, this.eventId, this.eventTitle = '',  List<String> deliverables = const <String>[],  List<String> ourObligations = const <String>[],  List<String> partnerObligations = const <String>[],  List<String> terms = const <String>[], this.status = MouStatus.draft, this.signedAt}): _deliverables = deliverables,_ourObligations = ourObligations,_partnerObligations = partnerObligations,_terms = terms;
  factory _Mou.fromJson(Map<String, dynamic> json) => _$MouFromJson(json);

@override final  String id;
@override final  String partnerId;
@override final  String partnerName;
@override final  PartnerType partnerType;
@override final  String organisation;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override final  DateTime createdAt;
@override final  String? eventId;
@override@JsonKey() final  String eventTitle;
 final  List<String> _deliverables;
@override@JsonKey() List<String> get deliverables {
  if (_deliverables is EqualUnmodifiableListView) return _deliverables;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deliverables);
}

 final  List<String> _ourObligations;
@override@JsonKey() List<String> get ourObligations {
  if (_ourObligations is EqualUnmodifiableListView) return _ourObligations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ourObligations);
}

 final  List<String> _partnerObligations;
@override@JsonKey() List<String> get partnerObligations {
  if (_partnerObligations is EqualUnmodifiableListView) return _partnerObligations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_partnerObligations);
}

 final  List<String> _terms;
@override@JsonKey() List<String> get terms {
  if (_terms is EqualUnmodifiableListView) return _terms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_terms);
}

@override@JsonKey() final  MouStatus status;
@override final  DateTime? signedAt;

/// Create a copy of Mou
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MouCopyWith<_Mou> get copyWith => __$MouCopyWithImpl<_Mou>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MouToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Mou&&(identical(other.id, id) || other.id == id)&&(identical(other.partnerId, partnerId) || other.partnerId == partnerId)&&(identical(other.partnerName, partnerName) || other.partnerName == partnerName)&&(identical(other.partnerType, partnerType) || other.partnerType == partnerType)&&(identical(other.organisation, organisation) || other.organisation == organisation)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.eventTitle, eventTitle) || other.eventTitle == eventTitle)&&const DeepCollectionEquality().equals(other.deliverables, _deliverables)&&const DeepCollectionEquality().equals(other.ourObligations, _ourObligations)&&const DeepCollectionEquality().equals(other.partnerObligations, _partnerObligations)&&const DeepCollectionEquality().equals(other.terms, _terms)&&(identical(other.status, status) || other.status == status)&&(identical(other.signedAt, signedAt) || other.signedAt == signedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,partnerId,partnerName,partnerType,organisation,startDate,endDate,createdAt,eventId,eventTitle,const DeepCollectionEquality().hash(_deliverables),const DeepCollectionEquality().hash(_ourObligations),const DeepCollectionEquality().hash(_partnerObligations),const DeepCollectionEquality().hash(_terms),status,signedAt);
}

@override
String toString() {
    return 'Mou(id: $id, partnerId: $partnerId, partnerName: $partnerName, partnerType: $partnerType, organisation: $organisation, startDate: $startDate, endDate: $endDate, createdAt: $createdAt, eventId: $eventId, eventTitle: $eventTitle, deliverables: $deliverables, ourObligations: $ourObligations, partnerObligations: $partnerObligations, terms: $terms, status: $status, signedAt: $signedAt)';
}


}

/// @nodoc
abstract mixin class _$MouCopyWith<$Res> implements $MouCopyWith<$Res> {
  factory _$MouCopyWith(_Mou value, $Res Function(_Mou) _then) = __$MouCopyWithImpl;
@override @useResult
$Res call({
 String id, String partnerId, String partnerName, PartnerType partnerType, String organisation, DateTime startDate, DateTime endDate, DateTime createdAt, String? eventId, String eventTitle, List<String> deliverables, List<String> ourObligations, List<String> partnerObligations, List<String> terms, MouStatus status, DateTime? signedAt
});




}
/// @nodoc
class __$MouCopyWithImpl<$Res>
    implements _$MouCopyWith<$Res> {
  __$MouCopyWithImpl(this._self, this._then);

  final _Mou _self;
  final $Res Function(_Mou) _then;

/// Create a copy of Mou
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? partnerId = null,Object? partnerName = null,Object? partnerType = null,Object? organisation = null,Object? startDate = null,Object? endDate = null,Object? createdAt = null,Object? eventId = freezed,Object? eventTitle = null,Object? deliverables = null,Object? ourObligations = null,Object? partnerObligations = null,Object? terms = null,Object? status = null,Object? signedAt = freezed,}) {
  return _then(_Mou(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,partnerName: null == partnerName ? _self.partnerName : partnerName // ignore: cast_nullable_to_non_nullable
as String,partnerType: null == partnerType ? _self.partnerType : partnerType // ignore: cast_nullable_to_non_nullable
as PartnerType,organisation: null == organisation ? _self.organisation : organisation // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,eventId: freezed == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String?,eventTitle: null == eventTitle ? _self.eventTitle : eventTitle // ignore: cast_nullable_to_non_nullable
as String,deliverables: null == deliverables ? _self._deliverables : deliverables // ignore: cast_nullable_to_non_nullable
as List<String>,ourObligations: null == ourObligations ? _self._ourObligations : ourObligations // ignore: cast_nullable_to_non_nullable
as List<String>,partnerObligations: null == partnerObligations ? _self._partnerObligations : partnerObligations // ignore: cast_nullable_to_non_nullable
as List<String>,terms: null == terms ? _self._terms : terms // ignore: cast_nullable_to_non_nullable
as List<String>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MouStatus,signedAt: freezed == signedAt ? _self.signedAt : signedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
