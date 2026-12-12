{
  inputs = {
    utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs = { self, nixpkgs, utils }: utils.lib.eachDefaultSystem (system:
    let
      pkgs = import nixpkgs {system = system; config.allowUnfree = true; config.android_sdk.accept_license = true;};
      androidSdk = androidComposition.androidsdk;
      androidComposition = pkgs.androidenv.composeAndroidPackages {
        platformVersions = [
          "36"
          #"latest"
        ];
        buildToolsVersions = ["36.0.0"];
        systemImageTypes = [ "android-tv" ];
        abiVersions = [
          "x86"
        ];
        includeNDK = true;
        includeEmulator = true;
        includeSystemImages = true;
        useGoogleTVAddOns = true;
        includeExtras = [
          "extras;google;auto"
        ];
        extraLicenses = [
          "android-googletv-license"
          "android-sdk-arm-dbt-license"
          "android-sdk-license"
          "android-sdk-preview-license"
          "google-gdk-license"
          "intel-android-extra-license"
          "intel-android-sysimage-license"
          "mips-android-sysimage-license"
        ];
      };
      fhs = (pkgs.buildFHSEnv {
        name = "android-sdk-env";
        targetPkgs = pkgs: (with pkgs;
          [
            android-studio
            android-tools
            jdk17
            glibc
          ]);
        runScript = "zsh";
      });
    in
    {
      #devShell = fhs.env;
      devShell = pkgs.mkShell {
        packages = with pkgs; [
          (android-studio.withSdk (androidComposition.androidsdk))
          android-tools
          qemu_kvm
          #androidenv.androidPkgs.emulator
          jdk17
          glibc
        ];

        # Where Gradle looks for the SDK: the composition's SDK root holds
        # platforms, build-tools, platform-tools and the accepted licenses.
        shellHook = ''
          export ANDROID_HOME=${androidSdk}/libexec/android-sdk
          export ANDROID_SDK_ROOT=$ANDROID_HOME
        '';
      };
    }
  );
}
