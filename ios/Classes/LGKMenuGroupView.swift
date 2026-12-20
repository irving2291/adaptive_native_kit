import Flutter
import SwiftUI
import UIKit

// The bar's glass buttons (iOS 26+): a lone button is a 44 pt circle, and a
// group is one 44 pt capsule with its buttons side by side, where any button
// can open a menu with titled sections and separators.
//
// One glass layer only: a `Capsule()` (radius = height / 2) with
// `.glassEffect(.regular.interactive())`, behind the buttons. No
// `GlassEffectContainer` and no `.glassEffectUnion` of circles: blending
// separate shapes is what made the edge of the group wavy. The glass is a
// background, so the buttons on top take the taps.
//
// A button with sections is a SwiftUI `Menu` whose content is `Section`s: a
// titled section shows its title in gray, untitled ones are split by a
// separator, as a `UIMenu` with `.displayInline` children.
//
// Channel `liquid_glass_kit/menu_group_<viewId>`:
//   Dart → native: `update` with the same map as the creation params.
//   native → Dart: `pressed` {index}, `selected` {index, value}.

// MARK: - Model

struct LGKMenuEntry: Identifiable {
  let id: Int
  let value: String
  let label: String
  let symbol: String?
  let destructive: Bool
}

struct LGKMenuSection: Identifiable {
  let id: Int
  let title: String?
  let entries: [LGKMenuEntry]
}

struct LGKGroupItem: Identifiable {
  let id: Int
  let symbol: String
  let label: String
  let enabled: Bool
  let tint: Color?
  let iconColor: Color?
  let sections: [LGKMenuSection]
  /// A number over the button (0: none), and its colors.
  let badge: Int
  let badgeColor: Color?
  let badgeTextColor: Color?
  /// A dot without a number, when there is no badge.
  let dot: Color?
}

/// An ARGB integer from Dart's `Color.toARGB32()` as a SwiftUI color.
func lgkColor(_ value: Any?) -> Color? {
  guard let number = value as? NSNumber else { return nil }
  let argb = UInt32(truncatingIfNeeded: number.int64Value)
  let a = Double((argb >> 24) & 0xFF) / 255.0
  let r = Double((argb >> 16) & 0xFF) / 255.0
  let g = Double((argb >> 8) & 0xFF) / 255.0
  let b = Double(argb & 0xFF) / 255.0
  return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
}

func lgkParseItems(_ raw: [[String: Any]]) -> [LGKGroupItem] {
  var items: [LGKGroupItem] = []
  for (index, dict) in raw.enumerated() {
    var sections: [LGKMenuSection] = []
    let rawSections = dict["sections"] as? [[String: Any]] ?? []
    for (sectionIndex, sectionDict) in rawSections.enumerated() {
      var entries: [LGKMenuEntry] = []
      let rawEntries = sectionDict["items"] as? [[String: Any]] ?? []
      for (entryIndex, entryDict) in rawEntries.enumerated() {
        entries.append(LGKMenuEntry(
          id: entryIndex,
          value: entryDict["value"] as? String ?? "",
          label: entryDict["label"] as? String ?? "",
          symbol: entryDict["sfSymbol"] as? String,
          destructive: (entryDict["destructive"] as? NSNumber)?.boolValue ?? false
        ))
      }
      sections.append(LGKMenuSection(
        id: sectionIndex,
        title: sectionDict["title"] as? String,
        entries: entries
      ))
    }
    items.append(LGKGroupItem(
      id: index,
      symbol: dict["sfSymbol"] as? String ?? "circle",
      label: dict["label"] as? String ?? "",
      enabled: (dict["enabled"] as? NSNumber)?.boolValue ?? true,
      tint: lgkColor(dict["tint"]),
      iconColor: lgkColor(dict["iconColor"]),
      sections: sections,
      badge: (dict["badge"] as? NSNumber)?.intValue ?? 0,
      badgeColor: lgkColor(dict["badgeColor"]),
      badgeTextColor: lgkColor(dict["badgeTextColor"]),
      dot: lgkColor(dict["dot"])
    ))
  }
  return items
}

@available(iOS 26.0, *)
final class LGKGroupModel: ObservableObject {
  @Published var items: [LGKGroupItem] = []
  var onPressed: (Int) -> Void = { _ in }
  var onSelected: (Int, String) -> Void = { _, _ in }
}

// MARK: - SwiftUI

@available(iOS 26.0, *)
struct LGKGroupView: View {
  @ObservedObject var model: LGKGroupModel
  /// The bar's metrics (a navigation bar's glass buttons in iOS 26): 44 pt
  /// tall; a lone button is a 44 pt circle; in a group each button is 36 pt
  /// wide with 4 pt at each end, so two buttons make an 80 × 44 capsule.
  /// Keep in step with `GlassMenuGroup.sizeFor` in Dart.
  static let height: CGFloat = 44
  static let groupItemWidth: CGFloat = 36
  static let groupInset: CGFloat = 4

  private var single: Bool { model.items.count <= 1 }

