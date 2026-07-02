import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../viewmodels/theme_view_model.dart';

void showCityDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Şehir Seç'),
      content: const Text('Şehir değiştirme özelliği yakında eklenecek.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}

void showThemeDialog(BuildContext context, ThemeViewModel themeViewModel) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Tema Seç'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: AppTheme.values.map((theme) {
          return ListTile(
            title: Text(theme.displayName),
            leading: Radio<AppTheme>(
              value: theme,
              groupValue: themeViewModel.currentTheme,
              onChanged: (AppTheme? value) {
                if (value != null) {
                  themeViewModel.setTheme(value);
                  Navigator.pop(context);
                }
              },
              activeColor: Theme.of(context).primaryColor,
            ),
            onTap: () {
              themeViewModel.setTheme(theme);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
      ],
    ),
  );
}

void showLanguageDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Dil Seç'),
      content: const Text('Dil değiştirme özelliği yakında eklenecek.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}

void showAppAboutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hava Durumu Uygulaması'),
      content: const Text(
        'Bu uygulama Flutter ile geliştirilmiştir.\n\n'
        'Versiyon: 1.0.0\n'
        'Geliştirici: Atılım Üniversitesi\n\n'
        'MVVM mimarisi kullanılarak oluşturulmuştur.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}

void showHelpDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Yardım'),
      content: const Text(
        '• Anasayfada hava durumu bilgilerini görüntüleyebilirsiniz\n'
        '• Farklı metrikleri seçerek grafikleri inceleyebilirsiniz\n'
        '• Ayarlar sayfasından uygulama ayarlarını yönetebilirsiniz\n\n'
        'Sorunuz mu var? Bize ulaşın!',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}

void showPrivacyDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Gizlilik Politikası'),
      content: const Text(
        'Bu uygulama kişisel verilerinizi toplamaz.\n\n'
        'Sadece hava durumu verilerini görüntülemek için kullanılır.\n\n'
        'Verileriniz güvende!',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tamam'),
        ),
      ],
    ),
  );
}
