DIGITAL SOLUTION - WHATSAPP WEB INSTALLER STARTER PACKAGE
Release: PeriService v1.0.60

FILES
- index.html: the landing page to host on GitHub Pages or another HTTPS host.
- Install-DigitalSolutionLauncher.bat: one-time per-Windows-user protocol registration.
- DigitalSolutionLauncher.ps1: downloads the approved MSI, verifies SHA256, and invokes msiexec quietly.

VERIFIED UPLOAD HASHES
PeriServiceSetup_v1.0.60.msi
SHA256: e7291a47858e4bf1996e4eef9cf86f4a1c58d711fc9eca7043ac7779d5e5998c
Size: 432,241,152 bytes

setup.exe
SHA256: de88288fdbed4a87519dc00ab38a69bad3b319902eea06b7b0faf2df72e0fd17
Size: 532,480 bytes

IMPORTANT SCOPE
This starter uses the MSI directly with msiexec /qn. The uploaded setup.exe appears to be a bootstrapper with prerequisite handling; its exact silent command-line behavior has not been confirmed, so it is intentionally not executed by this initial prototype. If the MSI requires prerequisites, installation may fail and the log will show the MSI result.

DEPLOYMENT
1. Host index.html on HTTPS (e.g. GitHub Pages).
2. Publish the BAT and PS1 as trusted files from the same controlled release/repository.
3. Give BCs the one-time launcher BAT link, and then the HTTPS index.html link.
4. BC runs the BAT once, returns to the web page, clicks Install, approves the browser external-app prompt, then approves Windows UAC.
5. Test on one non-production Windows PC first.

SECURITY
- Custom protocol is registered under HKCU (current Windows user only).
- Administrator elevation is requested by Windows UAC.
- MSI SHA256 is checked before installation.
- Logs are written under ProgramData\DigitalSolution\Logs.
- This package is a prototype and is not code-signed. SmartScreen/browser warnings may appear.
