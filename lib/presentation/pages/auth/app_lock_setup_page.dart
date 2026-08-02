import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wfer_flousk_firebase/presentation/controllers/tools_controller.dart';

class AppLockSetupPage extends StatefulWidget {
  const AppLockSetupPage({super.key});

  @override
  State<AppLockSetupPage> createState() => _AppLockSetupPageState();
}

class _AppLockSetupPageState extends State<AppLockSetupPage> {
  final TextEditingController _pinController = TextEditingController();

  bool _saving = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    if (_pinController.text.length != 4) return;

    setState(() {
      _saving = true;
    });

    final ToolsController tools = context.read<ToolsController>();

    await tools.setPinCode(_pinController.text);

    if (!mounted) return;

    // Clear the field right after saving: the PIN has already been hashed
    // and persisted, there is no reason to keep the plain digits sitting
    // in the text controller once the save succeeded. This also resets
    // the "Enregistrer" button back to disabled (needs 4 digits again),
    // preventing an accidental duplicate save.
    _pinController.clear();

    setState(() {
      _saving = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("✅ Code PIN enregistré"),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ToolsController tools = context.watch<ToolsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("App Lock"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwitchListTile(
              title: const Text("Activer la biométrie"),
              subtitle: Text(
                tools.biometricSupported
                    ? "Déverrouillage par empreinte"
                    : "Biométrie non disponible",
              ),
              value: tools.biometricEnabled,
              onChanged: tools.biometricSupported
                  ? (value) async {
                      await tools.setBiometricEnabled(value);
                    }
                  : null,
            ),

            const SizedBox(height: 20),

            // Small status indicator so the user always knows the current
            // state of their PIN without having to guess from the button.
            if (tools.pinEnabled)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                    SizedBox(width: 6),
                    Text(
                      "Un code PIN est actuellement actif",
                      style: TextStyle(fontSize: 13, color: Colors.green),
                    ),
                  ],
                ),
              ),

            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              obscureText: _obscurePin,
              maxLength: 4,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: tools.pinEnabled
                    ? "Nouveau code PIN (4 chiffres)"
                    : "Code PIN (4 chiffres)",
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePin ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePin = !_obscurePin;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: (_saving || _pinController.text.length != 4)
                    ? null
                    : _savePin,
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        tools.pinEnabled ? "Mettre à jour" : "Enregistrer",
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            if (tools.pinEnabled)
              OutlinedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text("Supprimer le code PIN"),
                onPressed: () async {
                  await tools.disablePin();

                  if (!mounted) return;

                  _pinController.clear();

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("🔓 Code PIN supprimé"),
                    ),
                  );

                  setState(() {});
                },
              ),

            const SizedBox(height: 20),

            // Explicit exit point once the user is done, instead of forcing
            // an automatic redirect right after saving.
            SizedBox(
              height: 46,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Terminé"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}