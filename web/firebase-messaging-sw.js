// Receives push messages for the web app while the tab is closed or in the
// background. Firebase looks for this exact file name at the site root.
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

// Same values as `DefaultFirebaseOptions.web` in lib/firebase_options.dart.
firebase.initializeApp({
  apiKey: 'AIzaSyAySkMubP-DssOumHVA3Sgao9jhTu_59no',
  appId: '1:817214631926:web:d02f94b962ae9d1c9a61d7',
  messagingSenderId: '817214631926',
  projectId: 'stock-check-8c769',
  authDomain: 'stock-check-8c769.firebaseapp.com',
  storageBucket: 'stock-check-8c769.firebasestorage.app',
});

// Messages with a `notification` payload are shown by the browser
// automatically; nothing else to do here.
firebase.messaging();
