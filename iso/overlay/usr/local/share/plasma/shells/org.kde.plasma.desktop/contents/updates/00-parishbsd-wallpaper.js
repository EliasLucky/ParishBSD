// Sets ParishBSD default Plasma 6 desktop wallpaper for new user sessions.
var wallpaperPath = "/usr/local/share/backgrounds/parishbsd/midnight-palm.png";
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://" + wallpaperPath);
}
