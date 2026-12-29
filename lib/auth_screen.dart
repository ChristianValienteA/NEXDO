import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

const _emeraldGreen = Color(0xFF087F5B);
const _darkEmeraldGreen = Color(0xFF056344);
const _surfaceColor = Color(0xFFF8FAF9);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isCreatingAccount = true;
  bool _isPasswordObscured = true;
  bool _isLoading = false;
  bool _isSendingResetEmail = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      if (_isCreatingAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = _messageFor(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendPasswordResetEmail() async {
    final email = _emailController.text.trim();
    final isEmailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    if (!isEmailValid) {
      _showMessage(
        'Escribe tu correo electrónico para recuperar tu contraseña.',
      );
      return;
    }

    setState(() {
      _isSendingResetEmail = true;
      _errorMessage = null;
    });

    try {
      await FirebaseAuth.instance.setLanguageCode('es');
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      _showMessage(
        'Si el correo está registrado, recibirás un enlace para restablecer tu contraseña.',
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      switch (error.code) {
        case 'network-request-failed':
          _showMessage(
            'No hay conexión. Revisa internet e inténtalo nuevamente.',
          );
        case 'too-many-requests':
          _showMessage('Demasiados intentos. Inténtalo más tarde.');
        case 'invalid-email':
          _showMessage('El correo electrónico no es válido.');
        default:
          _showMessage(
            'No fue posible procesar la solicitud. Inténtalo nuevamente.',
          );
      }
    } catch (_) {
      _showMessage(
        'No fue posible procesar la solicitud. Inténtalo nuevamente.',
      );
    } finally {
      if (mounted) setState(() => _isSendingResetEmail = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta. Inicia sesión.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos.';
      case 'weak-password':
        return 'Usa una contraseña de al menos 6 caracteres.';
      case 'invalid-email':
        return 'Escribe un correo electrónico válido.';
      case 'network-request-failed':
        return 'No hay conexión. Revisa internet e inténtalo de nuevo.';
      default:
        return 'No fue posible continuar. Inténtalo nuevamente.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _emeraldGreen,
      body: SafeArea(
        // LayoutBuilder adapta la distribución sin depender de la plataforma.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLargeScreen = constraints.maxWidth >= 800;

            return isLargeScreen
                ? _buildLargeScreenLayout()
                : _buildMobileLayout();
          },
        ),
      ),
    );
  }

  // En pantallas amplias, el espacio se reparte entre la bienvenida y el acceso.
  Widget _buildLargeScreenLayout() {
    return Row(
      children: [
        const Expanded(flex: 11, child: _WelcomePanel()),
        Expanded(
          flex: 13,
          child: ColoredBox(
            color: _surfaceColor,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _buildFormSurface(elevated: true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // En móvil el formulario ocupa todo el ancho y conserva un desplazamiento seguro.
  Widget _buildMobileLayout() {
    return ColoredBox(
      color: _surfaceColor,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _MobileWelcomeHeader(),
            _buildFormSurface(elevated: false),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSurface({required bool elevated}) {
    return Material(
      color: _surfaceColor,
      elevation: elevated ? 12 : 0,
      borderRadius: elevated ? BorderRadius.circular(28) : BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _buildFormFields(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFormFields() {
    final title = _isCreatingAccount ? 'Crea tu cuenta' : 'Inicia sesión';
    final action = _isCreatingAccount ? 'Crear cuenta' : 'Entrar';

    return [
      Text(
        title,
        style: const TextStyle(
          color: Color(0xFF1E293B),
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Tus tareas se sincronizarán en la web y en tu móvil.',
        style: TextStyle(color: Color(0xFF64748B)),
      ),
      const SizedBox(height: 28),
      TextFormField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        autocorrect: false,
        decoration: _inputDecoration('Correo electrónico'),
        validator: (value) => value == null || !value.contains('@')
            ? 'Escribe un correo válido.'
            : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _passwordController,
        obscureText: _isPasswordObscured,
        enableSuggestions: false,
        autocorrect: false,
        decoration: _inputDecoration('Contraseña').copyWith(
          suffixIcon: IconButton(
            tooltip: _isPasswordObscured
                ? 'Mostrar contraseña'
                : 'Ocultar contraseña',
            icon: Icon(
              _isPasswordObscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: () =>
                setState(() => _isPasswordObscured = !_isPasswordObscured),
          ),
        ),
        validator: (value) =>
            value == null || value.length < 6 ? 'Mínimo 6 caracteres.' : null,
        onFieldSubmitted: (_) {
          if (!_isLoading && !_isSendingResetEmail) _submit();
        },
      ),
      if (!_isCreatingAccount)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading || _isSendingResetEmail
                ? null
                : _sendPasswordResetEmail,
            child: _isSendingResetEmail
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('¿Olvidaste tu contraseña?'),
          ),
        ),
      if (_errorMessage != null) ...[
        const SizedBox(height: 16),
        Text(
          _errorMessage!,
          style: const TextStyle(
            color: Color(0xFFB42318),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _isLoading || _isSendingResetEmail ? null : _submit,
        style: FilledButton.styleFrom(
          backgroundColor: _emeraldGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(action),
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: _isLoading || _isSendingResetEmail
            ? null
            : () => setState(() {
                _isCreatingAccount = !_isCreatingAccount;
                _errorMessage = null;
              }),
        child: Text(
          _isCreatingAccount ? 'Ya tengo cuenta' : 'Necesito crear una cuenta',
        ),
      ),
    ];
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  );
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: _emeraldGreen,
      child: Padding(
        padding: EdgeInsets.all(56),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NexdoBrand(markSize: 76),
            SizedBox(height: 36),
            Text(
              'Organiza tu día,\nun paso a la vez.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            SizedBox(height: 18),
            Text(
              'NEXDO reúne tus tareas para que puedas enfocarte en lo importante.',
              style: TextStyle(
                color: Color(0xFFD1FAE5),
                fontSize: 18,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileWelcomeHeader extends StatelessWidget {
  const _MobileWelcomeHeader();

  @override
  Widget build(BuildContext context) {
    // Cabecera compacta para que el formulario sea prioritario en móvil.
    return const ColoredBox(
      color: _emeraldGreen,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28, 32, 28, 36),
        child: _NexdoBrand(markSize: 52),
      ),
    );
  }
}

class _NexdoBrand extends StatelessWidget {
  const _NexdoBrand({required this.markSize});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: markSize,
          width: markSize,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(markSize * .28),
          ),
          child: Icon(
            Icons.task_alt_rounded,
            color: _darkEmeraldGreen,
            size: markSize * .58,
          ),
        ),
        SizedBox(width: markSize * .24),
        Text(
          'NEXDO',
          style: TextStyle(
            color: Colors.white,
            fontSize: markSize * .42,
            fontWeight: FontWeight.w800,
            letterSpacing: markSize * .07,
          ),
        ),
      ],
    );
  }
}
