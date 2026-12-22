# AppKit menu bar

Status: approved by AJ on 22 December 2026 after trying a working demo. All three layers are built. The same day, after using it and trying five more demos, AJ replaced hovering with clicking.

The goal, in AJ's words: "a user doesn't need to run to the app to control things." The menu bar menu operates everything in Quorra, and its job is to manage that complexity rather than hide it.

## The design

**Flip the switch to turn something on or off. Click the name for everything else.**

```
▭  astrocompute:ilttu:organizationadmin           [on ]  ›
   Available to every app on this Mac
──────────────────────────────
●  astrocompute                                          ›
   Signed in until 21:40
──────────────────────────────
⌁  build-agent                                    [off]  ›
   Endpoint off, serves acme:dev
──────────────────────────────
▪  office                                         [on ]  ›
   VPN connected
▤  orders                                         [on ]  ›
   Database on localhost:5432, 2 clients
──────────────────────────────
New                                                      ›
Settings…                                               ⌘,
Open Quorra                                             ⌘O
──────────────────────────────
Quit Quorra                                             ⌘Q
```

- **Every endpoint, session, VPN and database is a row**, with one control. The subtitle says what it is and how it is doing, so groups need no headers.
- **A switch doesn't close the menu**, so several things can be changed in one visit, and rows follow what is happening while the menu is open.
- **A button replaces the switch only when a row needs one step from the user**: Sign In, Repair, Retry, Set Up, or Cancel while signing in. A signed-in session has no control, so it can't be signed out by accident.
- **Nothing opens until it is clicked.** Moving over a row only highlights it, so reaching for a switch never opens a submenu that then has to be closed. Clicking the name again closes its submenu. New works the same way. Right Arrow, Return and Space open the highlighted row. A submenu inside a submenu, such as a profile's commands or Recent Requests, still opens on hover, as in any menu.
- **The submenu has everything else** as standard menu items, and starts with the row's own control so the keyboard reaches it. Only This Mac's profiles have a second level, for copying a profile's credentials.
- **Turning something on does what has to come first.** It signs in when the session needs it, and a database connects its VPN.
- **A failure is written on the row** instead of opening the window. When it is too long for the row, the submenu starts with it in full.
- **The icon** dims while something is under way, shows a badge when something needs the user, and a tick for a moment after a copy.
- **Sessions, profiles, endpoints, VPNs and databases can be added, edited and deleted without the main window.** Forms open in windows of their own.

Still only in the main window: seeing credentials on screen (the menu copies them), full request and event logs (the menu shows the last ten), a VPN's routes, editing or deleting a saved database credential, choosing favourites, and first-run setup. Every submenu has Show in Quorra.

## Decisions

- **A native menu, not a panel.** AJ, 22 December 2026: progress doesn't have to be shown in the menu.
- **Custom rows for the items; standard items everywhere else.** AJ, the same day, replacing an earlier choice of standard rows only: "If you need to move to custom menu rows to be able to facilitate the UI that we need, then we should do that."
- **Click, not hover.** AJ, 22 December 2026: "Because of the way the hover is, to close the menu once you open it, you have to click somewhere not on the menu", and the switch "is a click. And so in order to click it, it triggers the hover action." AJ turned down opening a row in place because "it resizes the menu window continuously". Panels were also tried, and on macOS 27 the menu bar icon doesn't reliably close one.
- **No ⌥ alternates, no Start and Connect submenus.** The first version had both and AJ found it over-engineered.
- **Check for Updates left the menu.** It is in the app menu and in Settings, About.
- **Copy Credentials writes the bash and zsh form.** A profile's submenu also has fish and PowerShell. The main window's shell choice isn't saved, so there is nothing to follow.

## Structure

- `QuorraAppLogic/MenuBar`: `MenuBarSnapshot` (plain values read from the store and models), `MenuBarContent` (a pure function to items, submenus and app items), `MenuBarItem`, `MenuBarRow` and `MenuBarAction`. Actions never carry a secret; it is read when the action runs.
- `App/MenuBar/MenuBarController`: owns the status item, observes the models, and runs actions.
- `App/MenuBar/MenuBarItemView`: the custom row, and New, which is drawn like a standard item. `MenuBarRenderer`: standard items.
- `App/Views/FormWindow`: one scene for every form. `App/Views/ObjectDeletion`: deletion shared with the main window.
- `App/Runtime/SceneActions`: SwiftUI's window-opening actions for AppKit code.

## Findings (macOS 27)

- `NSSwitch` and SwiftUI's switch style are drawn grey in a menu, on or off, because a menu's window is never key. The row draws its own.
- A menu's event loop can take the mouse-up before a SwiftUI button sees it, so the hosting view tracks the click with `nextEvent(matching:)`, as AppKit's controls do.
- In a menu item's hosting view, SwiftUI's `.global` space is the whole menu's window. The control's frame has to be measured in a named space.
- Read from inside the app, a menu item's hosting view showed no SwiftUI accessibility elements, so the view describes the row itself. VoiceOver hasn't been tried.
- AppKit has no setting that opens submenus only on a click, but it never shows a submenu without items, and shows one as soon as it is filled. Each row's submenu is filled by the click and emptied when it closes.
- `menuNeedsUpdate(_:)` is sent for a submenu only the first time its row is highlighted while the menu is open, so it can't decide what a later hover shows.
- A submenu opened with the keyboard has to be filled in `menuWillOpen(_:)`. Filled any later it opens, but the keyboard stays in the main menu. `NSMenu.h` advises against changing items there; it works on macOS 27.
- Pressing the mouse on a row closes its open submenu before the row's view gets the click.
- A menu item with both a submenu and an action performs the action on a click. The action must be set after the submenu.
- A menu opened from inside a main-queue block holds up every main-actor task until it closes. `NSStatusItem.menu` doesn't.
- `openWindow` and `openSettings` read in the `App` struct work with no window on screen. Apple doesn't document reading them there.
- Without a `MenuBarExtra`, closing the main window quits the app unless `applicationShouldTerminateAfterLastWindowClosed` returns `false`.

## Layers

1. `refactor(menubar)`: the snapshot, content and actions, with tests. No visible change.
2. `feat(menubar)`: the status item, rows and controller replace `MenuBarExtra`.
3. `feat(menubar)`: New, Edit and Delete, the form windows, and the sign-in page of the site.

Still to check by hand: real mouse clicks, VoiceOver, and a live VPN and database.

## Sources

- The menu bar: https://developer.apple.com/design/human-interface-guidelines/the-menu-bar
- `NSMenuItem.view`: https://developer.apple.com/documentation/appkit/nsmenuitem/view
- `menuNeedsUpdate(_:)`: https://developer.apple.com/documentation/appkit/nsmenudelegate/menuneedsupdate(_:)
- `Window`: https://developer.apple.com/documentation/swiftui/window
