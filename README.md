<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo-dark.svg">
    <img src="docs/images/logo-light.svg" alt="BlissUI" width="360">
  </picture>
</p>

<p align="center"><strong>Beautiful by default.</strong></p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/pages/hero-dark.webp">
    <img src="docs/images/pages/hero-light.webp" alt="The BlissUI catalog: a sortable table with two rows selected and the selection bar floating below" width="880">
  </picture>
</p>

A SwiftUI component library for macOS — premium components, fluid motion, careful effects, and themes that cover accessibility out of the box. Every piece was built and tuned inside a shipping app before it landed here, so the details are already sweated: focus rings that only show for the keyboard, sheets that hug their content, toasts that stack, traffic lights that stay put through a live resize.

- **Themes** — System, High Contrast, Color Blind Safe and Low Glare built in, plus your own. Light, Dark or System on top of any of them, and a per-theme accent.
- **Tokens** — colors, typography, spacing, sizing and motion, so nothing is hardcoded.
- **Components** — 76 of them: buttons, fields, pickers, calendars, filters, a command palette, sidebars, menus, tooltips, toasts, sheets, tables, progress and data views, forms, avatars and more.
- **Window chrome** — a hidden-title-bar shell with an opaque backdrop, offset traffic lights, drag exclusion for title-bar controls, frame persistence.
- **Accessible** — every control is a Tab stop with one shared ring, VoiceOver labels on icon buttons, Reduce Motion fallbacks, Increase Contrast support.

## Requirements

- macOS 15 or later
- Xcode 26 or later (Swift 6.2 tools)

## Installation

Add the package in Xcode (**File → Add Package Dependencies…**) or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/portseif/bliss-ui.git", from: "2.7.10"),
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "BlissUI", package: "bliss-ui")]),
]
```

## Quick start

```swift
import SwiftUI
import BlissUI

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .appSheetHost()     // hosts every .appSheet in the window
                .globalToast()      // renders ToastService toasts
                .blissTheme()       // theme, light/dark, accent
                .blissWindowChrome() // opaque shell + traffic lights
                .persistsWindowFrame()
        }
        .windowStyle(.hiddenTitleBar)

        Settings {
            AppearanceSettings()
                .blissTheme()
        }
    }
}
```

```swift
struct ContentView: View {
    @State private var showingSheet = false

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Text("Hello, Bliss")
                .font(Typography.displaySmall)

            HStack(spacing: Spacing.sm) {
                Button("Save") { ToastService.shared.showSuccess(title: "Saved", message: "Your changes are in.") }
                    .buttonStyle(PrimaryButtonStyle())
                Button("Details") { showingSheet = true }
                    .buttonStyle(SecondaryButtonStyle())
            }

