// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'partner.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Partner {

 String get id; String get name;@JsonKey(unknownEnumValue: PartnerType.other) PartnerType get type; DateTime get createdAt; String get contactPerson; String get phone; String get email; String get instagramUrl; String get linkedinUrl; String get city; List<String> get tags; String get notes;@JsonKey(unknownEnumValue: StageId.toContact) StageId get stage; DateTime? get lastContactAt; DateTime? get lastReplyAt; DateTime? get nextFollowUpAt;
/// Create a copy of Partner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PartnerCopyWith<Partner> get copyWith => _$PartnerCopyWithImpl<Partner>(this as Partner, _$identity);

  /// Serializes this Partner to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Partner;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Partner&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.contactPerson, _this.contactPerson) || other.contactPerson == _this.contactPerson)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.instagramUrl, _this.instagramUrl) || other.instagramUrl == _this.instagramUrl)&&(identical(other.linkedinUrl, _this.linkedinUrl) || other.linkedinUrl == _this.linkedinUrl)&&(identical(other.city, _this.city) || other.city == _this.city)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.lastContactAt, _this.lastContactAt) || other.lastContactAt == _this.lastContactAt)&&(identical(other.lastReplyAt, _this.lastReplyAt) || other.lastReplyAt == _this.lastReplyAt)&&(identical(other.nextFollowUpAt, _this.nextFollowUpAt) || other.nextFollowUpAt == _this.nextFollowUpAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Partner;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.createdAt,_this.contactPerson,_this.phone,_this.email,_this.instagramUrl,_this.linkedinUrl,_this.city,const DeepCollectionEquality().hash(_this.tags),_this.notes,_this.stage,_this.lastContactAt,_this.lastReplyAt,_this.nextFollowUpAt);
}

@override
String toString() {
  final _this = this as Partner;
  return 'Partner(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, createdAt: ${_this.createdAt}, contactPerson: ${_this.contactPerson}, phone: ${_this.phone}, email: ${_this.email}, instagramUrl: ${_this.instagramUrl}, linkedinUrl: ${_this.linkedinUrl}, city: ${_this.city}, tags: ${_this.tags}, notes: ${_this.notes}, stage: ${_this.stage}, lastContactAt: ${_this.lastContactAt}, lastReplyAt: ${_this.lastReplyAt}, nextFollowUpAt: ${_this.nextFollowUpAt})';
}


}

