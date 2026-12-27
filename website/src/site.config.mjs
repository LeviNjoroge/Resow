// The one place to change when Resow is released.
//
// While a link is null, the site says that part isn't out yet and shows no button for it.
// Put the real addresses here on release day and every page switches over. They can be set on different days:
//   android: 'https://play.google.com/store/apps/details?id=tech.lensor.resow'
//   webApp:  'https://app.resow.lensor.tech/'
export const release = {
  android: null,
  webApp: null,
  // The Android app as a file, for as long as it isn't in Google Play. The GitHub workflow "Android app for the
  // website" makes the file and prints this block, ready to paste. The build fetches the file, checks it and serves it.
  //   apk: { version: '0.1.0', bytes: 22000000, sha256: '…', signer: 'AB:CD:…',
  //          from: 'https://github.com/LeviNjoroge/Resow/releases/download/android-0.1.0/resow-0.1.0.apk' }
  apk: null,
};

// Where the feedback form is sent. While this is null, /feedback says that feedback isn't open yet and shows no form.
// Before setting it: deploy supabase/functions/submit-feedback, and add the feedback row to the privacy policy
// (`npm run check` refuses a form that the policy doesn't mention). It will look like this:
//   'https://PROJECT.supabase.co/functions/v1/submit-feedback'
export const feedback = { endpoint: null };

// The Buy Me a Coffee address, once it exists. Nothing about donating is shown as a button until then.
export const donate = null;

// `npm run check` also builds a second copy with everything switched on, in a scratch folder, to test that state.
// RESOW_CHECK=android or RESOW_CHECK=web switches on one release alone.
const test = process.env.RESOW_CHECK;
if (test === 'open' || test === 'android') release.android = 'https://play.google.com/store/apps/details?id=tech.lensor.resow';
if (test === 'open' || test === 'web') release.webApp = 'https://app.resow.lensor.tech/';
if (test === 'apk') release.apk = { version: '9.9.9', bytes: 22000000, sha256: null, signer: Array(32).fill('AB').join(':'), from: null };
if (test === 'open') feedback.endpoint = 'https://feedback.example/submit-feedback';

// Where "Android" buttons go: Google Play once it is there, the file until then.
export const apkPath = release.apk && `/download/resow-${release.apk.version}.apk`;
export const androidLink = release.android ?? apkPath;

export const site = {
  url: 'https://resow.lensor.tech',
  name: 'Resow',
};
