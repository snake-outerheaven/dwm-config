#!/bin/sh
# install.sh - instala o desktop dwm (Tango) completo no OpenBSD
# Mesma estrutura do install.sh do cwm-config, mais as duas etapas que o dwm
# precisa: compilar dwm e st e instalar os scripts e temas do sistema.
#
#   sh install.sh       instala o que faltar e aplica tudo
#   sh install.sh -n    so mostra o que faria (nada muda)
#   PERFIL=desktop sh install.sh   forca o perfil (padrao: detecta pela bateria)
#
# Escopo: pacotes (doas pkg_add), dwm e st em /usr/local/bin, scripts em
# /usr/local/libexec/dwm-config, temas em /usr/local/share/dwm-config, o perfil
# em /etc/dwm-config/perfil e os arquivos do seu $HOME (.xinitrc e .xsession).
# Nao mexe em doas.conf, servicos, rede nem firmware: isso e seu.

set -u

SIMULA=0
case "${1:-}" in
"") ;;
-n) SIMULA=1 ;;
*) printf 'uso: sh install.sh [-n]\n' >&2; exit 2 ;;
esac

# -P: caminho fisico, o mesmo que o readlink -f devolve mais abaixo
REPO=$(cd "$(dirname "$0")" && pwd -P)
BACKUP="$HOME/.dwm-backup-$(date +%Y%m%d-%H%M%S)"
LIBEXEC=/usr/local/libexec/dwm-config
SHARE=/usr/local/share/dwm-config

msg()  { printf '==> %s\n' "$*"; }
aviso() { printf '!!  %s\n' "$*" >&2; }
faz() {
	if [ "$SIMULA" -eq 1 ]; then
		printf '    [simulacao] %s\n' "$*"
	else
		"$@"
	fi
}

# ---------------------------------------------------------------------------
# 1. checagens
# ---------------------------------------------------------------------------
checagens() {
	[ "$(uname -s)" = OpenBSD ] || { aviso "este instalador e so para OpenBSD"; exit 1; }
	[ "$(id -u)" -ne 0 ] || { aviso "rode como o seu usuario, nao como root"; exit 1; }
	command -v doas >/dev/null || { aviso "falta o doas: configure o /etc/doas.conf"; exit 1; }
	[ -f "$REPO/dwm/config.h" ] && [ -f "$REPO/dwm/patches.h" ] && [ -f "$REPO/st/config.h" ] ||
	    { aviso "arvore incompleta: faltam dwm/config.h, dwm/patches.h ou st/config.h"; exit 1; }
}

# ---------------------------------------------------------------------------
# 2. pacotes: um programa por funcao (nomes conferidos no openports.pl)
#    xidle, xsetroot, xprop, xbacklight e sndioctl ja vem na base;
#    o st nao e pacote: vem compilado da pasta st/ (etapa 4)
# ---------------------------------------------------------------------------
P_SESSAO="stow git dbus dunst libnotify copyq xclip i3lock scrot feh dmenu xdg-utils xdg-user-dirs"
P_FONTES="go-fonts noto-fonts noto-cjk noto-emoji"
P_TEMA="gnome-themes-extra papirus-icon-theme"
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim--no_x11 fastfetch curl lsblk"

FALHOU=""

# padrao do pkg_info -e para um nome do pkg_add: "nome" vira "nome-*" e
# "nome--flavor" vira "nome-*-flavor" (ex.: vim--no_x11 -> vim-*-no_x11)
padrao() {
	case "$1" in
	*--?*)	echo "${1%%--*}-*-${1#*--}" ;;
	*)	echo "$1-*" ;;
	esac
}

pacotes() {
	falta=""
	for p in $P_SESSAO $P_FONTES $P_TEMA $P_APPS $P_EXTRAS; do
		pkg_info -e "$(padrao "$p")" >/dev/null 2>&1 || falta="$falta $p"
	done
	if [ -z "$falta" ]; then
		msg "pacotes: tudo instalado"
		return
	fi
	msg "pacotes a instalar:$falta"
	# pkg_add segue nos outros se um falhar; conferimos depois quem ficou de fora
	# shellcheck disable=SC2086 # $falta precisa virar varios argumentos
	faz doas pkg_add $falta || true
	[ "$SIMULA" -eq 1 ] && return
	for p in $falta; do
		pkg_info -e "$(padrao "$p")" >/dev/null 2>&1 || FALHOU="$FALHOU $p"
	done
}

# ---------------------------------------------------------------------------
# 3. dwm e st: compilados do repositorio e instalados em /usr/local/bin
#    o pacote st, se existir, sai: o do repositorio (Go Mono, Tango) o substitui
# ---------------------------------------------------------------------------
compilar() {
	if pkg_info -e 'st-*' >/dev/null 2>&1; then
		msg "removendo o pacote st (o do repositorio substitui)"
		faz doas pkg_delete st || aviso "nao removeu o pacote st (seguindo)"
	fi
	for prog in dwm st; do
		msg "compilando o $prog"
		if ! ( cd "$REPO/$prog" && faz make clean >/dev/null && faz make ); then
			aviso "o $prog nao compilou"; FALHOU="$FALHOU ($prog)"; continue
		fi
		faz doas make -C "$REPO/$prog" install >/dev/null ||
		    { aviso "o $prog nao instalou"; FALHOU="$FALHOU ($prog)"; }
	done
}

