import 'package:flutter/material.dart';
import 'privacy_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Cartucho64App());
}

class Cartucho64App extends StatelessWidget {
  const Cartucho64App({super.key});

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF10172A);
    const violet = Color(0xFF7868E6);

    return MaterialApp(
      title: 'CARTUCHO 64',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: violet,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: ink,
        useMaterial3: true,
      ),
      home: const PrivacyHomePage(),
    );
  }
}

class PrivacyHomePage extends StatefulWidget {
  const PrivacyHomePage({super.key});

  @override
  State<PrivacyHomePage> createState() => _PrivacyHomePageState();
}

class _PrivacyHomePageState extends State<PrivacyHomePage> {
  final _privacy = PrivacyService();
  String _status = 'Tus datos permanecen en este dispositivo.';
  bool _busy = false;

  Future<void> _createDemoBackup() async {
    setState(() {
      _busy = true;
      _status = 'Preparando una demostración cifrada…';
    });

    try {
      // Solo cifra un texto de demostración en memoria.
      // No sube datos ni crea un archivo en esta versión.
      final encrypted = await _privacy.encryptText(
        'CARTUCHO 64: prueba local de cifrado.',
      );
      if (!mounted) return;
      setState(() {
        _status =
            'Prueba correcta: ${encrypted.length} bytes cifrados. '
            'No se envió información a internet.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'No se pudo completar la prueba: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CARTUCHO 64'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          const Icon(Icons.shield_moon_outlined, size: 76,
              color: Color(0xFF9B91FF)),
          const SizedBox(height: 12),
          Text(
            'Tu privacidad, bajo tu control.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Prototipo local-first. Esta versión no crea cuentas, '
            'no usa analíticas y no transmite información.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          _FeatureTile(
            icon: Icons.phone_android,
            title: 'Privacidad del dispositivo',
            subtitle: 'Panel inicial de funciones y permisos.',
          ),
          _FeatureTile(
            icon: Icons.sd_storage_outlined,
            title: 'Tarjeta SD / microSD',
            subtitle: 'Exportación cifrada: etapa futura.',
          ),
          _FeatureTile(
            icon: Icons.cloud_outlined,
            title: 'Respaldo en la nube',
            subtitle: 'Solo paquetes cifrados: etapa futura.',
          ),
          _FeatureTile(
            icon: Icons.family_restroom,
            title: 'Protección para todas las edades',
            subtitle: 'Diseño de privacidad con controles apropiados.',
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _createDemoBackup,
            icon: const Icon(Icons.lock_outline),
            label: Text(_busy ? 'Probando…' : 'Probar cifrado local'),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(_status),
          ),
          const SizedBox(height: 18),
          const Text(
            'Aviso: una aplicación no puede impedir que alguien '
            'fotografíe físicamente la pantalla ni controlar por completo '
            'otras aplicaciones o el sistema operativo.',
            style: TextStyle(fontSize: 12, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withValues(alpha: 0.06),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFB8B1FF)),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }
}
