const path = require('path');
const fs = require('fs');

/**
 * Published npm package name. Selects both the CocoaPods spec and the SwiftPM product.
 *
 * - `vwo-fme-react-native-sdk` -> VWO-FME / VwoFmeReactNativeSdk
 * - `wingify-fme-react-native-sdk` -> Wingify-FME / WingifyFmeReactNativeSdk
 */
function resolvePackageName() {
  const packageJsonPath = path.join(__dirname, 'package.json');
  let packageName = 'vwo-fme-react-native-sdk';

  try {
    const pkg = JSON.parse(fs.readFileSync(packageJsonPath, 'utf8'));
    if (pkg && typeof pkg.name === 'string' && pkg.name.length > 0) {
      packageName = pkg.name;
    }
  } catch {
    // Default to the VWO package if package.json is unavailable during config load.
  }

  return packageName;
}

function resolveSpmProductName() {
  return resolvePackageName() === 'wingify-fme-react-native-sdk'
    ? 'WingifyFmeReactNativeSdk'
    : 'VwoFmeReactNativeSdk';
}

module.exports = {
  // Must match the library product name declared in Package.swift.
  // React Native 0.88 rejects podspecPath in a library config, and a failed
  // config load drops this SwiftPM product name.
  spm: {
    name: resolveSpmProductName(),
  },
  dependency: {
    platforms: {
      android: {
        packageImportPath:
          'import com.vwofmereactnativesdk.FmeReactNativeSdkPackage;',
        packageInstance: 'new FmeReactNativeSdkPackage()',
      },
    },
  },
};
