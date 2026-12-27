# NEO MAPS — iOS starter project

Target: CitiJungle Neo GPS DM56 + iPhone + GloryFitPro ecosystem.

## Current prototype scope
- SwiftUI iPhone app with Apple MapKit map.
- CoreLocation current location and speed.
- Destination search and driving route preview.
- CoreBluetooth BLE scan, connect, GATT service/characteristic discovery.
- Read/Notify diagnostics for reverse engineering.

## Important limitations
This is a source-code prototype, not a verified DM56 navigation integration.
The BLE layer deliberately does not write unknown commands to the watch.
The app does not yet send turn-by-turn instructions to the DM56 display.
A watch may allow only one active BLE central connection; GloryFitPro may need
to be disconnected during protocol tests. Do not unpair or reset the watch yet.

## Build without owning a Mac
1. Create a GitHub repository and upload this folder.
2. Create a Codemagic account and connect the repository.
3. Select the `codemagic.yaml` workflow.
4. Run the build. Codemagic uses a hosted Mac.
5. The current workflow creates an **unsigned IPA payload for build validation**.
   It is not installable on a normal iPhone until it is signed.

## To create an installable IPA
Configure iOS code signing in Codemagic:
- Apple Developer Program membership (recommended for TestFlight / Ad Hoc).
- App Store Connect API key or supported automatic signing connection.
- Bundle ID: `com.neomaps.companion`.
- Choose TestFlight or Ad Hoc distribution and configure provisioning.
Then enable Codemagic's signing and IPA export workflow. Do not upload Apple
private keys or passwords into chat.

## Local Xcode project generation
Install XcodeGen, then run:
    xcodegen generate
Open `NEOMaps.xcodeproj` in Xcode.

## DM56 BLE test procedure
1. Keep GloryFitPro installed and note current pairing state.
2. Temporarily disconnect the watch inside GloryFitPro before scanning.
3. In NEO MAPS > Watch, scan and note candidate names/RSSI.
4. Connect only to the likely DM56 device.
5. Save service UUIDs, characteristic UUIDs, and properties.
6. Repeat while observing GloryFitPro behavior separately.
7. Do not write to unknown characteristics. Determine protocol and checksum first.

## Privacy
Location and Bluetooth are sensitive. Use permissions only while needed.
The prototype does not upload location data to a server.
