import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Cifrado de ejemplo para el prototipo.
/// La clave se conserva en el almacenamiento seguro del sistema.
///
/// Antes de producción: revisar configuración de copias del sistema,
/// recuperación de claves, rotación, migración y auditoría criptográfica.
class PrivacyService {
  static const _keyName = 'cartucho64_vault_key_v1';
  static const _secureStorage = FlutterSecureStorage();
  static final _algorithm = AesGcm.with256bits();

  Future<SecretKey> _loadOrCreateKey() async {
    final encoded = await _secureStorage.read(key: _keyName);

    if (encoded != null) {
      final bytes = base64Url.decode(encoded);
      return SecretKey(bytes);
    }

    final random = Random.secure();
    final keyBytes = List<int>.generate(32, (_) => random.nextInt(256));
    await _secureStorage.write(
      key: _keyName,
      value: base64UrlEncode(keyBytes),
    );
    return SecretKey(keyBytes);
  }

  /// Devuelve un paquete versionado: versión + nonce + MAC + ciphertext.
  /// El formato se debe mantener estable o migrar explícitamente.
  Future<Uint8List> encryptText(String plaintext) async {
    final key = await _loadOrCreateKey();
    final nonce = _randomNonce();
    final secretBox = await _algorithm.encrypt(
      utf8.encode(plaintext),
      secretKey: key,
      nonce: nonce,
      aad: utf8.encode('CARTUCHO64_BACKUP_V1'),
    );

    final package = <String, Object>{
      'format': 'cartucho64-encrypted-backup',
      'version': 1,
      'algorithm': 'AES-256-GCM',
      'nonce': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
      'ciphertext': base64Encode(secretBox.cipherText),
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(package)));
  }

  Future<String> decryptText(Uint8List packageBytes) async {
    final decoded = jsonDecode(utf8.decode(packageBytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'cartucho64-encrypted-backup' ||
        decoded['version'] != 1) {
      throw const FormatException('Formato de respaldo no reconocido.');
    }

    final key = await _loadOrCreateKey();
    final box = SecretBox(
      base64Decode(decoded['ciphertext'] as String),
      nonce: base64Decode(decoded['nonce'] as String),
      mac: Mac(base64Decode(decoded['mac'] as String)),
    );

    final clearBytes = await _algorithm.decrypt(
      box,
      secretKey: key,
      aad: utf8.encode('CARTUCHO64_BACKUP_V1'),
    );
    return utf8.decode(clearBytes);
  }

  List<int> _randomNonce() {
    final random = Random.secure();
    return List<int>.generate(12, (_) => random.nextInt(256));
  }
}

/// Contrato para un futuro proveedor de nube.
/// Debe recibir exclusivamente bytes ya cifrados.
/// No implementar aquí subida de datos hasta definir consentimiento,
/// autenticación, borrado remoto y política de metadatos.
abstract interface class EncryptedBackupCloudAdapter {
  Future<void> uploadEncryptedBackup({
    required String backupId,
    required Uint8List encryptedBytes,
  });

  Future<Uint8List> downloadEncryptedBackup({
    required String backupId,
  });

  Future<void> deleteBackup({
    required String backupId,
  });
}
