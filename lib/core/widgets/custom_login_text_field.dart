import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';

class CustomLoginTextField extends StatefulWidget {
  final TextEditingController? controller;

  final String stringInTextField;
  final String? hintText;

  final bool obscureText;
  final bool? isSuffix;
  final TextInputType textInputType;
  final double? height;
  final double? width;
  final int? multiLine;
  final String? Function(String?)? validator;
  final String? imagePath;
  final Function(String? val)? onChanged;
  final Color? fillColor;

  const CustomLoginTextField(
      {super.key,
      this.width,
      this.imagePath,
      this.multiLine,
      this.hintText,
      required this.stringInTextField,
      required this.textInputType,
      required this.obscureText,
      this.height,
      this.controller,
      this.validator,
      this.fillColor,
      this.onChanged,
      this.isSuffix = false});

  @override
  State<CustomLoginTextField> createState() => _CustomLoginTextFieldState();
}

class _CustomLoginTextFieldState extends State<CustomLoginTextField> {
  bool obscure = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: 10, horizontal: widget.width != null ? 0 : 30),
      child: TextFormField(
          onFieldSubmitted: widget.onChanged,
          textAlignVertical: TextAlignVertical.top,
          controller: widget.controller,
          //   textAlign: TextAlign.right,
          validator: widget.validator,
          obscureText: widget.obscureText ? obscure : false,
          keyboardType: widget.textInputType,
          maxLines: widget.multiLine ?? 1,
          decoration: InputDecoration(
            hintText: widget.hintText,
            label: Text(
              widget.stringInTextField,
              style: const TextStyle(
                overflow: TextOverflow.ellipsis,
                color: kTextColor,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 35, minHeight: 0),

            prefixIcon: widget.isSuffix == false
                ? widget.imagePath != null
                    ? Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Image.asset(
                          widget.imagePath!,
                          color: kTextColor,
                          scale: 1,
                          width: 20,
                          height: 20,
                        ),
                      )
                    : const SizedBox()
                : const SizedBox(),

            suffix: widget.isSuffix == true
                ? Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Icon(CupertinoIcons.search, color: kPrimaryColor),
                  )
                : widget.obscureText
                    ? Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              obscure = !obscure;
                            });
                          },
                          child: Icon(
                            obscure
                                ? CupertinoIcons.eye_slash
                                : CupertinoIcons.eye,
                            color: kTextColor,
                          ),
                        ),
                      )
                    : const SizedBox(),
            errorStyle: const TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 10,
              height: .7,
            ),

            filled: true,
            fillColor: widget.fillColor ?? kCardBackgroundColor,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 16,
            ),
            border: OutlineInputBorder(
              borderSide: const BorderSide(
                color: kBorderColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: kBorderColorFocused,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            errorMaxLines: 1,
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(
                color: kBorderColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: kErrorColor,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: kErrorColor,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
          )),
    );
  }
}
