//
//  LayoutPage.swift
//  BlissCatalog
//
//  The "Layout & People" page.
//

import AppKit
import BlissUI
import SwiftUI

struct LayoutPage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xl) {
            AvatarDemo()
            AvatarStackDemo()
            PersonRowDemo()
            KanbanDemo()
            InfiniteCanvasDemo()
            ResizableSplitDemo()
            BreadcrumbsDemo()
            InspectorSplitDemo()
            CodeFieldDemo()
            CodeBlockDemo()
        }
    }
}

private enum LayoutSamples {
    static let people = [
        "Ada Lovelace", "Grace Hopper", "Alan Turing", "Katherine Johnson", "Edsger Dijkstra",
        "Barbara Liskov", "Donald Knuth", "山田太郎", "Анна Каренина", "김민준",
    ]

    /// A stand-in photo: a soft two-tone gradient with a figure, so the page
    /// shows a picture in an avatar without shipping one.
    static let photo = Image(nsImage: NSImage(size: NSSize(width: 80, height: 80), flipped: false) { rect in
        NSGradient(colors: [NSColor(srgbRed: 0.96, green: 0.62, blue: 0.42, alpha: 1), NSColor(srgbRed: 0.45, green: 0.36, blue: 0.78, alpha: 1)])?
            .draw(in: rect, angle: -45)
        NSColor.white.withAlphaComponent(0.85).setFill()
        NSBezierPath(ovalIn: NSRect(x: 28, y: 40, width: 24, height: 24)).fill()
        NSBezierPath(ovalIn: NSRect(x: 14, y: -6, width: 52, height: 40)).fill()
        return true
    })
}

// MARK: - Person row

private struct PersonRowDemo: View {
    var body: some View {
        DemoBlock(title: "Person row") {
            RoundedSection(divided: true) {
                PersonRow(name: "Ada Lovelace", detail: "ada@example.com", status: .online) {
                    Badge("Owner").badgeStyle(.primary).badgeSize(.small)
                }
                PersonRow(name: "Grace Hopper", detail: "Reviewer", status: .away)
                PersonRow(name: "Alan Turing", detail: "Invited") {
                    Button("Resend") {}.buttonStyle(SecondaryButtonStyle(compact: true))
                }
                PersonRow(name: "Barbara Liskov", detail: "Photo, rounded", image: LayoutSamples.photo, shape: .rounded, status: .online)
                PersonRow(name: "Design Team", detail: "Large", size: .large, shape: .rounded)
            }
            .frame(maxWidth: 480)
        }
    }
}

// MARK: - Code block

private struct CodeBlockDemo: View {
    var body: some View {
        DemoBlock(title: "Code block") {
            Text("Read-only code in the editor's colors; long lines scroll sideways. Select to copy a piece, or use the button for the whole snippet.")
                .font(Typography.bodySmall)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            CodeBlock(CatalogMarkdown.shellSnippet, highlighter: .shell, showsLineNumbers: true)
                .frame(maxWidth: 560)
            Text("A titled block that wraps long lines, with the second line highlighted.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeBlock(CatalogMarkdown.shellSnippet + "\nswift run BlissCatalog -gallery /tmp/shots -bliss.colorScheme Dark -bliss.theme system -galleryArea core", highlighter: .shell, showsLineNumbers: true, wraps: true, title: "Terminal", highlightedLines: [2])
                .frame(maxWidth: 560)
        }
    }
}

// MARK: - Resizable split

// MARK: - Infinite canvas

/// A screen on the canvas demo: a stand-in page drawn at its canvas size.
struct CatalogCanvasScreen: Identifiable {
    let id: Int
    let title: String
    var rect: CGRect
    let tint: Color

    static var samples: [CatalogCanvasScreen] {
        [
            CatalogCanvasScreen(id: 1, title: "Home", rect: CGRect(x: 0, y: 0, width: 720, height: 480), tint: Info.info500),
            CatalogCanvasScreen(id: 2, title: "Pricing", rect: CGRect(x: 840, y: 0, width: 720, height: 480), tint: Success.success500),
            CatalogCanvasScreen(id: 3, title: "Checkout", rect: CGRect(x: 0, y: 620, width: 720, height: 480), tint: Warning.warning500),
            CatalogCanvasScreen(id: 4, title: "Receipt", rect: CGRect(x: 840, y: 620, width: 360, height: 560), tint: Purple.purple400),
        ]
    }

