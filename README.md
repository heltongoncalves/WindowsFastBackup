# Windows Fast Backup

Ferramenta leve para criar backups rápidos de pastas no Windows. Em vez de compactar a pasta manualmente e renomear o ZIP depois, você clica com o botão direito na pasta e escolhe a opção de backup. O sistema cria o ZIP com data/hora e o nome da pasta em segundos.

## O que é

O Windows Fast Backup é um conjunto de scripts PowerShell + uma integração no menu de contexto do Windows. Ele não instala serviços, não requer administrador e não altera os arquivos originais: apenas lê a pasta e cria um arquivo ZIP ao lado dela.

## Recursos

- ZIP da pasta selecionada, com a pasta raiz incluída.
- Nome automático no padrão `AAAAAMMDD_HHMM_nome-da-pasta.zip` (exemplo: `20261221_1439_eduplay.zip`).
- Se já existir um backup do mesmo minuto, o script usa `-2`, `-3`, etc., sem sobrescrever.
- Salva na pasta pai da pasta selecionada (ao lado dela).
- Registra cada execução em log.
- Mostra aviso de erro quando usada pelo menu do Windows.
- Ícone customizado na opção do menu (pasta com relógio).
- Instalação e desinstalação por usuário, sem administrador.

## Requisitos

- Windows 10 ou 11.
- PowerShell 5.1 (incluso no Windows).
- Permissão de escrita na pasta onde o ZIP será criado.
- A pasta de backup não pode ser a própria pasta nem estar dentro da pasta que está sendo compactada. O script recusa esse caso para não incluir o próprio ZIP.

## Instalação

1. Mantenha todos os arquivos na mesma pasta, por exemplo `D:\testes\WindowsFastBackup`.
2. Duplo clique em `Install-ContextMenu.cmd`.
3. Se aparecer a mensagem de confirmação, a integração está pronta.

O instalador registra a opção no menu de contexto de pastas do seu usuário:

`HKEY_CURRENT_USER\Software\Classes\Directory\shell\FastBackup`

Ele define:
- `MUIVerb`: texto "Backup do projeto (zip)".
- `Icon`: caminho do `icon.ico`.
- `command`: chamada do PowerShell oculto com `Backup-Folder.ps1` e `-Popup`.

No Windows 11, a opção fica em "Mostrar mais opções". No Windows 10, ela aparece diretamente no menu.

## Uso

1. Botão direito na pasta que deseja backupar.
2. Escolha "Backup do projeto (zip)".
3. O ZIP é criado ao lado da pasta.

Exemplo: pasta `D:\projetos\eduplay` -> ZIP `D:\projetos\20261221_1439_eduplay.zip`.

O menu executa o PowerShell em janela oculta. Em caso de sucesso, não abre nada. Em caso de erro, aparece uma caixa de mensagem e o detalhe é gravado no log.

Log: `%LOCALAPPDATA%\WindowsFastBackup\backup.log`.

### Uso manual

Você pode rodar o script diretamente:

```powershell
powershell -ExecutionPolicy Bypass -File .\Backup-Folder.ps1 -Path "D:\projetos\eduplay"
```

Para usar uma pasta de backup fixa:

```powershell
powershell -ExecutionPolicy Bypass -File .\Backup-Folder.ps1 -Path "D:\projetos\eduplay" -BackupsDir "D:\Backups"
```

O `-BackupsDir` não é usado pelo menu de contexto; o menu sempre salva na pasta pai. O `Backup-Folder.cmd` é um lançador manual que mostra uma janela e pausa se houver erro.

## Como a integração com o Windows funciona

- O menu de contexto de pastas no Windows é estendido por chaves sob `Software\Classes\Directory\shell` no registro do usuário (`HKCU`).
- O instalador cria a chave `FastBackup` e uma subchave `command`.
- O valor padrão de `command` é executado pelo Windows quando você escolhe a opção. Ele recebe o caminho do item clicado em `%1`.
- O comando chama `powershell.exe` com `-ExecutionPolicy Bypass`, `-WindowStyle Hidden` e o script `Backup-Folder.ps1`.
- O script valida o caminho, monta o nome do arquivo, verifica se o ZIP já existe e cria o arquivo com `System.IO.Compression.ZipFile`.
- A compressão usa `CompressionLevel.Optimal` e inclui o diretório raiz no ZIP.
- Em erro, o script remove um ZIP parcial, registra no log e, quando chamado pelo menu, exibe um MessageBox.
- O desinstalador remove a chave `FastBackup`; não apaga ZIPs nem o log.

## Arquivos

| Arquivo | Função |
| --- | --- |
| `Backup-Folder.ps1` | Script principal: valida, nomeia e cria o ZIP. |
| `Backup-Folder.cmd` | Lance manual com janela e pausa em erro. |
| `Install-ContextMenu.ps1` | Registra a opção no menu de contexto e aponta para o ícone. |
| `Install-ContextMenu.cmd` | Instalador duplo clique. |
| `Uninstall-ContextMenu.ps1` | Remove a opção do menu de contexto. |
| `Uninstall-ContextMenu.cmd` | Desinstalador duplo clique. |
| `icon.ico` | Ícone customizado em vários tamanhos (16, 24, 32, 48, 64 e 256 px). |
| `README.md` | Este documento. |

## Personalização

- **Ícone:** substitua `icon.ico` por outro arquivo .ico e rode `Install-ContextMenu.cmd` novamente. O instalador usa o arquivo que está ao lado dos scripts.
- **Local padrão dos backups:** o menu salva na pasta pai. Para uma pasta fixa, use o modo manual com `-BackupsDir` ou altere o script para sempre passar esse parâmetro.
- **Log:** `%LOCALAPPDATA%\WindowsFastBackup\backup.log`.
- **Nome do arquivo:** o padrão é definido em `Backup-Folder.ps1` (`yyyyMMdd_HHMM` + nome da pasta). Ajuste lá se quiser outro formato.

## Limitações e boas práticas

- É um backup pontual, não uma sincronização histórica. Ele não apaga backups antigos nem define retenção.
- Não há criptografia nem verificação automática de restauração. Para dados importantes, use uma estratégia de backup adequada (por exemplo, cópia em outro disco/nuvem) e teste a restauração.
- Projetos grandes podem demorar; arquivos abertos ou travados podem fazer a compactação falhar.
- O ZIP usa compressão ótima do .NET; arquivos já comprimidos (vídeos, imagens) podem não reduzir muito.
- No Windows 11, entradas de menu legados aparecem em "Mostrar mais opções". Uma entrada no menu novo exigiria um pacote shell/MSIX, que este projeto não implementa.

## Desinstalação

Duplo clique em `Uninstall-ContextMenu.cmd`. Isso remove a opção do menu de contexto do seu usuário. Os ZIPs já criados e o log permanecem intactos.
