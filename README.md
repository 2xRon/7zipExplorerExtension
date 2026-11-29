# 7-Zip Explorer Extension

Puts [7-Zip](https://www.7-zip.org/) in the top level of the Windows 11 right-click menu, instead of behind "Show more options".

## Menu items

| Command | Shown for | Does |
|---|---|---|
| Open archive | archives | Opens it in the 7-Zip File Manager |
| Extract files... | archives | Opens the Extract dialog |
| Extract Here | archives | Extracts next to the archive |
| Extract to "name\\" | archives | Extracts into a folder named after the archive |
| Test archive | archives | Checks integrity |
| Add to archive... | anything | Opens the Add to Archive dialog |
| Compress and email... | anything | Same, then attaches the archive to an email |
| Add to "name.7z" / "name.zip" | anything | Compresses straight to .7z or .zip |
| Compress to "name.7z" / "name.zip" and email | anything | Same, then attaches it to an email |

Labels use the real names, e.g. `Extract to "project\"` or `Add to "photos.7z"`. As in the classic 7-Zip menu, several selected items are archived under the name of their folder, and existing files are never overwritten without asking.

## Requirements

- Windows 11
- 7-Zip, registered under `HKLM\SOFTWARE\7-Zip` or installed in Program Files
- .NET 10 SDK
- Visual Studio 2022/2026 or Build Tools with **Desktop development with C++** (Native AOT links with MSVC)
- Windows 10/11 SDK (`makeappx.exe`, `signtool.exe`)

## Build and install

```powershell
.\scripts\build.ps1                # DLL and stub into build\Release
.\scripts\create-certificate.ps1   # as admin, first time only
.\scripts\install.ps1              # as admin: package, sign, register, restart Explorer
```

`create-certificate.ps1` makes a self-signed `CN=7ZipExplorerExtension` certificate. Its non-exportable key lives in `LocalMachine\My`, so only elevated code can sign with it; the public part is trusted in `LocalMachine\TrustedPeople`. Running it again replaces the certificate, so reinstall afterwards. If you set up before the key moved out of `CurrentUser\My`, `install.ps1` will ask you to run it again.

To remove everything, run `.\scripts\uninstall.ps1` as admin.

## How it works

`7ZipMenu.dll` is a COM server written in C# and compiled with .NET Native AOT, so no .NET runtime is needed. It implements `IExplorerCommand` with source-generated COM interop. Windows 11 only shows top-level menu entries from packaged apps, so a sparse MSIX package gives it that identity; the DLL is bundled inside the signed package.

Each command starts `7zG.exe` or `7zFM.exe` with its arguments passed separately, never as a hand-built command line. 7-Zip is located through `HKLM\SOFTWARE\7-Zip` (`Path64`, then `Path`), then Program Files. HKCU is ignored on purpose: any process running as the user can write it.

| Path | Contents |
|---|---|
| `src/7ZipMenu` | The extension; commands in `SubCommands/`, COM interfaces in `NativeMethods/` |
| `src/7ZipMenuStub` | Empty executable the MSIX schema requires |
| `src/Package` | Visual Studio packaging project, also the source of the package logo |
| `manifest/` | Package manifest and the DLL's activation manifest |
| `scripts/` | Build, certificate, install and uninstall scripts |

## License

MIT
