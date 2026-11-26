import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../services/supabase_service.dart';

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onBackToLogin;

  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onBackToLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _matriculaController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _handleRegister() async {
    if (_isLoading) return;

    final matricula = _matriculaController.text.trim();
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    // 1. Validaciones
    if (matricula.isEmpty || firstName.isEmpty || lastName.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos obligatorios.'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    if (matricula.length > 30) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La matrícula no puede superar los 30 caracteres.'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa un correo electrónico válido.'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La contraseña debe tener al menos 8 caracteres.'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden.'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Registro en Supabase Auth enviando metadatos requeridos (sin asignar roles directamente)
      final response = await SupabaseService.client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'iinicia://auth/callback',
        data: {
          'matricula': matricula,
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone.isNotEmpty ? phone : null,
        },
      );

      if (response.user != null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          // Mensaje requerido tras registro exitoso
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Registro Recibido', style: TextStyle(color: AppTheme.navyBlue, fontWeight: FontWeight.bold)),
              content: const Text(
                'Registro recibido. Revisa tu correo electrónico para confirmar tu cuenta. Después de la verificación, tu solicitud quedará pendiente de aprobación.',
                style: TextStyle(fontSize: 14, color: AppTheme.textDark, height: 1.4),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onRegisterSuccess();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.skyBlue),
                  child: const Text('Entendido'),
                ),
              ],
            ),
          );
        }
      } else {
        throw Exception('No se pudo completar el registro en Supabase.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error en el registro: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBackToLogin,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: 10),
              const Center(child: AppLogo(size: 60, showSubtitle: true)),
              const SizedBox(height: 20),
              const Text(
                'Registro de Estudiante',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.navyBlue),
              ),
              const SizedBox(height: 6),
              const Text('Crea tu cuenta institucional como aspirante.', style: TextStyle(fontSize: 14, color: AppTheme.textMuted)),
              const SizedBox(height: 24),

              const Text('Matrícula *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _matriculaController,
                maxLength: 30,
                decoration: const InputDecoration(hintText: 'Ej. 20245892', counterText: ''),
              ),
              const SizedBox(height: 16),

              const Text('Nombre(s) *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _firstNameController,
                decoration: const InputDecoration(hintText: 'Ej. María'),
              ),
              const SizedBox(height: 16),

              const Text('Apellidos *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _lastNameController,
                decoration: const InputDecoration(hintText: 'Ej. López Pérez'),
              ),
              const SizedBox(height: 16),

              const Text('Correo electrónico institucional *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'maria.lopez@inicia.edu.mx'),
              ),
              const SizedBox(height: 16),

              const Text('Teléfono (opcional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: 'Ej. +52 555 123 4567'),
              ),
              const SizedBox(height: 16),

              const Text('Contraseña (mínimo 8 caracteres) *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(hintText: '••••••••'),
              ),
              const SizedBox(height: 16),

              const Text('Confirmar contraseña *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(hintText: '••••••••'),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Registrarse'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes una cuenta?', style: TextStyle(color: AppTheme.textMuted)),
                  TextButton(
                    onPressed: widget.onBackToLogin,
                    child: const Text('Inicia sesión', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.skyBlue)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
