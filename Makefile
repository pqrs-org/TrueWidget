VERSION = `head -n 1 version`
NOTARY_PROFILE = pqrs.org notarization

all:
	$(MAKE) gitclean
	$(MAKE) clean
	./make-package.sh
	$(MAKE) clean-launch-services-database

build:
	$(MAKE) -C src

clean:
	$(MAKE) -C src clean
	rm -f *.dmg

clean-launch-services-database:
	$(MAKE) -C tools/clean-launch-services-database

gitclean:
	git clean -f -x -d

notarize:
	@set -e; \
	result=$$(xcrun notarytool submit "TrueWidget-$(VERSION).dmg" \
		--keychain-profile "$(NOTARY_PROFILE)" --wait --output-format plist); \
	status=$$(printf '%s\n' "$$result" | plutil -extract status raw -o - -); \
	submission_id=$$(printf '%s\n' "$$result" | plutil -extract id raw -o - -); \
	printf 'Notarization %s: %s\n' "$$submission_id" "$$status"; \
	if [ "$$status" != Accepted ]; then \
		xcrun notarytool log "$$submission_id" --keychain-profile "$(NOTARY_PROFILE)"; \
		exit 1; \
	fi
	$(MAKE) staple
	say "notarization completed"

staple:
	xcrun stapler staple TrueWidget-$(VERSION).dmg

check-staple:
	@xcrun stapler validate TrueWidget-$(VERSION).dmg

swift-format:
	$(MAKE) -C src swift-format

.PHONY: format xcode-project-format
format: xcode-project-format

xcode-project-format:
	xcrun xcprojformatter --update src/TrueWidget.xcodeproj

swiftlint:
	swiftlint

notarized-dmg: all
	$(MAKE) notarize
