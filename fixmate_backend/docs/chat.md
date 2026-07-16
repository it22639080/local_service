# FixMate Chat

Phase 10 adds booking-based customer/provider chat.

## Flow

1. Customer creates a booking.
2. Provider accepts the booking.
3. Backend creates one chat for that booking.
4. Customer and assigned provider can list chats, open messages, send messages, and mark messages as read.

Chats are blocked for pending, rejected, and cancelled bookings.

## REST APIs

- `GET /api/chats`
- `GET /api/chats/:id`
- `GET /api/chats/:id/messages`
- `POST /api/chats/:id/messages`
- `PATCH /api/chats/:id/read`

Send message example:

```json
{
  "messageType": "text",
  "messageText": "Hello, I am on the way."
}
```

## Socket.IO

Namespace: `/chat`

Client emits:

- `join_chat`
- `leave_chat`
- `send_message`
- `typing_start`
- `typing_stop`
- `mark_read`

Server emits:

- `new_message`
- `message_sent`
- `message_read`
- `user_typing`
- `user_stopped_typing`
- `chat_error`

Clients must pass the JWT access token in socket auth:

```json
{
  "auth": {
    "token": "ACCESS_TOKEN"
  }
}
```

## Testing

Accept a booking, call `GET /api/chats`, open the returned chat id, then test REST and socket message sending with customer and provider tokens.
