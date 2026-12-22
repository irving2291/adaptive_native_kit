# Publicar en pub.dev

Estado en 0.12.0: listo para publicar. El paquete se llama
`adaptive_native_kit` (nombre libre en pub.dev el 2026-12-22), tiene licencia
MIT, no depende de nada por git (lleva dentro las piezas de Material 3 que
antes eran `material_expressive_kit`) y `dart pub publish --dry-run` no da
avisos. Lo publica el dueño con su cuenta de Google; un agente nunca.

## Publicar (lo hace el dueño)

En una copia limpia del repo, en el tag de la versión:

```sh
git clone https://github.com/irving2291/adaptive_native_kit.git
cd adaptive_native_kit
git checkout v0.12.0
flutter pub get
dart pub publish --dry-run   # debe terminar con «Package has 0 warnings.»
dart pub publish             # la primera vez abre el navegador para entrar
                             # con la cuenta de Google; luego pide «y»
```

Publicar es definitivo: una versión publicada no se puede borrar (solo
marcar como retirada).

## Opcional

- **Publisher verificado**: un dominio propio en Google Search Console; en
  pub.dev, «Create publisher» y luego «Transfer» del paquete a ese
  publisher.
- **Capturas**: `doc/screenshots/android_catalog.png` es la galería en
  Android. Las de iOS 26 hay que sacarlas en un iPhone o simulador con
  Xcode 26 (en Windows no se compila el Swift): la app de ejemplo, «Piezas»
  → «Todos los controles de iOS 26». Después se pueden declarar en
  `screenshots:` del pubspec.

## Antes de cada versión

```sh
flutter analyze && flutter test && (cd example && flutter analyze && flutter test)
dart pub publish --dry-run
dart pub global run pana --flutter-sdk <ruta de flutter> .
```