            Badge("Live").badgeStyle(.success)
        }
        .padding(Spacing.xl)
        .appSheet(isPresented: $showingSheet) {
            DetailsSheet()
        }
    }
}
```

## Themes

```swift
BlissAppearance.theme = .colorBlindSafe   // or .system, .highContrast, .lowGlare
BlissAppearance.colorScheme = .dark       // .light, .dark, .system
```

| Theme | For |
|---|---|
| **System** | Follows macOS: the built-in palette and your system accent. |
| **High Contrast** | Low vision. Full-strength borders, status colors held to 7:1. |
| **Color Blind Safe** | Okabe & Ito's palette — success, warning, danger and info stay distinct with protan, deutan and tritan vision. |
| **Low Glare** | Light sensitivity and visual stress. Dim, warm surfaces; cream instead of white in light mode. |

<table>
  <tr>
    <td align="center"><img src="docs/images/pages/theme-system.webp" alt="System theme, dark" width="420"><br><sub>System (dark)</sub></td>
    <td align="center"><img src="docs/images/pages/theme-high-contrast.webp" alt="High Contrast theme, light" width="420"><br><sub>High Contrast (light)</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/images/pages/theme-color-blind-safe.webp" alt="Color Blind Safe theme, dark" width="420"><br><sub>Color Blind Safe (dark)</sub></td>
    <td align="center"><img src="docs/images/pages/theme-low-glare.webp" alt="Low Glare theme, light" width="420"><br><sub>Low Glare (light)</sub></td>
  </tr>
</table>

Add your own:

```swift
BlissTheme.register(BlissTheme(
    id: "harbor",
    name: "Harbor",
    light: ThemePalette(
        windowBackground: ThemeRGB(0xEEF2F5), contentBackground: ThemeRGB(0xFFFFFF),
        elevatedBackground: ThemeRGB(0xFFFFFF), border: ThemeRGB(0xD5DDE3), accent: ThemeRGB(0x1F6F8B)
    ),
    dark: ThemePalette(
        windowBackground: ThemeRGB(0x111A20), contentBackground: ThemeRGB(0x16222A),
        elevatedBackground: ThemeRGB(0x1E2D36), border: ThemeRGB(0x2B3D48), accent: ThemeRGB(0x5FB3CE)
    ),
    swatch: [ThemeRGB(0x111A20), ThemeRGB(0x1F6F8B), ThemeRGB(0x5FB3CE), ThemeRGB(0xEEF2F5)]
))
```

Give a palette `status:` colors and BlissUI derives the rest: a mark that clears 4.5:1 (or the theme's `minimumStatusContrast`) on every surface, and a deeper fill that white text reads on.

## Icons

Every glyph BlissUI draws is an SF Symbol unless you say otherwise. To draw them with your own icon set, set `BlissIcons.replacement` once at launch; return nil to keep a symbol:

```swift
BlissIcons.replacement = { symbolName in
    guard let iconName = myIconNames[symbolName] else { return nil }
    return AnyView(MyIcon(iconName))
}
```

The replacement fills the frame the symbol would have taken (the symbol is still laid out, hidden, at its font and image scale), takes the surrounding `foregroundStyle`, and VoiceOver still reads the symbol's description. It covers the symbols components draw themselves and the names you pass as `systemImage:`, which can be your own icons' names too: a name that isn't an SF Symbol takes the frame of `square`.

## Component index

All 106 components, light or dark to match your GitHub theme. Run `swift run BlissCatalog` to try them, and `scripts/screenshots.sh` regenerates these images.

Not pictured, because they're separate panels rather than part of the window: `.tooltip`, the floating menu panel itself, and `InfoHint`'s popover.

<details open>
<summary><b>Buttons & styles</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/buttons-dark.webp"><img src="docs/images/components/buttons-light.webp" alt="Buttons" width="420"></picture><br><b>Buttons</b><br><code>PrimaryButtonStyle</code> · <code>SecondaryButtonStyle</code> · <code>OutlineButtonStyle</code> · <code>GhostButtonStyle</code> · <code>DestructiveButtonStyle</code><br><sub>Tight text buttons: an accent-filled primary, hairline borders, neutral hover and press.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/compact-buttons-dark.webp"><img src="docs/images/components/compact-buttons-light.webp" alt="Compact buttons" width="420"></picture><br><b>Compact buttons</b><br><code>compact: true</code> on any button style<br><sub>The 28pt sizes every sheet footer uses.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/gradient-button-dark.webp"><img src="docs/images/components/gradient-button-light.webp" alt="Gradient and pill buttons" width="420"></picture><br><b>Gradient and pill buttons</b><br><code>AnimatedGradientBorderButtonStyle</code> · <code>SmallPillButtonStyle</code><br><sub>The animated border marks the action that kicks off something big.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/icon-buttons-dark.webp"><img src="docs/images/components/icon-buttons-light.webp" alt="Icon buttons" width="420"></picture><br><b>Icon buttons</b><br><code>ToolbarIconButtonStyle</code> · <code>HoverIconButton</code> · <code>InlineIconButtonStyle</code><br><sub>Title-bar icons, hover chips and small inline glyphs.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/text-link-dark.webp"><img src="docs/images/components/text-link-light.webp" alt="Text link" width="420"></picture><br><b>Text link</b><br><code>TextLink</code><br><sub>A URL over a faint underline that turns solid on hover.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/loading-buttons-dark.webp"><img src="docs/images/components/loading-buttons-light.webp" alt="Loading buttons" width="420"></picture><br><b>Loading buttons</b><br><code>.buttonLoading(_:)</code> on any text button style<br><sub>A spinner takes the label's place at the same size; the button can't be pressed but keeps its enabled look.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/control-shapes-dark.webp"><img src="docs/images/components/control-shapes-light.webp" alt="Control shapes" width="420"></picture><br><b>Control shapes</b><br><code>.controlShape(.square)</code> · <code>.rounded</code> · <code>.round</code><br><sub>One corner style for every button, field, picker and color control below.</sub></td>
    <td width="50%" valign="top"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Inputs</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/text-fields-dark.webp"><img src="docs/images/components/text-fields-light.webp" alt="Text fields" width="420"></picture><br><b>Text fields</b><br><code>.largePadded</code> · <code>.search</code> · <code>.inputBox(isFocused:)</code><br><sub>A boxed field that takes an accent hairline on focus; the search field stays bare until you reach it.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/flat-switch-dark.webp"><img src="docs/images/components/flat-switch-light.webp" alt="Switch" width="420"></picture><br><b>Switch</b><br><code>.toggleStyle(.flatSwitch)</code><br><sub>A Tab stop that Space flips, with real switch semantics for VoiceOver.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/checkbox-dark.webp"><img src="docs/images/components/checkbox-light.webp" alt="Checkbox" width="420"></picture><br><b>Checkbox</b><br><code>CheckboxGlyph</code><br><sub>The glyph the table and multi-select lists draw.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/segmented-pills-dark.webp"><img src="docs/images/components/segmented-pills-light.webp" alt="Segmented pills" width="420"></picture><br><b>Segmented pills</b><br><code>SegmentedPills</code><br><sub>A sliding pill; <code>.regular</code> fills its width, <code>.compact</code> hugs its labels.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/floating-menu-picker-dark.webp"><img src="docs/images/components/floating-menu-picker-light.webp" alt="Dropdown" width="420"></picture><br><b>Dropdown</b><br><code>FloatingMenuPicker</code><br><sub>Opens a floating menu with type-to-filter and keyboard navigation.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/pickers-dark.webp"><img src="docs/images/components/pickers-light.webp" alt="Color and icon pickers" width="420"></picture><br><b>Color and icon pickers</b><br><code>ColorPickerButton</code> · <code>IconPickerButton</code><br><sub>Swatches plus a custom color; SF Symbols by category, with search.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/browse-input-dark.webp"><img src="docs/images/components/browse-input-light.webp" alt="Browse input" width="420"></picture><br><b>Browse input</b><br><code>BrowseInput</code><br><sub>A path field with a Browse button that runs an open panel.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/number-field-dark.webp"><img src="docs/images/components/number-field-light.webp" alt="Number field" width="315"></picture><br><b>Number field</b><br><code>NumberField</code><br><sub>− / + steppers, ↑/↓ step (Shift ×10), typing applies as you go and reverts if it isn't a number.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/bliss-slider-dark.webp"><img src="docs/images/components/bliss-slider-light.webp" alt="Slider" width="315"></picture><br><b>Slider</b><br><code>BlissSlider</code><br><sub>An accent track with optional ticks and value label; ←/→ step, Home/End jump.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/text-area-dark.webp"><img src="docs/images/components/text-area-light.webp" alt="Text area" width="345"></picture><br><b>Text area</b><br><code>TextArea</code><br><sub>Grows with its text between a line range, then scrolls; optional character limit and count.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/token-field-dark.webp"><img src="docs/images/components/token-field-light.webp" alt="Token field" width="420"></picture><br><b>Token field</b><br><code>TokenField</code><br><sub>Labels or addresses as chips: Return, comma or paste adds, Backspace removes, invalid ones tint red.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/combo-box-dark.webp"><img src="docs/images/components/combo-box-light.webp" alt="Combo box" width="300"></picture><br><b>Combo box</b><br><code>ComboBox</code><br><sub>A field with ranked suggestions under it; free text or restricted to its options.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/shortcut-recorder-dark.webp"><img src="docs/images/components/shortcut-recorder-light.webp" alt="Shortcut recorder" width="300"></picture><br><b>Shortcut recorder</b><br><code>ShortcutRecorder</code> · <code>KeyboardShortcutValue</code><br><sub>Click and press a combo; Esc cancels, Delete clears.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/secret-field-dark.webp"><img src="docs/images/components/secret-field-light.webp" alt="Secret field" width="315"></picture><br><b>Secret field</b><br><code>SecretField</code> · <code>RevealToggleIcon</code><br><sub>Masked until revealed, with a copy that's concealed from clipboard managers; the value masks itself again when the app goes to the background.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/drop-zone-dark.webp"><img src="docs/images/components/drop-zone-light.webp" alt="Drop zone" width="360"></picture><br><b>Drop zone</b><br><code>DropZone</code><br><sub>A dashed target that lights up in the accent while files hover; click it or press Space for an open panel with the same rules.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/input-field-dark.webp"><img src="docs/images/components/input-field-light.webp" alt="Input field" width="315"></picture><br><b>Input field</b><br><code>InputField</code><br><sub>The boxed field with a leading icon, a clear button, a keyboard hint that hides on focus, a loading spinner and a trailing slot.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/one-time-code-dark.webp"><img src="docs/images/components/one-time-code-light.webp" alt="One-time code" width="270"></picture><br><b>One-time code</b><br><code>OneTimeCodeField</code><br><sub>A verification code in boxes over one real field: typing, Backspace and paste work as usual, and the next box carries the ring.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/multi-select-picker-dark.webp"><img src="docs/images/components/multi-select-picker-light.webp" alt="Multi-select picker" width="345"></picture><br><b>Multi-select picker</b><br><code>MultiSelectPicker</code><br><sub>Pick many: chips on the trigger, a menu of check rows that stays open, typing filters it and Clear empties it.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/message-composer-dark.webp"><img src="docs/images/components/message-composer-light.webp" alt="Message composer" width="360"></picture><br><b>Message composer</b><br><code>MessageComposer</code> · <code>ComposerAttachment</code><br><sub>A growing message field with attachment chips, an attach button, room for your own actions and a send button; Return sends, ⇧Return adds a line.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/rich-text-editor-dark.webp"><img src="docs/images/components/rich-text-editor-light.webp" alt="Rich text editor" width="420"></picture><br><b>Rich text editor</b><br><code>RichTextEditor</code><br><sub>Bold, italic, headings, lists, links, code and quotes in a toolbar over an <code>AttributedString</code>; ⌘B, ⌘I, ⌘U and ⌘K work in the text.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/rating-dark.webp"><img src="docs/images/components/rating-light.webp" alt="Rating" width="270"></picture><br><b>Rating</b><br><code>Rating</code><br><sub>Stars (or any symbol) you click, hover or arrow through; clicking the current value clears it.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Calendar & dates</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/month-calendar-dark.webp"><img src="docs/images/components/month-calendar-light.webp" alt="Month calendar" width="420"></picture><br><b>Month calendar</b><br><code>MonthCalendar</code> · <code>CalendarDayMarker</code><br><sub>Day markers, a legend and a day-detail slot; arrow keys move the day.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/date-picker-field-dark.webp"><img src="docs/images/components/date-picker-field-light.webp" alt="Date picker" width="420"></picture><br><b>Date picker</b><br><code>DatePickerField</code><br><sub>A closed field that opens a compact calendar, with optional time and bounds.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/date-range-picker-field-dark.webp"><img src="docs/images/components/date-range-picker-field-light.webp" alt="Date range picker" width="420"></picture><br><b>Date range picker</b><br><code>DateRangePickerField</code> · <code>DateRangePreset</code><br><sub>Start to end on one calendar, with presets like Last 7 days.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/time-field-dark.webp"><img src="docs/images/components/time-field-light.webp" alt="Time field" width="360"></picture><br><b>Time field</b><br><code>TimeField</code><br><sub>Hour, minute and AM/PM segments in the locale's order; arrows step, digits type.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Filters</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/filter-bar-dark.webp"><img src="docs/images/components/filter-bar-light.webp" alt="Filter bar" width="420"></picture><br><b>Filter bar</b><br><code>FilterBar</code> · <code>FilterField</code> · <code>FilterCondition</code><br><sub>Linear-style chips: field │ operator │ values │ ×, with a matcher for your rows.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/filter-menu-button-dark.webp"><img src="docs/images/components/filter-menu-button-light.webp" alt="Filter button" width="285"></picture><br><b>Filter button</b><br><code>FilterMenuButton</code><br><sub>The Filter / Display trigger with an active-count badge.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/filter-check-rows-dark.webp"><img src="docs/images/components/filter-check-rows-light.webp" alt="Filter rows" width="210"></picture><br><b>Filter rows</b><br><code>FilterCheckRow</code> · <code>FilterMenuSectionHeader</code><br><sub>Checkbox facets with counts for a Filter menu that stays open.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/display-radio-rows-dark.webp"><img src="docs/images/components/display-radio-rows-light.webp" alt="Display rows" width="195"></picture><br><b>Display rows</b><br><code>DisplayRadioRow</code><br><sub>Sort and column options; radio and checkbox rows line up.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/filter-menu-rows-dark.webp"><img src="docs/images/components/filter-menu-rows-light.webp" alt="Searchable menu rows" width="210"></picture><br><b>Searchable menu rows</b><br><code>FilterMenuSearchHeader</code> · <code>FilterMenuRow</code><br><sub>Type to filter a long menu; ↑/↓ and Return pick.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Display</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/badges-dark.webp"><img src="docs/images/components/badges-light.webp" alt="Badges" width="420"></picture><br><b>Badges</b><br><code>Badge</code> · <code>.badgeStyle(_:)</code> · <code>Badge(count:)</code> · <code>Badge.status</code><br><sub>One badge with semantic, count, status, solid and gradient styles.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/status-dot-pill-dark.webp"><img src="docs/images/components/status-dot-pill-light.webp" alt="Status pill" width="420"></picture><br><b>Status pill</b><br><code>StatusDotPill</code><br><sub>A dot and a label, lifted for contrast on dark.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/status-pill-dark.webp"><img src="docs/images/components/status-pill-light.webp" alt="Status pill (on/off)" width="255"></picture><br><b>Status pill (on/off)</b><br><code>StatusPill</code><br><sub>A bordered pill whose off state goes neutral with a hollow ring.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/key-hint-pill-dark.webp"><img src="docs/images/components/key-hint-pill-light.webp" alt="Key hint" width="225"></picture><br><b>Key hint</b><br><code>KeyHintPill</code><br><sub>Outlined key caps for footer hints like esc to cancel.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/spinner-shimmer-dark.webp"><img src="docs/images/components/spinner-shimmer-light.webp" alt="Spinner, shimmer and marquee" width="420"></picture><br><b>Spinner, shimmer and marquee</b><br><code>ThinkingSpinner</code> · <code>ShimmerTextOverlay</code> · <code>MarqueeText</code><br><sub>A tintable indeterminate spinner, a shimmer for "working" text, and a line that fades out where it doesn't fit and loops like a ticker on hover.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/numbers-keys-time-dark.webp"><img src="docs/images/components/numbers-keys-time-light.webp" alt="Numbers, keys and time" width="420"></picture><br><b>Numbers, keys and time</b><br><code>SlidingNumber</code> · <code>ShortcutKey</code> · <code>TimeAgoLabel</code> · <code>InfoButton</code><br><sub>Rolling digits, key caps, relative ages and a click-to-read hint.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/path-hover-chip-dark.webp"><img src="docs/images/components/path-hover-chip-light.webp" alt="Path chip" width="420"></picture><br><b>Path chip</b><br><code>PathHoverChip</code> · <code>PathHoverChip.code</code><br><sub>Morphs into a frosted chip with Copy and Reveal (or Run) on hover.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/terminal-output-dark.webp"><img src="docs/images/components/terminal-output-light.webp" alt="Terminal output" width="420"></picture><br><b>Terminal output</b><br><code>TerminalOutputView</code><br><sub>Collapsible stdout / stderr / system lines.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/empty-state-dark.webp"><img src="docs/images/components/empty-state-light.webp" alt="Empty state" width="420"></picture><br><b>Empty state</b><br><code>EmptyState</code> · <code>.contained()</code><br><sub>One empty state everywhere; <code>.contained()</code> for a section inside a page.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/timeline-dark.webp"><img src="docs/images/components/timeline-light.webp" alt="Timeline" width="315"></picture><br><b>Timeline</b><br><code>Timeline</code> · <code>TimelineItem</code><br><sub>An activity feed: dots or icons on one connector line, with the time trailing on each first line.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/carousel-dark.webp"><img src="docs/images/components/carousel-light.webp" alt="Carousel" width="390"></picture><br><b>Carousel</b><br><code>Carousel</code> · <code>PageControl</code><br><sub>Pages side by side that swipe, snap and page from the keyboard, with hover arrows, dots and optional autoplay that stays out of the way.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/markdown-view-dark.webp"><img src="docs/images/components/markdown-view-light.webp" alt="Markdown view" width="390"></picture><br><b>Markdown view</b><br><code>MarkdownView</code><br><sub>A document with headings, lists, quotes, links and fenced code, rendered at the library's sizes.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Data & progress</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/progress-bar-dark.webp"><img src="docs/images/components/progress-bar-light.webp" alt="Progress bar" width="420"></picture><br><b>Progress bar</b><br><code>ProgressBar</code><br><sub>Determinate with an optional label and percent, or an indeterminate sweep.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/progress-ring-dark.webp"><img src="docs/images/components/progress-ring-light.webp" alt="Progress ring" width="240"></picture><br><b>Progress ring</b><br><code>ProgressRing</code><br><sub>A determinate ring with a percentage or text in the middle.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/usage-bar-dark.webp"><img src="docs/images/components/usage-bar-light.webp" alt="Usage bar" width="420"></picture><br><b>Usage bar</b><br><code>UsageBar</code><br><sub>Stacked segments with a legend and total, or a meter that turns amber then red.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/tick-strip-dark.webp"><img src="docs/images/components/tick-strip-light.webp" alt="Tick strip" width="195"></picture><br><b>Tick strip</b><br><code>TickStrip</code><br><sub>One tick per period in its state's color, with a tooltip per tick.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/change-blocks-dark.webp"><img src="docs/images/components/change-blocks-light.webp" alt="Change blocks" width="165"></picture><br><b>Change blocks</b><br><code>ChangeBlocks</code><br><sub>Additions and deletions as blocks with compact counts.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/sparkline-dark.webp"><img src="docs/images/components/sparkline-light.webp" alt="Sparkline" width="300"></picture><br><b>Sparkline</b><br><code>Sparkline</code><br><sub>A tiny trend line with an optional area wash; gaps draw dashed.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/commit-graph-dark.webp"><img src="docs/images/components/commit-graph-light.webp" alt="Commit graph" width="420"></picture><br><b>Commit graph</b><br><code>CommitGraph</code> · <code>CommitGraphRef</code><br><sub>Git history as colored lanes: merge rings, rounded elbows where a branch leaves or rejoins, and pills for branches, remotes, tags and your own labels.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/time-series-chart-dark.webp"><img src="docs/images/components/time-series-chart-light.webp" alt="Time series chart" width="390"></picture><br><b>Time series chart</b><br><code>TimeSeriesChart</code> · <code>ChartSample</code><br><sub>Line or area on Swift Charts, one per series in the theme's marks, with a hover cursor and a card of the values under it.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/bar-chart-dark.webp"><img src="docs/images/components/bar-chart-light.webp" alt="Bar chart" width="390"></picture><br><b>Bar chart</b><br><code>BarChart</code> · <code>ChartBar</code> · <code>ChartLegend</code> · <code>.blissChartStyle()</code><br><sub>Rounded bars side by side or stacked, with the library's axes, grid and legend; the style modifier dresses any chart you build.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/stat-card-dark.webp"><img src="docs/images/components/stat-card-light.webp" alt="Stat card" width="420"></picture><br><b>Stat card</b><br><code>StatCard</code> · <code>StatChange</code><br><sub>A metric tile: title, value, a change pill that knows whether up was good, and a sparkline of recent readings.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Sections & forms</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/rounded-section-dark.webp"><img src="docs/images/components/rounded-section-light.webp" alt="Rounded section" width="420"></picture><br><b>Rounded section</b><br><code>RoundedSection</code> · <code>SettingsForm</code> · <code>DetailRow</code><br><sub>The settings and form card, with copyable and path rows.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/section-header-dark.webp"><img src="docs/images/components/section-header-light.webp" alt="Section header" width="420"></picture><br><b>Section header</b><br><code>SectionHeader</code><br><sub>A heading with a count capsule, a caption and a trailing action.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/info-rows-dark.webp"><img src="docs/images/components/info-rows-light.webp" alt="Info rows" width="420"></picture><br><b>Info rows</b><br><code>InfoRow.labeled</code> · <code>.status</code> · <code>.branch</code> · <code>.hint</code><br><sub>Prebuilt rows for status cards; a passing check tints the border, never fills it.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/settings-rows-dark.webp"><img src="docs/images/components/settings-rows-light.webp" alt="Settings rows" width="420"></picture><br><b>Settings rows</b><br><code>SettingsRow</code> · <code>SettingsToggleRow</code> · <code>SettingsActionRow</code><br><sub>Title and detail on the left, any control on the right.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/settings-table-of-contents-dark.webp"><img src="docs/images/components/settings-table-of-contents-light.webp" alt="Settings with contents" width="420"></picture><br><b>Settings with contents</b><br><code>SettingsScrollView</code> · <code>.settingsSection(_:)</code><br><sub>A rail that follows the section in view and jumps on click.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/option-cards-dark.webp"><img src="docs/images/components/option-cards-light.webp" alt="Option cards" width="420"></picture><br><b>Option cards</b><br><code>OptionCard</code> · <code>OptionCardGrid</code><br><sub>Pick one, with an icon, detail and optional badge.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/option-cards-plans-dark.webp"><img src="docs/images/components/option-cards-plans-light.webp" alt="Plan cards" width="420"></picture><br><b>Plan cards</b><br><code>OptionCardGrid(axis: .vertical)</code><br><sub>Stacked cards of equal height, like a pricing picker.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/option-cards-multiple-dark.webp"><img src="docs/images/components/option-cards-multiple-light.webp" alt="Multi-select cards" width="420"></picture><br><b>Multi-select cards</b><br><code>OptionCardGrid(selection: Set)</code><br><sub>Pick many, with checkboxes.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/wizard-radio-rows-dark.webp"><img src="docs/images/components/wizard-radio-rows-light.webp" alt="Wizard choices" width="330"></picture><br><b>Wizard choices</b><br><code>WizardRadioRow</code> · <code>RadioGlyph</code><br><sub>Large radio rows for the first step of a flow.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/wizard-step-rows-dark.webp"><img src="docs/images/components/wizard-step-rows-light.webp" alt="Wizard steps" width="300"></picture><br><b>Wizard steps</b><br><code>WizardStepRow</code><br><sub>Pending, current, running, done and failed, with details.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/form-field-dark.webp"><img src="docs/images/components/form-field-light.webp" alt="Form field" width="315"></picture><br><b>Form field</b><br><code>FormField</code> · <code>\.formFieldIsInvalid</code><br><sub>A title above the control and a hint or error under it; the error turns the field's line red.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/labeled-divider-dark.webp"><img src="docs/images/components/labeled-divider-light.webp" alt="Labeled divider" width="315"></picture><br><b>Labeled divider</b><br><code>LabeledDivider</code><br><sub>A hairline with "or", a date or any view set into it, centered or near one end.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Feedback</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/banners-dark.webp"><img src="docs/images/components/banners-light.webp" alt="Banners" width="420"></picture><br><b>Banners</b><br><code>Banner</code><br><sub>Inline info, success, warning and danger callouts with an action and dismiss.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/disclosure-section-dark.webp"><img src="docs/images/components/disclosure-section-light.webp" alt="Disclosure section" width="420"></picture><br><b>Disclosure section</b><br><code>DisclosureSection</code><br><sub>An accordion header; Space, Return, → and ← work on it.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/confirmation-sheet-dark.webp"><img src="docs/images/components/confirmation-sheet-light.webp" alt="Confirmation sheet" width="336"></picture><br><b>Confirmation sheet</b><br><code>.confirmationSheet(isPresented:…)</code><br><sub>An App Sheet for "are you sure": the question beside the ✕, Return confirms, Esc cancels.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/skeleton-dark.webp"><img src="docs/images/components/skeleton-light.webp" alt="Skeleton loading" width="420"></picture><br><b>Skeleton loading</b><br><code>.skeleton(isLoading:)</code> · <code>SkeletonBlock</code><br><sub>Placeholder shapes under one shimmer band; still under Reduce Motion.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Navigation</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/command-palette-dark.webp"><img src="docs/images/components/command-palette-light.webp" alt="Command palette" width="420"></picture><br><b>Command palette</b><br><code>.commandPalette(isPresented:commands:)</code> · <code>CommandPaletteCommand</code><br><sub>⌘K search with ranked matches, recents and full keyboard control.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/sidebar-dark.webp"><img src="docs/images/components/sidebar-light.webp" alt="Sidebar" width="201"></picture><br><b>Sidebar</b><br><code>Sidebar</code> · <code>SidebarRow</code> · <code>SidebarFilterRow</code><br><sub>Destinations with counts, saved filters, ⌘-number hints.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/slideout-panel-dark.webp"><img src="docs/images/components/slideout-panel-light.webp" alt="Slide-out panel" width="420"></picture><br><b>Slide-out panel</b><br><code>.slideoutPanel(isPresented:title:)</code><br><sub>A panel that slides over the trailing edge; click outside or Esc closes it.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/breadcrumbs-dark.webp"><img src="docs/images/components/breadcrumbs-light.webp" alt="Breadcrumbs" width="420"></picture><br><b>Breadcrumbs</b><br><code>Breadcrumbs</code><br><sub>Clickable path segments; the middle folds into a … menu when space runs out.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/underline-tab-bar-dark.webp"><img src="docs/images/components/underline-tab-bar-light.webp" alt="Underline tabs" width="420"></picture><br><b>Underline tabs</b><br><code>UnderlineTabBar</code><br><sub>A sliding underline with optional count chips and icons.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/step-indicator-dark.webp"><img src="docs/images/components/step-indicator-light.webp" alt="Step indicator" width="420"></picture><br><b>Step indicator</b><br><code>StepIndicator</code><br><sub>Dots for a wizard.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/window-title-bar-dark.webp"><img src="docs/images/components/window-title-bar-light.webp" alt="Window title bar" width="420"></picture><br><b>Window title bar</b><br><code>WindowTitleBar</code><br><sub>Leading and trailing controls around a centered title, with room for the traffic lights; the empty bar drags the window. <code>background: .progressiveBlur</code> blurs what scrolls under it.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/sidebar-collapsed-dark.webp"><img src="docs/images/components/sidebar-collapsed-light.webp" alt="Collapsed sidebar" width="420"></picture><br><b>Collapsed sidebar</b><br><code>Sidebar(isCollapsed:)</code> · <code>SidebarToggleButton</code><br><sub>Icons only, titles in tooltips and counts as dots; the toggle animates the width and the rows together.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/outline-list-dark.webp"><img src="docs/images/components/outline-list-light.webp" alt="Outline list" width="255"></picture><br><b>Outline list</b><br><code>OutlineList</code><br><sub>A tree with disclosure chevrons and one indent per level; one Tab stop where ← / → open and close and Space selects.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Tables & lists</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/bliss-table-dark.webp"><img src="docs/images/components/bliss-table-light.webp" alt="Table" width="420"></picture><br><b>Table</b><br><code>BlissTable</code> · <code>BlissTableColumn</code><br><sub>Sortable columns, checkbox selection with shift-click ranges, row taps.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/selection-bar-dark.webp"><img src="docs/images/components/selection-bar-light.webp" alt="Selection bar" width="390"></picture><br><b>Selection bar</b><br><code>.selectionBar(count:onClear:)</code> · <code>SelectionBarButton</code><br><sub>The floating bulk-action island; toasts lift to rest above it.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/divided-list-dark.webp"><img src="docs/images/components/divided-list-light.webp" alt="Divided list" width="420"></picture><br><b>Divided list</b><br><code>DividedForEach</code> · <code>.rowHover()</code> · <code>.rowTapAction</code><br><sub>Flat rows with a divider between each pair and one shared hover fill.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/flow-layout-dark.webp"><img src="docs/images/components/flow-layout-light.webp" alt="Flow layout" width="420"></picture><br><b>Flow layout</b><br><code>FlowLayout</code><br><sub>Wraps chips and tags onto as many lines as they need.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/reorderable-list-dark.webp"><img src="docs/images/components/reorderable-list-light.webp" alt="Reorderable list" width="270"></picture><br><b>Reorderable list</b><br><code>ReorderableList</code><br><sub>Drag a row by its grip and the others slide out of the way; ⌥↑ / ⌥↓ move it from the keyboard.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/pagination-dark.webp"><img src="docs/images/components/pagination-light.webp" alt="Pagination" width="315"></picture><br><b>Pagination</b><br><code>Pagination</code><br><sub>Previous, the page numbers and next as compact buttons; the current page is the filled one, skipped runs fold into an ellipsis.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Layout & people</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/avatars-dark.webp"><img src="docs/images/components/avatars-light.webp" alt="Avatars" width="390"></picture><br><b>Avatars</b><br><code>Avatar</code><br><sub>Image or initials on a name-hashed color, with presence states.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/avatar-stack-dark.webp"><img src="docs/images/components/avatar-stack-light.webp" alt="Avatar stack" width="315"></picture><br><b>Avatar stack</b><br><code>AvatarStack</code><br><sub>Overlapping avatars with +N and a tooltip of names.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/inspector-split-dark.webp"><img src="docs/images/components/inspector-split-light.webp" alt="Inspector split" width="420"></picture><br><b>Inspector split</b><br><code>InspectorSplit</code><br><sub>A resizable inspector, pinned beside the content or as a drawer.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/code-field-dark.webp"><img src="docs/images/components/code-field-light.webp" alt="Code field" width="420"></picture><br><b>Code field</b><br><code>CodeField</code> · <code>CodeHighlighter</code><br><sub>Syntax-highlighted input for shell and YAML, or your own rules.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/person-row-dark.webp"><img src="docs/images/components/person-row-light.webp" alt="Person row" width="315"></picture><br><b>Person row</b><br><code>PersonRow</code><br><sub>Avatar, name and a detail line with a trailing slot for a badge, a role or a button.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/kanban-board-dark.webp"><img src="docs/images/components/kanban-board-light.webp" alt="Kanban board" width="420"></picture><br><b>Kanban board</b><br><code>KanbanBoard</code> · <code>KanbanColumn</code><br><sub>Columns of cards that drag within a column or into another, the rest sliding to make room; ⌥ arrows move a card from the keyboard.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/resizable-split-dark.webp"><img src="docs/images/components/resizable-split-light.webp" alt="Resizable split" width="420"></picture><br><b>Resizable split</b><br><code>ResizableSplit</code><br><sub>Two panes and a divider you drag, nudge with the arrow keys or double-click to reset; the width is clamped and can persist.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/code-block-dark.webp"><img src="docs/images/components/code-block-light.webp" alt="Code block" width="390"></picture><br><b>Code block</b><br><code>CodeBlock</code><br><sub>A read-only snippet in the editor's colors, with line numbers and a copy button; long lines scroll sideways.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/infinite-canvas-dark.webp"><img src="docs/images/components/infinite-canvas-light.webp" alt="Infinite canvas" width="420"></picture><br><b>Infinite canvas</b><br><code>InfiniteCanvas</code> · <code>CanvasViewport</code> · <code>CanvasZoomControl</code><br><sub>A board that pans on two-finger scroll and zooms around the pointer. Content sits in canvas coordinates, the dot grid thins out as you zoom away, and the zoom control fits everything in one click.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Sheets & actions</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/sheet-dark.webp"><img src="docs/images/components/sheet-light.webp" alt="App sheet" width="360"></picture><br><b>App sheet</b><br><code>.appSheet</code> · <code>AppSheetScaffold</code> · <code>SheetHeader</code><br><sub>Hugs its content, scales from the click point, nests, and is modal for the keyboard too.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/action-bar-dark.webp"><img src="docs/images/components/action-bar-light.webp" alt="Action bar" width="360"></picture><br><b>Action bar</b><br><code>ActionBar</code><br><sub>The footer: side actions lead, Cancel sits directly left of the action.</sub></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Menus, toasts & overlays</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/menu-rows-dark.webp"><img src="docs/images/components/menu-rows-light.webp" alt="Menu rows" width="240"></picture><br><b>Menu rows</b><br><code>.floatingMenu</code> · <code>PopupMenuService</code> · <code>QuickActionMenuItem</code> · <code>.blissContextMenu</code> · <code>MenuDivider</code><br><sub>Menus open from the trigger's corner, right-click menus at the pointer, and both run from the keyboard. (Drawn inline here; the real one is a panel.)</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/toasts-dark.webp"><img src="docs/images/components/toasts-light.webp" alt="Toasts" width="420"></picture><br><b>Toasts</b><br><code>ToastService</code> · <code>.globalToast()</code><br><sub>Pills that stack into a deck, fan out on hover, and expand errors into a card.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/progress-overlay-dark.webp"><img src="docs/images/components/progress-overlay-light.webp" alt="Progress overlay" width="345"></picture><br><b>Progress overlay</b><br><code>ProgressOverlay</code><br><sub>A card for long imports and scans.</sub></td>
    <td width="50%"></td>
  </tr>
</table>

</details>

<details open>
<summary><b>Themes</b></summary>

<table>
  <tr>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/theme-cards-dark.webp"><img src="docs/images/components/theme-cards-light.webp" alt="Theme cards" width="390"></picture><br><b>Theme cards</b><br><code>ThemeCard</code><br><sub>A swatch per theme, built-in or registered.</sub></td>
    <td width="50%" valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/components/appearance-settings-dark.webp"><img src="docs/images/components/appearance-settings-light.webp" alt="Appearance settings" width="390"></picture><br><b>Appearance settings</b><br><code>AppearanceSettings</code><br><sub>The drop-in pane: Light / Dark / System, accent, theme.</sub></td>
  </tr>
</table>

</details>

Run the catalog to see them all (`-page table` opens on a page):

```bash
swift run BlissCatalog
```

## Using this repo as a template

BlissUI is set up as a GitHub template repository. **Use this template → Create a new repository** gives you the package, the test targets (including `BlissUIPublicAPITests`, which compiles only against the public API), CI, and the issue and PR templates. [CLAUDE.md](CLAUDE.md) holds the design-system rules the components follow.

## License

MIT — see [LICENSE](LICENSE).
