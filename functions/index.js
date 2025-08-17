// Firebase Admin
const admin = require("firebase-admin");
admin.initializeApp();

// Firebase Functions v2
const { onDocumentUpdated, onDocumentCreated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
// const functions = require("firebase-functions");

// Logger
const logger = require("firebase-functions/logger");

// ──────────────────────────────────────────────
// Helper Functions
// ──────────────────────────────────────────────

/* exports.sendStatusChangeNotification = onDocumentUpdated({ document: "special_requests/{requestId}" }, async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : {};
    const after = event.data.after.exists ? event.data.after.data() : {};

    if (before.status === after.status) return;

    // Use userPhone as in the rest of the file
    const userPhone = after.userPhone || after.userId;
    const token = await getUserToken(userPhone);

    // Arabic status names
    const statusNames = {
        pending: "قيد المراجعة",
        approved: "مقبول",
        rejected: "مرفوض",
        waiting_payment: "بانتظار الدفع",
        paid: "مدفوع"
    };
    const statusText = statusNames[after.status] || after.status;

    // Notification theme
    const title = "تم تحديث حالة طلبك ✨";
    const body = `الحالة الجديدة: ${statusText}`;

    await sendNotification(token, title, body);
}); */


exports.sendDailyReminder = onSchedule("every 24 hours", async () => {
    const usersSnap = await admin.firestore().collection("users").get();
    const now = new Date();
    const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());

    const messages = [];

    usersSnap.forEach(doc => {
        const data = doc.data();
        const token = data.token;
        const lastGift = data.lastDailyGift?.toDate();

        const claimedToday = lastGift &&
            lastGift.getFullYear() === today.getFullYear() &&
            lastGift.getMonth() === today.getMonth() &&
            lastGift.getDate() === today.getDate();

        if (token && !claimedToday) {
            messages.push({
                token,
                notification: {
                    title: "🎁 مكافأتك اليومية",
                    body: "سجل الدخول الآن لتحصل على عملات مجانية!",
                },
                data: {
                    type: "dailyGift",
                },
            });
        }
    });

    const batchSize = 500;
    for (let i = 0; i < messages.length; i += batchSize) {
        const batch = messages.slice(i, i + batchSize);
        await admin.messaging().sendAll(batch);
    }

    console.log(`تم إرسال ${messages.length} إشعار`);
    return null;
});


/** Fetch game data by gameId */
async function getGameData(gameId) {
    const doc = await admin.firestore().collection("games").doc(gameId).get();
    return doc.exists ? doc.data() : null;
}

/** Fetch user FCM token by userPhone */
async function getUserToken(userPhone) {
    const doc = await admin.firestore().collection("users").doc(userPhone).get();
    return doc.exists ? doc.data().token : null;
}

/** Send FCM notification to one user */
async function sendNotification(token, title, body, imageUrl = "") {
    if (!token) return;
    const payload = {
        token,
        notification: { title, body, image: imageUrl },
    };
    try {
        await admin.messaging().send(payload);
    } catch (error) {
        logger.error("Notification error", error);
    }
}

/** Send FCM notification to multiple users */
async function sendMulticast(tokens, title, body, imageUrl = "") {
    if (!Array.isArray(tokens) || !tokens.length) return;
    const payload = {
        tokens,
        notification: { title, body, image: imageUrl },
    };
    try {
        await admin.messaging().sendEachForMulticast(payload);
    } catch (error) {
        logger.error("Multicast error", error);
    }
}

// ──────────────────────────────────────────────
// Cloud Functions
// ──────────────────────────────────────────────

/** كل 73 ساعة، فحص المستخدمين غير النشطين */
exports.sendInactivityReminders = onSchedule("every 73 hours", async () => {
    const now = Date.now();
    const THRESHOLD = 1000 * 60 * 60 * 24 * 3; // 3 أيام

    const usersSnapshot = await admin.firestore().collection("users").get();
    const inactiveUsers = usersSnapshot.docs.filter(doc => {
        const last = doc.data().lastOpened?.toDate();
        return !last || isNaN(last.getTime()) || (now - last.getTime() > THRESHOLD);
    });

    const tokens = inactiveUsers.map(doc => doc.data().token).filter(Boolean);

    logger.info("Inactive users reminder", { count: tokens.length });

    if (tokens.length) {
        const message = {
            notification: {
                title: "مشتاقين ليك",
                body: "فاتك كتير! افتح التطبيق وشوف الجديد",
            },
            tokens: tokens,
        };
        await admin.messaging().sendEachForMulticast(message);
    }
});

