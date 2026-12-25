import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'core/tema.dart';
import 'data/ayarlar.dart';
import 'data/defter.dart';
import 'data/depo.dart';
import 'data/foto_sec.dart';
import 'data/ornek_dukkan.dart';
import 'presentation/kabuk.dart';
import 'presentation/ortak/kapsam.dart';
import 'presentation/ortak/parcalar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['IBM Plex Sans'],
      await rootBundle.loadString('assets/yazi/OFL.txt'),
    );
  });
  runApp(const Acilis());
}

Future<(Defter, Ayarlar)> _ac() async {
  final tercih = await SharedPreferences.getInstance();
  final ayarlar = Ayarlar(tercih);
  final db = await databaseFactory.openDatabase(
    p.join(await getDatabasesPath(), 'ornek.db'),
    options: Depo.ayar,
  );
  final defter = Defter(Depo(db));
  await defter.yukle();
  // Doldururken uygulama kapandıysa yarım kalmasın diye baştan doldurulur.
  if (!(tercih.getBool('ornek_dolu') ?? false)) {
    await defter.bosalt();
    await ornekDoldur(defter);
    await tercih.setBool('ornek_dolu', true);
  }
  unawaited(yarimFotoAl(defter, ayarlar));
  return (defter, ayarlar);
}

class Acilis extends StatefulWidget {
  const Acilis({super.key});
  @override
  State<Acilis> createState() => _AcilisState();
}

class _AcilisState extends State<Acilis> {
  late Future<(Defter, Ayarlar)> _yuk = _ac();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _yuk,
    builder: (_, s) {
      if (s.data case (final defter, final ayarlar)) {
        return TelefonDefteri(defter: defter, ayarlar: ayarlar);
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: tema(),
        home: Scaffold(
          body: Center(
            child: s.hasError
                ? BosHal(
                    yazi:
                        'Kayıtlar açılamadı. Telefonda boş yer olduğuna bakıp yeniden deneyin. '
                        'Kayıtlarınız silinmedi.',
                    dugme: 'Yeniden dene',
                    islem: () => setState(() => _yuk = _ac()),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      );
    },
  );
}

class TelefonDefteri extends StatelessWidget {
  const TelefonDefteri({super.key, required this.defter, required this.ayarlar});
  final Defter defter;
  final Ayarlar ayarlar;

  @override
  Widget build(BuildContext context) => Kapsam(
    defter: defter,
    ayarlar: ayarlar,
    child: MaterialApp(
      title: 'Telefon Defteri',
      debugShowCheckedModeBanner: false,
      theme: tema(),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const Kabuk(),
    ),
  );
}
