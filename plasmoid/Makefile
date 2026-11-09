PLUGIN_ID = org.kde.plasma.littlekef
PACKAGE_DIR = $(PLUGIN_ID)

.PHONY: install uninstall run reload

install:
	@if [ -d "$$HOME/.local/share/plasma/plasmoids/$(PLUGIN_ID)" ]; then \
		kpackagetool6 --type Plasma/Applet --upgrade $(PACKAGE_DIR); \
	else \
		kpackagetool6 --type Plasma/Applet --install $(PACKAGE_DIR); \
	fi

uninstall:
	kpackagetool6 --type Plasma/Applet --remove $(PLUGIN_ID)

run: install
	plasmawindowed $(PLUGIN_ID)
