import Flutter
import SwiftUI
import UIKit

// The expanding search of a top bar (iOS 26+): a glass group of buttons
// (for example "+" and the magnifying glass) that, when the search button is
// tapped, morphs into a full-width search field with a close (X) button next
// to it, and morphs back on close.
//
// All the glass lives in one `GlassEffectContainer`, and the shapes that
// turn into one another share a `glassEffectID` in a `@Namespace`:
//   - "field": the group capsule when collapsed, the field capsule when open;
//   - "close": the X circle, which only exists when open, so on opening it
//     comes out of the field like a drop and on closing it melts back in.
// The state change runs inside `withAnimation`, which is what makes SwiftUI
// morph the glass instead of cross-fading it. Every shape uses
// `.regular.interactive()`: it grows a little and glows under the finger.
//
// The text itself is not here: Flutter draws the text field on top of the
// field capsule (a native text field inside Flutter fights the keyboard,
// focus and autocorrect). This view only draws the glass, the icons and the
// buttons.
//
// The view is bigger than the Flutter widget by `outset` on every side, so
// the interactive glass can grow without being clipped.
//
// Channel `liquid_glass_kit/search_group_<viewId>`:
//   Dart → native: `update` with the same map as the creation params.
//   native → Dart: `pressed` {index} (an extra button), `open`, `close`.

@available(iOS 26.0, *)
final class LGKSearchModel: ObservableObject {
  @Published var items: [LGKGroupItem] = []
  @Published var expanded: Bool = false
  @Published var height: CGFloat = 44
  @Published var itemWidth: CGFloat = 48
  @Published var itemSpacing: CGFloat = 8
  /// The space between the open field and the X.
  @Published var gap: CGFloat = 10
  @Published var iconSize: CGFloat = 22
  @Published var outset: CGFloat = 8
  @Published var rtl: Bool = false
  @Published var searchSymbol: String = "magnifyingglass"
  @Published var searchLabel: String = ""
  @Published var closeLabel: String = ""
  @Published var iconColor: Color? = nil
  @Published var fieldIconColor: Color? = nil
  var onPressed: (Int) -> Void = { _ in }
  var onOpen: () -> Void = {}
  var onClose: () -> Void = {}
}

@available(iOS 26.0, *)
struct LGKSearchGroupView: View {
  @ObservedObject var model: LGKSearchModel
  @Namespace private var glass

  /// Glass shapes closer than this blend while they move: enough for the X
  /// to look joined to the field while it separates.
  private var containerSpacing: CGFloat { model.gap + 16 }

  static let morph: Animation = .bouncy(duration: 0.45, extraBounce: 0.04)

  var body: some View {
    GlassEffectContainer(spacing: containerSpacing) {
      HStack(spacing: model.gap) {
        if model.expanded {
          field
            .glassEffect(.regular.interactive(), in: Capsule())
            .glassEffectID("field", in: glass)
          closeButton
            .glassEffect(.regular.interactive(), in: Circle())
            .glassEffectID("close", in: glass)
        } else {
          Spacer(minLength: 0)
          group
            .glassEffect(.regular.interactive(), in: Capsule())
            .glassEffectID("field", in: glass)
        }
      }
      .frame(height: model.height)
    }
    .environment(\.layoutDirection, model.rtl ? .rightToLeft : .leftToRight)
    .padding(model.outset)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .ignoresSafeArea()
  }

  /// The open field: only the magnifying glass; Flutter draws the text.
  private var field: some View {
    HStack(spacing: 0) {
      Image(systemName: model.searchSymbol)
        .font(.system(size: 17, weight: .regular))
        .foregroundStyle(model.fieldIconColor ?? Color.secondary)
        .padding(.leading, 14)
      Spacer(minLength: 0)
    }
    .frame(maxWidth: .infinity)
    .frame(height: model.height)
    .contentShape(Capsule())
    .accessibilityHidden(true)
  }

  private var closeButton: some View {
    Button {
      withAnimation(Self.morph) { model.expanded = false }
      model.onClose()
    } label: {
      Image(systemName: "xmark")
        .font(.system(size: 17, weight: .medium))
        .foregroundStyle(model.iconColor ?? Color.primary)
        .frame(width: model.height, height: model.height)
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text(model.closeLabel))
    .transition(.opacity)
  }

  /// The collapsed group: the extra buttons and, last, the search button.
  private var group: some View {
    let single = model.items.isEmpty
    return HStack(spacing: single ? 0 : model.itemSpacing) {
      ForEach(model.items) { item in
        Button {
          model.onPressed(item.id)
        } label: {
          icon(item.symbol, color: item.iconColor, badge: item.badge,
               badgeColor: item.badgeColor, badgeTextColor: item.badgeTextColor)
        }
        .buttonStyle(.plain)
        .disabled(!item.enabled)
        .accessibilityLabel(Text(item.label))
        .frame(width: model.itemWidth, height: model.height)
        .transition(.opacity.combined(with: .scale(scale: 0.6)))
      }
      Button {
        withAnimation(Self.morph) { model.expanded = true }
        model.onOpen()
      } label: {
        icon(model.searchSymbol, color: nil, badge: 0, badgeColor: nil, badgeTextColor: nil)
      }
      .buttonStyle(.plain)
      .accessibilityLabel(Text(model.searchLabel))
      .frame(width: single ? model.height : model.itemWidth, height: model.height)
    }
    .frame(height: model.height)
  }