    static func bounds(of screens: [CatalogCanvasScreen]) -> CGRect {
        screens.dropFirst().reduce(screens.first?.rect ?? .zero) { $0.union($1.rect) }
    }
}

/// A card on the canvas: a stand-in page laid out at its canvas size, then scaled to
/// the zoom, the way a design tool draws a frame.
struct CatalogCanvasCard: View {
    let screen: CatalogCanvasScreen
    let scale: CGFloat
    var isSelected = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xl) {
            HStack(spacing: Spacing.md) {
                RoundedRectangle(cornerRadius: Sizing.radiusMedium).fill(screen.tint).frame(width: 36, height: 36)
                Text(verbatim: screen.title).font(Typography.displaySmall)
                Spacer()
            }
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: Sizing.radiusMedium).fill(Color.restingFill).frame(height: 72)
            }
        }
        .padding(Spacing.xxl)
        .frame(width: screen.rect.width, height: screen.rect.height, alignment: .topLeading)
        .scaleEffect(scale, anchor: .topLeading)
        .frame(width: screen.rect.width * scale, height: screen.rect.height * scale, alignment: .topLeading)
        .background(Color.controlBackground)
        .clipShape(.rect(cornerRadius: Sizing.radiusLarge))
        .overlay {
            RoundedRectangle(cornerRadius: Sizing.radiusLarge)
                .strokeBorder(isSelected ? Color.accent : Color.menuBorder, lineWidth: isSelected ? 2 : 1)
        }
    }
}

private struct InfiniteCanvasDemo: View {
    @State private var screens = CatalogCanvasScreen.samples
    @State private var viewport = CanvasViewport(offset: CGSize(width: 48, height: 56), scale: 0.3)
    @State private var viewportSize = CGSize.zero
    @State private var selectedID: Int?
    @State private var drag: (id: Int, offset: CGSize)?

    var body: some View {
        DemoBlock(title: "Infinite canvas") {
            Text("Scroll with two fingers to pan; pinch or ⌘-scroll to zoom around the pointer. Drag a card to move it, click empty canvas to deselect, and click the zoom level for Zoom to fit.")
                .font(Typography.bodySmall)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            InfiniteCanvas(viewport: $viewport) {
                ForEach(screens) { screen in
                    let rect = displayedRect(screen)
                    CatalogCanvasCard(screen: screen, scale: viewport.scale, isSelected: selectedID == screen.id)
                        .onTapGesture { selectedID = screen.id }
                        .gesture(moveGesture(screen))
                        .canvasFrame(rect)
                    Text(verbatim: screen.title)
                        .font(Typography.captionSmall)
                        .foregroundStyle(selectedID == screen.id ? Color.accentText : Color.secondary)
                        .padding(.bottom, Spacing.xxs)
                        .canvasPosition(rect.origin, anchor: .bottomLeading)
                }
            } background: { viewport in
                CanvasDotGrid(viewport: viewport)
                    .overlay {
                        Color.clear.contentShape(.rect).onTapGesture { selectedID = nil }
                    }
            }
            .onGeometryChange(for: CGSize.self) { $0.size } action: { viewportSize = $0 }
            .overlay(alignment: .bottomLeading) {
                CanvasZoomControl(viewport: $viewport, viewportSize: viewportSize, contentBounds: CatalogCanvasScreen.bounds(of: screens),
                                  showsFitButton: true)
                    .padding(Spacing.md)
            }
            .frame(height: 360)
            .clipShape(RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous)
                    .strokeBorder(Color.menuBorder, lineWidth: 1)
            }
        }
    }

    private func displayedRect(_ screen: CatalogCanvasScreen) -> CGRect {
        guard let drag, drag.id == screen.id else { return screen.rect }
        return screen.rect.offsetBy(dx: drag.offset.width, dy: drag.offset.height)
    }

    /// Drags in canvas units, so the card stays under the pointer at any zoom; the move
    /// commits on release.
    private func moveGesture(_ screen: CatalogCanvasScreen) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .infiniteCanvas)
            .onChanged { value in
                selectedID = screen.id
                drag = (screen.id, CGSize(width: value.translation.width / viewport.scale, height: value.translation.height / viewport.scale))
            }
            .onEnded { _ in
                if let drag, let index = screens.firstIndex(where: { $0.id == drag.id }) {
                    screens[index].rect = screens[index].rect.offsetBy(dx: drag.offset.width, dy: drag.offset.height)
                }
                drag = nil
            }
    }
}

