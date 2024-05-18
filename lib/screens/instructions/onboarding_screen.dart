import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:telefoncum/screens/login/login.dart';

class OnboardingScreen extends StatelessWidget {
  final PageDecoration pageDecoration = PageDecoration(
    titleTextStyle: TextStyle(
      fontSize: 28.0,
      fontWeight: FontWeight.bold,
      color: Colors.black,
    ),
    bodyTextStyle: TextStyle(
      fontSize: 18.0,
      color: Colors.black54,
    ),
    imagePadding: EdgeInsets.zero,
  );

  OnboardingScreen({Key? key});

  @override
  Widget build(BuildContext context) {
    {
      return SafeArea(
        child: IntroductionScreen(
          pages: [
            PageViewModel(
              title: "Hoşgeldiniz",
              body:
                  "Telefon Defteri uygulamasına hoşgeldiniz! Telefonlarınızı kolayca yönetmek için buradayız. Mevcut tüm cihazları görebilirsiniz. Cihaz adlarına tıklayarak ilgili cihazın detaylarını görüntüleyebilirsiniz.",
              image: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Image.asset(
                        'assets/instructions/cihaz_list.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
                child: Image.asset('assets/instructions/cihaz_list.jpeg'),
              ),
              decoration: pageDecoration.copyWith(
                contentMargin: EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
            PageViewModel(
              title: "Telefonlarınızı Takip Edin",
              body:
                  "2.el durumu, sattığınız cihazları garanti durumu ve daha fazlasını takip edin.",
              image: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Image.asset(
                        'assets/instructions/satilan_cihaz_list.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
                child:
                    Image.asset('assets/instructions/satilan_cihaz_list.jpeg'),
              ),
              decoration: pageDecoration,
            ),
            PageViewModel(
              title: "Kolay Alım-Satım",
              body:
                  "Telefon alım-satım işlemlerini dijital ortamda kaydedin. Yeni cihazlar ekleyerek kolayca alım-satım yapabilirsiniz.",
              image: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Image.asset(
                        'assets/instructions/cihaz_ekle.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
                child: Image.asset('assets/instructions/cihaz_ekle.jpeg'),
              ),
              decoration: pageDecoration,
            ),
            PageViewModel(
              title: "Profil Bilgileriniz",
              body:
                  "Toplam cihaz sayınız, satılan cihaz sayınız, harcadığınız fiyat, beklenen kazancınız ve mevcut kazancınız gibi bilgileri bir arada görün takip edin.",
              image: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      content: Image.asset(
                        'assets/instructions/profil.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  );
                },
                child: Image.asset('assets/instructions/profil.png',
                    fit: BoxFit.cover),
              ),
              decoration: pageDecoration,
            ),
            PageViewModel(
              title: "Hadi Başlayalım",
              body: "Hepsi ve daha fazlası için hemen kullanmaya başlayın",
              image: Image.asset('assets/images/mobilephone.png'),
              decoration: pageDecoration,
              footer: ElevatedButton(
                onPressed: () {
                  GetStorage().write('isFirstLaunch', false);
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                  );
                },
                child: const Text("Başlayın"),
              ),
            ),
          ],
          onDone: () {
            GetStorage().write('isFirstLaunch', false);
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
          },
          onSkip: () {
            GetStorage().write('isFirstLaunch', false);
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
          },
          showSkipButton: true,
          skip: const Text("Atla"),
          next: const Icon(Icons.arrow_forward),
          done: const Text("Tamam",
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      );
    }
  }
}
