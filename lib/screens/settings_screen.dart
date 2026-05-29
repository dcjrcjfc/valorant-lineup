import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppColors.text),
            title: const Text('关于',
                style: TextStyle(color: AppColors.text)),
            subtitle: const Text('无畏契约技能释放点位大全 v1.0.0',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppText.caption)),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: '无畏契约技能释放点位大全',
                applicationVersion: '1.0.0',
                applicationLegalese: '无畏契约技能点位速查工具',
              );
            },
          ),
          const Divider(color: AppColors.surface),
          ListTile(
            leading: const Icon(Icons.code_outlined, color: AppColors.text),
            title: const Text('开源许可',
                style: TextStyle(color: AppColors.text)),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    );
  }
}
