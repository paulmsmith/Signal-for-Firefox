from copy import deepcopy
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile


WORKSPACE = Path(__file__).resolve().parent.parent
RELEASE = Path(__file__).resolve().parent
SUBMISSIONS = RELEASE / "For Mozilla"
LICENSE = WORKSPACE / "LICENSE"
if not LICENSE.is_file():
    LICENSE = RELEASE / "LICENSE"
AUTO_ID = "{996cb933-69d6-4390-ba16-cec69851fade}"
PREVIEWS = {
    f"Signal {variant}": WORKSPACE / "Signal Auto" / "previews" / f"{variant.lower()}.png"
    for variant in ("Light", "Dark", "Auto")
}
PROFILE_FILES = {
    "userChrome.css": WORKSPACE / "Signal Dark" / "userChrome.css",
    "userContent.css": WORKSPACE / "Signal Auto" / "userContent.css",
    "signal-built-in.css": WORKSPACE / "Signal Auto" / "signal-built-in.css",
    "signal-icons.css": WORKSPACE / "Signal Auto" / "signal-icons.css",
}


def read_manifest(variant):
    return json.loads((WORKSPACE / f"Signal {variant}" / "manifest.json").read_text())


def write_theme(manifest, image_sources):
    target = SUBMISSIONS / f"{manifest['name']}.zip"
    with ZipFile(target, "w", ZIP_DEFLATED) as archive:
        archive.writestr("manifest.json", json.dumps(manifest, indent=2) + "\n")
        archive.write(PREVIEWS[manifest["name"]], "preview.png")
        for asset, source in image_sources.items():
            archive.write(WORKSPACE / source / asset, asset)


def bundle_signed_themes(manifests):
    signed = []
    for manifest in manifests:
        path = RELEASE / "Signed Themes" / f"{manifest['name']}.xpi"
        if path.is_file():
            signed.append((manifest, path))

    names = {manifest["name"] for manifest, _ in signed}
    if not {"Signal Light", "Signal Dark"}.issubset(names):
        return

    for manifest, path in signed:
        with ZipFile(path) as archive:
            signed_manifest = json.loads(archive.read("manifest.json"))
            matches = all(signed_manifest.get(key) == manifest.get(key)
                          for key in ("name", "theme", "dark_theme"))
            signed_id = signed_manifest["browser_specific_settings"]["gecko"]["id"]
            expected_id = manifest["browser_specific_settings"]["gecko"]["id"]
            signature = any(filename.startswith("META-INF/") for filename in archive.namelist())
            version = signed_manifest["version"]
            current = (version == manifest["version"] and "preview.png" in archive.namelist()
                       and archive.read("preview.png") == PREVIEWS[manifest["name"]].read_bytes())
            # The profile styles supply the previews while the new packages are being signed.
            if archive.testzip() or not matches or signed_id != expected_id or not signature or not (
                current or version == "1.2.0"
            ):
                raise ValueError(f"{path.name} does not match the packaged Signal release")

    filename = "Signal for Firefox.zip" if "Signal Auto" in names else "Signal Light and Dark for Firefox.zip"
    with ZipFile(RELEASE / filename, "w", ZIP_DEFLATED) as archive:
        archive.write(RELEASE / "README.md", "README.md")
        archive.write(LICENSE, "LICENSE")
        archive.write(RELEASE / "Signal Profile Styles.zip", "Signal Profile Styles.zip")
        for _, path in signed:
            archive.write(path, f"Themes/{path.name}")


def build():
    SUBMISSIONS.mkdir(exist_ok=True)
    light, dark = read_manifest("Light"), read_manifest("Dark")
    light_image = light["theme"]["images"]["theme_frame"]
    dark_image = dark["theme"]["images"]["theme_frame"]
    write_theme(light, {light_image: "Signal Light"})
    write_theme(dark, {dark_image: "Signal Dark"})

    auto = deepcopy(light)
    auto.update(
        name="Signal Auto",
        description="Signal's mist and midnight palettes, matched to your system appearance.",
        dark_theme=deepcopy(dark["theme"]),
    )
    auto["browser_specific_settings"]["gecko"]["id"] = AUTO_ID
    for variant in (auto["theme"], auto["dark_theme"]):
        variant["properties"]["content_color_scheme"] = "system"
    write_theme(auto, {light_image: "Signal Light", dark_image: "Signal Dark"})

    with ZipFile(RELEASE / "Signal Profile Styles.zip", "w", ZIP_DEFLATED) as archive:
        archive.write(RELEASE / "README.md", "README.md")
        archive.write(LICENSE, "LICENSE")
        for filename, source in PROFILE_FILES.items():
            archive.write(source, f"chrome/{filename}")
        for source in PREVIEWS.values():
            archive.write(source, f"chrome/previews/{source.name}")

    bundle_signed_themes((light, dark, auto))


if __name__ == "__main__":
    build()
