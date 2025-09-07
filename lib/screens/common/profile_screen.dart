/*
 * شاشة الملف الشخصي - تصميم عصري 2025
 * 
 * تحتوي على:
 * - معلومات المستخدم الشخصية
 * - إحصائيات التقدم
 * - إعدادات الحساب
 * - تصميم جلاس مورفيزم ونيومورفيزم
 */

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animations.dart';
import '../../utils/glass_morphism.dart';
import '../../utils/neumorphism.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildProfileHeader(),
                    const SizedBox(height: 24),
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    _buildMenuItems(),
                    const SizedBox(height: 24),
                    _buildLogoutButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppGradients.primaryGradient.scale(0.8),
          ),
        ),
        title: Text(
          'الملف الشخصي',
          style: AppTextStyles.arabicHeadlineLarge.copyWith(
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      actions: [
        GlassMorphism.button(
          onPressed: () {
            setState(() {
              _isEditing = !_isEditing;
            });
          },
          width: 40,
          height: 40,
          color: Colors.white.withOpacity(0.2),
          child: Icon(
            _isEditing ? PhosphorIcons.check() : PhosphorIcons.pencil(),
            color: Colors.white,
            size: 20,
          ),
        ).animate().scale(
          duration: AppAnimations.fast,
          curve: Curves.elasticOut,
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildProfileHeader() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // صورة المستخدم
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(Icons.person, size: 60, color: Colors.white),
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GlassMorphism.button(
                    onPressed: () {
                      // تغيير الصورة
                    },
                    width: 36,
                    height: 36,
                    color: AppColors.primaryColor,
                    child: Icon(
                      PhosphorIcons.camera(),
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ).animate().scale(
            duration: AppAnimations.slow,
            curve: Curves.elasticOut,
          ),

          const SizedBox(height: 20),

          // اسم المستخدم
          _isEditing
              ? GlassMorphism.textField(
                  hintText: 'اسم المستخدم',
                  keyboardType: TextInputType.text,
                  inputFormatters: [],
                )
              : Text(
                  'أحمد محمد',
                  style: AppTextStyles.arabicHeadlineLarge,
                ).animate().fadeIn(
                  duration: AppAnimations.medium,
                  delay: const Duration(milliseconds: 200),
                ),

          const SizedBox(height: 8),

          // البريد الإلكتروني
          _isEditing
              ? GlassMorphism.textField(
                  hintText: 'البريد الإلكتروني',
                  keyboardType: TextInputType.emailAddress,
                  inputFormatters: [],
                )
              : Text(
                  'ahmed@example.com',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ).animate().fadeIn(
                  duration: AppAnimations.medium,
                  delay: const Duration(milliseconds: 300),
                ),

          const SizedBox(height: 16),

          // شارة المستوى
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppGradients.educationGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.educationPrimary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  PhosphorIcons.star(PhosphorIconsStyle.fill),
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'مستوى متقدم',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ).animate().slideX(
            duration: AppAnimations.medium,
            delay: const Duration(milliseconds: 400),
            curve: Curves.elasticOut,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    final stats = [
      {
        'title': 'الدورات المكتملة',
        'value': '12',
        'icon': PhosphorIcons.graduationCap(),
        'color': AppColors.educationPrimary,
        'gradient': AppGradients.educationGradient,
      },
      {
        'title': 'المواعيد',
        'value': '8',
        'icon': PhosphorIcons.calendar(),
        'color': AppColors.appointmentPrimary,
        'gradient': AppGradients.appointmentGradient,
      },
      {
        'title': 'المهام المنجزة',
        'value': '24',
        'icon': PhosphorIcons.checkCircle(),
        'color': AppColors.taskPrimary,
        'gradient': AppGradients.taskGradient,
      },
    ];

    return Row(
      children: stats.asMap().entries.map((entry) {
        final index = entry.key;
        final stat = entry.value;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index < stats.length - 1 ? 8 : 0,
              right: index > 0 ? 8 : 0,
            ),
            child:
                GlassMorphism.card(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: stat['gradient'] as LinearGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (stat['color'] as Color).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          stat['icon'] as IconData,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        stat['value'] as String,
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: stat['color'] as Color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stat['title'] as String,
                        style: AppTextStyles.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ).animate().slideY(
                  duration: AppAnimations.medium,
                  delay: Duration(milliseconds: 200 + (index * 100)),
                  curve: Curves.elasticOut,
                ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMenuItems() {
    final menuItems = [
      {
        'title': 'معلومات الحساب',
        'subtitle': 'تحديث البيانات الشخصية',
        'icon': PhosphorIcons.user(),
        'onTap': () {},
      },
      {
        'title': 'الإعدادات',
        'subtitle': 'تخصيص التطبيق',
        'icon': PhosphorIcons.gear(),
        'onTap': () {},
      },
      {
        'title': 'الإشعارات',
        'subtitle': 'إدارة التنبيهات',
        'icon': PhosphorIcons.bell(),
        'onTap': () {},
      },
      {
        'title': 'الأمان والخصوصية',
        'subtitle': 'حماية الحساب',
        'icon': PhosphorIcons.shield(),
        'onTap': () {},
      },
      {
        'title': 'المساعدة والدعم',
        'subtitle': 'الحصول على المساعدة',
        'icon': PhosphorIcons.question(),
        'onTap': () {},
      },
    ];

    return Column(
      children: menuItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child:
              GlassMorphism.card(
                onTap: item['onTap'] as VoidCallback,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: AppColors.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] as String,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['subtitle'] as String,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      PhosphorIcons.caretLeft(),
                      color: AppColors.textSecondary,
                      size: 16,
                    ),
                  ],
                ),
              ).animate().slideX(
                duration: AppAnimations.medium,
                delay: Duration(milliseconds: 100 + (index * 50)),
                curve: Curves.easeOutBack,
              ),
        );
      }).toList(),
    );
  }

  Widget _buildLogoutButton() {
    return GlassMorphism.button(
      onPressed: () {
        _showLogoutDialog();
      },
      width: double.infinity,
      height: 56,
      color: AppColors.error,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PhosphorIcons.signOut(), color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Text(
            'تسجيل الخروج',
            style: AppTextStyles.buttonLarge.copyWith(
              fontFamily: AppTextStyles.arabicFont,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      duration: AppAnimations.slow,
      delay: const Duration(milliseconds: 800),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PhosphorIcons.warning(PhosphorIconsStyle.fill),
                color: AppColors.warning,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'تسجيل الخروج',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'هل أنت متأكد من رغبتك في تسجيل الخروج؟',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () => Navigator.pop(context),
                      height: 44,
                      color: AppColors.slate300,
                      child: Text(
                        'إلغاء',
                        style: AppTextStyles.buttonMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () {
                        Navigator.pop(context);
                        // تنفيذ تسجيل الخروج
                      },
                      height: 44,
                      color: AppColors.error,
                      child: Text(
                        'تسجيل الخروج',
                        style: AppTextStyles.buttonMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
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
