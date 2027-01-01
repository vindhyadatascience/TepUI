import Foundation

/// The Xcode project for iPhone and iPad that `tepui init` writes: a package alone has no app to install there.
enum TepAppleProject {
    static let folder = "iOS"

    /// `<name>-iOS`, so that its scheme isn't mistaken for the one that Xcode makes of the package's own program.
    static func files(name: String, title: String, bundleID: String, root: String, urlScheme: String?, opens: [String]) -> [TepPackageFileWrite] {
        let target = "\(name)-iOS"
        let main = """
        import SwiftUI
        import \(name)UI

        @main
        struct \(name)Launcher {
            @MainActor static func main() {
                \(name)App.main()
            }
        }
        """
        let opensInPlace = opens.isEmpty ? "" : "\n    <key>LSSupportsOpeningDocumentsInPlace</key>\n    <true/>"
        let infoPlist = """
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
        <dict>\(linksEntry(urlScheme, bundleID: bundleID))\(documentsEntry(opens))\(opensInPlace)
        </dict>
        </plist>
        """
        return [
            TepPackageFileWrite(path: "\(root)/\(folder)/\(target).xcodeproj/project.pbxproj", contents: project(
                name: name, target: target, title: title, bundleID: bundleID
            )),
            TepPackageFileWrite(path: "\(root)/\(folder)/\(name)/Main.swift", contents: main),
            TepPackageFileWrite(path: "\(root)/\(folder)/Info.plist", contents: infoPlist),
        ]
    }

    /// The Xcode project of a package: the given one, that of `tepui init`, or one beside `Package.swift`.
    static func find(packagePath: String, given: String?) -> String? {
        if let given { return given }
        for directory in ["\(packagePath)/\(folder)", packagePath] {
            let names = (try? FileManager.default.contentsOfDirectory(atPath: directory)) ?? []
            if let name = names.sorted().first(where: { $0.hasSuffix(".xcodeproj") }) { return "\(directory)/\(name)" }
        }
        return nil
    }

    // MARK: Info.plist

    static func linksEntry(_ urlScheme: String?, bundleID: String) -> String {
        urlScheme.map { """

            <key>CFBundleURLTypes</key>
            <array>
                <dict>
                    <key>CFBundleURLName</key>
                    <string>\(bundleID)</string>
                    <key>CFBundleURLSchemes</key>
                    <array>
                        <string>\($0)</string>
                    </array>
                </dict>
            </array>
        """ } ?? ""
    }

    static func documentsEntry(_ opens: [String]) -> String {
        opens.isEmpty ? "" : """

            <key>CFBundleDocumentTypes</key>
            <array>
                <dict>
                    <key>CFBundleTypeRole</key>
                    <string>Editor</string>
                    <key>LSHandlerRank</key>
                    <string>Alternate</string>
                    <key>LSItemContentTypes</key>
                    <array>
        \(opens.map { "                <string>\(TepPackagePlanner.appleType($0))</string>" }.joined(separator: "\n"))
                    </array>
                </dict>
            </array>
        """
    }

    // MARK: project.pbxproj

    private static func id(_ number: Int) -> String { "7E9000000000000000000" + String(format: "%03d", number) }

