# Firestore database structure

Suggested collections:

- `users/{uid}`: `uid`, `fullName`, `email`, `phone`, `role`, `memberId`, `status`, `createdAt`
- `books/{bookId}`: `isbn`, `title`, `author`, `category`, `publisher`, `publicationYear`, `description`, `totalCopies`, `availableCopies`, `createdAt`, `updatedAt`
- `borrowRecords/{borrowId}`: `memberId`, `bookId`, `issuedAt`, `dueDate`, `returnedAt`, `status`, `issuedBy`, `returnedBy`
- `reservations/{reservationId}`: `memberId`, `bookId`, `requestedAt`, `status`, `processedBy`, `processedAt`
- `fines/{fineId}`: `memberId`, `borrowId`, `amount`, `overdueDays`, `dailyRate`, `status`, `createdAt`, `paidAt`
- `categories/{categoryId}`: `name`, `description`
- `appSettings/library`: `dailyFineRate`, `maximumBorrowLimit`, `defaultBorrowingPeriod`

## Integrity notes
- Use Firestore transactions for inventory-sensitive issue/return operations.
- Do not allow client users to write `role`, inventory counts, fine payment status, or privileged audit fields.
- Use a trusted Cloud Function/backend for privileged workflows and validate authorization server-side.
- Add composite indexes based on actual queries.
