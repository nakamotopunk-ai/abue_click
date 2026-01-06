import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AbueClickApp());
}

class AbueClickApp extends StatelessWidget {
  const AbueClickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AbueClick',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.red),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String telSOS = "";
  String telFamilia = "";
  String telFarmacia = "";
  String telDoctor = "";

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      telSOS = prefs.getString('telSOS') ?? "";
      telFamilia = prefs.getString('telFamilia') ?? "";
      telFarmacia = prefs.getString('telFarmacia') ?? "";
      telDoctor = prefs.getString('telDoctor') ?? "";
    });
  }

  // FUNCIÓN PARA WHATSAPP (Asegura el formato 521 para México)
  Future<void> _abrirWhatsApp(String numero, String etiqueta) async {
    if (numero.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Configura el número de $etiqueta")),
      );
      return;
    }

    // Limpia el número y le pone el 521 si tiene 10 dígitos
    String numLimpio = numero.replaceAll(RegExp(r'\D'), '');
    if (numLimpio.length == 10) {
      numLimpio = "521$numLimpio";
    }

    String mensaje = "Hola, necesito ayuda. Mensaje enviado desde AbueClick.";
    String url =
        "whatsapp://send?phone=$numLimpio&text=${Uri.encodeComponent(mensaje)}";

    try {
      final Uri uri = Uri.parse(url);
      // Intento directo por aplicación (Mejor para OPPO)
      await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
    } catch (e) {
      // Intento por navegador si falla el anterior
      String webUrl = "https://wa.me/$numLimpio";
      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 180, // Espacio suficiente para Logo + Título
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: GestureDetector(
          onLongPress: _showAdmin,
          child: Column(
            children: [
              // EL LOGO QUE SUBISTE
              Image.asset(
                'assets/icon/logo.png',
                height: 100,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              const Text(
                "AbueClick",
                style: TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const Text(
                "Mantén presionado para configurar",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          children: [
            _crearBoton(
              "SOS",
              Icons.warning_amber_rounded,
              const Color(0xFFD32F2F),
              () => _abrirWhatsApp(telSOS, "SOS"),
            ),
            _crearBoton(
              "FAMILIA",
              Icons.favorite,
              const Color(0xFF1976D2),
              () => _abrirWhatsApp(telFamilia, "Familia"),
            ),
            _crearBoton(
              "FARMACIA",
              Icons.local_pharmacy,
              const Color(0xFF388E3C),
              () => _abrirWhatsApp(telFarmacia, "Farmacia"),
            ),
            _crearBoton(
              "DOCTOR",
              Icons.medical_services,
              const Color(0xFFF57C00),
              () => _abrirWhatsApp(telDoctor, "Doctor"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _crearBoton(
    String texto,
    IconData icono,
    Color color,
    VoidCallback accion,
  ) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        elevation: 10,
      ),
      onPressed: accion,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icono, size: 65),
          const SizedBox(height: 5),
          Text(
            texto,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAdmin() {
    final cSOS = TextEditingController(text: telSOS);
    final cFam = TextEditingController(text: telFamilia);
    final cFar = TextEditingController(text: telFarmacia);
    final cDoc = TextEditingController(text: telDoctor);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 30,
          right: 30,
          top: 30,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "CONFIGURACIÓN",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text("Solo los 10 dígitos sin el 52"),
            const SizedBox(height: 20),
            _campoTexto(cSOS, "WhatsApp SOS"),
            _campoTexto(cFam, "WhatsApp Familia"),
            _campoTexto(cFar, "WhatsApp Farmacia"),
            _campoTexto(cDoc, "WhatsApp Doctor"),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () async {
                final p = await SharedPreferences.getInstance();
                await p.setString('telSOS', cSOS.text);
                await p.setString('telFamilia', cFam.text);
                await p.setString('telFarmacia', cFar.text);
                await p.setString('telDoctor', cDoc.text);
                _loadSettings();
                Navigator.pop(context);
              },
              child: const Text("GUARDAR", style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _campoTexto(TextEditingController controller, String etiqueta) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          prefixIcon: const Icon(Icons.phone),
        ),
      ),
    );
  }
}
