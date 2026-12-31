all: update-version
	bash run-xcodebuild.sh $(XCODEBUILD_FLAGS)
# Copy LaunchDaemons
	mkdir -p 'build/Release/TrueWidget Privileged Helper.app/Contents/Library'
	cp -r PrivilegedHelper/LaunchDaemons 'build/Release/TrueWidget Privileged Helper.app/Contents/Library'
# Copy TrueWidget Privileged Helper.app
	mkdir -p 'build/Release/TrueWidget.app/Contents/Helpers'
	cp -r 'build/Release/TrueWidget Privileged Helper.app' 'build/Release/TrueWidget.app/Contents/Helpers'
# Copy embedded.provisionprofile
	cp TrueWidget/TrueWidget.provisionprofile build/Release/TrueWidget.app/Contents/embedded.provisionprofile
	$(MAKE) codesign
	$(MAKE) -C .. clean-launch-services-database

clean: purge-swift-package-manager-cache
	rm -f TrueWidget.xcodeproj/project.pbxproj
	rm -rf build

.PHONY: update-version
update-version:
	/usr/bin/python3 ../scripts/update_version.py

codesign:
# Helper
	bash ../scripts/codesign.sh 'build/Release/TrueWidget.app/Contents/XPCServices/TrueWidget Helper.xpc' $(CURDIR)/Helper/Helper.entitlements
# Privileged Daemon
	bash ../scripts/codesign.sh \
	  'build/Release/TrueWidget.app/Contents/Helpers/TrueWidget Privileged Helper.app/Contents/Resources/TrueWidget Privileged Daemon' \
	  $(CURDIR)/PrivilegedHelper/PrivilegedDaemon/PrivilegedDaemon.entitlements
# Privileged Helper
	bash ../scripts/codesign.sh \
	  'build/Release/TrueWidget.app/Contents/Helpers/TrueWidget Privileged Helper.app' \
	  $(CURDIR)/PrivilegedHelper/PrivilegedHelper.entitlements
# Sparkle
	bash ../scripts/codesign.sh build/Release/TrueWidget.app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices/Installer.xpc
	bash ../scripts/codesign.sh build/Release/TrueWidget.app/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices/Downloader.xpc $(CURDIR)/org.sparkle-project.Downloader.entitlements
	bash ../scripts/codesign.sh build/Release/TrueWidget.app/Contents/Frameworks/Sparkle.framework/Versions/B/Autoupdate
	bash ../scripts/codesign.sh build/Release/TrueWidget.app/Contents/Frameworks/Sparkle.framework/Versions/B/Updater.app
	bash ../scripts/codesign.sh build/Release/TrueWidget.app/Contents/Frameworks/Sparkle.framework
# Swift runtime libraries embedded by Xcode
	set -e; for library in build/Release/TrueWidget.app/Contents/Frameworks/libswift*.dylib; do \
		[ -f "$$library" ] || continue; \
		bash ../scripts/codesign.sh "$$library"; \
	done
# TrueWidget
	bash ../scripts/codesign.sh build/Release/TrueWidget.app $(CURDIR)/TrueWidget/TrueWidget.entitlements

purge-swift-package-manager-cache:
	rm -rf ~/Library/Developer/Xcode/DerivedData/TrueWidget-*
	rm -rf ~/Library/Caches/org.swift.swiftpm/repositories/Sparkle-*

xcode: update-version
	open TrueWidget.xcodeproj

run:
	open build/Release/TrueWidget.app
	make log

swift-format:
	find . -name '*.swift' -print0 | xargs -0 swift-format -i

install:
	rsync -a --delete build/Release/TrueWidget.app /Applications

log:
	/usr/bin/log stream --predicate 'subsystem:^org.pqrs.TrueWidget' --info --debug

check-privileged-daemon-info-plist:
	otool -P 'build/Release/TrueWidget.app/Contents/Helpers/TrueWidget Privileged Helper.app/Contents/Resources/TrueWidget Privileged Daemon'
