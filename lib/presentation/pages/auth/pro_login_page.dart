import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wfer_flousk_firebase/core/constants/app_colors.dart';
import 'package:wfer_flousk_firebase/core/constants/ui_tokens.dart';
import 'package:wfer_flousk_firebase/core/localization/app_localizations.dart';
import 'package:wfer_flousk_firebase/core/services/firebase_toolkit_service.dart';
import 'package:wfer_flousk_firebase/core/widgets/animated_primary_button.dart';
import 'package:wfer_flousk_firebase/core/widgets/fintech_page_app_bar.dart';
import 'package:wfer_flousk_firebase/core/widgets/glass_card.dart';
import 'package:wfer_flousk_firebase/core/widgets/gradient_background.dart';
import 'package:wfer_flousk_firebase/core/widgets/responsive_page_body.dart';
import 'package:wfer_flousk_firebase/presentation/controllers/settings_controller.dart';
import 'package:wfer_flousk_firebase/presentation/controllers/tools_controller.dart';

class ProLoginPage extends StatefulWidget {
  const ProLoginPage({super.key});

  @override
  State<ProLoginPage> createState() => _ProLoginPageState();
}

class _ProLoginPageState extends State<ProLoginPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final TextEditingController _resetEmailController = TextEditingController();
  late final TabController _tabController;

  bool _submitting = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  bool get _isSignUp => _tabController.index == 1;

  String _t(String english, {String? fr}) {
    return context.l10n.phrase(english, french: fr);
  }

  String _ta(String english, Map<String, String> args, {String? fr}) {
    return context.l10n.phraseWithArgs(english, args, french: fr);
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _resetEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ToolsController tools = context.watch<ToolsController>();
    final SettingsController settings = context.watch<SettingsController>();
    final UsageOverview usage = tools.usageOverview;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ResponsivePageBody(
            top: 8,
            bottom: 14,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const FintechPageAppBar(
                    title: 'Cloud Login',
                    showBackToHome: true,
                  ),
                  const SizedBox(height: UiTokens.spacingSm),
                  GlassCard(
                    borderRadius: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _t(
                            'Secure Account Access',
                            fr: 'Acces securise au compte',
                          ),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _t(
                            'Login to sync data across devices and track monthly free usage.',
                            fr: 'Connectez-vous pour synchroniser les donnees entre appareils et suivre l usage mensuel gratuit.',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: UiTokens.spacingMd),
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            indicator: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  AppColors.primaryBlue,
                                  AppColors.gradientBlue2,
                                ],
                              ),
                            ),
                            labelStyle: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                            unselectedLabelColor: AppColors.softGrayText,
                            tabs: <Widget>[
                              Tab(text: _t('Sign In', fr: 'Se connecter')),
                              Tab(text: _t('Sign Up', fr: 'Creer compte')),
                            ],
                          ),
                        ),
                        const SizedBox(height: UiTokens.spacingMd),
                        Form(
                          key: _formKey,
                          child: Column(
                            children: <Widget>[
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  hintText: _t('Email', fr: 'Email'),
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: (String? value) {
                                  final String text = value?.trim() ?? '';
                                  if (text.isEmpty || !text.contains('@')) {
                                    return _t(
                                      'Enter a valid email.',
                                      fr: 'Entrez un email valide.',
                                    );
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: UiTokens.spacingSm),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  hintText: _t('Password', fr: 'Mot de passe'),
                                  prefixIcon: Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                ),
                                validator: (String? value) {
                                  final String text = value?.trim() ?? '';
                                  if (text.length < 6) {
                                    return _t(
                                      'Minimum 6 characters.',
                                      fr: 'Minimum 6 caracteres.',
                                    );
                                  }
                                  return null;
                                },
                              ),
                              if (!_isSignUp)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _submitting || tools.authBusy
                                        ? null
                                        : _openForgotPasswordDialog,
                                    child: Text(
                                      _t(
                                        'Forgot password?',
                                        fr: 'Mot de passe oublie ?',
                                      ),
                                      style: const TextStyle(
                                        color: AppColors.skyBlue,
                                      ),
                                    ),
                                  ),
                                ),
                              if (_isSignUp) ...<Widget>[
                                const SizedBox(height: UiTokens.spacingSm),
                                TextFormField(
                                  controller: _confirmController,
                                  obscureText: _obscureConfirm,
                                  decoration: InputDecoration(
                                    hintText: _t(
                                      'Confirm Password',
                                      fr: 'Confirmer mot de passe',
                                    ),
                                    prefixIcon: Icon(
                                      Icons.verified_user_outlined,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscureConfirm
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscureConfirm = !_obscureConfirm;
                                        });
                                      },
                                    ),
                                  ),
                                  validator: (String? value) {
                                    if (!_isSignUp) {
                                      return null;
                                    }
                                    if ((value ?? '') !=
                                        _passwordController.text) {
                                      return _t(
                                        'Passwords do not match.',
                                        fr: 'Les mots de passe ne correspondent pas.',
                                      );
                                    }
                                    return null;
                                  },
                                ),
                              ],
                              const SizedBox(height: UiTokens.spacingMd),
                              AnimatedPrimaryButton(
                                label: _isSignUp
                                    ? _t('Create Account', fr: 'Creer un compte')
                                    : _t(
                                        'Login Securely',
                                        fr: 'Connexion securisee',
                                      ),
                                icon: _isSignUp
                                    ? Icons.person_add_alt_rounded
                                    : Icons.login_rounded,
                                isLoading: _submitting || tools.authBusy,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: UiTokens.spacingSm),
                  GlassCard(
                    borderRadius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          tools.userEmail == null
                              ? _t(
                                  'No cloud account connected',
                                  fr: 'Aucun compte cloud connecte',
                                )
                              : _ta(
                                  'Connected as {email}',
                                  <String, String>{
                                    'email': tools.userEmail ?? '',
                                  },
                                  fr: 'Connecte en tant que {email}',
                                ),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (tools.userEmail != null &&
                            !tools.isEmailVerified) ...<Widget>[
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.orange.withValues(alpha: 0.12),
                              border: Border.all(
                                color: Colors.orange.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(
                                  Icons.mark_email_unread_outlined,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _t(
                                          'Email not verified yet.',
                                          fr: 'Email pas encore verifie.',
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: tools.authBusy
                                            ? null
                                            : _resendVerificationEmail,
                                        child: Text(
                                          _t(
                                            'Resend verification email',
                                            fr: 'Renvoyer l email de verification',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          usage.isPro
                              ? _t(
                                  'Pro account active: unlimited monthly usage.',
                                  fr: 'Compte Pro actif : usage mensuel illimite.',
                                )
                              : _ta(
                                  'Free usage this month: {used}/{limit}',
                                  <String, String>{
                                    'used': usage.used.toString(),
                                    'limit': usage.limit.toString(),
                                  },
                                  fr: 'Usage gratuit ce mois : {used}/{limit}',
                                ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        if (!usage.isPro)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              minHeight: 8,
                              value: usage.limit <= 0
                                  ? 0
                                  : (usage.used / usage.limit).clamp(0, 1),
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            OutlinedButton.icon(
                              onPressed: () {
                                tools.refreshUsage(isProLocal: settings.isPro);
                              },
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(_t('Refresh Usage', fr: 'Actualiser usage')),
                            ),
                            const SizedBox(width: 8),
                            if (tools.userEmail != null)
                              OutlinedButton.icon(
                                onPressed: tools.signOut,
                                icon: const Icon(Icons.logout_rounded),
                                label: Text(_t('Logout', fr: 'Deconnexion')),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (tools.lastCloudError != null) ...<Widget>[
                    const SizedBox(height: UiTokens.spacingSm),
                    Text(
                      tools.lastCloudError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _submitting = true);
    final ToolsController tools = context.read<ToolsController>();
    final SettingsController settings = context.read<SettingsController>();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;

    final String? error = _isSignUp
        ? await tools.signUp(email, password)
        : await tools.signIn(email, password);

    await tools.refreshUsage(isProLocal: settings.isPro);

    if (!mounted) {
      return;
    }

    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    // Clear password fields right after a successful sign-in/sign-up: the
    // credentials have already been sent and are no longer needed, there
    // is no reason to keep them sitting in the text controllers. The email
    // field is left as-is since it is not sensitive and is convenient to
    // keep visible (e.g. before logging out and back in).
    _passwordController.clear();
    _confirmController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isSignUp
              ? _t(
                  'Account created successfully.',
                  fr: 'Compte cree avec succes.',
                )
              : _t('Logged in successfully.', fr: 'Connexion reussie.'),
        ),
      ),
    );
  }

  Future<void> _openForgotPasswordDialog() async {
    // Reuse a controller that belongs to this State (created once, disposed
    // once in dispose()) instead of creating a fresh TextEditingController
    // per dialog and disposing it right after showDialog() returns. Disposing
    // a controller immediately after popping a dialog can race with the
    // dialog's closing/exit animation (the TextFormField using it may still
    // be mid-teardown), which is what caused the
    // "_dependents.isEmpty is not true" assertion crash.
    _resetEmailController.text = _emailController.text.trim();
    final GlobalKey<FormState> resetFormKey = GlobalKey<FormState>();

    final String? email = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            _t('Reset Password', fr: 'Reinitialiser le mot de passe'),
          ),
          content: Form(
            key: resetFormKey,
            child: TextFormField(
              controller: _resetEmailController,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: InputDecoration(
                hintText: _t('Email', fr: 'Email'),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              validator: (String? value) {
                final String text = value?.trim() ?? '';
                if (text.isEmpty || !text.contains('@')) {
                  return _t(
                    'Enter a valid email.',
                    fr: 'Entrez un email valide.',
                  );
                }
                return null;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_t('Cancel', fr: 'Annuler')),
            ),
            ElevatedButton(
              onPressed: () {
                final FormState? form = resetFormKey.currentState;
                if (form == null || !form.validate()) {
                  return;
                }
                Navigator.of(
                  dialogContext,
                ).pop(_resetEmailController.text.trim());
              },
              child: Text(_t('Send Link', fr: 'Envoyer le lien')),
            ),
          ],
        );
      },
    );

    if (email == null || email.isEmpty) {
      return;
    }
    if (!mounted) {
      return;
    }

    final ToolsController tools = context.read<ToolsController>();
    final String? error = await tools.sendPasswordResetEmail(email);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              _t(
                'Reset link sent. Check your inbox.',
                fr: 'Lien envoye. Verifiez votre boite mail.',
              ),
        ),
      ),
    );
  }

  Future<void> _resendVerificationEmail() async {
    final ToolsController tools = context.read<ToolsController>();
    final String? error = await tools.resendEmailVerification();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              _t(
                'Verification email sent.',
                fr: 'Email de verification envoye.',
              ),
        ),
      ),
    );
  }
}