/// @nodoc
abstract mixin class $PartnerCopyWith<$Res>  {
  factory $PartnerCopyWith(Partner value, $Res Function(Partner) _then) = _$PartnerCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(unknownEnumValue: PartnerType.other) PartnerType type, DateTime createdAt, String contactPerson, String phone, String email, String instagramUrl, String linkedinUrl, String city, List<String> tags, String notes,@JsonKey(unknownEnumValue: StageId.toContact) StageId stage, DateTime? lastContactAt, DateTime? lastReplyAt, DateTime? nextFollowUpAt
});




}
/// @nodoc
class _$PartnerCopyWithImpl<$Res>
    implements $PartnerCopyWith<$Res> {
  _$PartnerCopyWithImpl(this._self, this._then);

  final Partner _self;
  final $Res Function(Partner) _then;

/// Create a copy of Partner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? createdAt = null,Object? contactPerson = null,Object? phone = null,Object? email = null,Object? instagramUrl = null,Object? linkedinUrl = null,Object? city = null,Object? tags = null,Object? notes = null,Object? stage = null,Object? lastContactAt = freezed,Object? lastReplyAt = freezed,Object? nextFollowUpAt = freezed,}) {
  return _then(Partner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PartnerType,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,contactPerson: null == contactPerson ? _self.contactPerson : contactPerson // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,instagramUrl: null == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String,linkedinUrl: null == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as StageId,lastContactAt: freezed == lastContactAt ? _self.lastContactAt : lastContactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastReplyAt: freezed == lastReplyAt ? _self.lastReplyAt : lastReplyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextFollowUpAt: freezed == nextFollowUpAt ? _self.nextFollowUpAt : nextFollowUpAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Partner].
extension PartnerPatterns on Partner {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Partner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Partner() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Partner value)  $default,){
final _that = this;
switch (_that) {
case _Partner():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Partner value)?  $default,){
final _that = this;
switch (_that) {
case _Partner() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(unknownEnumValue: PartnerType.other)  PartnerType type,  DateTime createdAt,  String contactPerson,  String phone,  String email,  String instagramUrl,  String linkedinUrl,  String city,  List<String> tags,  String notes, @JsonKey(unknownEnumValue: StageId.toContact)  StageId stage,  DateTime? lastContactAt,  DateTime? lastReplyAt,  DateTime? nextFollowUpAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Partner() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.createdAt,_that.contactPerson,_that.phone,_that.email,_that.instagramUrl,_that.linkedinUrl,_that.city,_that.tags,_that.notes,_that.stage,_that.lastContactAt,_that.lastReplyAt,_that.nextFollowUpAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(unknownEnumValue: PartnerType.other)  PartnerType type,  DateTime createdAt,  String contactPerson,  String phone,  String email,  String instagramUrl,  String linkedinUrl,  String city,  List<String> tags,  String notes, @JsonKey(unknownEnumValue: StageId.toContact)  StageId stage,  DateTime? lastContactAt,  DateTime? lastReplyAt,  DateTime? nextFollowUpAt)  $default,) {final _that = this;
switch (_that) {
case _Partner():
return $default(_that.id,_that.name,_that.type,_that.createdAt,_that.contactPerson,_that.phone,_that.email,_that.instagramUrl,_that.linkedinUrl,_that.city,_that.tags,_that.notes,_that.stage,_that.lastContactAt,_that.lastReplyAt,_that.nextFollowUpAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @JsonKey(unknownEnumValue: PartnerType.other)  PartnerType type,  DateTime createdAt,  String contactPerson,  String phone,  String email,  String instagramUrl,  String linkedinUrl,  String city,  List<String> tags,  String notes, @JsonKey(unknownEnumValue: StageId.toContact)  StageId stage,  DateTime? lastContactAt,  DateTime? lastReplyAt,  DateTime? nextFollowUpAt)?  $default,) {final _that = this;
switch (_that) {
case _Partner() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.createdAt,_that.contactPerson,_that.phone,_that.email,_that.instagramUrl,_that.linkedinUrl,_that.city,_that.tags,_that.notes,_that.stage,_that.lastContactAt,_that.lastReplyAt,_that.nextFollowUpAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()
@EpochConverter()
class _Partner extends Partner {
  const _Partner({required this.id, required this.name, @JsonKey(unknownEnumValue: PartnerType.other) required this.type, required this.createdAt, this.contactPerson = '', this.phone = '', this.email = '', this.instagramUrl = '', this.linkedinUrl = '', this.city = '',  List<String> tags = const <String>[], this.notes = '', @JsonKey(unknownEnumValue: StageId.toContact) this.stage = StageId.toContact, this.lastContactAt, this.lastReplyAt, this.nextFollowUpAt}): _tags = tags,super._();
  factory _Partner.fromJson(Map<String, dynamic> json) => _$PartnerFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey(unknownEnumValue: PartnerType.other) final  PartnerType type;
@override final  DateTime createdAt;
@override@JsonKey() final  String contactPerson;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String email;
@override@JsonKey() final  String instagramUrl;
@override@JsonKey() final  String linkedinUrl;
@override@JsonKey() final  String city;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  String notes;
@override@JsonKey(unknownEnumValue: StageId.toContact) final  StageId stage;
@override final  DateTime? lastContactAt;
@override final  DateTime? lastReplyAt;
@override final  DateTime? nextFollowUpAt;

/// Create a copy of Partner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PartnerCopyWith<_Partner> get copyWith => __$PartnerCopyWithImpl<_Partner>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PartnerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Partner&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.contactPerson, contactPerson) || other.contactPerson == contactPerson)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.instagramUrl, instagramUrl) || other.instagramUrl == instagramUrl)&&(identical(other.linkedinUrl, linkedinUrl) || other.linkedinUrl == linkedinUrl)&&(identical(other.city, city) || other.city == city)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.lastContactAt, lastContactAt) || other.lastContactAt == lastContactAt)&&(identical(other.lastReplyAt, lastReplyAt) || other.lastReplyAt == lastReplyAt)&&(identical(other.nextFollowUpAt, nextFollowUpAt) || other.nextFollowUpAt == nextFollowUpAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,createdAt,contactPerson,phone,email,instagramUrl,linkedinUrl,city,const DeepCollectionEquality().hash(_tags),notes,stage,lastContactAt,lastReplyAt,nextFollowUpAt);
}

@override
String toString() {
    return 'Partner(id: $id, name: $name, type: $type, createdAt: $createdAt, contactPerson: $contactPerson, phone: $phone, email: $email, instagramUrl: $instagramUrl, linkedinUrl: $linkedinUrl, city: $city, tags: $tags, notes: $notes, stage: $stage, lastContactAt: $lastContactAt, lastReplyAt: $lastReplyAt, nextFollowUpAt: $nextFollowUpAt)';
}


}

/// @nodoc
abstract mixin class _$PartnerCopyWith<$Res> implements $PartnerCopyWith<$Res> {
  factory _$PartnerCopyWith(_Partner value, $Res Function(_Partner) _then) = __$PartnerCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(unknownEnumValue: PartnerType.other) PartnerType type, DateTime createdAt, String contactPerson, String phone, String email, String instagramUrl, String linkedinUrl, String city, List<String> tags, String notes,@JsonKey(unknownEnumValue: StageId.toContact) StageId stage, DateTime? lastContactAt, DateTime? lastReplyAt, DateTime? nextFollowUpAt
});




}
/// @nodoc
class __$PartnerCopyWithImpl<$Res>
    implements _$PartnerCopyWith<$Res> {
  __$PartnerCopyWithImpl(this._self, this._then);

  final _Partner _self;
  final $Res Function(_Partner) _then;

/// Create a copy of Partner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? createdAt = null,Object? contactPerson = null,Object? phone = null,Object? email = null,Object? instagramUrl = null,Object? linkedinUrl = null,Object? city = null,Object? tags = null,Object? notes = null,Object? stage = null,Object? lastContactAt = freezed,Object? lastReplyAt = freezed,Object? nextFollowUpAt = freezed,}) {
  return _then(_Partner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PartnerType,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,contactPerson: null == contactPerson ? _self.contactPerson : contactPerson // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,instagramUrl: null == instagramUrl ? _self.instagramUrl : instagramUrl // ignore: cast_nullable_to_non_nullable
as String,linkedinUrl: null == linkedinUrl ? _self.linkedinUrl : linkedinUrl // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as StageId,lastContactAt: freezed == lastContactAt ? _self.lastContactAt : lastContactAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastReplyAt: freezed == lastReplyAt ? _self.lastReplyAt : lastReplyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextFollowUpAt: freezed == nextFollowUpAt ? _self.nextFollowUpAt : nextFollowUpAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