  var body: some View {
    HStack(alignment: .center, spacing: 0) {
      ForEach(model.items) { item in
        cell(for: item)
          .frame(width: single ? Self.height : Self.groupItemWidth, height: Self.height)
      }
    }
    .padding(.horizontal, single ? 0 : Self.groupInset)
    .frame(height: Self.height)
    .background {
      Capsule()
        .fill(Color.clear)
        .glassEffect(groupGlass, in: Capsule())
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    .ignoresSafeArea()
  }

  /// The material stays `.regular`; only a lone prominent button is tinted.
  private var groupGlass: Glass {
    var glass: Glass = .regular
    if single, let tint = model.items.first?.tint {
      glass = glass.tint(tint)
    }
    return glass.interactive()
  }

  private func icon(for item: LGKGroupItem) -> some View {
    Image(systemName: item.symbol)
      // The bar's glyph: 17 pt, regular weight, medium scale.
      .font(.system(size: 17, weight: .regular))
      .imageScale(.medium)
      .foregroundStyle(item.iconColor ?? Color.primary)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .contentShape(Rectangle())
      // Inside the button's frame so the platform view's bounds don't clip
      // it; it never takes the tap.
      .overlay(alignment: .topTrailing) {
        if item.badge > 0 {
          Text(item.badge > 99 ? "99+" : "\(item.badge)")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(item.badgeTextColor ?? Color.white)
            .padding(.horizontal, 4)
            .frame(minWidth: 16, minHeight: 16)
            .background(Capsule().fill(item.badgeColor ?? Color.red))
            .offset(x: 0, y: 3)
            .allowsHitTesting(false)
        } else if let dot = item.dot {
          Circle()
            .fill(dot)
            .frame(width: 8, height: 8)
            .offset(x: -6, y: 10)
            .allowsHitTesting(false)
        }
      }
  }

  @ViewBuilder
  private func cell(for item: LGKGroupItem) -> some View {
    if item.sections.isEmpty {
      Button {
        model.onPressed(item.id)
      } label: {
        icon(for: item)
      }
      .buttonStyle(.plain)
      .disabled(!item.enabled)
      .accessibilityLabel(Text(item.label))
    } else {
      Menu {
        ForEach(item.sections) { section in
          if let title = section.title, !title.isEmpty {
            Section(title) {
              entries(of: section, in: item)
            }
          } else {
            Section {
              entries(of: section, in: item)
            }
          }
        }
      } label: {
        icon(for: item)
      }
      // As cupertino_native_better does for its popup buttons.
      .menuStyle(.borderlessButton)
      .disabled(!item.enabled)
      .accessibilityLabel(Text(item.label))
    }
  }

  private func role(of entry: LGKMenuEntry) -> ButtonRole? {
    let role: ButtonRole? = entry.destructive ? .destructive : nil
    return role
  }

  @ViewBuilder
  private func entries(of section: LGKMenuSection, in item: LGKGroupItem) -> some View {
    ForEach(section.entries) { entry in
      Button(role: role(of: entry)) {
        model.onSelected(item.id, entry.value)
      } label: {
        if let symbol = entry.symbol, !symbol.isEmpty {
          Label(entry.label, systemImage: symbol)
        } else {
          Text(entry.label)
        }
      }
    }
  }
}

// MARK: - Platform view

@available(iOS 26.0, *)
final class LGKMenuGroupPlatformView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let channel: FlutterMethodChannel
  private let model: LGKGroupModel
  private let host: UIHostingController<LGKGroupView>

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let container = UIView(frame: frame)
    container.backgroundColor = .clear
    container.clipsToBounds = false
    self.container = container

    let channel = FlutterMethodChannel(
      name: "liquid_glass_kit/menu_group_\(viewId)",
      binaryMessenger: messenger
    )
    self.channel = channel

    let model = LGKGroupModel()
    model.onPressed = { index in
      channel.invokeMethod("pressed", arguments: ["index": index])
    }
    model.onSelected = { index, value in
      channel.invokeMethod("selected", arguments: ["index": index, "value": value])
    }
    self.model = model

    let host = UIHostingController(rootView: LGKGroupView(model: model))
    // Flutter places the view: the host must not take the window's safe area.
    host.safeAreaRegions = []
    host.view.backgroundColor = .clear
    host.view.translatesAutoresizingMaskIntoConstraints = false
    self.host = host

    super.init()

    container.addSubview(host.view)
    NSLayoutConstraint.activate([
      host.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
      host.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
      host.view.topAnchor.constraint(equalTo: container.topAnchor),
      host.view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
    ])

    apply(args)
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "update" {
        self?.apply(call.arguments)
      }
      result(nil)
    }
  }

  func view() -> UIView {
    return container
  }

  private func apply(_ args: Any?) {
    guard let dict = args as? [String: Any] else { return }
    if let isDark = (dict["isDark"] as? NSNumber)?.boolValue {
      let style: UIUserInterfaceStyle = isDark ? .dark : .light
      container.overrideUserInterfaceStyle = style
      host.overrideUserInterfaceStyle = style
    }
    model.items = lgkParseItems(dict["items"] as? [[String: Any]] ?? [])
  }
}

/// Before iOS 26 Flutter draws the fallback, so this view is never shown;
/// it only answers the channel so Dart calls don't throw.
final class LGKEmptyPlatformView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger) {
    self.container = UIView(frame: frame)
    self.channel = FlutterMethodChannel(
      name: "liquid_glass_kit/menu_group_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    channel.setMethodCallHandler { _, result in result(nil) }
  }

  func view() -> UIView {
    return container
  }
}

// MARK: - Factory

final class LGKMenuGroupFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    if #available(iOS 26.0, *) {
      return LGKMenuGroupPlatformView(frame: frame, viewId: viewId, args: args, messenger: messenger)
    }
    return LGKEmptyPlatformView(frame: frame, viewId: viewId, messenger: messenger)
  }
}
