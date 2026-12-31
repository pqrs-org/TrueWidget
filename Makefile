VERSION = `head -n 1 version`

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

.PHONY: notarized-dmg
notarized-dmg: all
	@set -e; \
	notary_profile="$${NOTARY_PROFILE:-pqrs.org notarization}"; \
	result=$$(xcrun notarytool submit "TrueWidget-$(VERSION).dmg" \
		--keychain-profile "$$notary_profile" --wait --output-format plist); \
	status=$$(printf '%s\n' "$$result" | plutil -extract status raw -o - -); \
	submission_id=$$(printf '%s\n' "$$result" | plutil -extract id raw -o - -); \
	printf 'Notarization %s: %s\n' "$$submission_id" "$$status"; \
	if [ "$$status" != Accepted ]; then \
		xcrun notarytool log "$$submission_id" --keychain-profile "$$notary_profile"; \
		exit 1; \
	fi
	$(MAKE) staple
	say "notarization completed"

staple:
	xcrun stapler staple TrueWidget-$(VERSION).dmg

check-staple:
	@xcrun stapler validate TrueWidget-$(VERSION).dmg

.PHONY: format swift-format xcode-project-format prettier-format
format: swift-format xcode-project-format prettier-format

swift-format:
	git ls-files -z -- '*.swift' | xargs -0 xcrun swift-format format --in-place

xcode-project-format:
	xcrun xcprojformatter --update src/TrueWidget.xcodeproj

prettier-format:
	git ls-files -z -- '*.md' | xargs -0 prettier --write

swiftlint:
	swiftlint
