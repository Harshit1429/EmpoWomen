/**
 * Cloud Functions backing EmpoWer's server-side SOS handling.
 *
 * Why these exist even though the app already sends SMS/notifications
 * directly from the device: the client can fail (killed app, no
 * signal, permission revoked). These functions are the redundant,
 * server-side half of the notification fanout, plus anything that
 * genuinely needs a trusted server (e.g. sending push notifications to
 * OTHER users' devices, which a client can't do on its own).
 */

const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();
const db = getFirestore();

// Fires whenever a new SOS alert document is created and pushes a
// notification to every trusted contact who also has the app
// installed (identified via a stored FCM token on their contact doc).
exports.onSosAlertCreated = onDocumentCreated('sos_alerts/{alertId}', async (event) => {
  const alert = event.data.data();
  if (!alert) return;

  const contactsSnapshot = await db
    .collection('users')
    .doc(alert.userId)
    .collection('trusted_contacts')
    .where('notifyOnSos', '==', true)
    .get();

  const tokens = [];
  for (const doc of contactsSnapshot.docs) {
    const contactData = doc.data();
    // If the trusted contact is also a registered EmpoWer user, look
    // up their FCM token so we can push a notification to their device.
    if (contactData.linkedUserId) {
      const contactUserDoc = await db.collection('users').doc(contactData.linkedUserId).get();
      const token = contactUserDoc.data()?.fcmToken;
      if (token) tokens.push(token);
    }
  }

  if (tokens.length === 0) {
    console.log(`No linked-app tokens found for alert ${event.params.alertId}; SMS fallback already covers this contact.`);
    return;
  }

  const message = {
    notification: {
      title: `🚨 ${alert.userName} needs help`,
      body: 'An SOS alert was triggered. Tap to view their live location.',
    },
    data: {
      alertId: event.params.alertId,
      type: 'SOS_ALERT',
    },
    tokens,
  };

  await getMessaging().sendEachForMulticast(message);
});

// Auto-escalate: if an SOS alert stays "active" for more than 10
// minutes with no resolution, this scheduled function (deploy with
// `firebase deploy --only functions:escalateStaleAlerts` and a Cloud
// Scheduler trigger) could re-notify contacts or alert a monitoring
// dashboard. Left as a stub - wire up to your own escalation policy.
exports.escalateStaleAlerts = async (req, res) => {
  const tenMinutesAgo = new Date(Date.now() - 10 * 60 * 1000).toISOString();
  const staleAlerts = await db
    .collection('sos_alerts')
    .where('status', '==', 'active')
    .where('timestamp', '<', tenMinutesAgo)
    .get();

  const escalated = [];
  for (const doc of staleAlerts.docs) {
    escalated.push(doc.id);
    // TODO: plug in your escalation policy - e.g. call a monitoring
    // webhook, notify a wider contact circle, or alert local authorities
    // where legally and contractually appropriate.
  }

  res.json({ escalatedCount: escalated.length, alertIds: escalated });
};
