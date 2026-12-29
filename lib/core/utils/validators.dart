/// Form and domain validators. Each returns an error message or null.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.[A-Za-z]{2,}$');
  static final _localPhone = RegExp(r'^03\d{9}$');
  static final _intlPhone = RegExp(r'^\+[1-9]\d{7,14}$');
  static final _phoneNoise = RegExp(r'[\s\-()]');

  static String? required(String? v, {String field = 'This field'}) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? name(String? v, {String field = 'Name', int max = 80}) {
    final missing = required(v, field: field);
    if (missing != null) return missing;
    return maxLength(v, max, field: field);
  }

  static String? maxLength(String? v, int max, {String field = 'Text'}) =>
      (v ?? '').trim().length > max
      ? '$field must be $max characters or fewer'
      : null;

  static String? email(String? v) =>
      required(v, field: 'Email') ??
      (_email.hasMatch(v!.trim()) ? null : 'Enter a valid email address');

  static String? optionalEmail(String? v) =>
      (v ?? '').trim().isEmpty ? null : email(v);

  static String? password(String? v) {
    if ((v ?? '').isEmpty) return 'Password is required';
    return v!.length < 8 ? 'Use at least 8 characters' : null;
  }

  static String? optionalPhone(String? v) {
    final phone = (v ?? '').replaceAll(_phoneNoise, '');
    if (phone.isEmpty) return null;
    return _localPhone.hasMatch(phone) || _intlPhone.hasMatch(phone)
        ? null
        : 'Use 03XXXXXXXXX or +<country code><number>';
  }

  static String? optionalUrl(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    final valid =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.contains('.');
    return valid ? null : 'Enter a full link starting with https://';
  }

  static String? optionalAmount(String? v) {
    final text = (v ?? '').replaceAll(',', '').trim();
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    return value == null || !value.isFinite || value < 0
        ? 'Enter a valid amount'
        : null;
  }

  /// Normalises a valid phone to the digits wa.me expects (`923001234567`).
  static String? whatsAppNumber(String? v) {
    final phone = (v ?? '').replaceAll(_phoneNoise, '');
    if (phone.isEmpty || optionalPhone(phone) != null) return null;
    return phone.startsWith('0')
        ? '92${phone.substring(1)}'
        : phone.substring(1);
  }
}
