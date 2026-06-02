
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color color;
  final bool isLoading;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.color = const Color(0xFF1E2A5E), // Dark blue
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: 355,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: isLoading ? Colors.grey : color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String labelText;
  final String? Function(String?)? validator;
  final bool obscureText;
  final FocusNode? focusNode;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    required this.labelText,
    this.validator,
    this.obscureText = false,
    this.focusNode,
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isObscured = true; // حالة إخفاء/إظهار الباسورد

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label يتحرك لأعلى عند الكتابة
        TextFormField(
          controller: widget.controller,
          obscureText: widget.obscureText && _isObscured, // إخفاء الباسورد إذا كان حقل باسورد
          focusNode: widget.focusNode,
          decoration: InputDecoration(
            labelText: widget.labelText, // النص الذي يتحرك لأعلى
            hintText: widget.hintText, // النص الثابت داخل الحقل
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Color(0xFF1E2A5E), // إطار كحلي
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: Color(0xFF1E2A5E), // إطار كحلي عند التحديد
                width: 2,
              ),
            ),
            suffixIcon: widget.obscureText
                ? IconButton(
                    icon: Icon(
                      _isObscured ? Icons.visibility : Icons.visibility_off,
                      color: Color(0xFF1E2A5E), // لون أيقونة العين
                    ),
                    onPressed: () {
                      setState(() {
                        _isObscured = !_isObscured; // تغيير حالة الإخفاء/الإظهار
                      });
                    },
                  )
                : null, // لا تظهر الأيقونة إذا لم يكن حقل باسورد
          ),
          validator: widget.validator,
        ),
      ],
    );
  }
}