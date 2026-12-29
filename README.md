<h1 align="center">
  <img src="Resources/vid/ice-bar.gif" width="100%" alt="Ice for macOS — a mail badge updates in Ice Bar, then the panel closes and reopens beneath the menu bar">
</h1>

<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a>
  &nbsp;&nbsp; / &nbsp;&nbsp;
  <a href="#installation">Install</a> · <a href="#set-up-ice-bar">Set up Ice Bar</a> · <a href="#donate">Donate</a>
</p>

**Ice** keeps the Mac menu bar clear without making you hunt for hidden apps. Keep the icons you use every day in sight and open the rest in **Ice Bar**, a small panel below the menu bar.

This is [dplei’s fork](https://github.com/dplei/Ice), focused on Ice Bar and macOS 27. The [animation](script/README.md#render-the-readme-animation) uses sample icons and notifications.

## What changes in this fork

- **Recognize hidden apps.** Ice Bar reuses native menu bar icons when available. While the panel is open, it checks the Dock for notification dots and counts every two seconds.
- **Keep your place.** The last set of icons stays visible during a rescan. Clicking an item no longer brings Ice Settings to the front.
- **Open system menus with one click.** On macOS 27.3.1 and later, macOS handles clicks on Wi-Fi, battery, Control Center and the clock directly. [Testing notes in Chinese](docs/ice-bar-macos-27.md)

## Installation

Ice targets **macOS 14 or later**. This fork has no published binaries yet. The build script uses **Apple silicon** and requires Xcode.

```sh
git clone https://github.com/dplei/Ice.git
cd Ice
./script/build.sh
```

Open `release/Ice.dmg` and drag **Ice** to **Applications**. Quit any other copy of Ice before launching this build. The script replaces the contents of `release/` on each run.

> [!IMPORTANT]
> **First launch on macOS.** Release builds are self-signed and have not been notarized by Apple. If Gatekeeper says the developer cannot be verified, first confirm that you built Ice yourself or downloaded it from [dplei/Ice Releases](https://github.com/dplei/Ice/releases). After trying to open Ice, go to **System Settings → Privacy & Security → Open Anyway** and confirm. If macOS reports malware or a damaged app, stop and check the download. [Apple’s guide](https://support.apple.com/en-us/102445)

### Updates

Release builds check this fork’s GitHub Releases through Sparkle. Ice verifies the signed update feed and the downloaded archive before extraction. Change automatic checks in **Ice Settings → About**.

**Switching from another build?** Install this fork manually once. Older copies may still check upstream. Debug builds and local builds without a Sparkle public key skip update checks. To update a source build, run `git pull --ff-only`, rebuild and replace the app.

## Permissions

Open **System Settings → Privacy & Security**. Ice requires **Accessibility** to find and arrange menu bar items. **Screen Recording** is optional for basic use. Grant it to capture native icon images and use appearance features. Locally signed builds may need permission again after a rebuild.

## Set up Ice Bar

1. Right-click the Ice icon (a dot by default) and choose **Ice Settings…**.
2. Under **General**, enable **Use Ice Bar**. Choose **Ice Cube** under **Ice icon** to match the demo.
3. In **Menu Bar Layout**, drag an icon from **Visible** to **Hidden**. Enable **Advanced → Enable always-hidden section** if you want a separate group for rarely used apps.
4. Click the Ice icon to open the panel. If an app is missing, use the refresh button. Ice may briefly reveal hidden items during the scan.

On macOS 27, the spacing control affects third-party icons. macOS sets the spacing for its own items.

## Donate

<p align="center">If Ice makes your menu bar easier to use, you can help <a href="https://github.com/dplei">@dplei</a> maintain this fork.</p>

<p align="center">
  <a href="https://ko-fi.com/dplay0216"><img alt="Ko-fi" src="https://img.shields.io/badge/Ko--fi-Worldwide-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white"></a>
  &nbsp;
  <a href="https://afdian.com/a/feedmycode"><img alt="Afdian: WeChat Pay / Alipay" src="https://img.shields.io/badge/Afdian-WeChat%20%7C%20Alipay-946CE6?style=for-the-badge"></a>
</p>

## Contributing and credits

See the [development and regression checks](script/README.md#ice-bar-regression-checks). For Ice Bar changes, please include your macOS version and the steps you used to test them in your pull request.

Built on [Jordan Baird’s original Ice](https://github.com/jordanbaird/Ice) and [cavaldos/Ice](https://github.com/cavaldos/Ice). Thanks to everyone who contributed to those projects and this fork. Licensed under [GPL-3.0](LICENSE).
