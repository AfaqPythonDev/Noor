import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/strings.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
import '../../shared/widgets/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final authState = ref.watch(authProvider);
    final authNotifier = ref.read(authProvider.notifier);
    final strings = AppStrings(settings.language);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.settingsTab),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            // 1. Language Picker (Two Big Selectable Cards)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "🌐 ${strings.language}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    onTap: () => settingsNotifier.setLanguage('ur'),
                    color: settings.language == 'ur' ? AppColors.primaryLight : null,
                    border: settings.language == 'ur' ? Border.all(color: AppColors.accentLight, width: 2) : null,
                    child: Column(
                      children: [
                        Text(
                          "اردو",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: settings.language == 'ur' ? Colors.white : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Urdu Translation",
                          style: TextStyle(
                            fontSize: 12,
                            color: settings.language == 'ur' ? Colors.white70 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: AppCard(
                    onTap: () => settingsNotifier.setLanguage('ps'),
                    color: settings.language == 'ps' ? AppColors.primaryLight : null,
                    border: settings.language == 'ps' ? Border.all(color: AppColors.accentLight, width: 2) : null,
                    child: Column(
                      children: [
                        Text(
                          "پښتو",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: settings.language == 'ps' ? Colors.white : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Pashto Translation",
                          style: TextStyle(
                            fontSize: 12,
                            color: settings.language == 'ps' ? Colors.white70 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 2. Theme Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "🎨 ${strings.theme}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            AppCard(
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(strings.lightMode),
                    icon: const Icon(Icons.wb_sunny_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(strings.darkMode),
                    icon: const Icon(Icons.nightlight_round),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(strings.systemMode),
                    icon: const Icon(Icons.settings_suggest),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (set) => settingsNotifier.setThemeMode(set.first),
              ),
            ),

            const SizedBox(height: 12),

            // 3. Font Size Slider & Live Preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "🔤 ${strings.fontSize}",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Slider(
                    value: settings.fontSizeStep.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: AppColors.accentLight,
                    label: "درجہ ${settings.fontSizeStep}",
                    onChanged: (val) => settingsNotifier.setFontSizeStep(val.toInt()),
                  ),
                  const SizedBox(height: 8),
                  // Live Preview Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
                          style: AppTypography.quranArabic(fontSize: 22 * settings.fontMultiplier, color: AppColors.primaryLight),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          settings.language == 'ps'
                              ? "د الله په نامه سره چې ډېر مهربان، بې حده رحم کوونکی دی."
                              : "شروع کرتا ہوں اللہ تعالیٰ کے نام سے جو بڑا مہربان نہایت رحم والا ہے۔",
                          style: settings.language == 'ps'
                              ? AppTypography.pashtoText(fontSize: 15 * settings.fontMultiplier)
                              : AppTypography.urduText(fontSize: 15 * settings.fontMultiplier),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 4. Default Urdu Translator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "📖 اردو مترجم (Default Translator)",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            AppCard(
              child: RadioListTile<String>(
                title: const Text("مولانا محمد جوناگڑھیؒ"),
                subtitle: const Text("احسن البیان - مستند اردو ترجمہ"),
                value: 'junagarhi',
                groupValue: settings.translatorKey,
                onChanged: (val) => settingsNotifier.setTranslatorKey(val!),
              ),
            ),
            AppCard(
              child: RadioListTile<String>(
                title: const Text("مفتی تقی عثمانی دامت برکاتہم"),
                subtitle: const Text("توضیح القرآن - مباین و سلیس اردو ترجمہ"),
                value: 'taqi_usmani',
                groupValue: settings.translatorKey,
                onChanged: (val) => settingsNotifier.setTranslatorKey(val!),
              ),
            ),

            const SizedBox(height: 12),

            // 5. Account & Auth
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "👤 اکاؤنٹ (Account)",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            AppCard(
              child: authState.isGuest
                  ? ListTile(
                      leading: const Icon(Icons.account_circle, size: 36, color: AppColors.accentLight),
                      title: Text(strings.guestMode),
                      subtitle: const Text("تمام مواد بلا انٹرنیٹ دستیاب ہے"),
                    )
                  : ListTile(
                      leading: const Icon(Icons.account_circle, size: 36, color: AppColors.primaryLight),
                      title: Text(authState.user?.displayName ?? authState.user?.email ?? 'مستخدم'),
                      subtitle: Text(authState.user?.email ?? ''),
                      trailing: IconButton(
                        icon: const Icon(Icons.logout, color: Colors.red),
                        onPressed: () => authNotifier.signOut(),
                      ),
                    ),
            ),

            const SizedBox(height: 12),

            // 6. About & Scholars Credit
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "ℹ️ معلومات (About)",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Noor App — Version 1.0.0", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(strings.scholarsCredit, style: const TextStyle(fontSize: 13)),
                  const Divider(height: 16),
                  const Text("مستند تفاسیر: معارف القرآن • ابن کثیر • تفہیم القرآن • بیان القرآن • تفسیر عثمانی", style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
