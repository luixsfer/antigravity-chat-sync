# Antigravity Chat Sync

[![License: MIT](https://img.shields.io/badge/License-MIT-10b981.svg)](LICENSE)
[![Node.js >= 18](https://img.shields.io/badge/Node.js-%3E%3D18-3b82f6.svg)](https://nodejs.org)
[![MCP App](https://img.shields.io/badge/Antigravity%202.0-MCP%20App-a855f7.svg)](https://github.com/modelcontextprotocol/ext-apps)
[![Opt-in & E2EE](https://img.shields.io/badge/Privacy-Opt--in%20%26%20E2EE-22c55e.svg)](#privacy--security)

A **native local-first MCP App plugin for Google Antigravity 2.0** that adds cross-device chat history synchronization, non-destructive OneDrive project preservation & path remapping, 1-click conversation resume, 3-way conflict resolution, and optional end-to-end encryption right inside the Antigravity desktop sidebar.

> **Why this plugin exists:** Antigravity stores conversations and project configs locally per device and does not expose a cloud-sync API to plugins. **Antigravity Chat Sync** is built natively with the [MCP Apps SDK (`@modelcontextprotocol/ext-apps`)](https://github.com/modelcontextprotocol/ext-apps) — following the same architecture as **Antigravity Usage Monitor** — so it lives directly inside **Antigravity 2.0's left sidebar (`global`)** and **auxiliary side pane (`aux_pane`)**, inherits your host light/dark theme automatically, and runs identically on **Windows, macOS, and Linux**.

---

## Features

- **Opt-In Sync Dashboard & Dry-Run Preview:** Sync starts **disabled by default**. Review the exact dry-run plan before any file leaves your machine, with explicit confirmation required for every upload.
- **Searchable Cross-Device History:** Browse local, synced, and restored conversations with search, project filtering, and clean message/artifact inspection across 5 tabs (`sync`, `history`, `projects`, `conflicts`, `restore`).
- **1-Click Resume via `ConversationService`:** Uses Antigravity's official local Connect HTTP+JSON API (`CreateConversation` + `UpdateConversation`) to resume any restored chat inside the recognized project with a structured context pack (plus clipboard/context fallback when the API is unavailable).
- **Non-Destructive OneDrive Project Preservation:** Never duplicates your source code. Detects workspaces inside OneDrive, stores portable relative paths (`OneDrive/<relative-path>`), and remaps `folderUri` automatically on another computer — always creating a `.bak` backup before editing any local project JSON.
- **3-Way Conflict Resolution:** Compares local, remote, and baseline states. Never silently overwrites diverging history; choose **Keep Local**, **Use Remote**, or **Keep Both**.
- **Automatic Secret Redaction & Optional E2EE:** Scrubs API keys, private keys, and JWT tokens automatically before export, and supports optional end-to-end encryption powered by `scrypt` + `AES-256-GCM` with RAM-only session keys.
- **Dual Authentication Modes:**
  - **OneDrive Local Vault** (`<OneDrive>/Apps/AntigravityChatSync`): instant setup using the OneDrive client already signed in on your device.
  - **Microsoft Graph OAuth 2.0 (PKCE or Device Code)**: minimal scopes (`User.Read Files.ReadWrite.AppFolder offline_access`) writing into the isolated `AppFolder`, with tokens encrypted via **Windows DPAPI** (`CurrentUser`) or `0600` local key files on macOS/Linux.
- **Auto EN / PT-BR Localization:** Automatically adapts between English and Brazilian Portuguese.
- **Fast & Self-Contained:** Streaming JSONL reader with `(mtime, size)` caching, bundled into a single zero-runtime-dependency MCP server (`bin/server.mjs`) and single-file HTML view (`ui/app.html`).

---

## Quick Install

**Requirements:** Node.js `>= 18` and Google Antigravity 2.0.

> **Before publishing to GitHub:** replace `<SEU-USUARIO>` in `README.md`, `package.json`, `install.ps1`, and `install.sh` with your GitHub username.

### Windows (PowerShell)

1-command remote install (after pushing to GitHub):
```powershell
irm https://raw.githubusercontent.com/<SEU-USUARIO>/antigravity-chat-sync/main/install.ps1 | iex
```

Local install (after cloning or downloading the ZIP):
```powershell
.\install.ps1
```

### macOS / Linux (Bash)

1-command remote install (after pushing to GitHub):
```bash
curl -fsSL https://raw.githubusercontent.com/<SEU-USUARIO>/antigravity-chat-sync/main/install.sh | bash
```

Local install:
```bash
bash install.sh
```

### Manual Install (from source)
```bash
git clone https://github.com/<SEU-USUARIO>/antigravity-chat-sync.git
cd antigravity-chat-sync
npm install
npm run build
npm run install:local
```

This installs the plugin into `~/.gemini/config/plugins/chat-sync/`. Antigravity discovers new plugins automatically — no manual config editing required.

---

## How to Open

Once installed in Google Antigravity 2.0:
1. **Full-page view:** Click **Chat Sync** in the left sidebar.
2. **Side pane view:** Click **`+`** in the auxiliary side pane and select **Chat Sync**.
3. **Via chat:** Ask Antigravity *"Open Chat Sync"* or *"Check my sync status and pending conflicts"*.

On another device, install the plugin, connect the same account (OneDrive Local Vault or Microsoft Graph OAuth), enter the same E2EE passphrase if enabled, remap your folders under **Projects**, and resume chats under **History** or **Restore**.

---

## Platform API Capabilities vs. Limitations

| Capability | Platform Status | Implemented Solution |
|---|---|---|
| List / create / update chats (`ConversationService`) | **Supported** via local Connect HTTP+JSON (`ListConversations`, `GetConversation`, `CreateConversation`, `UpdateConversation`, `DeleteConversation`) | Reads live metadata and resumes chats in 1 click inside the remapped project |
| Local transcripts & artifacts (`brain/<id>/`) | **Readable** (`transcript.jsonl` / `transcript_full.jsonl`, `*.md`) | Streaming parser with `(mtime, size)` cache, secret redaction, and portable JSON/Markdown export |
| Local project definitions (`~/.gemini/config/projects/*.json`) | **Readable / writable** | Detects OneDrive folders, converts absolute paths to portable relative paths, and remaps with `.bak` backups |
| Cloud sync API / Google account token | **Not exposed to plugins** | Bound to your Microsoft / OneDrive account (Graph OAuth 2.0 `AppFolder` or OneDrive Local Vault) |
| Direct write into raw `.pb` / SQLite WAL files | **Not supported** (unsafe while app is open) | Full viewer inside the plugin + resume via `CreateConversation` with structured context pack and clipboard fallback |

---

## Privacy & Security

- **Opt-in by default:** Sync starts disabled and no OneDrive vault folder is created until you enable it and confirm the dry-run preview.
- **No raw binary tampering:** Never modifies Antigravity `.pb` or SQLite WAL files directly.
- **Zero credentials in chat or logs:** OAuth tokens, refresh tokens, client secrets, and E2EE passphrases stay strictly inside the Chat Sync UI and OS-protected storage (Windows DPAPI / `0600` file) or RAM-only session memory.
- **Strict CSP & zero third-party telemetry:** The MCP App UI runs under Antigravity's strict CSP (`default-src 'none'`) with all assets bundled inline.
- **Custom paths (environment variables):** Override defaults with `ANTIGRAVITY_BRAIN_DIR`, `ANTIGRAVITY_DATA_DIR`, `ANTIGRAVITY_PROJECTS_DIR`, `CHAT_SYNC_DATA_DIR`, or `CHAT_SYNC_APP_HTML` if needed.

---

## Project Structure

```text
antigravity-chat-sync/
├── plugin/
│   ├── plugin.json                # Antigravity plugin manifest
│   ├── mcp_config.json            # MCP server entrypoint (${PLUGIN_ROOT})
│   ├── assets/logo.svg            # Plugin icon
│   └── skills/chat-sync/SKILL.md  # Agent skill instructions & safety rules
├── src/
│   ├── server.mjs                 # MCP server (resources, tools, error wrapping)
│   ├── sync-engine.mjs            # Sync planner, dry-run, 3-way conflicts & restore
│   ├── transcript-parser.mjs      # Streaming JSONL transcript parser & sanitizer
│   ├── antigravity-api.mjs        # Official local ConversationService client
│   ├── auth-microsoft.mjs         # Microsoft Graph OAuth 2.0 (PKCE & Device Code)
│   ├── crypto-store.mjs           # DPAPI / local key store & AES-256-GCM E2EE
│   ├── paths.mjs                  # Cross-platform paths & OneDrive root detection
│   ├── vault-graph.mjs            # Microsoft Graph AppFolder storage backend
│   └── vault-local.mjs            # OneDrive Local Vault storage backend
├── ui-src/
│   ├── main.js                    # MCP App UI logic & rendering (5 tabs)
│   ├── styles.css                 # Host-themed responsive CSS
│   └── i18n.js                    # EN / PT-BR translations
├── scripts/
│   ├── build.mjs                  # esbuild bundler (single-file server + HTML view)
│   ├── install-local.mjs          # Cross-platform installer to ~/.gemini/config/plugins/
│   └── test-mcp.mjs               # End-to-end MCP stdio & fixture test suite
├── dist/
│   └── chat-sync/                 # Prebuilt plugin bundle ready for direct install
│       ├── bin/server.mjs
│       ├── ui/app.html
│       ├── assets/logo.svg
│       ├── skills/chat-sync/SKILL.md
│       ├── plugin.json
│       ├── mcp_config.json
│       └── README.md
├── install.ps1                    # Windows PowerShell installer (local & remote)
├── install.sh                     # macOS / Linux Bash installer (local & remote)
├── package.json
├── package-lock.json
├── .gitignore
└── LICENSE                        # MIT License
```

## Development

```bash
npm install
npm run build
npm test
npm run install:local
```

After rebuilding an already-running plugin, refresh MCP Servers in Antigravity Settings to reload `bin/server.mjs` (UI changes in `ui/app.html` are picked up simply by reopening the view).

---

## Resumo em Português (PT-BR)

O **Antigravity Chat Sync** é um plugin nativo (MCP App) para o **Google Antigravity 2.0**, seguindo o mesmo estilo e arquitetura do **Usage Monitor**, que fica integrado direto na **barra lateral esquerda** e no **painel auxiliar** com:
- **Sincronização opt-in com prévia (Dry-Run):** começa desativada e exige revisão antes de enviar qualquer arquivo;
- **Histórico pesquisável entre dispositivos:** abas *Sincronização*, *Histórico*, *Projetos*, *Conflitos* e *Restaurar & API*, com visualização limpa de mensagens e artefatos;
- **Preservação não destrutiva de projetos no OneDrive:** não duplica código-fonte; salva apenas metadados relativos (`OneDrive/<caminho>`) e remapeia `folderUri` automaticamente em outro PC com backup `.bak`;
- **Retomada em 1 clique:** usa a API oficial local `ConversationService` (`CreateConversation` + `UpdateConversation`) para retomar chats dentro do projeto reconhecido;
- **Conflitos 3-way:** compara local, remoto e baseline (*Manter Local*, *Usar Remoto* ou *Manter Ambos*), sem sobrescrever nada silenciosamente;
- **Segurança reforçada:** remoção automática de segredos (API keys/JWT), criptografia ponta a ponta opcional (**E2EE** `scrypt` + `AES-256-GCM`), autenticação via **OneDrive Local Vault** ou **Microsoft Graph OAuth 2.0** (PKCE/Device Code) protegida por **Windows DPAPI**;
- **Idioma automático (PT-BR / EN)** e pacote pré-compilado em `dist/chat-sync/` pronto para instalar sem precisar rodar build.

Para instalar no Windows após baixar ou clonar a pasta:
```powershell
.\install.ps1
```

Ou via comando único depois de publicar no GitHub (trocando `<SEU-USUARIO>` pelo seu usuário):
```powershell
irm https://raw.githubusercontent.com/<SEU-USUARIO>/antigravity-chat-sync/main/install.ps1 | iex
```

---

## License

[MIT](LICENSE)
