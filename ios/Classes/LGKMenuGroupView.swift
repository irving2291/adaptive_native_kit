import Flutter
import SwiftUI
import UIKit

// The bar's glass buttons (iOS 26+): a lone button is a 44 pt circle, and a
// group is one 44 pt capsule with its buttons side by side, where any button
// can open a menu with titled sections and separators.
//
// One glass layer only: a `Capsule()` (radius = height / 2) with
// `.glassEffect(.regular.interactive())` around the buttons. No
// `GlassEffectContainer` and no `.glassEffectUnion` of circles: blending
// separate shapes is what made the edge of the group wavy. The glass is
// applied to the row of buttons itself (not as a `.background`), so a touch
// on a button also reaches the interactive glass: it grows and glows under
// the finger. Buttons that come and go are animated with a spring.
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
  /// Without its own glass: only the icon (`GlassMenuButton.plain`).
  @Published var plain: Bool = false
  /// The side of a plain button.
  @Published var size: CGFloat = 44
  /// The SF Symbol point size.
  @Published var iconSize: CGFloat = 22
  /// In a group: each button's width and the space between two.
  @Published var itemWidth: CGFloat = 48
  @Published var spacing: CGFloat = 8
  /// A button's menu is open: the button (glass and icons) is hidden, so
  /// the menu comes out of its place and the button comes back on close.
  @Published var menuOpen: Bool = false
  var onPressed: (Int) -> Void = { _ in }
  var onSelected: (Int, String) -> Void = { _, _ in }
}

// MARK: - UIKit menu button

/// A clear `UIButton` that opens the system `UIMenu` on tap
/// (`showsMenuAsPrimaryAction`) and says when the menu shows and hides.
/// `UIControl` is the delegate of the button's `UIContextMenuInteraction`;
/// overriding its `willDisplayMenuFor` / `willEndFor` is how a button learns
/// that its menu opened or closed.
final class LGKMenuButton: UIButton {
  var onMenuVisible: ((Bool) -> Void)?

  override func contextMenuInteraction(
    _ interaction: UIContextMenuInteraction,
    willDisplayMenuFor configuration: UIContextMenuConfiguration,
    animator: (any UIContextMenuInteractionAnimating)?
  ) {
    super.contextMenuInteraction(interaction, willDisplayMenuFor: configuration, animator: animator)
    onMenuVisible?(true)
  }

  override func contextMenuInteraction(
    _ interaction: UIContextMenuInteraction,
    willEndFor configuration: UIContextMenuConfiguration,
    animator: (any UIContextMenuInteractionAnimating)?
  ) {
    super.contextMenuInteraction(interaction, willEndFor: configuration, animator: animator)
    if let animator {
      // The button comes back while the menu goes back into its place.
      animator.addAnimations { [weak self] in self?.onMenuVisible?(false) }
    } else {
      onMenuVisible?(false)
    }
  }
}

/// The `UIMenu` of a button: each section is an inline submenu (its title in
/// gray, separators between sections); destructive options in red.
func lgkMenu(_ sections: [LGKMenuSection], onSelected: @escaping (String) -> Void) -> UIMenu {
  let children: [UIMenuElement] = sections.map { section in
    let actions: [UIMenuElement] = section.entries.map { entry in
      var image: UIImage? = nil
      if let symbol = entry.symbol, !symbol.isEmpty {
        image = UIImage(systemName: symbol)
      }
      return UIAction(
        title: entry.label,
        image: image,
        attributes: entry.destructive ? [.destructive] : []
      ) { _ in
        onSelected(entry.value)
      }
    }
    return UIMenu(title: section.title ?? "", options: .displayInline, children: actions)
  }
  return UIMenu(children: children)
}

@available(iOS 26.0, *)
struct LGKMenuButtonRepresentable: UIViewRepresentable {
  let item: LGKGroupItem
  let onSelected: (String) -> Void
  let onMenuVisible: (Bool) -> Void

