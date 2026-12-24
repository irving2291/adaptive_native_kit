import Flutter
import UIKit

/// Registers the kit's own native views. The rest of the native controls
/// come from `cupertino_native_better`.
public class LiquidGlassKitPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let factory = LGKMenuGroupFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "liquid_glass_kit/menu_group")
    let search = LGKSearchGroupFactory(messenger: registrar.messenger())
    registrar.register(search, withId: "liquid_glass_kit/search_group")
  }
}
