import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:wfer_flousk_firebase/presentation/controllers/tools_controller.dart';

class LockScreenPage extends StatefulWidget {
  const LockScreenPage({super.key});

  @override
  State<LockScreenPage> createState() => _LockScreenPageState();
}

class _LockScreenPageState extends State<LockScreenPage> {
  final TextEditingController _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlockWithPin() async {
    final ToolsController tools = context.read<ToolsController>();

    final bool ok = tools.unlockWithPin(
      _pinController.text.trim(),
    );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _error = 'PIN incorrect';
      });
    }
  }

  Future<void> _unlockWithBiometric() async {
    final ToolsController tools = context.read<ToolsController>();

    final bool ok = await tools.unlockWithBiometric();

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ToolsController>(
      builder: (
        BuildContext context,
        ToolsController tools,
        Widget? child,
      ) {
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 360,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.lock,
                        size: 72,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        'Application verrouillée',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      if (tools.pinEnabled) ...[
                        TextField(
                          controller: _pinController,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Code PIN',
                            errorText: _error,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (_) {
                            if (_error != null) {
                              setState(() => _error = null);
                            }
                          },
                          onSubmitted: (_) => _unlockWithPin(),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _unlockWithPin,
                            child: const Text(
                              'Déverrouiller avec le PIN',
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],

                      // Biometric unlock is only ever triggered by this
                      // explicit button tap. There is intentionally NO
                      // automatic biometric attempt on page load: an
                      // automatic attempt can silently succeed in the
                      // background (e.g. Windows Hello face/fingerprint
                      // already enrolled) and close this screen before
                      // the user has finished interacting with it, which
                      // looks indistinguishable from "any PIN unlocks it".
                      if (tools.biometricEnabled)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: tools.authInProgress
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.fingerprint),
                            label: Text(
                              tools.authInProgress
                                  ? 'Authentification...'
                                  : 'Déverrouiller avec la biométrie',
                            ),
                            onPressed: tools.authInProgress
                                ? null
                                : _unlockWithBiometric,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}