private struct ResizableSplitDemo: View {
    @State private var splitWidth: CGFloat = 220
    @State private var splitDestination = CatalogDestination.today
    @State private var splitIsCollapsed = false

    var body: some View {
        DemoBlock(title: "Resizable split") {
            Text("Drag the divider, double-click it to reset, or Tab to it and press ← / → (⇧ for ten times the step; Home / End jump). The width persists under a key.")
                .font(Typography.bodySmall)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(splitIsCollapsed ? "Show Sidebar" : "Hide Sidebar") { splitIsCollapsed.toggle() }
                .buttonStyle(SecondaryButtonStyle(compact: true))
            ResizableSplit(width: $splitWidth, in: 160...320, persistenceKey: "blissCatalog.splitWidth", isCollapsed: $splitIsCollapsed) {
                Sidebar(selection: $splitDestination) {
                    SidebarSection {
                        SidebarRow("Inbox", icon: "tray", value: CatalogDestination.inbox, count: 4)
                        SidebarRow("Today", icon: "sun.max", value: CatalogDestination.today)
                        SidebarRow("Projects", icon: "folder", value: CatalogDestination.projects)
                    }
                }
                .background(Color.appShell)
            } trailing: {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(verbatim: splitIsCollapsed ? "Collapsed — drag past the minimum collapses it too" : "\(Int(splitWidth)) pt")
                        .font(Typography.captionSmall)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.contentAreaBackground)
            }
            .frame(height: 260)
            .clipShape(RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous)
                    .strokeBorder(Color.menuBorder, lineWidth: 1)
            }
        }
    }
}

// MARK: - Kanban board

/// A task card for the kanban demo.
private struct CatalogKanbanTask: Identifiable {
    let id: Int
    let title: String
    let tag: String
    let assignee: String
}

private struct KanbanDemo: View {
    @State private var board: [KanbanColumn<CatalogKanbanTask>] = [
        KanbanColumn(id: "todo", title: "To do", cards: [
            CatalogKanbanTask(id: 1, title: "Write the release notes", tag: "Docs", assignee: "Ada Lovelace"),
            CatalogKanbanTask(id: 2, title: "Audit focus rings", tag: "A11y", assignee: "Grace Hopper"),
            CatalogKanbanTask(id: 3, title: "Tune the sheet spring", tag: "Motion", assignee: "Alan Turing"),
        ], color: Grey.grey500),
        KanbanColumn(id: "doing", title: "In progress", cards: [
            CatalogKanbanTask(id: 4, title: "Ship the Low Glare theme", tag: "Themes", assignee: "Katherine Johnson"),
        ], color: Warning.warning500, limit: 2),
        KanbanColumn(id: "done", title: "Done", cards: [
            CatalogKanbanTask(id: 5, title: "Polish the onboarding card", tag: "Design", assignee: "Ada Lovelace"),
        ], color: Success.success500),
    ]
    @State private var lastMove = ""

