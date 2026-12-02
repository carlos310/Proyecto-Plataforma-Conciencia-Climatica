import type { CapacitorConfig } from '@capacitor/cli';
const config: CapacitorConfig = {
  appId: 'com.aquanova.app',
  appName: 'Aqua Nova',
  webDir: 'dist/browser',
  server: {
    androidScheme: 'https'
  }
};
export default config;
