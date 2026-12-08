# FTW-5 Spec: Idempotency key for Send Money

## 1. Goal
A retried payment never charges the user twice.

## 2. Scenario
1. The user taps Send $50.
2. The request reaches the server, and the server charges the user.
3. The response is lost (timeout).
4. The app shows: "We couldn't confirm your payment. Try again."
5. The user taps Try again. The app sends the SAME key.
6. The server finds the key and returns the saved transaction. It does not charge again.
7. The user is charged once.

## 3. Key rules
- Who creates it: SendMoneyViewModel, as a UUID.
- New key: on the first Send for a payment, or after the user edits the amount or the recipient.
- Same key: when retrying the same payment after a timeout or network error.
- Cleared: after the payment succeeds, and when the user edits the amount or the recipient.
- Nothing below the ViewModel creates or changes the key.

## 4. Layers touched
- SendMoneyViewModel: holds `idempotencyKey: UUID?`. Creates it if nil. Keeps it on failure. Clears it on success or edit.
- SendMoneyUseCase: `execute(amount:recipientId:idempotencyKey:)`. Passes it through unchanged.
- SendMoneyRepository: `sendMoney(amount:recipientId:authToken:idempotencyKey:)`. Passes it through unchanged.
- Endpoint: `.sendMoney(amount:recipientId:idempotencyKey:)`.
- NetworkClient.makeRequest: sets the header for `.sendMoney`.

## 5. API contract
- Request: `POST /send-money`
- Header: `Idempotency-Key: <UUID as text>`
- Body: unchanged (SendMoneyBody: amount, recipientId)
- Same key again: the server returns the original transaction (same id).

## 6. Fake server (DemoNetworkClient)
- Keeps a notebook: `[idempotencyKey: Transaction]`.
- Can be set to time out once: it SAVES the transaction first, THEN throws a timeout.
- A request with a known key returns the saved transaction. No new transaction.
- It now holds state across calls, so it must be safe under concurrent calls (an actor).

## 7. Tests
1. makeRequest for `.sendMoney` sets `Idempotency-Key` to the key's text.
2. Timeout, then retry → the use case receives the SAME key both times.
3. Edit the amount, then send → a NEW key.
4. Success, then the next send → a NEW key.
5. Fake server: the same key twice → one transaction; both calls return the same id.

## 8. Out of scope
- Server-side duplicate detection (same recipient + amount + time).
- Automatic retries. The user taps Try again.
- Token refresh on 401 (FTW-6).
