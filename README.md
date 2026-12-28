# DotFiles

Repositório para organizar os arquivos de configuração do meu **PC** e **Notebook** usando **stow**.

- `common/`: arquivos compartilhados.
- `pc/`: arquivos específicos do PC.
- `notebook/`: arquivos específicos do Notebook.

## Requisitos

- `git`
- `stow`

## Instalação

```bash
cd
git clone https://github.com/ythmxz/dot-files.git DotFiles
cd DotFiles

# pc:
stow --no-folding common pc

# notebook:
stow --no-folding common notebook
```

> `--no-folding` mantém os diretórios reais em `~/.config/*` para que arquivos gerados em tempo de execução (`matugen`, `dms`, `zed`, `ghostty`) não sujem o repositório.

## Movendo arquivos entre módulos

O ideal é remover os links atuais **antes** de mover o arquivo no repositório (assim nenhum symlink antigo ou quebrado fica perdido na home):

### Exemplo: tirar um arquivo de `common/` e separar entre `pc/` e `notebook/`

```bash
cd ~/DotFiles

# remove os links atuais
stow --no-folding -D common pc

# move mantendo exatamente o mesmo caminho relativo
mkdir -p pc/.config/niri notebook/.config/niri
git mv common/.config/niri/config.kdl pc/.config/niri/config.kdl
cp pc/.config/niri/config.kdl notebook/.config/niri/config.kdl

# reaplica os módulos
stow --no-folding common pc
```

### Exemplo: unificar um arquivo de `pc/` | `notebook/` de volta em `common/`

```bash
cd ~/DotFiles

stow --no-folding -D common pc
mkdir -p common/.config/niri
git mv pc/.config/niri/config.kdl common/.config/niri/config.kdl
git rm -f notebook/.config/niri/config.kdl   # se existir nos dois
stow --no-folding common pc
```

### Na outra máquina após dar `git pull`

- Se o arquivo continuou existindo para essa máquina (apenas mudou de `common/` para `notebook/` ou vice-versa), basta rodar:

```bash
cd ~/DotFiles
git pull
stow --no-folding --restow common notebook
```
- Se o arquivo foi removido desse perfil (por exemplo, saiu de `common/` para existir **só** em `pc/`), rode `stow --no-folding -D common notebook` **antes** do `git pull` (ou remova o symlink quebrado na Home) e reaplique com `stow --no-folding common notebook`.
