   # Règles de base pour Flutter
   -keep class io.flutter.app.** { *; }
   -keep class io.flutter.plugin.**  { *; }
   -keep class io.flutter.util.**  { *; }
   -keep class io.flutter.view.**  { *; }
   -keep class io.flutter.**  { *; }
   -keep class io.flutter.plugins.**  { *; }

   # Éviter les avertissements pour certaines classes internes
   -dontwarn io.flutter.embedding.**

   # Conserver les méthodes natives
   -keepclasseswithmembernames class * {
       native <methods>;
   }