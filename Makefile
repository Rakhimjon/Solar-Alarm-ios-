DEVICE ?= iPhone 18 Pro

.PHONY: project test

# Regenerate the Xcode project from project.yml.
project:
	xcodegen generate

# Unit tests (Swift Testing).
test:
	xcodebuild test -scheme SolarAlarm -destination 'platform=iOS Simulator,name=$(DEVICE)'

