load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")

swift_library(
    name = "SettingsUI",
    module_name = "SettingsUI",
    srcs = glob([
        "Sources/**/*.swift",
    ], exclude = [
        "SourcesStub/**/*.swift",
    ]),
    copts = [
        "-warnings-as-errors",
    ],
    deps = [
        "//submodules/SSignalKit/SwiftSignalKit:SwiftSignalKit",
        "//submodules/AsyncDisplayKit:AsyncDisplayKit",
        "//submodules/Display:Display",
        "//submodules/Postbox:Postbox",
        "//submodules/TelegramCore:TelegramCore",
        "//submodules/TelegramPresentationData:TelegramPresentationData",
        "//submodules/AuthorizationUtils:AuthorizationUtils",
        "//submodules/AuthorizationUI:AuthorizationUI",
        "//submodules/AccountContext:AccountContext",
        "//submodules/AccountUtils:AccountUtils",
        "//submodules/LocalAuth:LocalAuth",
        "//submodules/PasscodeUI:PasscodeUI",
        "//submodules/PassportUI:PassportUI",
        "//submodules/TelegramUI/Components/Settings/WallpaperGridScreen:WallpaperGridScreen",
        "//submodules/TelegramUI/Components/Settings/QuickReactionSetupController:QuickReactionSetupController",
        "//submodules/TelegramUI/Components/Settings/ThemeSettingsThemeItem:ThemeSettingsThemeItem",
        "//submodules/TelegramUI/Components/Settings/ThemeCarouselItem:ThemeCarouselItem",
        "//submodules/TelegramUI/Components/Settings/PeerNameColorScreen:PeerNameColorScreen",
        "//submodules/SearchUI:SearchUI",
        "//submodules/TelegramUI/Components/Settings/ThemeAccentColorScreen",
        "//submodules/TelegramUI/Components/Settings/GenerateThemeName",
        "//submodules/TelegramUI/Components/Settings/PeerNameColorItem",
        "//submodules/TelegramUI/Components/StorageUsageScreen:StorageUsageScreen",
    ],
    visibility = [
        "//visibility:public",
    ],
)
