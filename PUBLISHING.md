# Publicar en pub.dev

Estado en 0.11.0: listo salvo cuatro decisiones del dueño. `pubspec.yaml`
sigue con `publish_to: none` para que nadie lo publique por error.

## Lo que falta decidir

1. **Licencia.** `LICENSE` es hoy privada («All rights reserved»): pub.dev
   la acepta pero pana no la reconoce como OSI (pierde los puntos de
   licencia) y nadie puede usarla. Sugerencias: **MIT** (la más común en
   pub.dev, la de `cupertino_native_better`) o **BSD-3-Clause** (la de
   Flutter). Hay que cambiar `LICENSE` y la línea `s.license` del podspec
   (lee el mismo archivo).
2. **Nombre.** `liquid_glass_kit` ya existe en pub.dev (otro autor, 1.0.0,
   un kit de glassmorphism sin vistas nativas). Libres el 2026-12-22:
   `liquid_glass_adaptive`, `native_glass_kit`, `cupertino_glass_kit`,
   `liquid_glass_cupertino`. Cambiar el nombre toca `pubspec.yaml`, el
   podspec (`s.name` y la carpeta), los `import` y el canal
   `liquid_glass_kit/menu_group_<id>` (Swift y Dart).
3. **material_expressive_kit.** pub.dev no acepta dependencias por git: hay
   que publicarlo antes (el nombre está libre) y depender de
   `material_expressive_kit: ^0.1.0`. Las apps que lo copian por subtree
   siguen con `dependency_overrides`.
4. **Publisher verificado y repo.** Publicar con un publisher verificado
   (un dominio propio en Google Search Console) en vez de la cuenta
   personal, y decidir si el repo de GitHub se hace público (`repository`,
   `homepage` e `issue_tracker` del pubspec apuntan a él; si sigue privado,
   pana no puede leerlo y pub.dev muestra enlaces rotos).

## Capturas

`doc/screenshots/android_catalog.png` es la galería en Android. Las de
iOS 26 hay que sacarlas en un iPhone o simulador con Xcode 26 (en Windows no
se compila el Swift): la app de ejemplo, «Piezas» → «Todos los controles de
iOS 26». Después se pueden declarar en `screenshots:` del pubspec.

## Pasos

```sh
# quitar publish_to: none del pubspec
flutter analyze && flutter test && (cd example && flutter test)
dart pub publish --dry-run
dart pub global run pana .
dart pub publish
```
