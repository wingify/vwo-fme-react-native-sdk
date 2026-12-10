const path = require('path');
const pkg = require('../package.json');

// The repo ships two podspecs. Autolinking otherwise picks the first file,
// which is the VWO spec. Use the spec that matches package.json.
const podspecName =
  pkg.name === 'wingify-fme-react-native-sdk'
    ? 'wingify-fme-react-native-sdk.podspec'
    : 'vwo-fme-react-native-sdk.podspec';

module.exports = {
  project: {
    ios: {
      automaticPodsInstallation: true,
    },
  },
  dependencies: {
    [pkg.name]: {
      root: path.join(__dirname, '..'),
      platforms: {
        // Codegen script incorrectly fails without this
        // So we explicitly specify the platforms with empty object
        ios: {
          podspecPath: path.join(__dirname, '..', podspecName),
        },
        android: {},
      },
    },
  },
};