    var body: some View {
        DemoBlock(title: "Kanban board") {
            Text("Drag a card within its column or into another; the rest slide to make room. Tab to a card and press ⌥ with an arrow to move it. In progress takes two cards at most; nothing moves back out of Done; click a card to open it.")
                .font(Typography.bodySmall)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            KanbanBoard(columns: $board, columnWidth: 240, onMove: { task, from, to in
                lastMove = "\(task.title): \(from) → \(to)"
            }, onOpen: { task in
                ToastService.shared.showInfo(title: "Opened", message: task.title)
            }, canMove: { _, from, _ in
                from != "done"
            }) { task in
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(verbatim: task.title)
                        .font(Typography.bodySmall)
                    HStack(spacing: Spacing.sm) {
                        Badge(.verbatim(task.tag)).badgeStyle(.secondary).badgeSize(.small)
                        Spacer(minLength: 0)
                        Avatar(name: task.assignee, size: .small)
                    }
                }
            } columnFooter: { column in
                Button {
                    addCard(to: column)
                } label: {
                    Label { Text("Add card") } icon: { Image(systemName: "plus") }
                }
                .buttonStyle(GhostButtonStyle(compact: true))
            }
            .frame(height: 360)
            if !lastMove.isEmpty {
                Text(verbatim: lastMove)
                    .font(Typography.captionSmall)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func addCard(to column: KanbanColumn<CatalogKanbanTask>) {
        let nextID = (board.flatMap(\.cards).map(\.id).max() ?? 0) + 1
        guard let index = board.firstIndex(where: { $0.id == column.id }) else { return }
        board[index].cards.append(CatalogKanbanTask(id: nextID, title: "New card \(nextID)", tag: "Todo", assignee: "Ada Lovelace"))
    }
}

// MARK: - Avatar

private struct AvatarDemo: View {
    private enum StatusOption: String, CaseIterable {
        case none = "None", online = "Online", away = "Away", busy = "Busy", offline = "Offline"

        var status: AvatarStatus? {
            switch self {
            case .none: nil
            case .online: .online
            case .away: .away
            case .busy: .busy
            case .offline: .offline
            }
        }
    }

    @State private var name = "Ada Lovelace"
    @State private var size: AvatarSize = .large
    @State private var shape: AvatarShape = .circle
    @State private var status: StatusOption = .online

    var body: some View {
        DemoBlock(title: "Avatar") {
            HStack(alignment: .center, spacing: Spacing.xl) {
                Avatar(name: name, size: size, shape: shape, status: status.status)
                    .frame(width: AvatarSize.large.diameter, height: AvatarSize.large.diameter)
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    TextField("Name", text: $name).textFieldStyle(.largePadded)
                    HStack(spacing: Spacing.sm) {
                        SegmentedPills(options: AvatarSize.allCases, selection: $size, style: .compact, title: { size in
                            switch size {
                            case .small: "Small"
                            case .medium: "Medium"
                            case .large: "Large"
                            case .xlarge: "XL"
                            }
                        })
                        SegmentedPills(options: [AvatarShape.circle, .rounded], selection: $shape, style: .compact, title: { $0 == .circle ? "Circle" : "Rounded" })
                    }
                    SegmentedPills(options: StatusOption.allCases, selection: $status, style: .compact, title: { $0.rawValue })
                }
                .frame(maxWidth: 420)
            }
            Text("Initials and color come from the name — type one in any script. The same name always gets the same color.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: Spacing.sm) {
                ForEach(LayoutSamples.people, id: \.self) { person in
                    Avatar(name: person, size: size, shape: shape)
                }
            }
            Text("A symbol in place of initials, a brand tint, a photo with a hairline, and the extra-large size.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: Spacing.md) {
                Avatar(name: "Bliss Bot", size: .large, tint: Color.accent, symbol: "sparkles")
                Avatar(name: "Design Team", size: .large, shape: .rounded, tint: Purple.purple400, symbol: "paintpalette")
                Avatar(name: "Barbara Liskov", image: LayoutSamples.photo, size: .large, status: .online, showsBorder: true)
                Avatar(name: "Ada Lovelace", size: .xlarge, status: .busy)
            }
        }
    }
}

// MARK: - Avatar stack

private struct AvatarStackDemo: View {
    @State private var count = 7
    @State private var limit = 4

