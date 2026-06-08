# API Documentation

All API endpoints are prefixed with `/api/v1`.

## Authentication
**Base Path:** `/api/v1/auth`

| Method | Endpoint | Description | Request Body | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/send-code` | Sends verification email code | `{ "email": "string" }` | `{ "message": "code_sent", "code": "string" }` |
| `POST` | `/verify-code` | Verifies the email code | `{ "email": "string", "code": "string" }` | `{ "setup_token": "string", "expires_in": 900 }` |
| `POST` | `/complete-signup` | Completes the signup process | `{ "setup_token": "string", "username": "string", "password": "string" }` | `{ "access_token": "string", "refresh_token": "string", "is_new": boolean }` |
| `POST` | `/login` | Logs in a user | `{ "email": "string", "password": "string" }` | `{ "access_token": "string", "refresh_token": "string" }` |
| `POST` | `/refresh` | Refreshes the access token | `{ "refresh_token": "string" }` | `{ "access_token": "string", "refresh_token": "string" }` |
| `POST` | `/logout` | Logs out the user | `{ "refresh_token": "string" }` | `{ "message": "logged_out" }` |

---

## User Management
**Base Path:** `/api/v1/users`
**Authentication Required:** Yes (JWT)

| Method | Endpoint | Description | Request Body / Params | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/me` | Get current user profile | N/A | `User` object (id, username, email, avatar_url, locale, is_verified, created_at) |
| `PATCH` | `/me` | Update current user profile | `{ "username": "string", "locale": "string" }` | `{ "id": "uuid", "username": "string", "locale": "string" }` |
| `GET` | `/me/stats` | Get user statistics | N/A | `{ "packs_created": int, "tests_created": int, "saves_count": int }` |
| `GET` | `/me/saved` | Get user's saved items | N/A | `{ "items": [ ... ] }` |
| `GET` | `/me/recently-viewed` | Get recently viewed items | N/A | `{ "items": [ ... ] }` |
| `GET` | `/me/packs` | Get user's created packs | `?status=draft\|published` | `{ "items": [ ... ] }` |
| `GET` | `/me/tests` | Get user's created tests | N/A | `{ "items": [ ... ] }` |
| `GET` | `/me/quizzes` | Get user's created quizzes | N/A | `{ "items": [ ... ] }` |
| `POST` | `/me/avatar` | Upload user avatar | `file` (multipart/form-data) | `{ "avatar_url": "string" }` |
| `DELETE` | `/me/avatar` | Delete user avatar | N/A | `{ "message": "avatar deleted" }` |

---

## Packs
**Base Path:** `/api/v1/packs`
**Authentication Required:** Yes (JWT)

| Method | Endpoint | Description | Request Body / Params | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/` | List packs | `?locale=string&limit=int&offset=int&my=true` | `{ "items": [ ... ], "limit": int, "offset": int }` |
| `GET` | `/:id` | Get pack by ID | `id` (path) | `Pack` object |
| `POST` | `/` | Create a new pack | `{ "title": "string", "locale": "string" }` | `Pack` object |
| `PATCH` | `/:id` | Update a pack | `{ "title": "string", "is_visible": boolean }` | `Pack` object |
| `DELETE` | `/:id` | Delete a pack | `id` (path) | `{ "message": "deleted" }` |
| `POST` | `/:id/publish` | Submit pack for review | `id` (path) | `{ "message": "submitted_for_review" }` |
| `POST` | `/:id/cover` | Upload cover image | `id` (path), `file` (multipart/form-data) | `Pack` object |
| `POST` | `/:id/cards` | Add a card to a pack | `{ "type": "truth\|dare", "text": "string" }` | `Card` object |
| `POST` | `/:id/cards/:card_id/media` | Upload media for a card | `card_id` (path), `file` (multipart/form-data) | `Card` object |
| `DELETE` | `/:id/cards/:card_id` | Delete a card from a pack | `card_id` (path) | `{ "message": "deleted" }` |

---

## Tests
**Base Path:** `/api/v1/tests`
**Authentication Required:** Yes (JWT)

| Method | Endpoint | Description | Request Body / Params | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/` | List tests | `?locale=string&limit=int&offset=int&my=true` | `{ "items": [ ... ], "limit": int, "offset": int }` |
| `GET` | `/:id` | Get test by ID | `id` (path) | `Test` object |
| `POST` | `/` | Create a new test | `{ "title": "string", "locale": "string" }` | `Test` object |
| `PATCH` | `/:id` | Update a test | `{ "title": "string", "is_visible": boolean }` | `Test` object |
| `DELETE` | `/:id` | Delete a test | `id` (path) | `{ "message": "deleted" }` |
| `POST` | `/:id/publish` | Submit test for review | `id` (path) | `{ "message": "submitted_for_review" }` |
| `POST` | `/:id/questions` | Add a question to a test | `{ "text": "string" }` | `Question` object |
| `PATCH` | `/:id/questions/:question_id` | Update a question | `{ "text": "string" }` | `Question` object |
| `DELETE` | `/:id/questions/:question_id` | Delete a question | `question_id` (path) | `{ "message": "deleted" }` |
| `POST` | `/:id/questions/:question_id/options` | Add an option to a question | `{ "text": "string", "is_correct": boolean }` | `Option` object |
| `PATCH` | `/:id/questions/:question </code>id/options/:option_id` | Update an option | `{ "text": "string", "is_correct": boolean }` | `Option` object |
| `DELETE` | `/:id/questions/:question_id/options/:option_id` | Delete an option | `option_id` (path) | `{ "message": "deleted" }` |

---

## Friendship Books
**Base Path:** `/api/v1/friendship-books`
**Authentication Required:** Yes (JWT)

| Method | Endpoint | Description | Request Body / Params | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/` | Get user's books | N/A | `{ "items": [ ... ] }` |
| `POST` | `/` | Create a new book | `{ "title": "string" }` | `FriendshipBook` object |
| `GET` | `/:id` | Get book by ID | `id` (path) | `FriendshipBook` object |
| `PATCH` | `/:id` | Update a book | `{ "title": "string", "cover_url": "url" }` | `FriendshipBook` object |
| `DELETE` | `/:id` | Delete a book | `id` (path) | `{ "message": "deleted" }` |
| `POST` | `/:id/share` | Create a shareable link | `id` (path) | `{ "share_code": "string", "share_url": "/s/CODE" }` |
| `DELETE` | `/:id/share` | Unshare a book | `id` (path) | `{ "message": "unshared" }` |
| `GET` | `/:id/answers` | Get all answers for a book | `id` (path) | `{ "items": [ ... ] }` |
| `GET` | `/:id/my-answers` | Get user's answers for a book | `id` (path) | `{ "items": [ ... ] }` |
| `POST` | `/:id/questions` | Add a question to a book | `{ "text": "string" }` | `FBQuestion` object |
| `PATCH` | `/:id/questions/:question_id` | Update a question | `{ "text": "string" }` | `FBQuestion` object |
| `DELETE` | `/:id/questions/:question_id` | Delete a question | `question_id` (path) | `{ "message": "deleted" }` |
| `POST` | `/:id/questions/:question_id/answer` | Submit an answer | `{ "text": "string" }` | `FBAnswer` object |
| `DELETE` | `/:id/questions/:question_id/answer` | Delete an answer | `question_id` (path) | `{ "message": "deleted" }` |

---

## Public Endpoints
**Authentication Required:** No

| Method | Endpoint | Description | Params | Response (Success) |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/s/:code` | View a shared book via code | `code` (path) | `FriendshipBook` object |
