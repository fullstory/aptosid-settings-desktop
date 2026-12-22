// The lock screen's wallpaper in place of a slideshow of every installed one
let lock = ConfigFile("kscreenlockerrc", "Greeter");
for (const group of ["Wallpaper", "org.kde.image", "General"])
    lock = ConfigFile(lock, group);
const image = lock.readEntry("Image");

for (const desktop of desktops()) {
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.slideshow", "General"];
    if (!image || desktop.wallpaperPlugin != "org.kde.slideshow" || desktop.readConfig("SlidePaths") != "/usr/share/wallpapers/")
        continue;
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", image);
}
