.PHONY: setup build run clean package setup-whisper uninstall-whisper

APP_NAME = VoiceInput
APP_BUNDLE = build/$(APP_NAME).app

setup:
	swift package resolve

build:
	./Scripts/build-app.sh release

debug:
	./Scripts/build-app.sh debug

run: build
	open $(APP_BUNDLE)

clean:
	rm -rf .build build
	swift package reset

package: build
	./Scripts/create-dmg.sh

setup-whisper:
	./Scripts/setup-whisper.sh small

uninstall-whisper:
	./Scripts/uninstall-whisper.sh
