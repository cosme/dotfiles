# Toolbar
Toolbar config extracted using:
defaults export com.apple.finder - \
  | plutil -extract "NSToolbar Configuration Browser" xml1 -o finder-toolbar.plist -

