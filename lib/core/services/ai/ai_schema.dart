enum AiType { object, array, string }

/// Provider-independent description of the JSON expected from a model. It is
/// sent to the model and also used to validate what comes back.
class AiSchema {
  const AiSchema.object(
    this.properties, {
    this.name = '',
    this.optional = const {},
    this.description,
  }) : type = AiType.object,
       items = null,
       enumValues = null;

  const AiSchema.array(AiSchema this.items, {this.name = '', this.description})
    : type = AiType.array,
      properties = const {},
      optional = const {},
      enumValues = null;

  const AiSchema.string({this.description, this.enumValues})
    : type = AiType.string,
      name = '',
      properties = const {},
      optional = const {},
      items = null;

  final AiType type;
  final String name;
  final String? description;
  final Map<String, AiSchema> properties;
  final Set<String> optional;
  final AiSchema? items;
  final List<String>? enumValues;

  /// Describes the first mismatch, or null when [value] fits.
  String? validate(Object? value, [String path = r'$']) {
    switch (type) {
      case AiType.string:
        if (value is! String) return '$path is not text';
        if (enumValues != null && !enumValues!.contains(value)) {
          return '$path is not one of $enumValues';
        }
        return null;
      case AiType.array:
        if (value is! List) return '$path is not a list';
        for (final (i, item) in value.indexed) {
          final error = items!.validate(item, '$path[$i]');
          if (error != null) return error;
        }
        return null;
      case AiType.object:
        if (value is! Map) return '$path is not an object';
        for (final MapEntry(:key, value: schema) in properties.entries) {
          final child = value[key];
          if (child == null && optional.contains(key)) continue;
          final error = schema.validate(child, '$path.$key');
          if (error != null) return error;
        }
        return null;
    }
  }
}