    private static func project(name: String, target: String, title: String, bundleID: String) -> String {
        func configuration(_ number: Int, _ name: String, _ settings: [String]) -> String {
            """
                    \(id(number)) /* \(name) */ = {
                        isa = XCBuildConfiguration;
                        buildSettings = {
            \(settings.map { "                \($0);" }.joined(separator: "\n"))
                        };
                        name = \(name);
                    };
            """
        }
        func configurations(_ number: Int, _ debug: Int, _ release: Int) -> String {
            """
                    \(id(number)) = {
                        isa = XCConfigurationList;
                        buildConfigurations = (\(id(debug)), \(id(release)));
                        defaultConfigurationIsVisible = 0;
                        defaultConfigurationName = Release;
                    };
            """
        }
        let shared = ["CLANG_ENABLE_MODULES = YES", "IPHONEOS_DEPLOYMENT_TARGET = 17.0", "SDKROOT = iphoneos", "SWIFT_VERSION = 6.0"]
        let app = [
            "CODE_SIGN_STYLE = Automatic",
            "CURRENT_PROJECT_VERSION = 1",
            "GENERATE_INFOPLIST_FILE = YES",
            "INFOPLIST_FILE = Info.plist",
            "INFOPLIST_KEY_CFBundleDisplayName = \"\(title)\"",
            "INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES",
            "INFOPLIST_KEY_UILaunchScreen_Generation = YES",
            "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = \"UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\"",
            "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone = \"UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight\"",
            "LD_RUNPATH_SEARCH_PATHS = \"$(inherited) @executable_path/Frameworks\"",
            "MARKETING_VERSION = 1.0.0",
            "PRODUCT_BUNDLE_IDENTIFIER = \"\(bundleID)\"",
            "PRODUCT_NAME = \"\(name)\"",
            "TARGETED_DEVICE_FAMILY = \"1,2\"",
        ]
        return """
        // !$*UTF8*$!
        {
            archiveVersion = 1;
            classes = {
            };
            objectVersion = 77;
            objects = {
                \(id(1)) = {
                    isa = PBXProject;
                    attributes = {
                        BuildIndependentTargetsInParallel = 1;
                    };
                    buildConfigurationList = \(id(20));
                    developmentRegion = en;
                    hasScannedForEncodings = 0;
                    knownRegions = (en, Base);
                    mainGroup = \(id(2));
                    minimizedProjectReferenceProxies = 1;
                    packageReferences = (\(id(10)));
                    preferredProjectObjectVersion = 77;
                    productRefGroup = \(id(3));
                    projectDirPath = "";
                    projectRoot = "";
                    targets = (\(id(5)));
                };
                \(id(2)) = {
                    isa = PBXGroup;
                    children = (\(id(4)), \(id(3)));
                    sourceTree = "<group>";
                };
                \(id(3)) /* Products */ = {
                    isa = PBXGroup;
                    children = (\(id(6)));
                    name = Products;
                    sourceTree = "<group>";
                };
                \(id(4)) /* \(name) */ = {
                    isa = PBXFileSystemSynchronizedRootGroup;
                    path = "\(name)";
                    sourceTree = "<group>";
                };
                \(id(5)) /* \(target) */ = {
                    isa = PBXNativeTarget;
                    buildConfigurationList = \(id(23));
                    buildPhases = (\(id(7)), \(id(8)), \(id(9)));
                    buildRules = ();
                    dependencies = ();
                    fileSystemSynchronizedGroups = (\(id(4)));
                    name = "\(target)";
                    packageProductDependencies = (\(id(11)));
                    productName = "\(name)";
                    productReference = \(id(6));
                    productType = "com.apple.product-type.application";
                };
                \(id(6)) /* \(name).app */ = {
                    isa = PBXFileReference;
                    explicitFileType = wrapper.application;
                    includeInIndex = 0;
                    path = "\(name).app";
                    sourceTree = BUILT_PRODUCTS_DIR;
                };
                \(id(7)) /* Sources */ = {
                    isa = PBXSourcesBuildPhase;
                    buildActionMask = 2147483647;
                    files = ();
                    runOnlyForDeploymentPostprocessing = 0;
                };
                \(id(8)) /* Frameworks */ = {
                    isa = PBXFrameworksBuildPhase;
                    buildActionMask = 2147483647;
                    files = (\(id(12)));
                    runOnlyForDeploymentPostprocessing = 0;
                };
                \(id(9)) /* Resources */ = {
                    isa = PBXResourcesBuildPhase;
                    buildActionMask = 2147483647;
                    files = ();
                    runOnlyForDeploymentPostprocessing = 0;
                };
                \(id(10)) /* The package around this folder */ = {
                    isa = XCLocalSwiftPackageReference;
                    relativePath = ..;
                };
                \(id(11)) /* \(name)UI */ = {
                    isa = XCSwiftPackageProductDependency;
                    package = \(id(10));
                    productName = "\(name)UI";
                };
                \(id(12)) /* \(name)UI in Frameworks */ = {
                    isa = PBXBuildFile;
                    productRef = \(id(11));
                };
        \(configurations(20, 21, 22))
        \(configuration(21, "Debug", shared + ["ENABLE_TESTABILITY = YES", "ONLY_ACTIVE_ARCH = YES", "SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG", "SWIFT_OPTIMIZATION_LEVEL = \"-Onone\""]))
        \(configuration(22, "Release", shared + ["SWIFT_COMPILATION_MODE = wholemodule", "VALIDATE_PRODUCT = YES"]))
        \(configurations(23, 24, 25))
        \(configuration(24, "Debug", app))
        \(configuration(25, "Release", app))
            };
            rootObject = \(id(1));
        }

        """
    }
}
