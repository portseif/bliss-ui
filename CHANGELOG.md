# Changelog

All notable changes to BlissUI. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.7.13] — 2026-12-26

Menu shortcuts lose their key caps, and a submenu opened with the keyboard starts on its first row.

### Changed

- A menu row's shortcut is plain text, a size smaller than the title and quieter. It was a key cap. This goes for `QuickActionMenuItem`'s `shortcut:` and `DisplayRadioRow`'s `keyHint:`; tooltips, search fields and the command palette keep their caps.

### Fixed

- A submenu opened with the keyboard starts on its first row. The highlight went on before the rows had their places, so it could land on any of them, and Return would run that one.

## [2.7.12] — 2026-12-26

A sheet title on its own lines up with its icon.

### Fixed

- A `SheetHeader` with an icon and no subtitle centers its title on the icon. The title sat about 6pt high.

## [2.7.11] — 2026-12-26

Submenus stay beside their row and close when they should, and any menu can leave out its icons.

### Added

- `showIcons:` on `.blissContextMenu` and `.floatingMenu`. Pass `false` and the menu's rows and their submenus leave out their icons, and the titles move into their place. `QuickActionMenuItem` and `QuickActionFlyoutRow` take it too, for one row.

### Fixed

- A `QuickActionFlyoutRow`'s submenu stays beside its row. Near the bottom of the screen it opened above the row, and near the right edge it covered the menu it came from. It now moves up to fit, and opens on the left when there's no room on the right. Any `.floatingMenu` at `.afterTrailing` does the same.
- A click outside a menu with a submenu open closes both. It sometimes closed only the submenu, and a click on another row of the menu could do nothing.
- Clicking a `QuickActionFlyoutRow` leaves its submenu open. The submenu disappeared, and hovering the row didn't bring it back.
- With a submenu open, Escape always closes that first. Now and then it closed the whole menu.
- The first row of a submenu is level with the row that opened it. It sat 2pt low.

## [2.7.10] — 2026-12-25

Every window gets its saved frame back, and toasts and sheets work in a window that's opened again.

### Fixed

- `.persistsWindowFrame()` restores and saves the frame of every window. It looked for the window once, and now and then that was before the view was in it, so that window opened at its default size and its frame was never saved.
- A `Window` scene that is closed and opened again goes on saving its frame. It stopped the first time it closed.
- A window that is moved or resized during an appearance change stays where it was put. The rebuilt content could move it back to its saved frame.
- `.globalToast()` and `.appSheetHost()` work in a `Window` scene that is opened again. Its toasts could show in another window, and right-click menus opened behind its sheet.
- `.onWindow` runs as soon as the view is in its window. It could miss a new window in the same way, until something updated the view.
- The section list of a `SettingsScrollView` always scrolls its form. In a window that was missed, clicking a section or scrolling over the list did nothing.

## [2.7.9] — 2026-12-24

Menu sections whose rows fill their panel, and text views that keep their own undo.

### Changed

- `MenuSection`'s rows run from side to side of its panel, so their icons and titles line up with rows outside it. They sat 3pt further in. A hovered row fills its whole width, and the keyboard ring sits inside it. Stack sections with `Spacing.xs`, where it was `Spacing.xxs`. Content that isn't a row now needs its own padding.
- `MenuSectionHeader` and `MenuSection`'s heading are 10pt medium capitals in the secondary tone, in line with the rows' icons, instead of 9pt widely spaced ones in the tertiary tone.
- `QuickActionMenuItem`'s `detail` is in the secondary tone, and its checkmark in the title's.

### Fixed

- `TextArea`, `MessageComposer` and `RichTextEditor` keep their own undo. Typing used to go on the window's undo stack, where it was mixed with the app's changes, and undoing it after the text view was gone crashed the app.

## [2.7.8] — 2026-12-24

Closing a window no longer crashes the app.

### Fixed

- Closing a window no longer crashes the app when its views update one last time as it's freed. The code that decides whether a window can be dragged kept a weak reference to it, which can't be made at that point.
- A window whose `isMovable` you've turned off stays that way. The sheet host turned it back on with every update, even with no sheet open.

## [2.7.7] — 2026-12-23

Settings' first section scrolls all the way to the top.

### Fixed

- Picking the first section of a `SettingsScrollView` scrolls all the way to the top in a window with a title bar. It stopped a title bar's height short, with the heading against the bar.

## [2.7.6] — 2026-12-23

A Zoom to fit button on the canvas's zoom control, and fitting that allows for a title bar.

### Added

- `CanvasZoomControl(showsFitButton: true)` has a Zoom to fit button after the +, as well as the one in its menu.
- `topInset` on `CanvasZoomControl` and `CanvasViewport.fit` is how much of the view's top a title bar covers, so content fits and zooms in what's below it.

## [2.7.5] — 2026-12-23

Even spacing over a menu section's heading, and composer text that lines up with the icons under it.

### Fixed

- `MenuSection`'s heading sits as far from the menu's top edge as from its side, where it had 14pt above it and 2pt below.
- `MessageComposer`'s text lines up with the icon in the bar's first button, where it started up to 10pt to the left of it, at the button's clear edge.

## [2.7.4] — 2026-12-22

A title bar that blurs what scrolls under it, and a composer that can drop its send button and take focus.

### Added

- `MessageComposer(showsSendButton: false)` leaves out the send button, for a composer that only sends from the keyboard.
- `MessageComposer(focusRequest:)` puts the caret in the message each time the number changes, so a shortcut can jump to the composer.
- `WindowTitleBar(background: .progressiveBlur)`, for a bar laid over content that scrolls under it: the content blurs away into the window's top edge, faint at first and strongest at the edge, with no tint. It reaches `Sizing.titleBarBlurFade` (24pt) below the bar. It's off by default. SwiftUI has no variable blur, so this one uses two private Core Animation classes, found by name; on a macOS without them the bar has no background.

## [2.7.3] — 2026-12-21

Pale custom accents fill darker in light mode, so switches and selection marks read on white.

### Changed

