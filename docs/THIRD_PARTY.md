# Third-party distribution

The public release is deliberately not advertised as an entirely offline kit.
It preserves upstream archives and notices without modification.

| Component | Public release asset | License / source |
| --- | --- | --- |
| Python embeddable 3.15.2 | Yes, unchanged ZIP including LICENSE.txt | PSF license; https://docs.python.org/3/license.html |
| Microsoft Python | Yes, unchanged VSIX | MIT, extension/LICENSE.txt |
| Python Debugger | Yes, unchanged VSIX | MIT, extension/LICENSE.txt and third-party notices |
| Python Environments | Yes, unchanged VSIX | MIT, extension/LICENSE.txt and third-party notices |
| Code Runner | Yes, unchanged VSIX | MIT, extension/LICENSE.txt |
| VS Code Microsoft binary | No, official download only | https://code.visualstudio.com/license |
| Microsoft C/C++ | No, official download only | https://marketplace.visualstudio.com/items/ms-vscode.cpptools/license |
| Pylance | No, official download only | https://marketplace.visualstudio.com/items/ms-python.vscode-pylance/license |
| CPH | No, official download only | GPL-3.0; https://github.com/agrawal-d/cph |
| WinLibs GCC / MinGW | No, official download only | Mixed GPL/runtime/library licenses; https://winlibs.com |
| Git for Windows MinGit | No, official download only | GPL-2.0 and bundled notices; https://github.com/git-for-windows/git |
| GitHub Copilot | No, optional official Marketplace install | https://marketplace.visualstudio.com/items?itemName=GitHub.copilot |

C/C++ and Pylance license scope clauses restrict publishing and distributing the
packaged software. The source repository's license is not necessarily the license
of the downloadable Microsoft binary. In particular the Pylance documentation
repository license does not grant redistribution rights to the Pylance VSIX.

The `/prepare` option downloads the official pinned archives for personal offline
use. It does not publish them, weaken signatures, bypass access controls or change
Windows security policy. Hashes and exact source URLs are in scripts/components.json.