/** إشعار الأدمن عند تسجيل مستخدم جديد */
exports.notifyAdminsOnNewUser = onDocumentCreated("users/{userId}", async (event) => {
    const newUser = event.data?.data();
    if (!newUser) {
        logger.warn("No user data found in the document.");
        return;
    }

    const userPhone = newUser.phone || "بدون رقم";

    const adminsSnapshot = await admin.firestore()
        .collection("users")
        .where("role", "==", "admin")
        .get();

    const tokens = adminsSnapshot.docs
        .map(doc => doc.data().token)
        .filter(Boolean);

    logger.info("New user registered", {
        phone: userPhone,
        tokensCount: tokens.length,
    });

    if (tokens.length) {
        await sendMulticast(tokens, "مستخدم جديد", `تم تسجيل مستخدم جديد برقم ${userPhone}`);
    }
});

/** إشعار المستخدمين عند تغيير حالة الطلب */
exports.notifyOrderStatusChange = onDocumentUpdated({ document: "orders/{orderId}" }, async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : {};
    const after = event.data.after.exists ? event.data.after.data() : {};

    const gameId = after.gameId;
    const userPhone = after.userPhone;
    const gameData = await getGameData(gameId);
    const token = await getUserToken(userPhone);
    const imageUrl = (gameData && gameData.imageUrl) ? gameData.imageUrl : "";

    logger.info("Order status change", { beforeStatus: before.status, afterStatus: after.status });

    if (!before.status && after.status === "pending_review") {
        const adminsSnapshot = await admin.firestore().collection("users").where("role", "==", "admin").get();
        const tokens = adminsSnapshot.docs.map(doc => doc.data().token).filter(Boolean);

        await sendMulticast(tokens, "طلب جديد", `تم استلام طلب من ${after.userPhone}`, imageUrl);
        await sendNotification(token, "تم استلام طلبك", "تم استلام طلبك بنجاح وسيتم مراجعته قريبًا", imageUrl);
    }

    if (before.status !== "confirmed" && after.status === "confirmed") {
        await sendNotification(token, "تم تأكيد الدفع", "سيتم تنفيذ طلبك خلال دقائق", imageUrl);
    }

    if (before.status !== "complete" && after.status === "complete") {
        await sendNotification(token, "تم تنفيذ طلبك", "تم تنفيذ طلبك بنجاح، شكرًا لاستخدام G.O.G", imageUrl);
    }

    if (before.status !== "notConfirmed" && after.status === "notConfirmed") {
        await sendNotification(token, "طلبك مرفوض", "حدثت مشكلة في تأكيد الطلب، راجع بياناتك أو تواصل معنا", imageUrl);
    }
});