  private func icon(
    _ symbol: String, color: Color?, badge: Int, badgeColor: Color?, badgeTextColor: Color?
  ) -> some View {
    Image(systemName: symbol)
      .font(.system(size: model.iconSize, weight: .regular))
      .imageScale(.medium)
      .foregroundStyle(color ?? model.iconColor ?? Color.primary)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .contentShape(Rectangle())
      .overlay(alignment: .topTrailing) {
        if badge > 0 {
          Text(badge > 99 ? "99+" : "\(badge)")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(badgeTextColor ?? Color.white)
            .padding(.horizontal, 4)
            .frame(minWidth: 16, minHeight: 16)
            .background(Capsule().fill(badgeColor ?? Color.red))
            .offset(x: 0, y: 3)
            .allowsHitTesting(false)
        }
      }
  }
}

// MARK: - Platform view

@available(iOS 26.0, *)
final class LGKSearchGroupPlatformView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let channel: FlutterMethodChannel
  private let model: LGKSearchModel
  private let host: UIHostingController<LGKSearchGroupView>
  private var applied = false

  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let container = UIView(frame: frame)
    container.backgroundColor = .clear
    container.clipsToBounds = false
    self.container = container

    let channel = FlutterMethodChannel(
      name: "liquid_glass_kit/search_group_\(viewId)",
      binaryMessenger: messenger
    )
    self.channel = channel

    let model = LGKSearchModel()
    model.onPressed = { index in
      channel.invokeMethod("pressed", arguments: ["index": index])
    }
    model.onOpen = { channel.invokeMethod("open", arguments: nil) }
    model.onClose = { channel.invokeMethod("close", arguments: nil) }
    self.model = model

    let host = UIHostingController(rootView: LGKSearchGroupView(model: model))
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
    if let rtl = (dict["rtl"] as? NSNumber)?.boolValue { model.rtl = rtl }
    if let v = (dict["height"] as? NSNumber)?.doubleValue { model.height = CGFloat(v) }
    if let v = (dict["itemWidth"] as? NSNumber)?.doubleValue { model.itemWidth = CGFloat(v) }
    if let v = (dict["itemSpacing"] as? NSNumber)?.doubleValue { model.itemSpacing = CGFloat(v) }
    if let v = (dict["gap"] as? NSNumber)?.doubleValue { model.gap = CGFloat(v) }
    if let v = (dict["iconSize"] as? NSNumber)?.doubleValue { model.iconSize = CGFloat(v) }
    if let v = (dict["outset"] as? NSNumber)?.doubleValue { model.outset = CGFloat(v) }
    if let v = dict["searchSymbol"] as? String { model.searchSymbol = v }
    if let v = dict["searchLabel"] as? String { model.searchLabel = v }
    if let v = dict["closeLabel"] as? String { model.closeLabel = v }
    model.iconColor = lgkColor(dict["iconColor"])
    model.fieldIconColor = lgkColor(dict["fieldIconColor"])

    let items = lgkParseItems(dict["items"] as? [[String: Any]] ?? [])
    let expanded = (dict["expanded"] as? NSNumber)?.boolValue ?? false
    if !applied {
      // The first state is drawn as is, without a morph.
      model.items = items
      model.expanded = expanded
      applied = true
      return
    }
    // Buttons that come and go, and opening or closing from Dart, morph.
    withAnimation(LGKSearchGroupView.morph) {
      model.items = items
      if expanded != model.expanded { model.expanded = expanded }
    }
  }
}

/// Before iOS 26 Flutter draws the fallback, so this view is never shown;
/// it only answers the channel so Dart calls don't throw.
final class LGKEmptySearchPlatformView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let channel: FlutterMethodChannel

  init(frame: CGRect, viewId: Int64, messenger: FlutterBinaryMessenger) {
    self.container = UIView(frame: frame)
    self.channel = FlutterMethodChannel(
      name: "liquid_glass_kit/search_group_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()
    channel.setMethodCallHandler { _, result in result(nil) }
  }

  func view() -> UIView {
    return container
  }
}

final class LGKSearchGroupFactory: NSObject, FlutterPlatformViewFactory {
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
      return LGKSearchGroupPlatformView(frame: frame, viewId: viewId, args: args, messenger: messenger)
    }
    return LGKEmptySearchPlatformView(frame: frame, viewId: viewId, messenger: messenger)
  }
}
