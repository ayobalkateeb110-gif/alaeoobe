const { onDocumentUpdated } = require("firebase-functions/v2/firestore");
const admin = require("firebase-admin");

admin.initializeApp();

const ORDER_STATUS_AR = {
  0: "قيد المراجعة",
  1: "قيد التجهيز",
  2: "جاهز للاستلام",
  3: "مكتمل",
  4: "ملغي",
};

const REPAIR_STATUS_AR = {
  0: "تم استلام الجهاز",
  1: "قيد الفحص الفني",
  2: "قيد الإصلاح",
  3: "جاهز للاستلام",
  4: "تم التسليم",
};

exports.notifyOrderStatusChange = onDocumentUpdated("orders/{orderId}", async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (!before || !after || before.status === after.status) return;

  const uid = after.uid;
  if (!uid) return;

  const userDoc = await admin.firestore().collection("users").doc(uid).get();
  const token = userDoc.exists ? userDoc.data().fcmToken : null;
  if (!token) return;

  const statusText = ORDER_STATUS_AR[after.status] || "تم التحديث";
  await admin.messaging().send({
    token,
    notification: {
      title: "تحديث حالة طلبك - مركز الأيوبي",
      body: `أصبحت حالة طلبك الآن: ${statusText}`,
    },
    data: {
      type: "order",
      orderId: event.params.orderId,
      status: String(after.status),
    },
  });
});

exports.notifyRepairStatusChange = onDocumentUpdated("repairs/{code}", async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (!before || !after || before.status === after.status) return;

  const code = event.params.code;
  const statusText = REPAIR_STATUS_AR[after.status] || "تم التحديث";
  const device = after.deviceName || "جهازك";

  await admin.messaging().send({
    topic: `repair_${code.toUpperCase()}`,
    notification: {
      title: `تحديث صيانة ${device}`,
      body: `الكود ${code}: ${statusText}`,
    },
    data: {
      type: "repair",
      code,
      status: String(after.status),
    },
  });
});