    var body: some View {
        DemoBlock(title: "Avatar stack") {
            HStack(spacing: Spacing.xl) {
                AvatarStack(names: Array(LayoutSamples.people.prefix(count)), limit: limit, size: .small)
                AvatarStack(names: Array(LayoutSamples.people.prefix(count)), limit: limit)
                AvatarStack(names: Array(LayoutSamples.people.prefix(count)), limit: limit, size: .large)
                AvatarStack(
                    Array(LayoutSamples.people.prefix(count)),
                    name: { $0 },
                    status: { $0.hasPrefix("A") || $0.hasPrefix("G") ? .online : nil },
                    limit: limit,
                    onOverflowSelect: { ToastService.shared.showInfo(title: "Members", message: "\(count) people") }
                )
            }
            HStack(spacing: Spacing.sm) {
                Text("People").font(Typography.caption).foregroundStyle(.secondary)
                SegmentedPills(options: [1, 3, 5, 7, 10], selection: $count, style: .compact, title: { "\($0)" })
                Text("Show up to").font(Typography.caption).foregroundStyle(.secondary)
                SegmentedPills(options: [2, 3, 4, 6], selection: $limit, style: .compact, title: { "\($0)" })
            }
            Text("Hover a stack for everyone's names.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Breadcrumbs

private struct BreadcrumbsDemo: View {
    private static let fullPath = ["Projects", "BlissUI", "Sources", "BlissUI", "Components", "Layout", "Breadcrumbs.swift"]

    @State private var depth = fullPath.count
    @State private var isNarrow = true

    private var path: [String] { Array(Self.fullPath.prefix(depth)) }

    var body: some View {
        DemoBlock(title: "Breadcrumbs") {
            Breadcrumbs(path, title: { $0 }, systemImage: { $0.hasSuffix(".swift") ? "swift" : "folder" }) { segment in
                if let index = path.firstIndex(of: segment) { depth = index + 1 }
            }
            .frame(maxWidth: isNarrow ? 360 : .infinity, alignment: .leading)
            .padding(.vertical, Spacing.xs)
            .animation(Animations.pane, value: isNarrow)
            HStack(spacing: Spacing.sm) {
                SegmentedPills(options: [true, false], selection: $isNarrow, style: .compact, title: { $0 ? "Narrow" : "Wide" })
                Button("Reset path") { depth = Self.fullPath.count }
                    .buttonStyle(SecondaryButtonStyle(compact: true))
                    .disabled(depth == Self.fullPath.count)
            }
            Text("Click a segment to go back to it. Segments that don't fit fold into the … menu.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            Breadcrumbs(Self.fullPath, title: { $0 }, separator: .slash, maximumSegments: 3) { _ in }
            Text("Slashes, and never more than three segments.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Inspector split

private struct InspectorSplitDemo: View {
    @State private var showsInspector = true
    @State private var pinsInspector = true

    var body: some View {
        DemoBlock(title: "Inspector split") {
            VStack(spacing: 0) {
                HStack(spacing: Spacing.sm) {
                    Text("Q3 Planning")
                        .font(Typography.bodySmallSemibold)
                    Spacer()
                    Button { pinsInspector.toggle() } label: {
                        Image(systemName: pinsInspector ? "pin.fill" : "pin")
                    }
                    .buttonStyle(ToolbarIconButtonStyle(isActive: pinsInspector))
                    .accessibilityLabel(Text(pinsInspector ? "Unpin inspector" : "Pin inspector"))
                    .tooltip(pinsInspector ? "Unpin inspector" : "Pin inspector", position: .below)
                    Button { showsInspector.toggle() } label: {
                        Image(systemName: "sidebar.right")
                    }
                    .buttonStyle(ToolbarIconButtonStyle(isActive: showsInspector))
                    .accessibilityLabel(Text(showsInspector ? "Hide inspector" : "Show inspector"))
                    .tooltip(showsInspector ? "Hide inspector" : "Show inspector", position: .below)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                Divider()
                InspectorSplit(
                    isPresented: $showsInspector,
                    isPinned: $pinsInspector,
                    idealWidth: 260,
                    minWidth: 200,
                    maxWidth: 420,
                    widthStorageKey: "blissCatalog.inspectorWidth"
                ) {
                    InspectorDemoDocument()
                } inspector: {
                    InspectorDemoDetails()
                }
            }
            .frame(height: 320)
            .background(Color.contentAreaBackground)
            .clipShape(RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Sizing.radiusLarge, style: .continuous)
                    .strokeBorder(Color.menuBorder, lineWidth: 1)
            }
            Text("Drag the inspector's edge to resize it (the width is kept). Pinned, the document makes room; unpinned, the inspector is a drawer — click the dim or press Esc to close it.")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct InspectorDemoDocument: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Goals for the quarter")
                .font(Typography.headingSmall)
            Text("Ship the theme picker, finish the accessibility audit, and cut the 1.0 release. Each goal has an owner and a date in the inspector.")
                .font(Typography.bodySmall)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(["Theme picker", "Accessibility audit", "1.0 release"], id: \.self) { goal in
                HStack(spacing: Spacing.sm) {
                    Image(systemName: "circle")
                        .foregroundStyle(.tertiary)
                    Text(goal)
                        .font(Typography.bodySmall)
                    Spacer()
                }
                .rowHover()
            }
            Spacer()
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct InspectorDemoDetails: View {
    @State private var notifies = true

    var body: some View {
        ScrollViewWithThinIndicator {
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Details")
                    .font(Typography.bodySmallSemibold)
                HStack(spacing: Spacing.sm) {
                    Avatar(name: "Grace Hopper", size: .small, status: .online)
                        .accessibilityHidden(true)
                    Text(verbatim: "Grace Hopper")
                        .font(Typography.bodySmall)
                }
                DetailRow(label: "Due", value: "Sep 30")
                DetailRow(label: "Status", value: "On track")
                Toggle("Notify me", isOn: $notifies)
                    .toggleStyle(.flatSwitch(showsLabel: true))
                AvatarStack(names: Array(LayoutSamples.people.prefix(6)), size: .small)
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Code field

private struct CodeFieldDemo: View {
    @State private var command = "cd {path} && composer install --no-dev"
    @State private var workflow = """
    # Runs on every push to main
    name: CI
    on:
      push:
        branches: [main]
    jobs:
      build:
        runs-on: macos-15
        timeout-minutes: 30
        steps:
          - uses: actions/checkout@v4
          - name: Test
            run: swift test --parallel
            continue-on-error: false
    """
    @State private var query = "SELECT name, email FROM users WHERE id = 42 -- the owner"

    var body: some View {
        DemoBlock(title: "Code field") {
            Text("Shell")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeField(text: $command, highlighter: .shell, prompt: "composer create-project…")
                .onSubmit {
                    ToastService.shared.showInfo(title: "Run", message: command)
                }
            Text("Compact, with a Run button in its trailing slot")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeField(text: $command, highlighter: .shell, compact: true) {
                Button("Run") { ToastService.shared.showInfo(title: "Run", message: command) }
                    .buttonStyle(GhostButtonStyle(compact: true))
            }
            Text("YAML, with line numbers")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeField(text: $workflow, highlighter: .yaml, prompt: "name: Workflow", layout: .editor(height: 200), font: Typography.codeSmall, showsLineNumbers: true)
            Text("A rule-based highlighter (SQL) — apps add their own languages")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeField(text: $query, highlighter: .catalogSQL)
            Text("Read-only")
                .font(Typography.caption)
                .foregroundStyle(.secondary)
            CodeField(code: "git clone \"https://github.com/user/repo\" {path}  # then open it", highlighter: .shell)
        }
    }
}

extension CodeHighlighter {
    /// A small SQL highlighter built from rules — what an app would add.
    static let catalogSQL = CodeHighlighter(rules: [
        CodeHighlightRule(#"--[^\n]*"#, kind: .comment),
        CodeHighlightRule(#"'[^']*'"#, kind: .string),
        CodeHighlightRule(#"(?i)\b(select|from|where|join|on|and|or|order by|group by|limit|insert|into|values|update|set|delete)\b"#, kind: .keyword),
        CodeHighlightRule(#"\b\d+(\.\d+)?\b"#, kind: .number),
        CodeHighlightRule(#"[=<>!]+|,"#, kind: .operator),
    ])
}

/// Sample text for the code block and markdown demos and pictures.
enum CatalogMarkdown {
    static let shellSnippet = """
    # Build and test
    swift build --build-tests
    swift test --filter BlissUIPublicAPITests
    """

    static let releaseNotes = """
    ## What changed

    The **Low Glare** theme ships this week. Read the [design notes](https://example.com/notes) before you change a `token`.

    - Status marks hold 7:1 on both surfaces
      - The light ramp's `*50` steps are near-full saturation
    - Badges fill with a wash of their tint

    > A theme's accent is its default; a pick is kept per theme.

    ```sh
    swift build --build-tests && swift test
    ```
    """
}
