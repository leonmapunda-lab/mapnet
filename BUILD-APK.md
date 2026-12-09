# Build the MapNET Wi-Fi Android app (APK)

The APK is built on a free cloud build server, because building Android apps needs the
Android SDK (several GB). Pick one of the two ways below. Both give you an `.apk` file you
can copy to an Android phone and install.

## Option A – GitHub (no software to install)

1. Create a free account at https://github.com and a new **private** repository, e.g. `mapnet`.
2. On the repository page click **uploading an existing file** and drag in everything from
   the unzipped `mapnet` folder (including the hidden `.github` folder), then **Commit changes**.
   *(Or with Git: `git init && git add . && git commit -m "MapNET" && git push`.)*
3. Open the **Actions** tab › **Android APK** › **Run workflow**. In *API address* put the
   address of your MapNET server (you can also change it later inside the app). Click **Run workflow**.
4. Wait about 15–20 minutes until the run shows a green tick. Open the run and download
   **MapNET-WiFi-apk** under *Artifacts*. Unzip it to get `MapNET-WiFi-<n>.apk`.

## Option B – Expo EAS (needs Node.js 20+ on your computer)

```
cd mapnet
npm install
cd apps/mobile
npx eas-cli login                 # free account at https://expo.dev
npx eas-cli build -p android --profile preview
```
When the build finishes, EAS shows a download link and QR code for the APK.

## Install on the phone

1. Copy the `.apk` to the phone (USB cable, WhatsApp to yourself, Google Drive, or Bluetooth).
2. Tap the file. If Android asks, allow **Install unknown apps** for the app you opened it from.
3. Tap **Install**, then **Open**. Play Protect may warn that the app is unknown – tap
   **More details › Install anyway** (this is normal for apps not from the Play Store).

## Connect the app to your MapNET server

The app needs a running MapNET server.

* **Demo on your own computer:** start MapNET with `START-MapNET.bat`, connect the phone to the
  **same Wi-Fi** as the computer, and find the computer's address (Command Prompt › `ipconfig` ›
  *IPv4 Address*, e.g. `192.168.1.20`). In the app tap **Server** on the login screen, type the
  address with the port shown by START-MapNET.bat, e.g. `192.168.1.20:8080`, and tap **Save**.
  If it cannot connect, allow Docker Desktop through Windows Firewall (Private networks).
* **Live server:** use your public address, e.g. `https://api.mapnet.co.tz`.

Log in with any phone number. In the demo no real SMS is sent – the code is shown on screen
as **Demo code**. Demo customer with prepaid bundles: `0756123123`.
