# CARTUCHO 64

**Versión:** 0.1.0 (prototipo de arquitectura)  
**Licencia:** Apache License 2.0  
**Plataformas objetivo:** Android e iOS mediante Flutter.

CARTUCHO 64 es un proyecto de privacidad **local-first**. El prototipo establece una base para:
- guardar datos localmente;
- cifrar respaldos antes de exportarlos;
- preparar respaldos cifrados para almacenamiento externo o nube;
- mantener una política explícita de no compartir datos sin autorización.

## Estado real del prototipo

Esta entrega es un esqueleto de código fuente, no una aplicación lista para producción. Incluye una pantalla inicial, un servicio de cifrado AES-256-GCM y una interfaz abstracta para almacenamiento remoto. **No incluye todavía** sincronización en la nube, exportación/importación de archivos, controles parentales completos, auditoría independiente ni protección global del teléfono.

Ninguna app puede impedir que otra persona fotografíe físicamente una pantalla con otro dispositivo. Android e iOS también limitan el control que una app puede ejercer sobre otras apps y sobre el sistema operativo.

## Requisitos

- Flutter estable (consulta https://docs.flutter.dev/get-started/install)
- Android Studio y/o Xcode para compilar cada plataforma.
- Para compilar iOS se necesita macOS con Xcode.

## Cómo ejecutar

1. Instala Flutter.
2. Desde esta carpeta ejecuta:

   ```bash
   flutter create .
   flutter pub get
   flutter run
   ```

3. Para compilar Android:

   ```bash
   flutter build apk
   ```

4. Para compilar iOS (en macOS):

   ```bash
   flutter build ios
   ```

## Modelo de privacidad

- **Local:** el contenido permanece en el dispositivo por defecto.
- **Copia externa:** la intención es exportar únicamente paquetes cifrados.
- **Nube:** la intención es subir paquetes cifrados de extremo a extremo; el proveedor no debe recibir la clave de descifrado.
- **Compartir:** no se implementa en esta versión. Cualquier función futura debe requerir una acción clara y específica del propietario.

### Advertencia importante sobre claves

La clave de cifrado no debe guardarse junto al archivo cifrado. En producción se debe generar una clave aleatoria por instalación o por bóveda y protegerla mediante Android Keystore / iOS Keychain, idealmente con una estrategia de recuperación que el usuario comprenda. Si se pierde la clave, los respaldos pueden quedar irrecuperables.

El ejemplo usa `flutter_secure_storage` como integración inicial de almacenamiento seguro. Antes de producción hay que revisar configuración nativa, copias de seguridad del sistema, migraciones, recuperación y pruebas de seguridad.

## Arquitectura propuesta

```text
Interfaz Flutter
   |
   +-- PrivacyController
          |
          +-- LocalVaultService
          |      +-- AES-256-GCM
          |      +-- Clave protegida por Secure Storage
          |
          +-- ExternalBackupAdapter (pendiente)
          |
          +-- CloudBackupAdapter (pendiente)
                 +-- Solo recibe blobs ya cifrados
```

## Próximas etapas

1. Implementar importación/exportación de respaldos cifrados.
2. Añadir adaptador de almacenamiento elegido por el usuario (sin acceso del proveedor a claves).
3. Añadir pantalla de permisos y estado de privacidad por plataforma.
4. Añadir pruebas automatizadas, revisión de dependencias y auditoría externa.
5. Añadir accesibilidad, localización y controles adecuados para perfiles infantiles.

## Contribuciones

Las contribuciones deben incluir pruebas y explicar cualquier cambio que afecte al tratamiento de datos personales. No se deben añadir analíticas, publicidad ni SDK de seguimiento sin una revisión pública y una decisión explícita del proyecto.