exports.notifySpecialOrderStatusChange = onDocumentUpdated({ document: "special_requests/{orderId}" }, async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : {};
    const after = event.data.after.exists ? event.data.after.data() : {};
    // Use event.params.orderId as the document ID for the order
    var id = event.params?.orderId || event.data.after.id;
    const userPhone = after.userPhone;
    const imageUrl = after.imageUrl;
    const token = await getUserToken(userPhone);

    logger.info("Order status change", { beforeStatus: before.status, afterStatus: after.status });

    if (!before.status && after.status === "pending") {
        const adminsSnapshot = await admin.firestore().collection("users").where("role", "==", "admin").get();
        const tokens = adminsSnapshot.docs.map(doc => doc.data().token).filter(Boolean);

        await sendMulticast(tokens, "طلب جديد", `تم استلام طلب من ${after.userPhone}`, imageUrl);
        await sendNotification(token, "تم استلام طلبك", "تم استلام طلبك بنجاح وسيتم مراجعته قريبًا", imageUrl);
    }

    if (before.status !== "waiting_payment" && after.status === "waiting_payment") {
        if (after.userPhone && typeof after.userPhone === "string" && after.userPhone.trim() !== "") {
            await admin.firestore().collection("users").doc(after.userPhone).update({ 'hasSpecialOrder': true, 'specialOrderId': id, 'specialOrderStatus': 'pending' });
        } else {
            logger.warn("Cannot update user document: after.userPhone is missing or invalid.", { userPhone: after.userPhone, orderId: id });
        }
        await sendNotification(token, "تم تأكيد الطلب في انتظار الدفع", "اضغط هنا لاستكمال الدفع وسيتم تنفيذ الطلب خلال دقائق", imageUrl);
    }

    if (before.status !== "paid" && after.status === "paid") {
        const adminsSnapshot = await admin.firestore().collection("users").where("role", "==", "admin").get();
        const tokens = adminsSnapshot.docs.map(doc => doc.data().token).filter(Boolean);

        await sendMulticast(tokens, "تم الدفع", `تاكد من الدفع للتنفيذ ${after.userPhone}`, imageUrl);
        await sendNotification(token, "تم تأكيد الدفع", "سيتم تنفيذ طلبك خلال دقائق", imageUrl);
    }
    if (before.status !== "complete" && after.status === "complete") {
        await sendNotification(token, "تم تنفيذ طلبك", "تم تنفيذ طلبك بنجاح، شكرًا لاستخدام G.O.G", imageUrl);
    }

    if (before.status !== "rejected" && after.status === "rejected") {
        await sendNotification(token, "طلبك مرفوض", "حدثت مشكلة في تأكيد الطلب، راجع بياناتك أو تواصل معنا", imageUrl);
    }
});




exports.notifyAdminsOnNewReportChats = onDocumentCreated("reports/{phone}/reports/{messageId}", async (event) => {
    const newmessage = event.data?.data();
    if (!newmessage) {
        logger.warn("No message data found in the document.");
        return;
    }
    if (newmessage.sender === 'user') {

    const userPhone = newmessage.userPhone || "بدون رقم";

    const adminsSnapshot = await admin.firestore()
        .collection("users")
        .where("role", "in", ["admin", "manager"])
        .get();

    const tokens = adminsSnapshot.docs
        .map(doc => doc.data().token)
        .filter(Boolean);

    logger.info("New message received", {
        phone: userPhone,
        tokensCount: tokens.length,
    });

    if (tokens.length) {
        if (newmessage.type == 'image' && newmessage.imageUrl.trim() !== "") {
            await sendMulticast(tokens, ` ${userPhone} . رسالة جديدة`, `تم إرسال رسالة جديدة من المستخدم`, newmessage.imageUrl || "");
        } else {
            await sendMulticast(tokens, `${userPhone} . رسالة جديدة`, (newmessage.message ? `${newmessage.message}` : ""), "");
        }
    }
    }
});

/** إشعار المستخدم عند وصول رد جديد من الدعم الفني في الشات */
exports.notifyUserOnAdminReplyInReportChat = onDocumentCreated("reports/{phone}/reports/{messageId}", async (event) => {
    const newmessage = event.data?.data();
    if (!newmessage) {
        logger.warn("No message data found in the document.");
        return;
    }
    // إذا كان المرسل هو الأدمن، أرسل إشعار للمستخدم فقط
    if (newmessage.sender === 'admin') {
        const userPhone = newmessage.userPhone || event.params.phone;
        const token = await getUserToken(userPhone);
        if (token) {
            logger.info("Admin reply to user in report chat", { phone: userPhone });
            if (newmessage.type === 'image' && newmessage.imageUrl && newmessage.imageUrl.trim() !== "") {
                await sendNotification(token, 'رد جديد من الدعم الفني', 'تم إرسال صورة جديدة من الدعم الفني', newmessage.imageUrl);
            } else {
                await sendNotification(token, 'رد جديد من الدعم الفني', newmessage.message ? `${newmessage.message}` : 'تم إرسال رد جديد من الدعم الفني');
            }
        }
    }
});