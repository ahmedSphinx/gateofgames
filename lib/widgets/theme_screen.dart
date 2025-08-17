import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/theme_controller.dart';

class ThemeToggleScreen extends StatelessWidget {
  const ThemeToggleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          final isDark = themeMode == ThemeMode.dark;
          final colorScheme = Theme.of(context).colorScheme;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 18.0),
                child: Text(
                  'اختر وضع التطبيق',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: colorScheme.primary, fontWeight: FontWeight.bold),
                ),
              ),
              Card(
                color: colorScheme.surface,
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.light,
                      groupValue: themeMode,
                      activeColor: AppColors.primary,
                      title: Text('الوضع الفاتح', style: TextStyle(color: !isDark ? colorScheme.primary : colorScheme.onSurface)),
                      secondary: Icon(Icons.wb_sunny, color: !isDark ? AppColors.primary : Colors.grey),
                      onChanged: (value) {
                        if (themeMode != ThemeMode.light) {
                          context.read<ThemeCubit>().setTheme(ThemeMode.light);
                        }
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.dark,
                      groupValue: themeMode,
                      activeColor: AppColors.red,
                      title: Text('الوضع الداكن', style: TextStyle(color: isDark ? AppColors.red : colorScheme.onSurface)),
                      secondary: Icon(Icons.nights_stay, color: isDark ? AppColors.red : Colors.grey),
                      onChanged: (value) {
                        if (themeMode != ThemeMode.dark) {
                          context.read<ThemeCubit>().setTheme(ThemeMode.dark);
                        }
                      },
                    ),
                    RadioListTile<ThemeMode>(
                      value: ThemeMode.system,
                      groupValue: themeMode,
                      activeColor: colorScheme.secondary,
                      title: Text('حسب النظام', style: TextStyle(color: colorScheme.secondary)),
                      secondary: Icon(Icons.phone_iphone, color: colorScheme.secondary),
                      onChanged: (value) {
                        if (themeMode != ThemeMode.system) {
                          context.read<ThemeCubit>().setTheme(ThemeMode.system);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}
