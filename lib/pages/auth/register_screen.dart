import 'package:app_inka_taxi/pages/auth/role_selection_modal.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedRole;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _termsAccepted = false;

  void _showRoleSelectionModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RoleSelectionModal(
        currentRole: _selectedRole,
        onRoleSelected: (role) {
          setState(() => _selectedRole = role);
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _register() async {
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _selectedRole == null ||
        !_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos y acepta los términos'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(role: _selectedRole!),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Ocurrió un error';
      if (e.code == 'email-already-in-use') message = 'El correo ya está en uso';
      if (e.code == 'weak-password') message = 'La contraseña es muy débil';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Crear cuenta',
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFFD4AF37)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 8),
            Text(
              'Completa tus datos para comenzar',
              style: GoogleFonts.montserrat(
                fontSize: 17,
                color: Colors.white70,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 32),

            // Selector de rol (diseño mejorado)
            Text(
              'SELECCIONA TU ROL',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _showRoleSelectionModal,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedRole == 'driver'
                        ? const Color(0xFF4CAF50) // verde
                        : _selectedRole == 'passenger'
                        ? const Color(0xFF6B8EFF) // azul
                        : const Color(0xFF262626),
                    width: 1.5,
                  ),
                  boxShadow: _selectedRole != null
                      ? [
                    BoxShadow(
                      color: _selectedRole == 'driver'
                          ? const Color(0xFF4CAF50).withOpacity(0.2)
                          : const Color(0xFF6B8EFF).withOpacity(0.2),
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    )
                  ]
                      : null,
                ),
                child: Row(
                  children: [
                    // Icono con mejor diseño según el rol seleccionado
                    if (_selectedRole != null) ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: _selectedRole == 'driver'
                                ? [
                              const Color(0xFF4CAF50).withOpacity(0.3),
                              const Color(0xFF4CAF50).withOpacity(0.1),
                            ]
                                : [
                              const Color(0xFF6B8EFF).withOpacity(0.3),
                              const Color(0xFF6B8EFF).withOpacity(0.1),
                            ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedRole == 'driver'
                                ? const Color(0xFF4CAF50).withOpacity(0.5)
                                : const Color(0xFF6B8EFF).withOpacity(0.5),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          _selectedRole == 'driver'
                              ? Icons.directions_car_rounded
                              : Icons.person_rounded,
                          color: _selectedRole == 'driver'
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFF6B8EFF),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ] else ...[
                      // Icono cuando no hay selección
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.4),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: Colors.grey,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],

                    // Texto y descripción
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedRole != null
                                ? _selectedRole == 'driver'
                                ? 'Conductor'
                                : 'Pasajero'
                                : 'Selecciona tu rol',
                            style: GoogleFonts.montserrat(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          if (_selectedRole != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              _selectedRole == 'driver'
                                  ? 'Ofrece servicios de transporte'
                                  : 'Solicita viajes fácilmente',
                              style: GoogleFonts.montserrat(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Indicador de selección
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _selectedRole == 'driver'
                            ? const Color(0xFF4CAF50).withOpacity(0.1)
                            : _selectedRole == 'passenger'
                            ? const Color(0xFF6B8EFF).withOpacity(0.1)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_drop_down_rounded,
                        color: _selectedRole == 'driver'
                            ? const Color(0xFF4CAF50)
                            : _selectedRole == 'passenger'
                            ? const Color(0xFF6B8EFF)
                            : const Color(0xFFD4AF37),
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Campo de nombre
            Text(
              'NOMBRE COMPLETO',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: 'Ingresa tu nombre completo',
                hintStyle: GoogleFonts.montserrat(
                  color: Colors.white54,
                  fontSize: 16,
                ),
                filled: true,
                fillColor: const Color(0xFF0D0D0D),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFFD4AF37), width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
                prefixIcon: const Icon(
                  Icons.person_outline_rounded,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Campo de email
            Text(
              'CORREO ELECTRÓNICO',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: 'tu.correo@ejemplo.com',
                hintStyle: GoogleFonts.montserrat(
                  color: Colors.white54,
                  fontSize: 16,
                ),
                filled: true,
                fillColor: const Color(0xFF0D0D0D),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFFD4AF37), width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
                prefixIcon: const Icon(
                  Icons.email_outlined,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Campo de contraseña
            Text(
              'CONTRASEÑA',
              style: GoogleFonts.montserrat(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              decoration: InputDecoration(
                hintText: 'Crea una contraseña segura',
                hintStyle: GoogleFonts.montserrat(
                  color: Colors.white54,
                  fontSize: 16,
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: const Color(0xFFD4AF37),
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                filled: true,
                fillColor: const Color(0xFF0D0D0D),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFFD4AF37), width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFFD4AF37),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Términos y condiciones
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() => _termsAccepted = !_termsAccepted);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _termsAccepted
                          ? const Color(0xFFD4AF37)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: const Color(0xFFD4AF37),
                        width: 1.5,
                      ),
                    ),
                    child: _termsAccepted
                        ? const Icon(
                      Icons.check,
                      size: 18,
                      color: Colors.black,
                    )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _termsAccepted = !_termsAccepted);
                    },
                    child: Text.rich(
                      TextSpan(
                        text: 'Acepto los ',
                        style: GoogleFonts.montserrat(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(
                            text: 'términos y condiciones',
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFFD4AF37),
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          const TextSpan(text: ' y la '),
                          TextSpan(
                            text: 'política de privacidad',
                            style: GoogleFonts.montserrat(
                              color: const Color(0xFFD4AF37),
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Botón de crear cuenta
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_termsAccepted &&
                    _selectedRole != null &&
                    _nameController.text.isNotEmpty &&
                    _emailController.text.isNotEmpty &&
                    _passwordController.text.isNotEmpty)
                    ? _register
                    : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: const Color(0xFFD4AF37),
                  foregroundColor: Colors.black,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  textStyle: GoogleFonts.montserrat(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.black,
                  ),
                )
                    : const Text('Crear cuenta'),
              ),
            ),

            const SizedBox(height: 24),

            // Enlace de inicio de sesión
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: RichText(
                  text: TextSpan(
                    text: '¿Ya tienes cuenta? ',
                    style: GoogleFonts.montserrat(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                    children: [
                      TextSpan(
                        text: 'Inicia sesión',
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFFD4AF37),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}