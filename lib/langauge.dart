import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class Dil extends Translations {
  static final en = Locale("en", "US");
  static final tr = Locale("tr", "TR");
  static final varsayilan = tr;
  static final diller = [tr, en];

  @override
  Map<String, Map<String, String>> get keys => {
    
      'en_US' : {

      },
      'tr_TR':{

      }
      };
}
