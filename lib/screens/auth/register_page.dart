import 'package:flutter/material.dart';
import 'package:realestate/screens/home/home_screen.dart';
import 'package:realestate/services/auth_service.dart';
import 'package:realestate/theme/app_theme.dart';

class RegisterPage extends StatefulWidget {
  final VoidCallback toggleView;
  const RegisterPage({super.key, required this.toggleView});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  final AuthService _auth = AuthService();

  // بما أن الـ API يحتوي على "role"، يمكننا افتراض أن "نوع الحساب" هو اختيار الدور
  String? _selectedRole;
  final List<String> _roles = [
    'User',
    'Agent',
  ]; // الأدوار المتاحة (يمكن تعديلها حسب API)

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // هنا يجب عليك إرسال الدور مع بيانات التسجيل إذا كان الـ API يدعم ذلك
      // حالياً، الـ AuthService لا يدعم إرسال الدور مباشرةً في دالة register
      // سأقوم بتمرير الاسم والايميل وكلمة المرور فقط بناءً على الـ API الذي قدمته سابقاً
      final result = await _auth.register(
        _nameController.text,
        _emailController.text,
        _passwordController.text,
        _confirmPasswordController.text,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (result['success']) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          setState(() {
            _errorMessage = result['message'];
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryBlue,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppTheme.primaryBlue,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_add_alt_1_outlined, // أيقونة تسجيل جديدة
                      size: 100,
                      color: Colors.white,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'إنشاء حساب جديد',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'يرجى ملء البيانات لإنشاء حساب جديد',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(24.0),
              decoration: const BoxDecoration(
                color: AppTheme.lightGrey,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30.0)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'الاسم الكامل',
                        prefixIcon: Icon(Icons.person),
                        hintText: 'ادخل اسمك بالكامل',
                      ),
                      validator: (val) =>
                          val!.isEmpty ? 'الرجاء إدخال الاسم' : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني',
                        prefixIcon: Icon(Icons.email),
                        hintText: 'ادخل بريدك الإلكتروني',
                      ),
                      validator: (val) =>
                          val!.isEmpty ? 'الرجاء إدخال بريد إلكتروني' : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: Icon(Icons.visibility_off),
                        hintText: 'ادخل كلمة المرور',
                      ),
                      validator: (val) => val!.length < 6
                          ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'تأكيد كلمة المرور',
                        prefixIcon: Icon(Icons.lock),
                        suffixIcon: Icon(Icons.visibility_off),
                        hintText: 'أعد إدخال كلمة المرور',
                      ),
                      validator: (val) => val != _passwordController.text
                          ? 'كلمة المرور غير متطابقة'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    // DropdownButtonFormField for 'نوع الحساب' (Role)
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      decoration: const InputDecoration(
                        labelText: 'نوع الحساب',
                        prefixIcon: Icon(Icons.person_outline),
                        hintText: 'اختر نوع حسابك',
                      ),
                      items: _roles.map((String role) {
                        return DropdownMenuItem<String>(
                          value: role,
                          child: Text(role),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedRole = newValue;
                        });
                      },
                      validator: (val) =>
                          val == null ? 'الرجاء اختيار نوع الحساب' : null,
                    ),
                    const SizedBox(height: 30),
                    _isLoading
                        ? const CircularProgressIndicator(
                            color: AppTheme.primaryBlue,
                          )
                        : ElevatedButton(
                            onPressed: _register,
                            child: const Text('إنشاء الحساب'),
                          ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: widget.toggleView,
                      child: const Text('هل لديك حساب؟ تسجيل الدخول'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
