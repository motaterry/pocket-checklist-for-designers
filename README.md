# Floating Pocket Checklist

A native macOS menubar app that provides a floating, always-on-top checklist panel for designers. Toggle with ⌥⌘K, drag around your screen, and keep your design quality checklist visible while working.

## Features

- **Always-on-top floating panel** - stays visible over all windows
- **Global hotkey toggle** (⌥⌘K) - instant access without losing focus
- **Draggable & resizable** - position and size remembered across launches
- **Profile-based checklists** - different lists for different design phases
- **Template system** - JSON-based, importable/exportable
- **Cross-Space support** - works on all macOS Spaces and fullscreen apps

## Quick Start

1. Open `app/FPC/FPC.xcodeproj` in Xcode
2. Build and run (⌘R)
3. Look for the checklist icon in your menubar
4. Press ⌥⌘K to toggle the floating panel

## Profiles

- **New Feature**: States, tooltips, accessibility, edge cases
- **Existing Feature**: Regression testing, i18n, overflow handling
- **Handoff**: Dev notes, assets, specifications

## Keybindings

- `⌥⌘K` - Toggle floating panel
- `⌘N` - Add new checklist item
- `⌘⌫` - Delete selected item
- `⌘↑/↓` - Reorder items

## Permissions

No special permissions required for MVP. Future OCR features will request Screen Recording permission only when first used.

## Prototype

Try the Hammerspoon prototype in `/prototype/hammerspoon/init.lua` for immediate testing.

## Roadmap

- [ ] OCR auto-scan for missing design elements
- [ ] Snap to screen edges
- [ ] Opacity slider ("ghost mode")
- [ ] Menubar badge with unchecked count
- [ ] Drag-and-drop template import

## License

MIT License - see LICENSE file for details.
