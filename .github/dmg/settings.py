# dmgbuild settings for the Quorra install window. package-dmg.sh passes `app`, `notices` and `background` with -D.
format = "UDZO"
filesystem = "APFS"

files = [(defines["app"], "Quorra.app"), (defines["notices"], "THIRD_PARTY_NOTICES.md")]
symlinks = {"Applications": "/Applications"}

# background@2x.png is found beside this file and combined with it for Retina displays.
background = defines["background"]

# Points. The height includes the 32-point title bar, and the positions match the artwork in background.svg.
window_rect = ((240, 240), (660, 420))
icon_size = 128
text_size = 13
icon_locations = {
    "Quorra.app": (165, 180),
    "Applications": (508, 180),
    # Below the opening view, so it is one scroll away and nothing competes with the drag.
    "THIRD_PARTY_NOTICES.md": (165, 500),
}

# Leave hide_extensions unset: it adds Finder metadata to the app, and `codesign --verify --strict` then rejects it.
