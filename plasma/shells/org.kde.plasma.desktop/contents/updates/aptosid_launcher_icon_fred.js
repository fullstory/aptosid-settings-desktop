// emblem-aptosid is the installer's icon now
for (const containment of desktops().concat(panels())) {
    for (const widget of containment.widgets()) {
        if (widget.type != "org.kde.plasma.kicker" && widget.type != "org.kde.plasma.kickoff")
            continue;

        widget.currentConfigGroup = ["General"];
        if (widget.readConfig("icon") == "emblem-aptosid")
            widget.writeConfig("icon", "emblem-aptosid-fred");
    }
}
