importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDrZiOTuoYFAKM8rdaemYCB_KdevFP7WVQ',
  appId: '1:925346266878:web:5a2d2b88ee4b00f3856faf',
  messagingSenderId: '925346266878',
  projectId: 'hakathon20260418',
  authDomain: 'hakathon20260418.firebaseapp.com',
  storageBucket: 'hakathon20260418.firebasestorage.app',
  measurementId: 'G-Q9Q2ZDLVYZ',
});

const messaging = firebase.messaging();

// バックグラウンドメッセージ受信
messaging.onBackgroundMessage((payload) => {
  console.log('バックグラウンドメッセージ受信:', payload);

  const notificationTitle = payload.notification?.title || 'お知らせ';
  const notificationOptions = {
    body: payload.notification?.body || '',
    icon: '/icons/Icon-192.png',
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
