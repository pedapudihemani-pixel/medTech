// Firebase Cloud Messaging Service Worker for MED TECH Web
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyA_v7z9RSvVyOK2pmKR7Q7EwcOtFOF3RiU",
  authDomain: "med-tech-2c81b.firebaseapp.com",
  projectId: "med-tech-2c81b",
  storageBucket: "med-tech-2c81b.firebasestorage.app",
  messagingSenderId: "189272676916",
  appId: "1:189272676916:web:ab8592a386d2961b7f4861"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);
  const notificationTitle = payload.notification?.title || payload.data?.title || 'MED TECH Alert';
  const notificationOptions = {
    body: payload.notification?.body || payload.data?.body || '',
    icon: '/favicon.png',
    data: payload.data || {}
  };

  return self.registration.showNotification(notificationTitle, notificationOptions);
});
