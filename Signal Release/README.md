# Signal for Firefox

Signal is a minimal desktop Firefox theme. Light uses pale blue and muted teal. Dark uses midnight navy and cool cyan. Auto switches between the two with your system appearance.

## Install and switch themes

1. Save the signed `.xpi` files you want to use. In Firefox, open `about:addons`, select the gear, and choose **Install Add-on From File**. Pick one `.xpi` at a time.
2. Under **Themes**, select **Enable** next to Signal Light, Signal Dark or Signal Auto. Firefox keeps the installed themes between restarts.
3. If Firefox Color is controlling your appearance, disable it under **Extensions** before enabling a Signal theme. It can be enabled again if you want to return to its saved presets.

The native themes target Firefox 157 or later. The optional profile styles were tested in Firefox 162. You can still choose **Website appearance** in Firefox's **Appearance** settings. The profile styles use the selected Signal scheme for Firefox's own controls.

## Add the 4 px corners and soft teal icons

The themes install the colours and header artwork. Version 1.2.1 also includes native thumbnails in **Themes**. Firefox loads the 4 px corners, icon tint, detailed built-in page styling, and thumbnails for Signal 1.2.0 from a separate profile folder.

1. Unzip **Signal Profile Styles.zip**. In Firefox, open `about:support` and use **Show in Finder** or **Open Folder** next to **Profile Folder**.
2. If your profile has no `chrome` folder, copy the supplied `chrome` folder into it. If you already have a `chrome` folder, copy the supplied folder inside it and rename the copy to `signal`. Add `@import url("signal/userChrome.css");` at the top of your own `userChrome.css`, and `@import url("signal/userContent.css");` at the top of your own `userContent.css`. Create either file if you need it.
3. Open `about:config` and set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`. Restart Firefox.

The soft teal tint applies to bookmark favicons in the toolbar and menus, extension icons, and ordinary icons in the Downloads toolbar and panel. The Firefox account avatar has a lighter tint so more of the original photo shows through. A stronger teal marks new completed downloads. The progress ring, warning colours and status badges use Firefox's own styling. To remove the extra styling, remove the files or imports you added and restart Firefox. [Mozilla's profile CSS guide](https://support.mozilla.org/en-US/kb/contributors-guide-firefox-advanced-customization)

## Prepare a release

`python3 'Signal Release/build.py'` rebuilds the three source ZIPs in **For Mozilla** and the profile styles archive from the workspace. On a Mac with Swift installed, run `swift 'Signal Release/build-previews.swift'` first if you have changed the theme palettes or trace artwork. Submit each theme ZIP in the Mozilla Add-ons Developer Hub using the self-distribution option. Share the signed `.xpi` files returned by Mozilla, together with the optional profile styles archive. [Mozilla's signing and distribution guide](https://extensionworkshop.com/documentation/publish/signing-and-distribution-overview/)

To build one shareable archive, save Mozilla's signed files in **Signed Themes** as `Signal Light.xpi`, `Signal Dark.xpi` and `Signal Auto.xpi` and rerun the build. The resulting **Signal for Firefox.zip** includes the three signed themes, the profile styles and this guide.

## Licence

Signal's source, profile styles and original artwork are available under the BSD Zero Clause Licence (0BSD). You can use, change and redistribute them for any purpose, including commercially, without keeping a credit or licence notice. See the included `LICENSE` file.
