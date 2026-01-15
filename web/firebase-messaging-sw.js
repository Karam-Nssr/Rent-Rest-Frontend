importScripts('https://www.gstatic.com/firebasejs/9.6.10/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.6.10/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyDnLtN2_P2YAGrUTcfwVUOsF-LIKY54QxY",
  appId: "1:356996040946:web:1a680ee61e803b797de86b",
  messagingSenderId: "356996040946",
  projectId: "appartmentreservation-12db5",
  authDomain: "appartmentreservation-12db5.firebaseapp.com",
  storageBucket: "appartmentreservation-12db5.firebasestorage.app",
  measurementId: "G-NPY0YY17V9"
});

const messaging = firebase.messaging();