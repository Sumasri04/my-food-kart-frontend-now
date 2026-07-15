importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.1/firebase-messaging.js");

firebase.initializeApp({
    apiKey: "AIzaSyAvLNWt4EbQG2ZXNFMgssUsqZgN2qfN2Oo",
    authDomain: "my-food-kart.firebaseapp.com",
    databaseURL: "https://my-food-kart-default-rtdb.firebaseio.com",
    projectId: "my-food-kart",
    storageBucket: "my-food-kart.firebasestorage.app",
    messagingSenderId: "561809267214",
    appId: "1:561809267214:web:992e19b244b7b1ab983a5f",
    measurementId: "G-23HJX7B0VF"
});

const messaging = firebase.messaging();

messaging.setBackgroundMessageHandler(function (payload) {
    const promiseChain = clients
        .matchAll({
            type: "window",
            includeUncontrolled: true
        })
        .then(windowClients => {
            for (let i = 0; i < windowClients.length; i++) {
                const windowClient = windowClients[i];
                windowClient.postMessage(payload);
            }
        })
        .then(() => {
            const title = payload.notification.title;
            const options = {
                body: payload.notification.score
              };
            return registration.showNotification(title, options);
        });
    return promiseChain;
});
self.addEventListener('notificationclick', function (event) {
    console.log('notification received: ', event)
});