# ---------------------------------------------------------------------------
# 4. sistema: scripts da barra, print e midia em $LIBEXEC (o config.h do dwm
#    chama por esse caminho), temas em $SHARE e o perfil da maquina
# ---------------------------------------------------------------------------
sistema() {
	msg "scripts em $LIBEXEC, temas em $SHARE"
	faz doas install -d -m 755 "$LIBEXEC" "$SHARE" /etc/dwm-config || {
		aviso "nao criou as pastas do sistema"; FALHOU="$FALHOU (sistema)"; return
	}
	for f in "$REPO"/scripts/*; do
		faz doas install -m 755 "$f" "$LIBEXEC/" || FALHOU="$FALHOU ($(basename "$f"))"
	done
	# share/ tem subpastas (xdg/gtk-3.0, xdg/fastfetch): a arvore e copiada como esta
	for f in $(cd "$REPO/share" && find . -type f | sed 's|^\./||'); do
		faz doas install -d -m 755 "$SHARE/$(dirname "$f")" &&
		faz doas install -m 644 "$REPO/share/$f" "$SHARE/$f" || FALHOU="$FALHOU ($f)"
	done

	# notebook (com bateria: barra mostra bateria e avisa) ou desktop
	detectado=$(sh "$REPO/scripts/perfil-maquina" -d)
	case "${PERFIL:-}" in
	desktop|notebook) perfil=$PERFIL ;;
	'') perfil=$detectado ;;
	*) aviso "PERFIL=$PERFIL invalido (use desktop ou notebook); usando $detectado"; perfil=$detectado ;;
	esac
	msg "perfil da maquina: $perfil (detectado: $detectado)"
	if [ "$SIMULA" -eq 1 ]; then
		printf '    [simulacao] gravar "%s" em /etc/dwm-config/perfil\n' "$perfil"
	else
		echo "$perfil" | doas tee /etc/dwm-config/perfil >/dev/null || FALHOU="$FALHOU (perfil)"
	fi
}

# ---------------------------------------------------------------------------
# 5. dotfiles: cada pasta da lista e um pacote do stow
#    --no-folding: so arquivos viram link; as pastas ficam reais no $HOME
# ---------------------------------------------------------------------------
DOTS="x11"
MOVIDOS=0
LISTA=""	# arquivos movidos para o backup, para desfazer se o stow falhar

dotfiles() {
	command -v stow >/dev/null || {
		[ "$SIMULA" -eq 1 ] && { msg "dotfiles: o stow sera instalado antes"; return; }
		aviso "falta o stow: os dotfiles nao foram aplicados"; FALHOU="$FALHOU (dotfiles)"; return
	}
	# arquivo seu no lugar de um link vai para o backup; nada e apagado
	for d in $DOTS; do
		for f in $(cd "$REPO/$d" && find . -type f | sed 's|^\./||'); do
			alvo="$HOME/$f"
			# ja e link para o repo: nao mexe
			[ "$(readlink -f "$alvo" 2>/dev/null)" = "$REPO/$d/$f" ] && continue
			if [ -e "$alvo" ] || [ -L "$alvo" ]; then
				msg "backup: ~/$f"
				faz mkdir -p "$BACKUP/$(dirname "$f")"
				faz mv "$alvo" "$BACKUP/$f"
				MOVIDOS=$((MOVIDOS + 1))
				LISTA="$LISTA $f"
			fi
		done
	done
	msg "dotfiles: $DOTS"
	# shellcheck disable=SC2086 # $DOTS e a lista de pacotes do stow
	if [ "$SIMULA" -eq 1 ]; then
		# com backup pendente o stow -n acusaria conflito no que seria movido
		if [ "$MOVIDOS" -eq 0 ]; then
			stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS
		else
			printf '    [simulacao] stow --no-folding %s (depois do backup)\n' "$DOTS"
		fi
	elif stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS; then
		stow --no-folding -d "$REPO" -t "$HOME" $DOTS || { aviso "o stow falhou"; FALHOU="$FALHOU (dotfiles)"; }
	else
		# conflito: o stow nao aplicaria nada, entao devolve os arquivos ao lugar
		aviso "o stow acusou conflito: nada foi aplicado, devolvendo seus arquivos"
		for f in $LISTA; do
			mv "$BACKUP/$f" "$HOME/$f"
		done
		find "$BACKUP" -type d -empty -delete 2>/dev/null
		MOVIDOS=0
		FALHOU="$FALHOU (dotfiles)"
	fi
}

# ---------------------------------------------------------------------------
# 6. pastas de usuario (Documentos, Downloads, Imagens...) no idioma do $LANG
#    o print (Print, Alt+Print) salva em Downloads; pasta que ja existe fica
# ---------------------------------------------------------------------------
pastas() {
	if ! command -v xdg-user-dirs-update >/dev/null; then
		[ "$SIMULA" -eq 1 ] && { msg "pastas: o xdg-user-dirs sera instalado antes"; return; }
		aviso "falta o xdg-user-dirs: as pastas de usuario nao foram criadas"
		FALHOU="$FALHOU (pastas)"
		return
	fi
	msg "pastas de usuario: xdg-user-dirs-update"
	faz xdg-user-dirs-update || { aviso "o xdg-user-dirs-update falhou"; FALHOU="$FALHOU (pastas)"; }
}

# ---------------------------------------------------------------------------
# resumo
# ---------------------------------------------------------------------------
resumo() {
	if [ "$MOVIDOS" -gt 0 ] && [ "$SIMULA" -eq 0 ]; then
		msg "seus arquivos antigos estao em $BACKUP"
	fi
	if [ "$SIMULA" -eq 1 ]; then
		msg "simulacao: nada foi alterado"
	fi
	if [ -n "$FALHOU" ]; then
		aviso "nao instalados:$FALHOU (rode de novo ou instale a mao)"
		exit 1
	fi
	[ "$SIMULA" -eq 1 ] || msg "pronto: saia da sessao e rode startx"
	exit 0
}

checagens
pacotes
compilar
sistema
dotfiles
pastas
resumo
