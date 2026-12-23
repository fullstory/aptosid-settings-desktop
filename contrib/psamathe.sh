#!/bin/sh
# psamathe.sh dawn|dusk: one Psamathe look from GRUB to the Plasma desktop.
# Run it as your own user in a Plasma session, then reboot.
#
# Your own pictures and Konsole colours stay. Only the newest kernel's initramfs is rebuilt,
# older kernels keep their boot splash.
# shellcheck disable=SC2086
set -e

die() { echo "$0: $*" >&2; exit 1; }

case "$1" in
	dawn) theme=aptosid-psamathe lnf=com.aptosid.kde.desktop ;;
	dusk) theme=aptosid-psamathe-dusk lnf=com.aptosid.kde.dusk.desktop ;;
	*) die "dawn or dusk?" ;;
esac
[ "$(id -u)" -ne 0 ] || die "run this as your own user, it calls sudo itself"
case "$XDG_CURRENT_DESKTOP" in
	*KDE*) ;;
	*) die "run this in a Plasma session" ;;
esac

walls=/usr/share/wallpapers
grub=/usr/share/grub/themes/$theme/theme.txt
login=/etc/plasmalogin.conf
keys="--group Greeter --group Wallpaper --group org.kde.image --group General --key"

missing=
if [ -f /boot/grub/grub.cfg ] && [ ! -f "$grub" ]; then
	missing="$missing aptosid-art-grub-psamathe"
fi
if [ ! -f "/usr/share/plymouth/themes/$theme/$theme.plymouth" ]; then
	missing="$missing aptosid-art-plymouth-psamathe"
fi
[ -z "$missing" ] || die "please install first:$missing"

# picture FILE PICTURE [sudo]: set the login or lock screen's, unless it is your own
picture() {
	old=$(kreadconfig6 --file "$1" $keys Image)
	case "$old" in
		''|*$walls/aptosid-*)
			for key in Image PreviewImage; do
				$3 kwriteconfig6 --file "$1" $keys $key "$2"
			done
			;;
		*) echo "$1: keeping $old" ;;
	esac
}

if [ -f /boot/grub/grub.cfg ]; then
	echo "GRUB"
	if grep -q '^GRUB_THEME=' /etc/default/grub; then
		sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$grub\"|" /etc/default/grub
	else
		echo "GRUB_THEME=\"$grub\"" | sudo tee -a /etc/default/grub >/dev/null
	fi
	sudo update-grub
fi

echo "Boot splash"
sudo plymouth-set-default-theme "$theme"
sudo update-initramfs -u

if [ -x /usr/bin/plasmalogin ]; then
	echo "Login screen"
	[ -f "$login" ] || sudo install -m 644 /dev/null "$login"
	picture "$login" "file://$walls/$theme-plain/" sudo
fi

echo "Desktop"
plasma-apply-lookandfeel -a "$lnf"
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
for (const desktop of desktops()) {
	if (desktop.wallpaperPlugin != 'org.kde.image')
		continue;
	desktop.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];
	const old = desktop.readConfig('Image');
	if (old && !old.includes('$walls/aptosid-')) {
		print('desktop: keeping ' + old + '\n');
		continue;
	}
	desktop.writeConfig('Image', 'file://$walls/$theme/');
	desktop.reloadConfig();
}"
picture kscreenlockerrc "$walls/$theme-plain/"

profile=${XDG_DATA_HOME:-$HOME/.local/share}/konsole/$(kreadconfig6 --file konsolerc --group 'Desktop Entry' --key DefaultProfile)
if [ -f "$profile" ]; then
	old=$(kreadconfig6 --file "$profile" --group Appearance --key ColorScheme)
	case "$old" in
		''|Breeze|Aptosid*)
			kwriteconfig6 --file "$profile" --group Appearance --key ColorScheme AptosidPsamathe
			;;
		*) echo "$profile: keeping $old" ;;
	esac
fi

echo "Done, please reboot."