- In light mode a custom accent too pale to stand out on white (under 3:1, WCAG's floor for the parts of a control, like a neon green or a yellow) now fills in its `Color.accentText` tone: the same hue, darkened until it reads. Switch tracks, checkboxes, radio dots, selection dots and primary buttons take it, and `AccentHue.contrastForeground` turns white on it, so a switch's thumb is white instead of near-black on neon. Dark mode, accents that already stand out, near-white picks and theme accents are unchanged.

## [2.7.2] — 2026-12-06

A multi-select picker that fills its width and shows every chip.

### Added

- `MultiSelectPicker(fillsWidth:)` stretches the trigger to its container's width, like a field, and shows every chip, wrapping them onto more lines instead of folding the rest into "+N". The chevron stays on the first line.

## [2.7.1] — 2026-12-01

Right-click menus stay closed under an open sheet.

### Fixed

- A right-click menu (`.blissContextMenu`, `.onSecondaryClick`) no longer opens for a view behind an open app sheet. Its event monitor saw the whole window and only checked the view's bounds, so right-clicking inside a sheet opened the menu of whatever was under it. A view inside a sheet still gets its menu unless another sheet is stacked over it.

## [2.7.0] — 2026-12-01

Text that fades and loops where it doesn't fit, even edges on the zoom control, and cards that keep their content while they lift.

### Added

- `MarqueeText`, one line of text that fades out at its trailing edge when it doesn't fit, instead of ending in "…", and runs like a ticker while it's hovered (or while `isActive`, for a row that tracks its own hover): the line moves left with a second copy following a gap behind it, and loops until the pointer leaves. It takes the space a one-line `Text` would. Under Reduce Motion it only fades.

### Changed

- `QuickActionMenuItem`'s title is a `MarqueeText`: a title that doesn't fit fades out and loops while the row is pointed at or has the keys, instead of ending in "…". Titles that fit look the same.
- `CanvasZoomControl` keeps one 3pt (`Spacing.insetSpacing`) gap on every edge. Its card padded all four sides while the − and + buttons padded their own sides too, so the sides got 6pt and the top and bottom 3pt.
- `InfiniteCanvas`'s scroll and pinch monitor is a zero-size view told the canvas's size, so no AppKit view covers the canvas's content.
- `AppearanceSettings`' Advanced toggle is a ghost button.

### Fixed

- Changing a view's `.elevation` tier (a card lifting while it's dragged) no longer replaces the view underneath. Each tier was its own view structure, so switching reset the content's state, and an image loaded into `@State` went blank for a frame.

## [2.6.1] — 2026-12-01

A smaller zoom level and an evenly inset message composer.

### Added

- `MessageComposer(cornerRadius:)` replaces the box's corners. Inside a rounded card, pass the card's radius less the gap around the composer so the corners are concentric.

### Changed

- `CanvasZoomControl`'s zoom level is `labelMedium` (13pt), the size of the controls around it. It was `headingLarge` (20pt), which crowded the − and + buttons.
- `MessageComposer` keeps one 8pt (`Spacing.sm`) inset on every side: the first line of text, the attachment chips and the bar's buttons all sit that far from the box's edge. The text sat 12pt in from the side and 10pt from the top, and the bar 6pt from the bottom, so a text button at the start of the bar ("Model: Opus") started 4pt left of the text above it.

## [2.6.0] — 2026-12-01

An infinite canvas, an accent color for text, and sheets and toasts that stay in their own window.

### Added

