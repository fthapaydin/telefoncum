/// Alan ve hesap sınırlarının tek kaynağı (specs/02, bölüm 3 ve 4).
/// Aynı sayılar `firestore.rules` içinde de durur; birini değiştiren ikisini
/// ve `test/kurallar/` testini değiştirir.
abstract final class Sinir {
  static const imei = 15;
  static const seriEnAz = 4;
  static const seriEnCok = 20;
  static const adEnAz = 2;
  static const adEnCok = 60;
  static const notEnCok = 500;
  static const masrafAdEnCok = 40;
  static const masrafSatiri = 30;
  static const iadeSatiri = 20;
  static const foto = 6;

  /// Kuruş.
  static const tutarEnAz = 100;
  static const tutarEnCok = 100000000;

  static const cihaz = 5000;
  static const kisi = 2000;
  static const hareket = 20000;

  static const copGun = 30;
  static const bekleyenGun = 30;
  static const gecmisYil = 5;
  static const ileriSaat = 24;
}
