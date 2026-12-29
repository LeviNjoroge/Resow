// The one place to change when Resow is released.
//
// While a link is null, the site says that part isn't out yet and shows no button for it.
// Put the real addresses here on release day and every page switches over. They can be set on different days:
//   android: 'https://play.google.com/store/apps/details?id=tech.lensor.resow'
//   webApp:  'https://resow.lensor.tech/app/', which scripts/app.sh builds and puts there
export const release = {
  android: null,
  webApp: 'https://resow.lensor.tech/app/',
  // The Android app as a file, for as long as it isn't in Google Play. The GitHub workflow "Android app for the
  // website" makes the file and prints this block, ready to paste. The build fetches the file, checks it and serves it.
  //   apk: { version: '1.0.0', bytes: 22000000, sha256: '…', signer: 'AB:CD:…',
  //          from: 'https://github.com/LeviNjoroge/Resow/releases/download/android-1.0.0/resow-1.0.0.apk' }
  apk: {
    version: '1.0.1', bytes: 24121545,
    sha256: 'd232977073493737b9a393d63126b0470bc83a973405961683509595f163b85f',
    signer: '36:D9:3F:13:43:4F:FC:BA:C3:44:85:7E:22:DC:5E:9F:40:31:0B:9F:92:55:64:0D:76:3C:33:1E:BC:AF:8A:DE',
    from: 'https://github.com/LeviNjoroge/Resow/releases/download/android-1.0.1/resow-1.0.1.1.apk',
  },
};

// Where the feedback form is sent. When this is null, /feedback says that feedback isn't open yet and shows no form.
export const feedback = { endpoint: 'https://rnhnawucpnsrezxbwqzz.supabase.co/functions/v1/submit-feedback' };

// Where the Google Play waitlist on /install is sent. The form is there until release.android has an address, and it
// disappears when this is null.
export const waitlist = { endpoint: 'https://rnhnawucpnsrezxbwqzz.supabase.co/functions/v1/join-waitlist' };

// The Buy Me a Coffee address, once it exists. Nothing about donating is shown as a button until then.
export const donate = null;

// `npm run check` also builds a second copy with everything switched on, in a scratch folder, to test that state.
// RESOW_CHECK=android or RESOW_CHECK=web switches on one release alone.
const test = process.env.RESOW_CHECK;
if (test === 'open' || test === 'android') release.android = 'https://play.google.com/store/apps/details?id=tech.lensor.resow';
if (test === 'open' || test === 'web') release.webApp = 'https://resow.lensor.tech/app/';
if (test === 'apk') release.apk = { version: '9.9.9', bytes: 22000000, sha256: null, signer: Array(32).fill('AB').join(':'), from: null };
if (test === 'open') feedback.endpoint = 'https://feedback.example/submit-feedback';
if (test === 'apk') waitlist.endpoint = 'https://waitlist.example/join-waitlist';

export const waitlistOpen = Boolean(waitlist.endpoint && !release.android);

// Where "Android" buttons go: Google Play once it is there, the file until then.
export const apkPath = release.apk && `/download/resow-${release.apk.version}.apk`;
export const androidLink = release.android ?? apkPath;

export const site = {
  url: 'https://resow.lensor.tech',
  name: 'Resow',
};