- `InfiniteCanvas`, a board that pans and zooms without end. Two-finger scroll pans, and pinch or ⌘/⌃-scroll zooms around the pointer. Children go where `.canvasFrame(_:)` (a canvas rect that scales with the zoom) or `.canvasPosition(_:anchor:)` (a canvas point, at the child's own size) puts them. The viewport is a value the app keeps (`CanvasViewport`: pan, zoom around a point, fit a rect, convert between canvas and screen, test visibility), gestures on content stay the app's in the `.infiniteCanvas` coordinate space, and `background:` replaces the `CanvasDotGrid`. `CanvasZoomControl` is the "− 26% +" card with Zoom to fit, 50% and 100%.
- `Color.accentText`, the accent for text and glyphs drawn in it. In light mode a light accent (a pale green or yellow) is darkened, keeping its hue, until it reads at the theme's `minimumStatusContrast` on the content and window backgrounds. An accent that already reads, and every accent in dark mode, is unchanged.

### Fixed

- In an app with several windows, a sheet shows only in the window it was presented in. `.appSheetHost()` drew every sheet in the app, so opening one in Settings also covered every board window with it. Each host now draws the sheets presented under it; an `.appSheet` applied above the host goes to the key window (or the frontmost window with a host).
- Toasts land in one window too: the one the user is in when the toast appears (the key window, or the frontmost one with a `.globalToast()`). A toast whose window closes moves to the window the user is in. A single-window app sees no change.
- `InputField`'s glyph turns `Color.accentText` while focused instead of `Color.accent`, so a pale custom accent no longer fades into a light field. macOS's blue reads at 4.0:1 on white, so in light mode it takes a slightly deeper shade there.

## [2.5.0] — 2026-11-26

A tighter look for the controls, one corner style for all of them, and a hook for drawing the glyphs with an app's own icon set.

### Changed

- **Text buttons take a tighter look.** Labels are `labelSmall` (12pt) on 12pt side padding at both tiers (regular buttons were 18pt). `PrimaryButtonStyle` and `SecondaryButtonStyle(accent: true)` are the accent fill with `AccentHue.contrastForeground` text, no longer the neutral gray surface; Secondary's label is full-strength at rest. Solid fills (Primary, prominent Destructive) thin to 92% on hover instead of lifting, and a disabled text button dims as a whole to `Animations.disabledOpacity` instead of swapping in gray fills and text. Heights, corners, hairlines, focus rings and press scale are unchanged.
- **Sheet headers and confirmations.** `SheetHeader`'s title is `bodyLarge` (16pt, was `headingLarge`) over a `caption` subtitle, 8pt apart. `SheetCloseButton` is a 32pt rounded square, clear at rest with the row hover and a glyph that turns full-strength (was a 24pt circle on the resting fill); a regular header tucks it toward the card's corner. `ConfirmationSheet` puts the question and its detail beside a ✕, over Cancel and the action at the regular size; the ✕ takes Esc, which Cancel used to own.
- **Toasts.** A status pill leads with its words: an error or warning shows a plain filled glyph in its status color (a `customIcon` shows the same way) instead of the white-on-color disc, and a success or info toast shows none. The title is `captionSemibold` and the detail `caption` (12pt, were 13pt) on a 40pt capsule. A plain `ToastAction` (Undo) is a small capsule on `RowTint.selected` instead of accent text, and a success or info toast with an action drops its ✕. Prominent actions, the stack, the expanding error card and the progress pill are unchanged.
- **Segmented control.** `SegmentedPills`' regular selected pill is a 10% wash of the text color on a soft contact shadow (was the control surface on a hairline), and its labels are `labelSmall` (`labelXSmall` compact, a step down from before). The compact track rests on `Color.restingFill` inside its hairline.
- **Switch.** `.flatSwitch` is smaller and flat: 26 × 16 regular (22 × 14 small, 20 × 12 mini; was the native 38 × 22), no thumb shadow, a thumb in `AccentHue.contrastForeground` on the accent track and a gray one on `RowTint.selected` when off. A drawn label is `labelSmall`, `Spacing.xs` from the switch, and dims while off.
- **Text fields.** `.largePadded` is a 32pt box, no longer an underline, and `.compact` the same box at 28pt: `Color.restingFill` with a hairline at rest, an accent hairline at 60% while focused, red inside a `FormField` with an error. `Sizing.fieldCornerRadius` is `radiusMedium` on every macOS (it was a capsule on macOS 26), so `.inputBox`, `NumberField`, `SecretField`, `ShortcutRecorder` and `TimeField` take the same corners. `.search` (32pt, `radiusLarge`) and `.toolbarSearch` (28pt) rest in the same well and hairline, take an accent hairline while focused, and keep a quiet glyph instead of turning it accent.
- **Key caps, spinner, links and copy.** `ShortcutKey` is a 6% wash of the text color inside a 12% hairline of it (it had no hairline unless outlined or floating) and is never narrower than it is tall. `ThinkingSpinner` turns on the clock (a `TimelineView`) instead of a repeating animation, so a spinner that appears during a layout change no longer drags that change into its loop, and its stroke stays inside its frame. `TextLink`'s underline is solid, 30% at rest and full on hover, and the link turns full-strength rather than accent on hover. `CopyButton` is a bare glyph, tertiary at rest and primary on hover, instead of a `HoverIconButton` chip.
- **Menus.** Every detached panel (menus, popups, tooltips, the command palette) is solid `Color.controlBackground`; under System it was the vibrant material. Menu rows are 7pt tall at the top and bottom (`Spacing.menuRowPaddingV`, was 5) with 8pt between icon and title; a `QuickActionMenuItem`'s `detail` follows the title on its line in the tertiary tone (it was a caption under it) and its `isChecked` check trails the row (it led it). `MenuSectionHeader` is tiny tracked capitals in the tertiary tone; `MenuDivider` is a `Color.menuBorder` hairline inset `Spacing.xxs`.
- **Banner.** The title is `captionSemibold` and the message `caption` (12pt; were 13pt and 11pt).
- **Drop zone.** `DropZone` carries a real Browse button (`SecondaryButtonStyle(compact: true)`) in place of the drawn Browse link, and the card itself is no longer a button.
- **Small pill button.** `SmallPillButtonStyle` is 28pt with 12pt side padding (was 24pt with 8pt).
- **Banner and toast actions.** A `Banner`'s `actionTitle` button is `GhostButtonStyle(compact: true)` (was accent text); a toast's prominent action is a pill.
- **One pill size.** `StatusPill`, `StatusDotPill` and `Badge.status` default to `.regular` (were `.small`, `.small` and `.large`), the size every badge defaults to, and `Badge(count:)` is now as tall as the other pills at its size, in their bold face.
- **Markdown.** Inline code takes the size of the text around it (it was pinned to 12pt).
- **Labeled divider.** A label at the leading or trailing end has no line past it.
- **Rounded section.** The header and footer sit flush with the card's edge by default (`insetsHeader` now defaults to `false`).
- **Tabs.** A disabled `UnderlineTabBar` tab doesn't brighten under the pointer.
- **Sidebar.** Collapsed to icons, a row is a 28pt square centered in the rail; a row's hover control no longer makes the row taller.
- **Breadcrumbs.** Each link has a small hover fill inside its own layout (it bled over the chevrons), and the "…" stays lit while its menu is open.
- **Sheets.** `.appSheetHost()` centers sheets in the whole window; `appSheetHost(leadingInset:)` is deprecated and ignores the inset.
- **Split grip.** The divider stays a 1pt hairline; hovering or dragging shows a 3pt rounded thumb in its middle (accent while dragging) instead of thickening the line.
- **Sparkline.** Smooth by default (`smooths: true`).
- **Bar chart.** The category order is pinned to the data's, so hovering no longer reorders the bars.
- **Carousel.** Every page fills the carousel at the tallest page's height, and swipes snap to each page's edge, so `pageSpacing` no longer leaves a sliver of the next page in view.
- **Avatar stack.** `+N` is bare text centered in an avatar-wide slot, with no chip behind it.
- **Reorderable list.** A drag redraws only the dragged row, and lifting a row no longer swaps its identity mid-drag.
- **Color picker.** Under the default rounded control shape, `ColorPickerButton`'s presets are rounded squares and its `.hexChip` label has the field's corners (they were always circles and a capsule); `.controlShape(.round)` gives the old look.

### Added

- `BlissIcons.replacement`: draw BlissUI's glyphs with another icon set. Every symbol a component draws, and every `systemImage:` an app passes, asks it first; a replacement fills the frame the SF Symbol would have taken, so layouts and baselines don't move, and VoiceOver still reads the symbol's description. A `systemImage:` can be the app's own icon name, laid out in the frame of `square`.
- `BlissAppearance.accent(for:)`: the accent picked for a theme, the getter beside `setAccent(_:for:)`.
- `FloatingMenuPickerButtonStyle` is public, for a custom picker that opens its own `.floatingMenu` and should look like the `FloatingMenuPicker`s beside it.
- `.controlShape(.square)` / `.rounded` / `.round`: one corner style for every control below. Text buttons, toolbar icon buttons, text and search fields, `.inputBox`, `FloatingMenuPicker`'s trigger, `ShortcutRecorder`, `SegmentedPills`, `ColorPickerButton` (its swatch, hex chip and presets) and `ThemeCard` read it. Square is sharp; rounded keeps each control's own corners; round is a capsule on a single-line control and `radiusXLarge` on a box that holds more than one line. A button's `cornerRadiusOverride` still wins. `.inputBox` takes `isMultiline: true` for a box's corners, and its `cornerRadius` is now optional (nil follows the shape).
- `.toggleStyle(.flatCheckbox)` / `.flatCheckbox(tint:)`: a checkbox whose label toggles it too, one Tab stop. A `.flatSwitch`'s drawn label now flips the switch as well.
- `StepIndicator(grows: true)`: the current dot stretches into a short line.
- `.calendarDayShape(.circle)`: circle days (and capsule range bands) for `MonthCalendar`, `DateRangeCalendar` and the date pickers.
- `MenuSection(title) { rows }`: a group of menu rows under a heading, held in an inset panel a step darker than the menu (a project switcher's recent projects, a model picker's providers).
- `StatusDotPill(isPulsing:)`: the dot breathes for a state that's under way or waiting. It holds still under Reduce Motion.

## [2.4.1] — 2026-11-17

Memory fixes found while profiling Skills Buddy.

### Fixed

- `BlissTable(isLazy: true)` builds rows as they scroll into view. Its rows sat inside `DividedForEach`'s one `VStack`, which a lazy stack builds whole, so the flag built every row at once. Each row is now its own child of the lazy stack, with the divider above it.
- `TerminalOutputView`'s collapse toggle turns one chevron instead of swapping `chevron.up` for `chevron.down`. Each swap drew a new symbol, and RenderBox took ~240 MB of shared GPU surfaces for it, freed about 1.6s later.
- `.blissWindowChrome()` removes its window observers when its view leaves the window or is freed. It dropped its seven notification tokens, so every window ever opened kept its observers registered for the life of the app.
- `StatusTones` keeps the last 8 built tone sets, not one for every color a Settings slider passed through.

## [2.4.0] — 2026-11-16

A consistency pass over every component, and a variant axis on each control.

### Changed

- **Control tiers are pinned by frame.** Compact buttons are 28pt and regular ones 32pt (they rendered at 30 and 36); every single-line field, picker trigger, `Pagination`, `Rating`, `IconPickerButton` and `FilterMenuButton` is 28pt; `.largePadded`, `.search` and `SegmentedPills` are 32pt; toolbar chips, `SmallPillButtonStyle` and filter chips 24pt. All five text button styles share one `ButtonMetrics` table (18pt regular inset everywhere, `labelMedium` labels, `Color.menuBorder` hairline on Secondary).
- **Radius by role.** Single-line fields take `Sizing.fieldCornerRadius` (a capsule on macOS 26, 6pt before) through `.inputBox`'s new default — `NumberField`, `SecretField`, `ShortcutRecorder` and `TimeField` now match `InputField`; multi-line boxes (`TextArea`, `RichTextEditor`, `MessageComposer`, `TokenField`, `CodeField`, `CodeBlock`, the one-time-code cells) take `Sizing.textBoxCornerRadius` (8pt); cards (`OptionCard`, `WizardRadioRow`) are 10pt; panels (`CommandPalette`, `SlideoutPanel`, `ProgressOverlay`) are 10pt and tooltips 8pt.
- **One hairline, one wash, one hover, three shadows.** Every input, card, panel and divider strokes `Color.menuBorder` at 1pt (`RoundedSection`, `UnderlineTabBar`, `Tooltip`, `ProgressOverlay`, the toasts and the checkbox ring included); every status surface draws `StatusWash` (badges, status pills, `Banner`, `Timeline`, invalid token chips, destructive menu rows); every hoverable control hovers with `RowTint.hover` (toolbar and inline icon buttons, the copy button, the sheet's ✕ included) and presses at `Animations.pressScale`; menus, popups, tooltips, toasts, the selection bar and slide-out panels float on `.elevation(.panel)`, sheets and the palette on `.elevation(.sheet)`. `SegmentedPills`' selected pill and the slider thumb lose their shadows.
- **Pills share `BadgeSize`.** `Badge`, `StatusPill`, `StatusDotPill`, `ShortcutKey` and every count chip are 16 / 20 / 24pt on the same fonts, paddings and radii; `StatusPill` is a capsule; `KeyHintPill` is `ShortcutKey(outlined: true)`; `SectionHeader`'s count and `UnderlineTabBar`'s count are `Badge`s.
- **Rows come in three insets.** List rows keep `listRowPadding`; sidebar, outline and palette rows are 28pt (`Spacing.navRowPaddingV`); every menu row — quick-action, filter, picker, suggestion, date-range preset — sits on `Spacing.menuRowPaddingH` / `menuRowPaddingV` with full-strength text. `RoundedSection` insets its content by `Spacing.cardPadding` (16, was 12).
- **Typography.** No `.font(.system(size:))`, native text style or `.weight()` remains, previews included; a field's value is `labelMedium`, a row title `bodySmall`, a detail `captionSmall`, tooltip text `captionSmall`, code `codeSmall` (`CodeField`, `CodeBlock` and `TerminalOutputView` agree at 12pt); the compact calendar's type is now smaller than the regular's, not larger; hosted `NSTextView`s (`TextArea`, `RichTextEditor`) follow the user's font and size through `FontResolver.nsFont`; rich-text headings are regular weight like the tokens.
- **Surfaces.** Toasts, the selection bar, slide-out panels and the progress overlay are solid `Color.controlBackground`; menus, popups, tooltips and the palette share `PanelSurface`; every box rests on `Color.restingFill`; the table header is `RowTint.band`; the modal scrim is `Scrim.opacity` everywhere.
- Motion: `ThinkingSpinner` holds still under Reduce Motion and names itself for VoiceOver; `SlidingNumber` snaps under Reduce Motion; `TerminalOutputView`'s transitions respect it; `FormField` animates only its footer.
- `InspectorSplit`'s grip is the same focusable, keyboard-driven divider as `ResizableSplit`'s; `CodeField(code:)` is a `CodeBlock`; `CustomColorPicker`'s HSL rows are `BlissSlider`s (keyboard, ring, VoiceOver); `AppearanceSettings` uses `SettingsToggleRow`; `ThemeCard` and the mode thumbnails share one accent selection ring; `SheetHeader` draws the `icon` it always accepted; `FlowLayout` reports its real width to an unspecified proposal.

### Added

- `TimeField` — the time half of `DatePickerField(showsTime:)` on its own, with `showsSeconds`.
- Tokens: `Spacing.menuRowPaddingH/V`, `fieldPaddingH/V`, `navRowPaddingV`, `ringOutset`; `Sizing.controlXLarge`, `fieldCornerRadius`, `textBoxCornerRadius`, `menuMinWidth`, `inlineIconButton` and the width tokens; `Color.restingFill`; `RowTint.band` / `.stripe`; `StatusWash`; `Elevation` + `.elevation(_:)`; `Scrim`; `Animations.pressScale` / `iconPressScale` / `disabledOpacity` / `spinner` / `slidingNumber`; `Typography.displayLargeLight` / `captionBold` / `captionSmallBold`; `.inputBox(fill:)`; `BadgeSize`'s public metrics; `BarThickness`, `ProgressReadout`, `UsageThresholds`.
- Variants on every control (each defaulted to today's look): buttons `iconOnly`, `fullWidth`, `cornerRadiusOverride`, `SmallPillButtonStyle(isSelected:compact:)`, `ToolbarIconButtonStyle(tint:)`, `SelectableCardButtonStyle(isSelected:)`, `.flatSwitch(tint:labelPlacement:)`, `TextLink(tone:showsUnderline:)`; fields `InputField(leading:isReadOnly:)`, `ComboBox(systemImage:isClearable:optionIcon:)`, `NumberField(unitPlacement:showsSteppers:fillsWidth:)`, `SecretField(isRevealable:monospaced:)`, `TextArea(isBordered:onCommandReturn:)`, `TokenField(tokenIcon:maximumTokens:allowsCustomTokens:)`, `MessageComposer(sendsOnReturn:monospaced:characterLimit:)`, `RichTextEditor(tools:maximumHeight:)`, `MultiSelectPicker(summary:showsSelectAll:)`, `FloatingMenuPicker(compact:showsBorder:placeholder:iconOnly:)`, `SegmentedPills(labelStyle:fillsWidth:)`, `BlissSlider(color:trackGradient:minimumValueLabel:maximumValueLabel:)`, `CheckboxGlyph(isMixed:color:)`, `RadioGlyph(tint:)`, `DropZone(compact:isLoading:)`, `OneTimeCodeField(compact:isSecure:)`, `Rating(size:isReadOnly:valueLabel:)`, `ShortcutRecorder(placeholder:isClearable:)`, `ColorPickerButton(compact:)`, `ColorPickerPopover(showsPresets:)`, `IconPickerButton(compact:)`, `GroupIconPicker(showsSearch:)`, `BrowseInput(isClearable:)`, `DatePickerField` / `DateRangePickerField(showsTitle:dateStyle:isDateEnabled:)`, `MonthCalendar(displayedMonth:isDateEnabled:showsHeader:showsOutOfMonthDays:)`, `DateRangeCalendar(maximumLength:presetPlacement:showsFooter:)`; display `Badge(.outline)`, `Badge(count:maximum:)`, `Badge.status(size:)`, `StatusPill` / `StatusDotPill(size:icon:bordered:isActive:)`, `ShortcutKey(outlined:tint:)`, `EmptyState(compact:iconColor:minHeight:)`, `InfoButton(size:systemImage:title:)`, `MarkdownView(size:compact:)`, `SlidingNumber(size:prefix:suffix:)`, `TerminalOutputView(isExpanded:wrapsLines:headerAccessory:)`, `ThinkingSpinner(size:label:)`, `TimeAgoLabel(showsIcon:style:)`, `Timeline(compact:timePlacement:)` + `TimelineMark.avatar`, `Carousel(cornerRadius:loops:pageSpacing:)`, `PathHoverChip(compact:showsCopy:onOpen:)`, `HoverIconButton(size:isActive:)`; feedback and sections `Banner(compact:actions:cornerRadius:showsIcon:)`, `ConfirmationSheet(cancelTitle:style:width:)`, `DisclosureSection(trailing:chevronPlacement:indentsContent:)`, `SkeletonBlock.paragraph` / `.control`, `DetailRow(labelWidth:isSecret:lineLimit:)`, `InfoRow.status(detail:)`, `LabeledDivider(prominent:verticalPadding:)`, `RoundedSection(footer:padding:)` + `.headerTrailing`, `SectionHeader(size:hugsContent:)`, `ActionBar(isConfirmLoading:compact:secondaryTitle:onSecondary:)`, `QuickActionMenuItem(shortcut:isEnabled:isChecked:detail:)`; navigation and overlays `.commandPalette(width:placement:compact:showsLegend:noResultsText:)`, `OutlineList(compact:onOpen:accessory:)`, `Sidebar(header:)`, `SidebarRow(trailing:countStyle:)`, `SidebarSection(isExpanded:trailing:)`, `.slideoutPanel(subtitle:insetsContent:dimsBackground:footer:)`, `StepIndicator(axis:style:labels:onSelect:)`, `UnderlineTabBar(compact:showsTitles:)` + item `isEnabled` / `isCountProminent`, `.floatingMenu(width:maxHeight:)`, `.blissContextMenu(isEnabled:)`, `MenuSectionHeader`, `.tooltip(_:shortcut:)` / `(_:detail:)` / `(_:isPresented:)`, `TooltipConfiguration(delay:)`, `.appSheet(size:dismissesOnScrimTap:interactiveDismissDisabled:)`, `AppSheetScaffold(showsHairlines:)`, `SheetHeader(actions:compact:)`, `WindowTitleBar(title:subtitle:centerInset:)`, `ProgressOverlay(progress:onCancel:maximumActiveItems:width:)`, `ScrollViewWithThinIndicator(showsIndicatorAlways:)`; tables and toasts `BlissTable(compact:striped:divided:showsHeader:emptyState:)`, `rowHover(cornerRadius:isSelected:)`, `DividedForEach(separatorInset:includesTrailingSeparator:)`, `Pagination(totalItems:pageSize:pageSizeOptions:showsFirstLast:)`, `ReorderableList(compact:canMove:onMove:)`, `SelectionBar(placement:total:onSelectAll:)` + button `isDestructive`, `ToastAction(isProminent:)`, `ToastData(layout:)`, `.globalToast(position:)`, `ToastService.showWarning` / `showInProgress`, `FlowLayout(lineSpacing:alignment:)`, `AppearanceSettings(options:themes:footer:)`, `ThemeCard(showsName:)`, `AppearanceModePicker(showsLabels:options:)`, `.glassBorder(tint:)`, `ShimmerTextOverlay(isActive:)`; data and layout `ProgressBar(thickness:readout:inline:)`, `ProgressRing(label:)` with a derived `lineWidth`, `UsageBar(thickness:thresholds:showsPercentage:showsShares:)`, `Sparkline(baseline:showsExtremes:smooths:)`, `TimeSeriesChart` / `BarChart(compact:range:seriesColors:isInteractive:)` + `BarChart(orientation:)`, `ChartLegend(colors:)`, `.blissChartStyle(showsAxes:showsGrid:)`, `StatCard(compact:sparklineColor:isLoading:onOpen:)`, `TickStrip(highlightedIndex:fillsWidth:onSelect:)`, `ChangeBlocks(showsBlocks:countStyle:accessibilityLabel:)`, `CommitGraph(selection:compact:showsAuthor:)`, `Avatar(.xlarge, tint:symbol:showsBorder:)`, `AvatarStack(status:onOverflowSelect:)`, `PersonRow(image:shape:)`, `Breadcrumbs(separator:maximumSegments:)`, `CodeBlock(font:wraps:title:maxHeight:highlightedLines:)`, `CodeField(showsLineNumbers:compact:trailing:)`, `CodeHighlighter.json` / `.swift`, `InspectorSplit(edge:)` + `in:persistenceKey:`, `KanbanBoard(onOpen:canMove:columnAccessory:)`, `KanbanColumn(limit:)`, `ResizableSplit(isCollapsed:showsDivider:)`; forms and filters `FormField(labelPlacement:titleAccessory:characterCount:showsOptionalMark:)`, `OptionCard(artwork:value:compact:showsMark:)`, `OptionCardGrid(minimumCardWidth:)`, `SettingsRow(systemImage:badge:error:alignsControlToTitle:)`, `SettingsToggleRow(systemImage:badge:)`, `SettingsActionRow(value:leadingSystemImage:badge:isLoading:)`, `SettingsTableOfContentsItem(systemImage:)`, `SettingsTableOfContents(activeStyle:)`, `SettingsScrollView(railPlacement:)`, `WizardRadioRow(detail:badge:trailing:showsBorder:compact:)`, `WizardStepRow(trailing:progress:compact:)`, `FilterBar(matchMode:showsClearButton:alwaysShowsAddTitle:)`, `FilterCondition(isLocked:)`, `FilterMenuButton(compact:showsTitle:showsChevron:)`, `FilterCheckRow(detail:color:systemImage:)`, `DisplayRadioRow(detail:systemImage:keyHint:)`, `FilterMenuRow(detail:isDestructive:trailing:)`, `FilterMenuSearchHeader(resultCount:showsIcon:)`, `FilterMenuSectionHeader(trailing:)`.
- Tests: `ControlHeightTests` measures the rendered tiers and the pill heights; a `…VariantsAPITests` file per area constructs every new parameter from the public API.

### Deprecated

- `ProgressBar(height:)` and `UsageBar(height:)` → `thickness:`; `.shimmer()` → `ShimmerTextOverlay`. The `font:` initializers of `StatusDotPill` and `SlidingNumber` and `HoverIconButton(size: CGFloat, chipPadding:)` still compile but are superseded by their `size:` enums.

## [2.3.0] — 2026-11-16

The five from the web-kit comparison: a split, a markdown view, a code block, a stat card and a rating.

### Added

- `ResizableSplit` — two panes with a divider you drag, nudge from the keyboard or double-click to reset; the width is clamped and can persist.
- `MarkdownView` — a document's blocks (headings, lists, quotes, links, fenced code) at the library's sizes.
- `CodeBlock` — a read-only snippet in `CodeField`'s colors with line numbers and a copy button.
- `StatCard` and `StatChange` — the metric tile with a change pill and a sparkline.
- `Rating` — stars or any symbol, clicked, hovered or arrowed through.

## [2.2.0] — 2026-11-16

The three large pieces from the web-kit comparison: a board, an editor and a carousel.

### Added

- `KanbanBoard` and `KanbanColumn` — columns of cards that drag within a column or into another, with keyboard moves.
- `RichTextEditor` — a formatting toolbar over a hosted text view, bound to `AttributedString`.
- `Carousel` and `PageControl` — paged content with hover arrows, dots, keyboard paging and optional autoplay.

## [2.1.0] — 2026-11-16

Nine components that close most of the gap to a web kit's component list: the inputs an app needs in its first week, plus charts.

### Added

- `MultiSelectPicker` — the pick-many picker: chips on the trigger and a check-row menu that stays open.
- `MessageComposer` and `ComposerAttachment` — a chat composer with attachment chips, a toolbar slot and a send button; Return sends, ⇧Return adds a line.
- `TimeSeriesChart`, `BarChart`, `ChartLegend`, `ChartPalette` and `.blissChartStyle()` — themed charts on Swift Charts with a hover cursor and value card.
- `InputField` — the boxed text field with a leading icon, a clear button, a keyboard hint, a loading spinner and a trailing slot.
- `OneTimeCodeField` — a verification code typed into a row of boxes over one hidden field.
- `Pagination` — page controls for a table or list, 1-based, with an ellipsis for skipped runs.
- `Timeline` and `TimelineItem` — an activity feed with dot or icon marks on one connector line.
- `PersonRow` — avatar, name and detail with a trailing slot.
- `LabeledDivider` — a hairline with a label set into it.

## [2.0.0] — 2026-11-15

A title bar, a collapsible sidebar, a commit graph and theme-aware everything. Two changes break source compatibility: `ToastService` is `@Observable` (drop `@ObservedObject`), and `\.appSheetDismiss` is an `AppSheetDismissAction` (where it was passed as a closure, write `{ dismiss() }`). Both are under Changed.

### Added

- `WindowTitleBar` — the custom title bar for a hidden-title-bar window: leading and trailing controls around a centered title, room for the traffic lights (dropped in full screen), and the empty bar drags the window.
- `Sidebar(isCollapsed:)` and `SidebarToggleButton` — the sidebar collapses to its icons (titles in tooltips, counts as dots) at `Sizing.sidebarCollapsedWidth`.
- `SidebarRow(_:image:value:)` — a row whose icon is an `Image` (a logo, or one your app draws), shown as a template in the row's text color like the symbol icons.
- `OutlineList` — a tree with disclosure chevrons and one indent per level; one Tab stop with a roving row.
- `ReorderableList` — rows with a grip handle that drag into a new order; ⌥↑ / ⌥↓ move the focused row.
- `DropZone` — a file drop target that doubles as a Browse button, with the same rules for both.
- `CommitGraph` — a git history as a graph: colored lanes, merge rings, rounded elbows where branches leave and rejoin, and ref pills, with an optional trailing accessory per row.
- `RoundedSection(insetsHeader:)` — `false` puts the section's title flush with the card's edge instead of in line with its content.
- `BlissTable(pinsHeader:)` — the header stays at the top of the enclosing scroll view while the rows scroll under it. Rows stay eager unless `isLazy`, so a width animation doesn't rebuild them off screen.
- `AvatarStack(overflowStyle: .plain)` — `+N` as plain text after the avatars instead of a filled chip.
- `BlissTable(autoSizeColumns:)` — flexible columns size to their widest cell or header label instead of splitting the room evenly. Badges and dates hug their content; when the table is too narrow, the widest columns give way first (never below their minimum) and text truncates, so no column collapses or overflows. `BlissTableRowLayout(contentWidths:)` is the layout side of it.
- `AppearanceModePicker` — Light / Dark / System as three window previews (System split down the middle), drawn with the active theme's palettes.
- `ColorPickerButton(label: .hexChip)` — the color as a capsule with a round swatch and its hex value.
- `BlissAppearance.reduceMotion` (`ReduceMotionOption`: System / On / Off) — force reduced motion on or off for the app; `prefersReducedMotion` honors it. `BlissAppearance.resetToDefaults()` returns every appearance choice to its default.
- `.sidebarResizeHandle(width:in:isEnabled:)` — a grip on a sidebar's trailing edge that drags it wider or narrower, like `InspectorSplit`'s, adjustable with VoiceOver.
- `LocalizedStringKey.verbatimWithCode(_:)` — like `.verbatim(_:)`, but `backticked` spans show as inline code (monospaced on a faint tint). Nothing else is parsed, so names with `_` or `*` still show as-is.
- Custom background and foreground per theme and mode — `BlissAppearance.surfaceColor(_:for:in:)` / `setSurfaceColor(_:_:for:in:)` (`ThemeSurfaceRole`). A new background rebuilds the content pane, raised surfaces and border around it (`ThemePalette.withBackground(_:)`), and text turns light or dark to suit it unless a foreground is set. System takes them too, on its built-in surfaces.
- `ThemePalette.foreground` — a theme's text color. `Color.textPrimary` uses it, `.textSecondary` and `.textTertiary` are mixed from it toward the background as far as 4.5:1 allows, and `.blissTheme()` sets it as the root foreground style. High Contrast, Color Blind Safe and Low Glare publish one.
- When a picked background makes a mode's surfaces light in dark mode (or dark in light mode), `.blissTheme()` gives the views that scheme, so system colors and control labels stay readable on it.
- Separate light and dark themes — `BlissAppearance.separateModes`, `theme(for:)` / `setTheme(_:for:)` and `BlissTheme.active(for:)`. `ThemeColors.palette(for:)` returns a mode's palette with the user's colors laid over.
- `AppearanceSettings` gains Background and Foreground hex chips (for the mode being edited) and, under Advanced, "Separate light and dark modes" with a Light / Dark switch for which mode the card edits.
- Fonts and font sizes — `BlissAppearance.font(_:for:)` / `setFont(_:_:for:)` pick a family and base face (`FontChoice`) for the UI, content and code (`FontRole`), and `uiFontSize` / `codeFontSize` set the base sizes (13 and 12 by default). Every `Typography` style is drawn in them and scaled from them, so a change re-sizes the whole app. The UI font is kept per mode while light and dark are separate.
- `Typography.contentMedium`, `.contentSmall` and `.contentCaption` — text the app shows rather than labels it (descriptions, documents), in the content font.
- `AppearanceSettings` gains a Font row in the theme card and, under Advanced, UI and code font sizes, UI font style, and content and code fonts (a monospaced family for code), like a modern editor's settings.
- `BlissAppearance.contrast` (0–100, 50 by default): above 50, hairlines (`Color.menuBorder`), hover and selection washes (`RowTint`) and muted text step toward the text color; below, they soften, with muted text held at 4.5:1.
- `BlissAppearance.translucentSidebar` and `Color.shellBackground`: the title bar and sidebar show the desktop blurred through a tint of the shell color. Fill the window's root with `Color.shellBackground` instead of `.appShell`.
- `BlissAppearance.usesPointerCursors`: every BlissUI button style, switch, picker and menu row shows the pointing hand on hover. Off by default, like the rest of macOS.
- Alternate Dock icons — `DockIconOption`, `BlissAppearance.dockIconID` and `applyDockIcon(from:)`. `AppearanceSettings(dockIcons:)` offers them.
- Custom themes — `BlissTheme` (and its palettes) are `Codable`, colors as `#RRGGBB`. `BlissTheme.duplicate(_:)` copies a theme as it looks (picked background, foreground and accent included), `importTheme(from:)` reads a theme file, and `deleteCustom(_:)` removes one. They're kept under `BlissAppearance.Keys.customThemes` and listed with the built-ins; `resetToDefaults()` leaves them alone. `ThemeColors.palette(of:for:)` gives any theme's palette with the user's colors over it.
- `AppearanceSettings` gains import, duplicate and delete buttons beside the theme, and Translucent sidebar, Contrast, Use pointer cursors and Dock icon under Advanced.

### Changed

- `ToastService` is `@Observable` instead of an `ObservableObject`: views that read its toasts update when they change, not on every `@Published` broadcast. Hold it as a plain property (`let toastService = ToastService.shared`); `@ObservedObject` no longer applies.
- `\.appSheetDismiss` is an `AppSheetDismissAction` (call it as `dismiss()`) instead of a closure, so the environment can tell it hasn't changed and a sheet's content isn't redrawn for it. Where it was passed as a closure, write `{ dismiss() }`.
- A `Sidebar`'s rows no longer all redraw whenever the sidebar does: its selection reaches them through a writer it keeps for its lifetime rather than a fresh closure in the environment.
- Environment values are declared with `@Entry`. `.accentColor(_:)`, which is deprecated, is no longer set by `.blissTheme()`; it sets `.tint`, and `Color.accent` follows the theme. The view-argument forms of `.background`, `.overlay` and `.mask`, `.coordinateSpace(name:)` and `.cornerRadius(_:)` gave way to their current forms.

- Text tooltips (`.tooltip("…")`) use the same tight 10/5 padding as every preset; `TooltipConfiguration`'s init defaults now match.
- `AvatarStack`'s `+N` chip is a pill sized for `+99` at a fixed, larger font, so stacks in a column line up whatever the counts.
- `ToolbarIconButtonStyle` buttons are square (28pt, 30pt before macOS 26, 24pt compact) whatever the glyph's shape.
- `BlissTable`'s header sits on a darker rounded band, as wide as the rows' hover fill, in place of the hairline under it, so it reads as its own strip.
- `CompactTextFieldStyle`, `SearchTextFieldStyle` and `ToolbarSearchTextFieldStyle` fill with the active color theme's raised surface and border instead of fixed greys (and `LargePaddedTextFieldStyle`'s underline takes the theme's border); System keeps the greys.
- `TerminalOutputView` takes the theme's colors instead of a fixed dark terminal — the read-only `CodeField` surface and hairline, primary text, accent system lines, the danger mark for stderr — so it reads right in light mode and under every color theme.

- `BlissTable`'s header band in light mode is the window's shell surface with a hairline (rows' hover and selection fills darken, so a darker band looked like a selected row); its labels are secondary instead of tertiary, readable on the band.
- `RowTint.hover` and `.selected` are a faint wash of the theme's accent when a color theme is active, so list, table, sidebar and menu highlights take the theme's color; System keeps the neutral grays.
- `Banner` puts its action under the message when it's narrower than 360pt, instead of squeezing the text into a column beside it.
- `TerminalOutputView(isDocked:contentInset:)` — docked, it's a flush panel with a hairline on top for a console along the bottom of a pane; `contentInset` lines its text up with the content above. Docked, it has no fill of its own (the pane shows through); its header and the card take the theme's `RowTint.hover`.

- Text meets WCAG AA. `Color.textSecondary`, `.textTertiary` and `.textPrimary` adapt to light and dark (they were fixed light-mode grays, about 3:1 in dark mode) and hold 4.5:1 on every built-in theme's surfaces, the accent-tinted selections included. The table header, sidebar rows and section titles, banner and sheet messages, detail labels, empty-state subtitles, `+N` counts, the terminal view's header and the secondary badge use them instead of SwiftUI's `.secondary` / `.tertiary`, which fall to about 3.9:1 and 1.9:1 on white.
- `AppearanceSettings` is laid out like a modern settings page: Mode as window previews, a card with the theme (a menu with each theme's swatch) and the accent (Theme / System or Custom, plus a hex chip), and an Advanced disclosure (reduce motion) beside Reset to default. The theme card grid is gone; `ThemeCard` remains public.
- Floating menus (dropdowns, kebab and context menus) cast a slightly stronger shadow (14% at an 18pt blur in light mode, 42% in dark) and draw a darker edge (the theme's border at full strength, or 12% black), so they don't blend into pale or tinted surfaces.
- Text on the accent (`AccentHue.contrastForeground`) is chosen by WCAG contrast, not a brightness cutoff, which put white on a lavender accent at 2.7:1.

- Tooltips, the action bar under a table and `AppSheet`'s dividers take the theme's surfaces and text instead of system materials and grays.
- Toasts sit on the theme's raised surface with its border (like menus), and their close button's hover takes the theme's wash.
- `SidebarToggleButton` answers ⌃⌘S, macOS's Toggle Sidebar shortcut, and its tooltip shows it.
- `AppearanceModePicker` names a hovered mode on the preview itself, blurring it behind a centered label, instead of a tooltip under it.
- `AppearanceSettings`' switches are the compact size (`.controlSize(.small)`), like `SettingsToggleRow`'s.

### Fixed

- Switching from Light or Dark back to System could leave a color theme's own colors on the forced mode (light cards in a dark window). The window went back to the Mac's appearance, but SwiftUI's `colorScheme` stayed on the forced one, so nothing re-rendered. `.blissTheme()` now re-renders after it syncs the appearance, and gives views the mode actually in effect when SwiftUI's lags behind.

- Switching the color scheme from Light or Dark back to System no longer leaves a window half in each: `preferredColorScheme(nil)` doesn't hand a macOS window back to the system, so `.blissTheme()` now also sets the app's appearance and clears what each window was forced to. A System window whose appearance flips with the Mac re-reads the theme's palette too.
- `ScrollViewWithThinIndicator` keeps the system scroller hidden after its content grows past the viewport (a sidebar whose rows load after it appears showed the wide legacy scroller).
- `ScrollViewWithThinIndicator` no longer rebuilds its content on every resize and scroll frame. It sat in a `GeometryReader` and kept the scroll offset in its own state, so a sidebar collapse or a scroll re-ran `content()` each frame — seconds of main-thread work for a 100-row table. The thumb, fades and viewport fill now read the scroll metrics themselves.

## [1.0.0] — 2026-11-09

The first tagged release — the StackMe component set, extracted into a package.

### Added

- 79 components for macOS 15+: buttons and text-field styles, inputs (dropdown, segmented pills, checkbox, switch, number field, slider, text area, secret field, token field, combo box, shortcut recorder, color and icon pickers, browse input), a calendar family (month, date and range pickers, time of day), filters, tables with a selection bar, forms (settings rows with a table-of-contents rail, form field, option cards, wizard rows), feedback (banner, disclosure, confirmation sheet, skeletons), data views (progress bar and ring, usage bar, tick strip, change blocks, sparkline), navigation (command palette, sidebar, slide-out panel, tab bar, step indicator, breadcrumbs), overlays (floating menus, right-click menu, tooltips, toasts, progress overlay, thin scroll indicator), sheets (`AppSheet`), avatars, inspector split and code field.
- Four built-in themes — System, High Contrast, Color Blind Safe and Low Glare — plus `BlissTheme.register(_:)` for your own, and the `AppearanceSettings` pane.
- Window chrome for `.hiddenTitleBar` windows: traffic-light offset, shell backdrop, drag exclusion, frame persistence and a borderless first-run card.
- Motion tokens with Reduce Motion fallbacks, and focus rings that show only after keyboard input.
- The library's own strings in 10 languages (de, en, es, fr, it, ja, ko, pt-BR, ru, zh-Hans).
- `BlissCatalog`, a demo app of every component built on the public API, and `scripts/screenshots.sh`, which regenerates the README images from it.

[Unreleased]: https://github.com/portseif/bliss-ui/compare/2.7.13...HEAD
[2.7.13]: https://github.com/portseif/bliss-ui/releases/tag/2.7.13
[2.7.12]: https://github.com/portseif/bliss-ui/releases/tag/2.7.12
[2.7.11]: https://github.com/portseif/bliss-ui/releases/tag/2.7.11
[2.7.10]: https://github.com/portseif/bliss-ui/releases/tag/2.7.10
[2.7.9]: https://github.com/portseif/bliss-ui/releases/tag/2.7.9
[2.7.8]: https://github.com/portseif/bliss-ui/releases/tag/2.7.8
[2.7.7]: https://github.com/portseif/bliss-ui/releases/tag/2.7.7
[2.7.6]: https://github.com/portseif/bliss-ui/releases/tag/2.7.6
[2.7.5]: https://github.com/portseif/bliss-ui/releases/tag/2.7.5
[2.7.4]: https://github.com/portseif/bliss-ui/releases/tag/2.7.4
[2.7.3]: https://github.com/portseif/bliss-ui/releases/tag/2.7.3
[2.7.2]: https://github.com/portseif/bliss-ui/releases/tag/2.7.2
[2.7.1]: https://github.com/portseif/bliss-ui/releases/tag/2.7.1
[2.7.0]: https://github.com/portseif/bliss-ui/releases/tag/2.7.0
[2.6.1]: https://github.com/portseif/bliss-ui/releases/tag/2.6.1
[2.6.0]: https://github.com/portseif/bliss-ui/releases/tag/2.6.0
[2.5.0]: https://github.com/portseif/bliss-ui/releases/tag/2.5.0
[2.4.1]: https://github.com/portseif/bliss-ui/releases/tag/2.4.1
[2.4.0]: https://github.com/portseif/bliss-ui/releases/tag/2.4.0
[2.3.0]: https://github.com/portseif/bliss-ui/releases/tag/2.3.0
[2.2.0]: https://github.com/portseif/bliss-ui/releases/tag/2.2.0
[2.1.0]: https://github.com/portseif/bliss-ui/releases/tag/2.1.0
[2.0.0]: https://github.com/portseif/bliss-ui/releases/tag/2.0.0
[1.0.0]: https://github.com/portseif/bliss-ui/releases/tag/1.0.0
