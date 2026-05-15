.PHONY: build run clean

build:
	swift build
	mkdir -p LittleKef.app/Contents/MacOS
	cp .build/debug/LittleKef LittleKef.app/Contents/MacOS/LittleKef

run: build
	open LittleKef.app

clean:
	swift package clean
	rm -rf LittleKef.app/Contents/MacOS/LittleKef
