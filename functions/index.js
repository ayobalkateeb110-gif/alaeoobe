// إشعارات الدفع (Push) عند تغيّر حالة الطلب أو الصيانة. تتطلب خطة Blaze في Firebase.
const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const admin = require('firebase-admin');
admin.initializeApp();

const orderStages = ['بانتظار التأكيد', 'تم تأكيد الدفع', 'قيد التجهيز', 'جاهز أو في الطريق', 'تم التسليم'];
const repairStages = ['تم الاستلام', 'قيد الفحص', 'بانتظار القطعة', 'قيد الإصلاح', 'جاهز للتسليم'];
const push = (topic, body) => admin.messaging().send({ topic, notification: { title: 'مركز الأيوبي', body } });

exports.orderStatus = onDocumentWritten('orders/{id}', (e) => {
  const a = e.data.before.data(), b = e.data.after.data();
  if (!b || !a || a.status === b.status) return null;
  return push(`order_${e.params.id}`, `طلبك ${e.params.id}: ${orderStages[b.status]}`);
});

exports.repairStatus = onDocumentWritten('repairs/{code}', (e) => {
  const a = e.data.before.data(), b = e.data.after.data();
  if (!b || (a && a.stage === b.stage)) return null;
  return push(`repair_${e.params.code}`, `جهازك ${e.params.code}: ${repairStages[b.stage]}`);
});