  func makeUIView(context: Context) -> LGKMenuButton {
    let button = LGKMenuButton(frame: .zero)
    button.backgroundColor = .clear
    button.showsMenuAsPrimaryAction = true
    // The options keep their order even when the menu opens upwards.
    button.preferredMenuElementOrder = .fixed
    update(button)
    return button
  }

  func updateUIView(_ button: LGKMenuButton, context: Context) {
    update(button)
  }

  private func update(_ button: LGKMenuButton) {
    button.isEnabled = item.enabled
    button.accessibilityLabel = item.label
    button.onMenuVisible = onMenuVisible
    button.menu = lgkMenu(item.sections, onSelected: onSelected)
  }
}

// MARK: - SwiftUI

@available(iOS 26.0, *)
struct LGKGroupView: View {
  @ObservedObject var model: LGKGroupModel
  /// The bar's metrics (iOS 26): 44 pt tall; a lone button is a 44 pt
  /// circle; in a group each button is 48 pt wide with 8 pt between two, so
  /// two buttons make a 104 × 44 capsule. Glyphs are 22 pt SF Symbols. Keep
  /// in step with `GlassMenuGroup` in Dart (it sends these values too).
  static let height: CGFloat = 44

  private var single: Bool { model.items.count <= 1 }

  private var hidden: Bool { model.menuOpen }

  var body: some View {
    Group {
      if model.plain {
        HStack(spacing: 0) {
          ForEach(model.items) { item in
            cell(for: item)
              .frame(width: model.size, height: model.size)
          }
        }
      } else {
        HStack(alignment: .center, spacing: single ? 0 : model.spacing) {
          ForEach(model.items) { item in
            cell(for: item)
              .frame(width: single ? Self.height : model.itemWidth, height: Self.height)
              // A button that comes or goes melts in and out of the glass.
              .transition(.opacity.combined(with: .scale(scale: 0.6)))
          }
        }
        .frame(height: Self.height)
        // The glass wraps the buttons (it is not a background behind
        // them): that way the touch on a button reaches the interactive
        // glass, which grows a little and glows under the finger, as the
        // bar buttons of iOS 26 do. While a menu is open the glass is
        // `.identity` (none), so the button disappears into the menu.
        .glassEffect(hidden ? .identity : groupGlass, in: Capsule())
      }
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
      .font(.system(size: model.iconSize, weight: .regular))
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
      .opacity(hidden ? 0 : 1)
    } else {
      // The icon is drawn by SwiftUI; a clear UIButton on top opens the
      // system menu and tells when it shows, to hide the button meanwhile.
      ZStack {
        icon(for: item)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
          .opacity(item.enabled ? 1 : 0.38)
          .opacity(hidden ? 0 : 1)
        LGKMenuButtonRepresentable(
          item: item,
          onSelected: { value in model.onSelected(item.id, value) },
          onMenuVisible: { visible in
            withAnimation(.easeInOut(duration: 0.18)) {
              model.menuOpen = visible
            }
          }
        )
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
    if let plain = (dict["plain"] as? NSNumber)?.boolValue { model.plain = plain }
    if let size = (dict["size"] as? NSNumber)?.doubleValue { model.size = CGFloat(size) }
    if let iconSize = (dict["iconSize"] as? NSNumber)?.doubleValue { model.iconSize = CGFloat(iconSize) }
    if let itemWidth = (dict["itemWidth"] as? NSNumber)?.doubleValue { model.itemWidth = CGFloat(itemWidth) }
    if let spacing = (dict["spacing"] as? NSNumber)?.doubleValue { model.spacing = CGFloat(spacing) }
    let items = lgkParseItems(dict["items"] as? [[String: Any]] ?? [])
    if !model.items.isEmpty && items.count != model.items.count {
      // A button comes or goes: the capsule and the icons change with a
      // spring while Flutter animates the view's width (`GlassMenuGroup`).
      withAnimation(.bouncy(duration: 0.4)) { model.items = items }
    } else {
      model.items = items
    }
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
