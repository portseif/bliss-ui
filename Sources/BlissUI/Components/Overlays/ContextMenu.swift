//
//  ContextMenu.swift
//  BlissUI
//
//  `.blissContextMenu { rows }` — the right-click menu. It opens the same popup
//  every other menu uses (`PopupMenuService`), so it matches them instead of
//  the native `.contextMenu`: right-click or control-click opens it at the
//  pointer, ⌃Return / ⇧F10 open it under the view's leading edge while
//  something in the view has focus, the arrow keys walk its rows, and a picked
//  row closes it. Rows are `QuickActionMenuItem`s, submenus are
//  `QuickActionFlyoutRow`s, and `MenuDivider` separates groups.
//

import SwiftUI

// MARK: - Modifier

private struct BlissContextMenuModifier<MenuContent: View>: ViewModifier {
    let isEnabled: Bool
    let showIcons: Bool
    let menuContent: () -> MenuContent

    @ViewBuilder
    func body(content: Content) -> some View {
        if isEnabled {
            content.onSecondaryClick { point in
                PopupMenuService.shared.show(at: point) {
                    VStack(alignment: .leading, spacing: Spacing.hairline) {
                        menuContent()
                    }
                    .padding(Spacing.menuPadding)
                    .environment(\.showsMenuIcons, showIcons)
                }
            }
        } else {
            content
        }
    }
}

extension View {
    /// A right-click menu of `QuickActionMenuItem` rows (with
    /// `QuickActionFlyoutRow` submenus and `MenuDivider`s between groups), in
    /// place of the native `.contextMenu`. Right-click, control-click, ⌃Return
    /// or ⇧F10 open it; a picked row closes it.
    ///
    /// ```swift
    /// row.blissContextMenu {
    ///     QuickActionMenuItem(title: "Rename", icon: "pencil") { rename() }
    ///     MenuDivider()
    ///     QuickActionMenuItem(title: "Delete", icon: "trash", isDestructive: true) { delete() }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - isEnabled: Off while the row has no actions (loading, read-only):
    ///     a right-click then does nothing.
    ///   - showIcons: Whether the rows and their submenus draw their icons.
    ///   - content: The rows.
    public func blissContextMenu<Content: View>(isEnabled: Bool = true, showIcons: Bool = true, @ViewBuilder _ content: @escaping () -> Content) -> some View {
        modifier(BlissContextMenuModifier(isEnabled: isEnabled, showIcons: showIcons, menuContent: content))
    }
}

// MARK: - Divider

/// The hairline between groups of menu rows, spaced for a menu.
public struct MenuDivider: View {
    public init() {}

    public var body: some View {
        Color.menuBorder
            .frame(height: 1)
            .padding(.vertical, Spacing.xxs)
            .padding(.horizontal, Spacing.xxs)
    }
}

// MARK: - Section header

/// A small heading over a group of menu rows ("Open with", the item's name):
/// tiny capitals in the secondary tone, in line with the rows' icons, or with
/// their titles in a menu without icons.
public struct MenuSectionHeader: View {
    private let title: LocalizedStringKey
    private let topInset: CGFloat
    @Environment(\.showsMenuIcons) private var showsMenuIcons

    /// - Parameter title: Looked up in your app's strings like `Text("…")`;
    ///   pass `.verbatim(name)` for a name that isn't.
    public init(_ title: LocalizedStringKey) {
        self.init(title, topInset: Spacing.sm)
    }

    /// A heading with less over it: a `MenuSection`'s, whose menu has its own
    /// inset above.
    init(_ title: LocalizedStringKey, topInset: CGFloat) {
        self.title = title
        self.topInset = topInset
    }

    public var body: some View {
        Text(title)
            .font(Typography.labelTinySemibold)
            .textCase(.uppercase)
            .tracking(MenuSectionMetrics.headerTracking)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .padding(.horizontal, showsMenuIcons ? MenuSectionMetrics.headerInset : MenuRowMetrics.horizontalPadding)
            .padding(.top, topInset)
            .padding(.bottom, Spacing.hairline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Section

enum MenuSectionMetrics {
    /// The heading's letter spacing: tiny capitals need a little room to read.
    static let headerTracking: CGFloat = 0.3
    /// Where the heading starts: at the rows' icons, which are narrower than
    /// the slot they're centered in.
    static let headerInset: CGFloat = Spacing.md
    /// The group's panel: a step darker than the menu around it.
    static func groupFill(_ scheme: ColorScheme) -> Color {
        Color.black.opacity(scheme == .dark ? 0.25 : 0.025)
    }
}

/// A group of menu rows under a heading, held together in a panel a step darker
/// than the menu: a project switcher's Recent projects, a model picker's
/// providers. The rows run from side to side of it, so they line up with rows
/// outside it. Stack sections with `Spacing.xs` between them. Content that
/// isn't a row brings its own padding.
///
/// ```swift
/// MenuSection("Recent") {
///     QuickActionMenuItem(title: "Bakery", icon: "storefront", isChecked: true) {}
///     QuickActionMenuItem(title: "Observatory", icon: "sparkles") {}
/// }
/// ```
public struct MenuSection<Content: View>: View {
    private let title: LocalizedStringKey
    private let content: Content

    @Environment(\.colorScheme) private var colorScheme

    /// - Parameters:
    ///   - title: The heading, looked up in your app's strings.
    ///   - content: The group's rows.
    public init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Sizing.radiusMedium, style: .continuous)
        VStack(alignment: .leading, spacing: Spacing.hairline) {
            MenuSectionHeader(title, topInset: Spacing.hairline)
            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .environment(\.isInMenuSection, true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(MenuSectionMetrics.groupFill(colorScheme))
            // The first and last rows' fills follow the panel's corners.
            .clipShape(shape)
            .overlay { shape.strokeBorder(Color.menuBorder, lineWidth: 1).allowsHitTesting(false) }
        }
    }
}

// MARK: - Preview

#Preview("Right-click menu", traits: .fixedLayout(width: 320, height: 160)) {
    Text("Right-click here")
        .font(Typography.bodySmall)
        .frame(maxWidth: .infinity, minHeight: 80)
        .background {
            RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous)
                .strokeBorder(Color.menuBorder, style: StrokeStyle(lineWidth: 1, dash: [4]))
        }
        .blissContextMenu {
            MenuSectionHeader("Document")
            QuickActionMenuItem(title: "Rename", icon: "pencil") {}
            QuickActionMenuItem(title: "Duplicate", icon: "plus.square.on.square") {}
            MenuDivider()
            QuickActionMenuItem(title: "Delete", icon: "trash", isDestructive: true) {}
        }
        .padding(Spacing.xl)
}

#Preview("Menu sections", traits: .fixedLayout(width: 280, height: 300)) {
    VStack(alignment: .leading, spacing: Spacing.xs) {
        MenuSection("Recent") {
            QuickActionMenuItem(title: "Neighborhood Bakery", icon: "storefront", isFocused: true, isChecked: true) {}
            QuickActionMenuItem(title: "Northlight Observatory", icon: "sparkles", isChecked: false) {}
        }
        MenuSection("Project") {
            QuickActionMenuItem(title: "Rename", icon: "pencil", shortcut: "⌘R") {}
            QuickActionMenuItem(title: "Show in Finder", icon: "folder", detail: "No files yet") {}
        }
        QuickActionMenuItem(title: "New Project", icon: "plus", shortcut: "⌘N") {}
    }
    .padding(Spacing.menuPadding)
    .background(Color.controlBackground)
}
