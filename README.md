# Criador de Papel de Parede Dinâmico (Dia / Noite) — KDE Plasma 6
![Preview do Breeze Dark Blue](Dynamic_wallpaper_preview)

Ferramenta simples e nativa para criar papéis de parede dinâmicos que alternam automaticamente entre uma versão **Dia** e uma versão **Noite** no **KDE Plasma 6**, sem precisar instalar plugins ou aplicativos externos.

![Preview no KDE Plasma 6](preview.png)

## Como funciona no KDE Plasma 6

O KDE Plasma suporta nativamente papéis de parede com variação dia/noite quando organizados em pacotes locais dentro de `~/.local/share/wallpapers/` seguindo esta estrutura:

```text
meu-tema/
├── metadata.json
└── contents/
    ├── images/
    │   └── 1920x1080.jpg       # Imagem exibida durante o dia
    └── images_dark/
        └── 1920x1080.jpg       # Imagem exibida à noite (modo escuro)
```

## Método 1: Usando o Script Automático (Recomendado)

1. Clone este repositório:
   ```bash
   git clone https://github.com
   cd kde-dynamic-wallpaper-creator
   ```

2. Execute o script interativo:
   ```bash
   chmod +x criar-wallpaper-dinamico.sh
   ./criar-wallpaper-dinamico.sh
   ```

3. Informe o **nome do tema**, o **autor** e o **caminho das imagens** de dia e noite (você pode simplesmente arrastar os arquivos de imagem para dentro da janela do terminal).

## Método 2: Criação Manual

Caso prefira montar manualmente:

1. Crie as pastas dentro do seu diretório de usuário:
   ```bash
   mkdir -p ~/.local/share/wallpapers/meu-tema/contents/{images,images_dark}
   ```
2. Copie a imagem clara para `contents/images/` e a imagem escura para `contents/images_dark/`, renomeando ambas com a resolução (ex: `1920x1080.png` ou `1920x1080.jpg`).
3. Crie o arquivo `metadata.json` na raiz de `~/.local/share/wallpapers/meu-tema/`:
   ```json
   {
       "KPackageStructure": "Plasma/Wallpaper",
       "KPlugin": {
           "Authors": [
               {
                   "Name": "Seu Nome"
               }
           ],
           "Id": "meu-tema",
           "License": "CC-BY-SA-4.0",
           "Name": "Meu Tema"
       }
   }
   ```

## Como ativar no KDE Plasma 6

1. Clique com o botão direito na Área de Trabalho e escolha **Configurar área de trabalho e papel de parede**.
2. Em **Alternar papéis de parede dinâmicos**, selecione **Baseado no ciclo dia-noite** (ou *Usar versão escura quando o esquema de cores escuro estiver ativo*).
3. Selecione o seu tema recém-criado na lista e clique em **Aplicar**.
