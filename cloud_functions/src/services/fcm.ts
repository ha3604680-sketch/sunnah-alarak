import * as admin from "firebase-admin";

export const ADMIN_TOPIC = "sunnah_admin_orders";
export const ALL_USERS_TOPIC = "sunnah_all_users";

export async function sendAdminNewOrderPush(params: {
  orderNumber: string;
  customerName: string;
  total: number;
}): Promise<void> {
  await admin.messaging().send({
    topic: ADMIN_TOPIC,
    notification: {
      title: `🔔 طلب جديد ${params.orderNumber}`,
      body: `${params.customerName} — ${params.total.toFixed(2)} ر.س`,
    },
    android: {
      priority: "high",
      notification: {
        channelId: "sunnah_orders_channel",
        sound: "default",
      },
    },
    apns: {
      payload: {
        aps: {
          sound: "default",
          badge: 1,
        },
      },
    },
    data: {
      type: "new_order",
      orderNumber: params.orderNumber,
    },
  });
}

export async function sendCustomerStatusPush(params: {
  tokens: string[];
  orderNumber: string;
  statusLabelAr: string;
}): Promise<void> {
  const uniqueTokens = Array.from(new Set(params.tokens.filter(Boolean)));
  if (uniqueTokens.length === 0) return;

  await admin.messaging().sendEachForMulticast({
    tokens: uniqueTokens,
    notification: {
      title: `تحديث الطلب ${params.orderNumber}`,
      body: `حالة طلبك الآن: ${params.statusLabelAr}`,
    },
    android: {
      priority: "high",
      notification: {
        channelId: "sunnah_orders_channel",
        sound: "default",
      },
    },
    apns: {
      payload: { aps: { sound: "default" } },
    },
    data: {
      type: "order_status",
      orderNumber: params.orderNumber,
    },
  });
}

export async function sendBroadcastPush(params: {
  title: string;
  body: string;
  imageUrl?: string;
}): Promise<void> {
  await admin.messaging().send({
    topic: ALL_USERS_TOPIC,
    notification: {
      title: params.title,
      body: params.body,
      imageUrl: params.imageUrl || undefined,
    },
    android: {
      priority: "high",
      notification: {
        channelId: "sunnah_orders_channel",
        sound: "default",
      },
    },
    apns: {
      payload: { aps: { sound: "default" } },
    },
  });
}
