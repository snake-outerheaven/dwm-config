# Cores: Gruvbox dark com destaque vermelho

O dwm usa a paleta **Gruvbox dark**: vermelho apagado `#9d0006` (faded red), com texto creme `#ebdbb2` por cima, sobre o fundo `#282828`. O st, o dmenu e o dunst seguem a mesma paleta.

## A paleta (o que o dwm usa)

| Nome Gruvbox | Hex | Uso no dwm |
|---|---|---|
| faded red | `#9d0006` | **Destaque**: tag ativa, título e borda da janela com foco |
| bright red | `#fb4934` | Cursor, textos vermelhos sobre o fundo escuro e notificações críticas (o `#9d0006` é escuro demais para texto sobre `#282828`) |
| bg0 | `#282828` | Fundo da barra e da tela |
| bg2 | `#504945` | Borda das janelas sem foco |
| fg1 | `#ebdbb2` | Texto da barra e texto sobre o destaque |

## dwm: `dwm/config.h`

```c
static const char col_gray1[] = "#282828"; /* fundo da barra          */
static const char col_gray2[] = "#504945"; /* borda da janela inativa */
static const char col_gray3[] = "#ebdbb2"; /* texto da barra          */
static const char col_gray4[] = "#ebdbb2"; /* texto sobre o destaque  */
static const char col_cyan[]  = "#9d0006"; /* destaque: faded red     */
```

Os nomes (`col_gray1`, `col_cyan`) vêm do dwm original. O nome não importa, o valor sim.

| Variável | Onde aparece |
|---|---|
| `col_gray1` | Fundo da barra e das tags inativas |
| `col_gray2` | Borda das janelas sem foco |
| `col_gray3` | Texto das tags inativas e do status |
| `col_gray4` | Texto da tag ativa e do título |
| `col_cyan` | Fundo da tag ativa, do título e borda da janela com foco |

O **dmenu** (pacote) recebe essas mesmas cores pelo `dmenucmd` do `config.h`, então abre em vermelho pelo `Alt+p`.

Depois de mudar:

```sh
cd ~/dwm-config/dwm && make && doas make install
```

Saia do dwm (`Alt+Shift+q`) e rode `startx` de novo.

### Trocas rápidas de destaque

Cores escuras (como a atual) pedem texto claro em `col_gray4` (`#ebdbb2`); cores claras (`#fb4934`, `#fabd2f`) pedem texto escuro (`#282828`).

| Quer o destaque em | `col_cyan` |
|---|---|
| Vermelho apagado (atual) | `#9d0006` |
| Vermelho claro | `#fb4934` |
| Amarelo | `#fabd2f` |
| Amarelo escuro | `#d79921` |
| Laranja | `#fe8019` |
| Vermelho escuro | `#cc241d` |
| Verde | `#b8bb26` |
| Azul | `#83a598` |
| Aqua | `#8ec07c` |

## Fundo da tela: `x11/.xinitrc`

```sh
xsetroot -solid "#282828"     # aparece se não houver ~/.fehbg
[ -f ~/.fehbg ] && sh ~/.fehbg
```

## Terminal: `st` e `share/Xresources`

O terminal usa a paleta Gruvbox dark completa: fundo `#282828`, texto `#ebdbb2`, cursor `#fb4934`.

| Cor | Normal (0-7) | Clara (8-15) |
|---|---|---|
| Preto / cinza | `#282828` | `#928374` |
| Vermelho escuro | `#cc241d` | `#fb4934` |
| Verde | `#98971a` | `#b8bb26` |
| Amarelo | `#d79921` | `#fabd2f` |
| Azul | `#458588` | `#83a598` |
| Roxo | `#b16286` | `#d3869b` |
| Ciano (aqua) | `#689d6a` | `#8ec07c` |
| Branco | `#a89984` | `#ebdbb2` |

As mesmas cores estão no `st/config.h` (padrão) e no `share/Xresources`, instalado em `/usr/local/share/dwm-config/Xresources` e carregado pelo `.xinitrc` (prioridade, pelo patch xresources). Um `~/.Xresources` seu, se existir, é carregado depois e ganha.

Para ajustar sem recompilar o st:

```sh
xrdb -merge ~/.Xresources     # vale para os terminais abertos depois
```

## Notificações: `share/dunstrc`

Fundo `#282828` em todas, barra de progresso `#9d0006`.

| Urgência | Texto | Moldura |
|---|---|---|
| Baixa | `#a89984` | `#504945` |
| Normal | `#ebdbb2` | `#9d0006` |
| Crítica | `#ebdbb2` | `#fb4934` (vermelho claro, mais vivo que a normal; fica até você fechar) |

## Testar uma cor antes

```sh
printf '\033[48;2;157;0;6m        \033[0m\n'      # mostra #9d0006 (157,0,6 em decimal)
```

## Outros apps: GTK, zathura e CopyQ

| App | Arquivo em `share/` | Cores |
|---|---|---|
| GTK3 (Firefox, LibreOffice) | `xdg/gtk-3.0/settings.ini` | Adwaita escuro (`GTK_THEME=Adwaita:dark` no `.xinitrc`), ícones Papirus-Dark |
| GTK2 | `gtkrc-2.0` | Adwaita-dark |
| zathura | `xdg/zathurarc` | Fundo `#282828`, texto `#ebdbb2`, barra `#504945`, seleção `#9d0006` com texto `#ebdbb2`, textos da barra de comando `#fb4934`; o PDF é recolorido (`Ctrl+r` volta ao original) |
| CopyQ | `copyq-gruvbox.ini` | Fundo `#282828`, seleção `#9d0006` com texto `#ebdbb2`; aplicar uma vez com `copyq loadTheme /usr/local/share/dwm-config/copyq-gruvbox.ini` |
