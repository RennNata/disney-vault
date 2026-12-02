import 'package:flutter/material.dart';

import 'package:disney_vault/pages/splash_page.dart';
import 'package:disney_vault/pages/register_page.dart';
import 'package:disney_vault/pages/login_page.dart';
import 'package:disney_vault/pages/home_page.dart';
import 'package:disney_vault/pages/explore_page.dart';
import 'package:disney_vault/pages/detail_page.dart';
import 'package:disney_vault/pages/collection_page.dart';
import 'package:disney_vault/pages/character_collection_page.dart';
import 'package:disney_vault/pages/add_char_page.dart';
import 'package:disney_vault/pages/profile_page.dart';
import 'package:disney_vault/pages/edit_char_page.dart';

class AppRoutes {
  static const splash = '/';
  static const register = '/register';
  static const login = '/login';
  static const home = '/home';
  static const explore = '/explore';
  static const detail = '/detail-page';
  static const collection = '/collection-page';
  static const charCollection = '/char-collection-page';
  static const addChar = '/add-char-page';
  static const profilePage = '/profile-page';
  static const editCharPage = '/edit-char-page';

  static Map<String, WidgetBuilder> routes = {
    splash: (context) => SplashPage(),
    register: (context) => RegisterPage(),
    login: (context) => LoginPage(),
    home: (context) => HomePage(),
    explore: (context) => ExplorePage(),
    detail: (context) => DetailPage(),
    collection: (context) => CollectionPage(),
    charCollection: (context) => CharacterCollectionPage(),
    addChar: (context) => AddCharPage(),
    profilePage: (context) => ProfilePage(),
    editCharPage: (context) => const EditCharPage(),
  };
}