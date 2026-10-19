.PHONY: build run clean

build:
	swift build
	mkdir -p LittleKef.app/Contents/MacOS LittleKef.app/Contents/Resources
	cp .build/debug/LittleKef LittleKef.app/Contents/MacOS/LittleKef
	cp -R .build/debug/LittleKef_LittleKef.bundle LittleKef.app/Contents/Resources/

run: build
	open LittleKef.app

clean:
	swift package clean
	rm -rf LittleKef.app/Contents/MacOS/LittleKef LittleKef.app/Contents/Resources
