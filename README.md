# hanMenu

App leve para macOS que fica na barra superior e exibe o dashboard do Home Assistant num popover.

![macOS](https://img.shields.io/badge/macOS-14%2B-blue) ![Swift](https://img.shields.io/badge/Swift-6.0-orange)

## Funcionalidades

- Icone na barra superior do Mac (sem icone no dock)
- Popover com WebView carregando o dashboard Lovelace do Home Assistant
- Sessao de login persistente (nao precisa logar toda vez)
- Tema escuro
- Configuravel: URL, largura, altura, margens, esconder header
- Preview ao vivo ao ajustar configuracoes
- App nativo Swift (~114KB, ~20-40MB RAM)

## Requisitos

- macOS 14 (Sonoma) ou superior

## Instalacao rapida (sem compilar)

1. Baixe o `hanMenu.zip` em [Releases](https://github.com/cliquemania/hanMenu/releases/latest)
2. Descompacte
3. Mova `hanMenu.app` para `~/Applications` ou `/Applications`
4. Abra o app

> Na primeira vez o macOS pode bloquear. Va em **Ajustes do Sistema** > **Privacidade e Seguranca** e clique em **Abrir mesmo assim**.

## Compilar do codigo fonte

Precisa do Xcode Command Line Tools:

```bash
xcode-select --install
chmod +x bundle.sh
./bundle.sh
mv hanMenu.app ~/Applications/
open ~/Applications/hanMenu.app
```

### Modo desenvolvimento

```bash
swift build
.build/debug/hanMenu
```

## Como usar

| Acao | Resultado |
|---|---|
| **Clique esquerdo** no icone | Abre/fecha o dashboard do Home Assistant |
| **Clique direito** no icone | Menu com Settings, Reload e Quit |

## Configuracoes

Clique direito no icone > **Settings**:

| Opcao | Descricao |
|---|---|
| **URL** | URL do dashboard do Home Assistant |
| **Width** | Largura do popover (100-800px) |
| **Height** | Altura do popover (100-1000px) |
| **Hide header** | Esconde o header de navegacao do HA |
| **Header height** | Altura do header a esconder (padrao: 58px) |
| **Margin Top** | Margem superior do conteudo (-100 a 100px) |
| **Margin Bottom** | Margem inferior do conteudo (-100 a 100px) |
| **Iniciar com o Mac** | Abre o app automaticamente ao ligar o Mac |

As mudancas sao aplicadas em tempo real. Clique **Save** para salvar.

## Configuracao padrao

O app vem configurado para carregar:

```
http://homeassistant.local:8123/lovelace/default_view
```

Altere nas Settings para apontar para o seu dashboard.

## Iniciar com o Mac

Clique direito no icone > **Settings** > marque **Iniciar com o Mac** > **Save**.

O app usa `SMAppService` para se registrar automaticamente nos Itens de Abertura do macOS.

## Estrutura do projeto

```
hanMenu/
├── Package.swift                    # Configuracao Swift Package Manager
├── Sources/hanMenu/
│   ├── main.swift                   # Bootstrap do app
│   ├── AppDelegate.swift            # Icone menu bar + popover
│   ├── WebViewController.swift      # WKWebView com sessao persistente
│   ├── Settings.swift               # Persistencia via UserDefaults
│   └── SettingsViewController.swift # UI de configuracoes com preview
├── Resources/
│   └── Info.plist                   # Config do app (sem dock, HTTP local)
└── bundle.sh                        # Script para gerar o .app
```

## Problemas comuns

**Pagina nao carrega** — Verifique se o Home Assistant esta acessivel na URL configurada.

**Cmd+C / Cmd+V nao funciona** — O app ja inclui menu Edit com os atalhos. Se nao funcionar, clique no popover primeiro para dar foco.

**Hide header nao funciona** — O HA usa Shadow DOM. Se o HA atualizar a estrutura interna, os seletores CSS em `WebViewController.swift` podem precisar de ajuste.
