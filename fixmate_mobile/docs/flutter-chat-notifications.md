# Flutter Chat and Notifications

Phase 10 adds customer/provider chat screens, Socket.IO room messaging, and Firebase Messaging setup.

## Mobile Routes

- `/chats`
- `/chat-room/:chatId`
- `/notifications`

## Chat Flow

1. User opens Messages.
2. App fetches `GET /api/chats`.
3. User opens a chat.
4. App fetches history from `GET /api/chats/:id/messages`.
5. App connects to Socket.IO `/chat`, joins `chat:{chatId}`, and listens for `new_message`.
6. Sending uses `send_message`.
7. Opening the room marks messages as read.

## Notifications Flow

1. App initializes Firebase safely on startup.
2. If Firebase files are configured, the app requests permission and gets an FCM token.
3. Token is sent to `POST /api/notifications/push-token` after login/register.
4. Foreground push messages show local notifications.
5. Notifications screen reads `GET /api/notifications`.

## Firebase Native Setup

Android:

- Add `android/app/google-services.json`.
- Configure Gradle Firebase plugin when moving from placeholder to production push.

iOS:

- Add `ios/Runner/GoogleService-Info.plist`.
- Enable push notifications and background modes in Xcode.

The app catches missing Firebase config during development so normal local UI testing still works.

## Known Placeholders

- Image attachments show a placeholder button.
- Notification tap deep-linking is intentionally left for a later polish pass.
- Payments, reviews, ads, and admin are not part of Phase 10.
