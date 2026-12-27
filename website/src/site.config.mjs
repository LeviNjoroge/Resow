// The one place to change when Resow is released.
//
// While a link is null, the site says that part isn't out yet and shows no button for it.
// Put the real addresses here on release day and every page switches over. They can be set on different days:
//   android: 'https://play.google.com/store/apps/details?id=tech.lensor.resow'
//   webApp:  'https://app.resow.lensor.tech/'
export const release = {
  android: null,
  webApp: null,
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
if (test === 'open') feedback.endpoint = 'https://feedback.example/submit-feedback';

export const site = {
  url: 'https://resow.lensor.tech',
  name: 'Resow',
};
