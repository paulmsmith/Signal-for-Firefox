# Signal for Firefox

Signal is a minimal theme for desktop Firefox, with cool colours and a fine instrument-panel trace across the tab bar.

- **Signal Light** uses pale blue and muted teal.
- **Signal Dark** uses midnight navy and muted cyan.
- **Signal Auto** follows your system appearance.

![Signal Auto preview showing the light and dark palettes](Signal%20Auto/previews/auto.png)

## Install

[Install Signal Auto from Firefox Add-ons](https://addons.mozilla.org/en-GB/firefox/addon/signal-auto/)

1. Download the [latest Signal bundle](https://github.com/paulmsmith/signal-for-firefox/releases/latest) and unzip it.
2. In Firefox 157 or later, open `about:addons`, select the gear and choose **Install Add-on From File**. Pick a signed `.xpi` from the `Themes` folder. Repeat for any other variant you want to keep installed.
3. Under **Themes**, select **Enable** next to the variant you want to use. You can switch between installed variants from this list.

## Optional profile styles

The profile styles add 4 px corners, soft teal bookmark and extension icons, and matching controls on New Tab, Settings and other built-in pages. Extension badges keep their original colours. The styles also supply previews for older Signal versions.

1. Unzip `Signal Profile Styles.zip`. In Firefox, open `about:support` and use **Show in Finder** or **Open Folder** next to **Profile Folder**.
2. Copy the supplied `chrome` folder into your profile folder. If your profile already has a `chrome` folder, copy the supplied folder inside it as `signal` and add `@import url("signal/userChrome.css");` to the top of your existing `userChrome.css`. Add `@import url("signal/userContent.css");` to the top of your existing `userContent.css`. Create either file if needed.
3. In `about:config`, set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`, then restart Firefox.

To remove the extra styling, remove the files or imports you added and restart Firefox. [Mozilla's profile CSS guide](https://support.mozilla.org/en-US/kb/contributors-guide-firefox-advanced-customization)

## Build or remix

Edit the Light and Dark palettes in their `manifest.json` files. The build script combines them to make Auto. The profile CSS lives in `Signal Auto` and `Signal Dark`.

```sh
python3 'Signal Release/build.py'
```

The script builds the three theme ZIPs under `Signal Release/For Mozilla` and the optional profile styles archive. If you change the palettes or trace artwork, regenerate the previews first with `swift 'Signal Release/build-previews.swift'` on a Mac with Swift installed.

Before submitting a remix to Mozilla, give it its own Gecko add-on IDs. Update the Light and Dark manifests and `AUTO_ID` in the build script. If you use the profile styles with your remix, update the matching theme IDs in the CSS as well. [Mozilla's signing guide](https://extensionworkshop.com/documentation/publish/signing-and-distribution-overview/)

## Licence

Signal's source, profile styles and original artwork are available under the BSD Zero Clause Licence (0BSD). You can use, remix and redistribute them for any purpose, including commercially, without keeping a credit or licence notice. See [LICENSE](LICENSE).
