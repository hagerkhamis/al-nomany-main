import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:animate_do/animate_do.dart';
import '../../../../../core/utils/constants.dart';

class SettingCard extends StatefulWidget {
  final String text;
  final String? path;
  final IconData? icon;
  final VoidCallback function;
  final int index;
  final Color? cardColor;

  const SettingCard({
    super.key,
    required this.text,
    this.path,
    this.icon,
    required this.function,
    required this.index,
    this.cardColor,
  }) : assert(path != null || icon != null, 'Either path or icon must be provided');

  @override
  State<SettingCard> createState() => _SettingCardState();
}

class _SettingCardState extends State<SettingCard>
    with TickerProviderStateMixin {
  bool _isPressed = false;
  bool _isHovered = false;
  late AnimationController _animationController;
  late AnimationController _hoverController;
  late AnimationController _iconController;
  late AnimationController _hoverScaleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _hoverAnimation;
  late Animation<double> _hoverScaleAnimation;
  late Animation<double> _iconScaleAnimation;
  late Animation<double> _iconRotationAnimation;

  // Enhanced colors that complement red - more vibrant and professional
  final List<Color> _cardColors = [
    const Color(0xFFFFF5F5), // Light red tint
    const Color(0xFFFFF0E6), // Light orange tint
    const Color(0xFFFFF5E6), // Light peach tint
    const Color(0xFFFFF0F0), // Light pink tint
    const Color(0xFFFFE6E6), // Light rose tint
    const Color(0xFFFFF5ED), // Light cream tint
    const Color(0xFFFFF8F0), // Light beige tint
    const Color(0xFFFFF0F5), // Lavender blush tint
    const Color(0xFFFFF5F0), // Floral white tint
  ];
  
  // Gradient colors for more depth
  final List<List<Color>> _gradientColors = [
    [const Color(0xFFFFF5F5), const Color(0xFFFFE8E8)],
    [const Color(0xFFFFF0E6), const Color(0xFFFFE0CC)],
    [const Color(0xFFFFF5E6), const Color(0xFFFFE8CC)],
    [const Color(0xFFFFF0F0), const Color(0xFFFFE0E0)],
    [const Color(0xFFFFE6E6), const Color(0xFFFFD6D6)],
    [const Color(0xFFFFF5ED), const Color(0xFFFFE8D6)],
    [const Color(0xFFFFF8F0), const Color(0xFFFFF0E0)],
    [const Color(0xFFFFF0F5), const Color(0xFFFFE0EB)],
    [const Color(0xFFFFF5F0), const Color(0xFFFFE8E0)],
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _hoverScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _hoverAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );
    _hoverScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _hoverScaleController, curve: Curves.easeOutCubic),
    );
    _iconScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.elasticOut),
    );
    _iconRotationAnimation = Tween<double>(begin: 0.0, end: 0.15).animate(
      CurvedAnimation(parent: _iconController, curve: Curves.easeInOut),
    );
    
    // Start subtle pulse animation
    _iconController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _hoverController.dispose();
    _iconController.dispose();
    _hoverScaleController.dispose();
    super.dispose();
  }

  Color _getCardColor() {
    if (widget.cardColor != null) return widget.cardColor!;
    return _cardColors[widget.index % _cardColors.length];
  }
  
  List<Color> _getGradientColors() {
    return _gradientColors[widget.index % _gradientColors.length];
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      delay: Duration(milliseconds: widget.index * 50),
      duration: const Duration(milliseconds: 400),
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleAnimation, _hoverScaleAnimation]),
        builder: (context, child) {
          final combinedScale = _scaleAnimation.value * _hoverScaleAnimation.value;
          return Transform.scale(
            scale: combinedScale,
            child: child,
          );
        },
        child: AnimatedBuilder(
          animation: _hoverAnimation,
          builder: (context, child) {
            final gradientColors = _getGradientColors();
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      gradientColors[0],
                      kPrimaryColor.withOpacity(0.08),
                      _hoverAnimation.value,
                    )!,
                    Color.lerp(
                      gradientColors[1],
                      kPrimaryColor.withOpacity(0.12),
                      _hoverAnimation.value,
                    )!,
                  ],
                ),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Color.lerp(
                    kPrimaryColor.withOpacity(0.12),
                    kPrimaryColor.withOpacity(0.35),
                    _hoverAnimation.value,
                  )!,
                  width: 1 + (_hoverAnimation.value * 0.6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(
                      kPrimaryColor.withOpacity(0.1),
                      kPrimaryColor.withOpacity(0.2),
                      _hoverAnimation.value,
                    )!,
                    blurRadius: 10 + (_hoverAnimation.value * 6),
                    offset: Offset(0, 4 + (_hoverAnimation.value * 2)),
                    spreadRadius: -1 + (_hoverAnimation.value * 1.5),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: child,
            );
          },
          child: MouseRegion(
            onEnter: (_) {
              setState(() => _isHovered = true);
              _hoverScaleController.forward();
              _hoverController.forward();
            },
            onExit: (_) {
              setState(() => _isHovered = false);
              _hoverScaleController.reverse();
              _hoverController.reverse();
            },
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.function,
                onTapDown: (_) {
                  setState(() => _isPressed = true);
                  _animationController.forward();
                  _hoverController.forward();
                  if (_iconController.isAnimating) {
                    _iconController.stop();
                  }
                  _iconController.forward();
                },
                onTapUp: (_) {
                  setState(() => _isPressed = false);
                  _animationController.reverse();
                  _iconController.reverse();
                  Future.delayed(const Duration(milliseconds: 400), () {
                    if (mounted && !_isPressed) {
                      _iconController.repeat(reverse: true);
                    }
                  });
                  Future.delayed(const Duration(milliseconds: 150), () {
                    if (mounted && !_isHovered) {
                      _hoverController.reverse();
                    }
                  });
                },
                onTapCancel: () {
                  setState(() => _isPressed = false);
                  _animationController.reverse();
                  if (!_isHovered) {
                    _hoverController.reverse();
                  }
                  _iconController.reverse();
                  Future.delayed(const Duration(milliseconds: 400), () {
                    if (mounted && !_isPressed) {
                      _iconController.repeat(reverse: true);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(16.r),
                splashColor: kPrimaryColor.withOpacity(0.2),
                highlightColor: kPrimaryColor.withOpacity(0.1),
                child: Padding(
                  padding: EdgeInsets.all(14.sp),
                  child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: Listenable.merge([_iconScaleAnimation, _iconRotationAnimation]),
                      builder: (context, child) {
                        // Subtle pulse effect (0.98 to 1.02)
                        final pulseScale = 0.98 + (_iconController.value * 0.04);
                        final combinedScale = _isPressed 
                            ? _iconScaleAnimation.value 
                            : pulseScale;
                        final rotation = _isPressed ? _iconRotationAnimation.value : 0.0;
                        
                        return Transform.scale(
                          scale: combinedScale,
                          child: Transform.rotate(
                            angle: rotation,
                            child: Container(
                              width: 46.sp,
                              height: 46.sp,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    kPrimaryColor.withOpacity(0.12 + (_hoverAnimation.value * 0.08)),
                                    kPrimaryColor.withOpacity(0.2 + (_hoverAnimation.value * 0.08)),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: kPrimaryColor.withOpacity(0.15 + (_hoverAnimation.value * 0.12)),
                                    blurRadius: 6 + (_hoverAnimation.value * 3),
                                    offset: Offset(0, 3 + (_hoverAnimation.value * 1.5)),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: widget.path != null
                                    ? Image.asset(
                                        widget.path!,
                                        width: 24.sp,
                                        height: 24.sp,
                                        color: kPrimaryColor,
                                      )
                                    : Icon(
                                        widget.icon,
                                        size: 24.sp,
                                        color: kPrimaryColor,
                                      ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 10.sp),
                    Text(
                      widget.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kTextColorDark,
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        letterSpacing: 0.1,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
