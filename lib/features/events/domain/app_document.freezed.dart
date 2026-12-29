// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppDocument {

 String get id; String get name; DocumentOwner get ownerType; String get ownerId; String get storagePath; int get size; DateTime get uploadedAt;
/// Create a copy of AppDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppDocumentCopyWith<AppDocument> get copyWith => _$AppDocumentCopyWithImpl<AppDocument>(this as AppDocument, _$identity);

  /// Serializes this AppDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppDocument&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ownerType, _this.ownerType) || other.ownerType == _this.ownerType)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.uploadedAt, _this.uploadedAt) || other.uploadedAt == _this.uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppDocument;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ownerType,_this.ownerId,_this.storagePath,_this.size,_this.uploadedAt);
}

@override
String toString() {
  final _this = this as AppDocument;
  return 'AppDocument(id: ${_this.id}, name: ${_this.name}, ownerType: ${_this.ownerType}, ownerId: ${_this.ownerId}, storagePath: ${_this.storagePath}, size: ${_this.size}, uploadedAt: ${_this.uploadedAt})';
}


}

/// @nodoc
abstract mixin class $AppDocumentCopyWith<$Res>  {
  factory $AppDocumentCopyWith(AppDocument value, $Res Function(AppDocument) _then) = _$AppDocumentCopyWithImpl;
@useResult
$Res call({
 String id, String name, DocumentOwner ownerType, String ownerId, String storagePath, int size, DateTime uploadedAt
});




}
/// @nodoc
class _$AppDocumentCopyWithImpl<$Res>
    implements $AppDocumentCopyWith<$Res> {
  _$AppDocumentCopyWithImpl(this._self, this._then);

  final AppDocument _self;
  final $Res Function(AppDocument) _then;

/// Create a copy of AppDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ownerType = null,Object? ownerId = null,Object? storagePath = null,Object? size = null,Object? uploadedAt = null,}) {
  return _then(AppDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as DocumentOwner,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AppDocument].
extension AppDocumentPatterns on AppDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppDocument value)  $default,){
final _that = this;
switch (_that) {
case _AppDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppDocument value)?  $default,){
final _that = this;
switch (_that) {
case _AppDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DocumentOwner ownerType,  String ownerId,  String storagePath,  int size,  DateTime uploadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppDocument() when $default != null:
return $default(_that.id,_that.name,_that.ownerType,_that.ownerId,_that.storagePath,_that.size,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DocumentOwner ownerType,  String ownerId,  String storagePath,  int size,  DateTime uploadedAt)  $default,) {final _that = this;
switch (_that) {
case _AppDocument():
return $default(_that.id,_that.name,_that.ownerType,_that.ownerId,_that.storagePath,_that.size,_that.uploadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DocumentOwner ownerType,  String ownerId,  String storagePath,  int size,  DateTime uploadedAt)?  $default,) {final _that = this;
switch (_that) {
case _AppDocument() when $default != null:
return $default(_that.id,_that.name,_that.ownerType,_that.ownerId,_that.storagePath,_that.size,_that.uploadedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()
@EpochConverter()
class _AppDocument implements AppDocument {
  const _AppDocument({required this.id, required this.name, required this.ownerType, required this.ownerId, required this.storagePath, required this.size, required this.uploadedAt});
  factory _AppDocument.fromJson(Map<String, dynamic> json) => _$AppDocumentFromJson(json);

@override final  String id;
@override final  String name;
@override final  DocumentOwner ownerType;
@override final  String ownerId;
@override final  String storagePath;
@override final  int size;
@override final  DateTime uploadedAt;

/// Create a copy of AppDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppDocumentCopyWith<_AppDocument> get copyWith => __$AppDocumentCopyWithImpl<_AppDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppDocument&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ownerType, ownerType) || other.ownerType == ownerType)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.size, size) || other.size == size)&&(identical(other.uploadedAt, uploadedAt) || other.uploadedAt == uploadedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ownerType,ownerId,storagePath,size,uploadedAt);
}

@override
String toString() {
    return 'AppDocument(id: $id, name: $name, ownerType: $ownerType, ownerId: $ownerId, storagePath: $storagePath, size: $size, uploadedAt: $uploadedAt)';
}


}

/// @nodoc
abstract mixin class _$AppDocumentCopyWith<$Res> implements $AppDocumentCopyWith<$Res> {
  factory _$AppDocumentCopyWith(_AppDocument value, $Res Function(_AppDocument) _then) = __$AppDocumentCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DocumentOwner ownerType, String ownerId, String storagePath, int size, DateTime uploadedAt
});




}
/// @nodoc
class __$AppDocumentCopyWithImpl<$Res>
    implements _$AppDocumentCopyWith<$Res> {
  __$AppDocumentCopyWithImpl(this._self, this._then);

  final _AppDocument _self;
  final $Res Function(_AppDocument) _then;

/// Create a copy of AppDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ownerType = null,Object? ownerId = null,Object? storagePath = null,Object? size = null,Object? uploadedAt = null,}) {
  return _then(_AppDocument(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ownerType: null == ownerType ? _self.ownerType : ownerType // ignore: cast_nullable_to_non_nullable
as DocumentOwner,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,uploadedAt: null == uploadedAt ? _self.uploadedAt : uploadedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
