import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';
import '../services/session_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _loginEmailCtrl    = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  final _regUsernameCtrl   = TextEditingController();
  final _regEmailCtrl      = TextEditingController();
  final _regPasswordCtrl   = TextEditingController();
  final _regPassword2Ctrl  = TextEditingController();

  bool _obscureLogin = true;
  bool _obscureReg   = true;
  bool _isLoading    = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final c in [_loginEmailCtrl, _loginPasswordCtrl, _regUsernameCtrl, _regEmailCtrl, _regPasswordCtrl, _regPassword2Ctrl]) {
      c.dispose();
    }
    super.dispose();
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: Colors.red[700], behavior: SnackBarBehavior.floating),
  );

  Future<void> _login() async {
    if (_loginEmailCtrl.text.trim().isEmpty || _loginPasswordCtrl.text.isEmpty) {
      _showError('Tüm alanları doldurun.'); return;
    }
    setState(() => _isLoading = true);
    final user = await DatabaseHelper.instance.loginUser(_loginEmailCtrl.text.trim(), _loginPasswordCtrl.text);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (user == null) { _showError('Email veya şifre hatalı.'); return; }
    SessionManager.instance.setUser(user);
    await DatabaseHelper.instance.saveSession(user.id!);
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  Future<void> _register() async {
    final username = _regUsernameCtrl.text.trim();
    final email    = _regEmailCtrl.text.trim();
    final password = _regPasswordCtrl.text;

    if (username.isEmpty || email.isEmpty || password.isEmpty) { _showError('Tüm alanları doldurun.'); return; }
    if (!email.contains('@'))      { _showError('Geçerli bir email girin.'); return; }
    if (password.length < 6)       { _showError('Şifre en az 6 karakter olmalı.'); return; }
    if (password != _regPassword2Ctrl.text) { _showError('Şifreler eşleşmiyor.'); return; }

    setState(() => _isLoading = true);
    if (await DatabaseHelper.instance.isEmailTaken(email))       { setState(() => _isLoading = false); _showError('Bu email kullanılıyor.'); return; }
    if (await DatabaseHelper.instance.isUsernameTaken(username)) { setState(() => _isLoading = false); _showError('Bu kullanıcı adı alınmış.'); return; }

    final newUser = UserModel(username: username, email: email, password: password, createdAt: DateTime.now().toIso8601String());
    final id      = await DatabaseHelper.instance.registerUser(newUser);
    SessionManager.instance.setUser(UserModel(id: id, username: username, email: email, password: password, createdAt: newUser.createdAt));
    await DatabaseHelper.instance.saveSession(id);
    if (mounted) { setState(() => _isLoading = false); Navigator.pushReplacementNamed(context, '/home'); }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.indigo[700],
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          SizedBox(
            height: topPadding + 140,
            child: SafeArea(
              bottom: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.remove_red_eye_outlined, size: 36, color: Colors.indigo),
                    ),
                    const SizedBox(height: 10),
                    const Text('WatchLog', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                    const SizedBox(height: 2),
                    Text('Dizi · Film · Anime', style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(10)),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.grey[500],
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        dividerColor: Colors.transparent,
                        tabs: const [Tab(text: 'Giriş Yap'), Tab(text: 'Kayıt Ol')],
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [_loginForm(), _registerForm()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Email veya Kullanıcı Adı'),
          _field(controller: _loginEmailCtrl, hint: 'ornek@mail.com'),
          const SizedBox(height: 16),
          _label('Şifre'),
          _field(controller: _loginPasswordCtrl, hint: '••••••••', obscure: _obscureLogin,
              toggle: () => setState(() => _obscureLogin = !_obscureLogin)),
          const SizedBox(height: 28),
          _button('Giriş Yap', _login),
        ],
      ),
    );
  }

  Widget _registerForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _label('Kullanıcı Adı'),
          _field(controller: _regUsernameCtrl, hint: 'ornek_kullanici'),
          const SizedBox(height: 14),
          _label('Email'),
          _field(controller: _regEmailCtrl, hint: 'ornek@mail.com', type: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _label('Şifre (min. 6 karakter)'),
          _field(controller: _regPasswordCtrl, hint: '••••••••', obscure: _obscureReg,
              toggle: () => setState(() => _obscureReg = !_obscureReg)),
          const SizedBox(height: 14),
          _label('Şifre Tekrar'),
          _field(controller: _regPassword2Ctrl, hint: '••••••••', obscure: _obscureReg),
          const SizedBox(height: 28),
          _button('Kayıt Ol', _register),
        ],
      ),
    );
  }

  Widget _label(String text) =>
      Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.indigo));

  Widget _field({required TextEditingController controller, required String hint, bool obscure = false, VoidCallback? toggle, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.indigo, width: 1.5)),
        suffixIcon: toggle != null
            ? IconButton(icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey[400], size: 20), onPressed: toggle)
            : null,
      ),
    );
  }

  Widget _button(String label, VoidCallback onPressed) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: _isLoading
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
