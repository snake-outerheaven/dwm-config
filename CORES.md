# Cores: Tango com destaque sky blue

Nesta branch (`flexipatch`) o rice usa a paleta **Tango** (a do projeto Tango Desktop): destaque sky blue `#729fcf` com texto escuro `#2e3436` por cima, sobre o fundo `#2e3436`. O st, o dmenu, o dunst, o zathura e o CopyQ seguem a mesma paleta.

## A paleta (o que o dwm usa)

| Nome Tango | Hex | Uso no dwm |
|---|---|---|
| Sky Blue 1 | `#729fcf` | **Destaque**: tag ativa e borda da janela com foco; cursor do terminal |
| Aluminium 6 | `#2e3436` | Fundo da barra e da tela; texto sobre o destaque |
| Aluminium 5 | `#555753` | Borda das janelas sem foco; título da janela com foco |
| Aluminium 3 | `#babdb6` | Texto das tags inativas e do título sem foco |
| Aluminium 1 | `#eeeeec` | Texto da barra e do status |
| Scarlet Red 1 | `#ef2929` | Janela urgente e notificações críticas |

## dwm: `dwm/config.h`

O dwm-flexipatch tem uma variável por esquema. As que mudam o visual:

| Variável | Valor |
|---|---|
| `normbgcolor`, `tagsnormbgcolor`, `titlenormbgcolor` | `#2e3436` |
| `normfgcolor`, `titleselfgcolor` | `#eeeeec` |
| `normbordercolor` | `#555753` |
| `selbgcolor`, `selbordercolor`, `tagsselbgcolor`, `titleselbordercolor` | `#729fcf` |
| `selfgcolor`, `tagsselfgcolor` | `#2e3436` (texto escuro, porque o sky blue é claro) |
| `titleselbgcolor` | `#555753` |
| `urgbgcolor`, `urgbordercolor` | `#ef2929` |

O **dmenu** recebe essas mesmas cores pelo `dmenucmd`, então abre em azul pelo `Alt+p`.

Depois de mudar:

```sh
cd ~/dwm-config/dwm && make && doas make install
```

Saia do dwm (`Alt+Shift+q`) e rode `startx` de novo.

### Trocas rápidas de destaque (Tango)

Cores claras pedem texto escuro (`#2e3436`) em `selfgcolor`/`tagsselfgcolor`; cores escuras pedem texto claro (`#eeeeec`).

| Quer o destaque em | Hex | Texto por cima |
|---|---|---|
| Sky Blue 1 (atual) | `#729fcf` | `#2e3436` |
| Sky Blue 2 | `#3465a4` | `#eeeeec` |
| Chameleon 1 (verde) | `#8ae234` | `#2e3436` |
| Butter 1 (amarelo) | `#fce94f` | `#2e3436` |
| Orange 1 | `#fcaf3e` | `#2e3436` |
| Plum 1 (roxo) | `#ad7fa8` | `#2e3436` |
| Scarlet Red 2 | `#cc0000` | `#eeeeec` |

## Barra: o status

O lado direito da barra vem do `dwm-status` (`scripts/dwm-status`, instalado em `/usr/local/libexec/dwm-config/` e iniciado pelo autostart):

```
 cpu 12% | mem 812M/7936M | vol 60% | bat 87%+ | 03/12 02:45
```

No perfil desktop a bateria some. Teste no terminal com `dwm-status -1`.

## Fundo da tela: `x11/.xinitrc`

```sh
xsetroot -solid "#2e3436"     # aparece se não houver ~/.fehbg
[ -f ~/.fehbg ] && sh ~/.fehbg
```

## Terminal: `st` e `share/Xresources`

Paleta Tango padrão: fundo `#2e3436`, texto `#eeeeec`, cursor `#729fcf`.

| Cor | Normal (0-7) | Clara (8-15) |
|---|---|---|
| Preto / cinza | `#2e3436` | `#555753` |
| Vermelho | `#cc0000` | `#ef2929` |
| Verde | `#4e9a06` | `#8ae234` |
| Amarelo | `#c4a000` | `#fce94f` |
| Azul | `#3465a4` | `#729fcf` |
| Roxo | `#75507b` | `#ad7fa8` |
| Ciano | `#06989a` | `#34e2e2` |
| Branco | `#d3d7cf` | `#eeeeec` |

As mesmas cores estão no `st/config.h` (padrão) e no `share/Xresources`, carregado pelo `.xinitrc`. Um `~/.Xresources` seu, se existir, é carregado depois e ganha.

```sh
xrdb -merge ~/.Xresources     # vale para os terminais abertos depois
```

## Notificações: `share/dunstrc`

Fundo `#2e3436` em todas, barra de progresso `#729fcf`.

| Urgência | Texto | Moldura |
|---|---|---|
| Baixa | `#babdb6` | `#555753` |
| Normal | `#eeeeec` | `#729fcf` |
| Crítica | `#eeeeec` | `#ef2929` (fica até você fechar) |

## Testar uma cor antes

```sh
printf '\033[48;2;114;159;207m        \033[0m\n'   # mostra #729fcf (114,159,207 em decimal)
```

## Outros apps: GTK, zathura e CopyQ

| App | Arquivo em `share/` | Cores |
|---|---|---|
| GTK3 (Firefox) | `xdg/gtk-3.0/settings.ini` | Adwaita escuro (`GTK_THEME=Adwaita:dark` no `.xinitrc`), ícones Papirus-Dark |
| GTK2 | `gtkrc-2.0` | Adwaita-dark |
| zathura | `xdg/zathurarc` | Fundo `#2e3436`, texto `#eeeeec`, barra `#555753`, seleção `#729fcf` com texto `#2e3436`; o PDF é recolorido (`Ctrl+r` volta ao original) |
| CopyQ | `copyq-tango.ini` | Fundo `#2e3436`, seleção `#729fcf` com texto `#2e3436`; aplicar uma vez com `copyq loadTheme /usr/local/share/dwm-config/copyq-tango.ini` |
