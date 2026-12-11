{ lib, pkgs, ... }:

let
  # Versions the React Native / Expo toolchain asks for. Source of truth is the
  # Gradle version catalog in node_modules/react-native/gradle/libs.versions.toml
  # (compileSdk, buildTools, ndkVersion) plus android/gradle/wrapper — read them
  # again after an Expo upgrade, a mismatch makes Gradle ask for an sdkmanager
  # install it cannot do inside the read-only Nix store.
  # 37.0.0 is what the catalog pins; AGP 9.2.1 falls back to its own default of
  # 36.0.0 for library subprojects that set no version of their own (:expo is
  # one), and a missing build-tools stops the build dead.
  buildToolsVersions = [ "37.0.0" "36.0.0" ];
  compileSdkVersion = "37.0";
  ndkVersion = "27.1.12297006";

  androidComposition = pkgs.androidenv.composeAndroidPackages {
    cmdLineToolsVersion = "20.0";
    platformToolsVersion = "37.0.0";
    inherit buildToolsVersions;
    platformVersions = [ compileSdkVersion ];

    # Gradle compiles the C++ in react-native-worklets, react-native-screens
    # and expo-updates itself, so the NDK and CMake are not optional. AGP asks
    # for exactly cmake;3.22.1 — its own default, used by every module that
    # pins no version — and will not fall back to a newer one it finds.
    includeNDK = true;
    ndkVersions = [ ndkVersion ];
    includeCmake = true;
    cmakeVersions = [ "3.22.1" ];

    # No emulator or system images: builds go to a phone over USB. Adding them
    # back costs ~5 GB, mostly because one system image comes along per entry
    # in platformVersions, and software rendering made the AVD unusable here
    # anyway (hw.gpu.mode=auto picks lavapipe and crawls; only the
    # command-line -gpu swiftshader_indirect was quick enough to boot).
    includeEmulator = false;
    includeSystemImages = false;
  };

  androidSdk = androidComposition.androidsdk;
  androidHome = "${androidSdk}/libexec/android-sdk";
in
{
  # Google ships the SDK and NDK under its own terms.
  nixpkgs.config.android_sdk.accept_license = true;

  # Every component and every zip it is fetched from shares androidenv's meta,
  # so one test covers the lot. Listing names instead would mean allowing
  # "platforms", "tools" and "cmake" globally — far too generic — and
  # revisiting the list on every version bump.
  allowedUnfreePredicates = [
    (pkg: (pkg.meta.homepage or "") == "https://developer.android.com/tools")
  ];

  environment.systemPackages = [
    # One package for adb, fastboot, sdkmanager and avdmanager, all linked out
    # of $out/bin. Deliberately not pkgs.android-tools as well: two adb builds
    # on PATH fight over the adb server's protocol version.
    androidSdk
    # Gradle 9 / AGP 9 run on JDK 17; newer JDKs are not all supported yet.
    pkgs.jdk17
  ];

  environment.sessionVariables = {
    ANDROID_HOME = androidHome;
    # Deprecated upstream but still what parts of the Gradle plugin and the
    # Expo CLI look at.
    ANDROID_SDK_ROOT = androidHome;
    JAVA_HOME = pkgs.jdk17.home;
  };

  # AGP runs aapt2 from a Maven artifact that ships a generic-linux binary, and
  # NixOS refuses to start it (stub-ld). The build-tools copy is the same tool
  # autoPatchelf-ed by androidenv, so point AGP at that. It belongs in
  # ~/.gradle and not in the project: `expo prebuild` regenerates android/
  # from app.config.js and would wipe a gradle.properties placed there.
  home-manager.users.gazab.home.file.".gradle/gradle.properties".text = ''
    android.aapt2FromMavenOverride=${androidHome}/build-tools/${lib.head buildToolsVersions}/aapt2
  '';

  # A phone over USB needs no udev rules: systemd 258 handles the uaccess
  # tagging that programs.adb used to add before it was removed from nixpkgs.
}
