/// Uploadable files and limits. `storage.rules` enforces the same limits.
const maxUploadBytes = 10 * 1024 * 1024;

const _contentTypes = {
  'pdf': 'application/pdf',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'webp': 'image/webp',
};

List<String> get allowedExtensions => _contentTypes.keys.toList();

String extensionOf(String name) =>
    name.contains('.') ? name.split('.').last.toLowerCase() : '';

bool isAllowedFile(String name) => _contentTypes.containsKey(extensionOf(name));

String contentTypeOf(String name) =>
    _contentTypes[extensionOf(name)] ?? 'application/octet-stream';
