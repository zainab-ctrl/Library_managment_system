
const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");
const { getFirestore } = require("firebase-admin/firestore");

initializeApp();

const db = getFirestore();
const messaging = getMessaging();

// Get notification tokens from a user document.
function getTokens(userData) {
  const tokens = [];

  if (userData.fcmToken) {
    tokens.push(userData.fcmToken);
  }

  if (Array.isArray(userData.fcmTokens)) {
    tokens.push(...userData.fcmTokens);
  }

  return [...new Set(tokens.filter((token) => typeof token === "string" && token.length > 0))];
}

// Send notification to one or more devices.
async function sendNotification(tokens, title, body, data = {}) {
  if (!tokens || tokens.length === 0) {
    console.log("No notification tokens found.");
    return;
  }

  const response = await messaging.sendEachForMulticast({
    tokens,
    notification: {
      title,
      body,
    },
    data,
    android: {
      priority: "high",
      notification: {
        channelId: "library_notifications",
      },
    },
  });

  console.log(
    `Notifications sent: ${response.successCount}, failed: ${response.failureCount}`
  );
}

// 1. MEMBER REQUESTS A BOOK → NOTIFY LIBRARIAN
exports.notifyLibrarianOnBookRequest = onDocumentCreated(
  "reservations/{reservationId}",
  async (event) => {
    const reservation = event.data.data();

    if (!reservation) return;

    const librarianSnapshot = await db
      .collection("users")
      .where("role", "==", "librarian")
      .where("status", "==", "active")
      .get();

    const tokens = [];

    librarianSnapshot.forEach((doc) => {
      tokens.push(...getTokens(doc.data()));
    });

    const uniqueTokens = [...new Set(tokens)];

    await sendNotification(
      uniqueTokens,
      "New Book Request",
      `A member has requested "${reservation.bookTitle || "a book"}".`,
      {
        type: "book_request",
        reservationId: event.params.reservationId,
      }
    );
  }
);

// 2. LIBRARIAN APPROVES OR REJECTS → NOTIFY MEMBER
exports.notifyMemberOnRequestUpdate = onDocumentUpdated(
  "reservations/{reservationId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    if (!before || !after) return;

    // Notify only when the request status changes.
    if (before.status === after.status) return;

    const newStatus = String(after.status || "").toLowerCase();

    if (!["approved", "rejected"].includes(newStatus)) return;

    const memberId = after.memberId;

    if (!memberId) {
      console.log("Member ID is missing.");
      return;
    }

    const memberDoc = await db.collection("users").doc(memberId).get();

    if (!memberDoc.exists) {
      console.log("Member account not found:", memberId);
      return;
    }

    const tokens = getTokens(memberDoc.data());

    const title = newStatus === "approved"
      ? "Book Request Approved"
      : "Book Request Rejected";

    const body = newStatus === "approved"
      ? `Your request for "${after.bookTitle || "the book"}" has been approved.`
      : `Your request for "${after.bookTitle || "the book"}" has been rejected.`;

    await sendNotification(
      tokens,
      title,
      body,
      {
        type: "request_update",
        reservationId: event.params.reservationId,
        status: newStatus,
      }
    );
  }
);
