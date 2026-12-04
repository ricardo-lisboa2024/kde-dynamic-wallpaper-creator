#!/usr/bin/env bash
set -e

# ==============================================================================
# Gerador de Papel de Parede Dinâmico (Dia / Noite) para KDE Plasma 6
# ==============================================================================

echo "=================================================================="
echo "  Criador de Papel de Parede Dinâmico (Dia/Noite) - KDE Plasma 6  "
echo "=================================================================="
echo ""

# 1. Coleta as informações do usuário
read -p "Nome do tema (ex: Meu Tema Dinamico): " TEMA_NOME
if [ -z "$TEMA_NOME" ]; then
    echo "Erro: O nome do tema não pode ficar vazio."
    exit 1
fi

read -p "Nome do autor [Padrão: $USER]: " AUTOR_NOME
AUTOR_NOME=${AUTOR_NOME:-$USER}

read -e -p "Caminho da imagem para o DIA (arraste o arquivo aqui): " IMG_DIA
IMG_DIA="${IMG_DIA//\'/}" # Remove aspas simples se arrastado no terminal
IMG_DIA="${IMG_DIA//\"/}" # Remove aspas duplas se arrastado no terminal

read -e -p "Caminho da imagem para a NOITE (arraste o arquivo aqui): " IMG_NOITE
IMG_NOITE="${IMG_NOITE//\'/}"
IMG_NOITE="${IMG_NOITE//\"/}"

# Valida se os arquivos existem
if [ ! -f "$IMG_DIA" ] || [ ! -f "$IMG_NOITE" ]; then
    echo "Erro: Uma ou ambas as imagens não foram encontradas. Verifique os caminhos."
    exit 1
fi

# 2. Gera um ID limpo para a pasta (minúsculo e sem espaços/acentos)
TEMA_ID=$(echo "$TEMA_NOME" | iconv -t ascii//TRANSLIT 2>/dev/null || echo "$TEMA_NOME")
TEMA_ID=$(echo "$TEMA_ID" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//')

DESTINO="$HOME/.local/share/wallpapers/$TEMA_ID"

echo ""
echo ">>> Criando estrutura em $DESTINO..."
rm -rf "$DESTINO"
mkdir -p "$DESTINO/contents/images"
mkdir -p "$DESTINO/contents/images_dark"

# 3. Detecta a resolução da imagem (se 'file' ou 'identify' estiver disponível) ou usa 1920x1080
EXT_DIA="${IMG_DIA##*.}"
EXT_NOITE="${IMG_NOITE##*.}"

RESOLUCAO=$(file "$IMG_DIA" 2>/dev/null | grep -oE '[0-9]{3,5} ?x ?[0-9]{3,5}' | head -n1 | tr -d ' ')
RESOLUCAO=${RESOLUCAO:-"1920x1080"}

cp "$IMG_DIA" "$DESTINO/contents/images/${RESOLUCAO}.${EXT_DIA}"
cp "$IMG_NOITE" "$DESTINO/contents/images_dark/${RESOLUCAO}.${EXT_NOITE}"

# 4. Cria o metadata.json no padrão do KDE Plasma 6
cat << EOF > "$DESTINO/metadata.json"
{
    "KPackageStructure": "Plasma/Wallpaper",
    "KPlugin": {
        "Authors": [
            {
                "Name": "$AUTOR_NOME"
            }
        ],
        "Id": "$TEMA_ID",
        "License": "CC-BY-SA-4.0",
        "Name": "$TEMA_NOME"
    }
}
