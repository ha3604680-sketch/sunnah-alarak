import * as admin from "firebase-admin";
import * as crypto from "crypto";
import { onCall, onRequest, HttpsError } from "firebase-functions/v2/https";
import {
  onDocumentCreated,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import {
  calculateVatHalalas,
  fromHalalas,
  percentOfHalalas,
  toHalalas,
} from "./utils/money";
import { generateZatcaQrBase64 } from "./utils/zatca";
import {
  OrderNotificationData,
  sendAdminWhatsappAlert,
} from "./services/whatsapp";
import {
  sendBroadcastEmail,
  sendOrderEmails,
  sendOutForDeliveryEmail,
} from "./services/email";
import {
  sendAdminNewOrderPush,
  sendBroadcastPush,
  sendCustomerStatusPush,
} from "./services/fcm";

admin.initializeApp();
const db = admin.firestore();

const ADMIN_DEFAULT_EMAIL = "h0541164191@gmail.com";
const ADMIN_DEFAULT_WHATSAPP = "0511595902";

const STATUS_LABELS_AR: Record<string, string> = {
  received: "تم استلام الطلب",
  preparing: "جاري التجهيز والتغليف",
  out_for_delivery: "خرج مع المندوب",
  delivered: "تم التوصيل",
  cancelled: "ملغي",
};

interface OrderItemInput {
  productId: string;
  quantity: number;
}

/**
 * 1) Server-side Order Creation (Anti-Tampering, Idempotency, Transactional Stock Deduction)
 * Never trusts client-calculated prices, discounts, tax, or totals.
 */
export const createOrder = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }

  const data = request.data as {
    idempotencyKey?: string;
    customerName?: string;
    customerPhone?: string;
    customerEmail?: string;
    couponCode?: string | null;
    paymentMethod?: string;
    address?: {
      city?: string;
      district?: string;
      street?: string;
      buildingNotes?: string;
      lat?: number;
      lng?: number;
      googleMapsUrl?: string;
    };
    items?: OrderItemInput[];
  };

  const idempotencyKey = (data.idempotencyKey || "").trim();
  if (!idempotencyKey) {
    throw new HttpsError("invalid-argument", "idempotencyKey is required.");
  }
  if (!Array.isArray(data.items) || data.items.length === 0) {
    throw new HttpsError("invalid-argument", "Order items cannot be empty.");
  }

  const paymentMethod = (data.paymentMethod || "cod").toLowerCase();
  if (!["mada", "apple_pay", "card", "cod"].includes(paymentMethod)) {
    throw new HttpsError("invalid-argument", "Invalid payment method.");
  }

  const idempRef = db.collection("idempotency_keys").doc(idempotencyKey);
  const settingsRef = db.collection("settings").doc("store");
  const counterRef = db.collection("counters").doc("orders");

  const result = await db.runTransaction(async (tx) => {
    // Idempotency guard: return existing order if retried/double-clicked
    const existingKey = await tx.get(idempRef);
    if (existingKey.exists) {
      const existingOrderId = existingKey.data()?.orderId as string;
      const existingOrder = await tx.get(db.collection("orders").doc(existingOrderId));
      if (existingOrder.exists) {
        return { orderId: existingOrder.id, order: existingOrder.data() };
      }
    }

    const settingsSnap = await tx.get(settingsRef);
    const settings = settingsSnap.data() || {};
    const vatRate = Number(settings.vatRate ?? 15);
    const pricesIncludeVat = Boolean(settings.pricesIncludeVat ?? true);
    const freeDeliveryThreshold = Number(settings.freeDeliveryThreshold ?? 100);
    const defaultDeliveryFee = Number(settings.defaultDeliveryFee ?? 15);
    const codEnabled = Boolean(settings.codEnabled ?? true);
    const codFee = Number(settings.codFee ?? 10);
    const codMax = Number(settings.codMaxOrderAmount ?? 500);
    const vatNumber = String(settings.vatNumber || "300000000000003");

    if (paymentMethod === "cod" && !codEnabled) {
      throw new HttpsError("failed-precondition", "COD is currently disabled.");
    }

    // Read & verify all products and stock transactionally
    let subtotalHalalas = 0;
    const verifiedItems: Array<Record<string, unknown>> = [];

    for (const reqItem of data.items!) {
      const qty = Math.floor(Number(reqItem.quantity));
      if (!reqItem.productId || qty <= 0) {
        throw new HttpsError("invalid-argument", "Invalid line item.");
      }
      const prodRef = db.collection("products").doc(reqItem.productId);
      const prodSnap = await tx.get(prodRef);
      if (!prodSnap.exists) {
        throw new HttpsError("not-found", `Product ${reqItem.productId} not found.`);
      }
      const prod = prodSnap.data()!;
      if (prod.isActive === false) {
        throw new HttpsError("failed-precondition", "Product is unavailable.");
      }
      const stock = Number(prod.stock || 0);
      if (stock < qty) {
        throw new HttpsError(
          "failed-precondition",
          `Insufficient stock for ${prod.name_ar}`
        );
      }

      const unitHalalas = toHalalas(Number(prod.price || 0));
      const lineHalalas = unitHalalas * qty;
      subtotalHalalas += lineHalalas;

      verifiedItems.push({
        productId: prodSnap.id,
        name_ar: String(prod.name_ar || ""),
        name_en: String(prod.name_en || prod.name_ar || ""),
        unitPrice: fromHalalas(unitHalalas),
        quantity: qty,
        lineTotal: fromHalalas(lineHalalas),
        image: Array.isArray(prod.images) ? prod.images[0] || "" : "",
      });

      // Deduct stock immediately inside transaction
      tx.update(prodRef, {
        stock: stock - qty,
        soldCount: admin.firestore.FieldValue.increment(qty),
      });
    }

    // Validate coupon strictly on the server (max 1 coupon)
    let discountHalalas = 0;
    let appliedCouponCode: string | null = null;
    if (data.couponCode && data.couponCode.trim().length > 0) {
      const code = data.couponCode.trim().toUpperCase();
      const couponRef = db.collection("coupons").doc(code);
      const couponSnap = await tx.get(couponRef);
      if (couponSnap.exists) {
        const c = couponSnap.data()!;
        const now = Date.now();
        const expiresAt = c.expiresAt?.toDate?.()?.getTime?.() || 0;
        const maxUses = Number(c.maxUses || 0);
        const usedCount = Number(c.usedCount || 0);
        const minHalalas = toHalalas(Number(c.minOrderAmount || 0));

        if (
          c.isActive !== false &&
          (expiresAt === 0 || expiresAt > now) &&
          (maxUses === 0 || usedCount < maxUses) &&
          subtotalHalalas >= minHalalas
        ) {
          const rawDiscount =
            c.type === "fixed"
              ? toHalalas(Number(c.value || 0))
              : percentOfHalalas(subtotalHalalas, Number(c.value || 0));
          discountHalalas = Math.min(rawDiscount, subtotalHalalas);
          appliedCouponCode = code;
          tx.update(couponRef, {
            usedCount: admin.firestore.FieldValue.increment(1),
          });
        }
      }
    }

    const afterDiscount = Math.max(0, subtotalHalalas - discountHalalas);
    const thresholdHalalas = toHalalas(freeDeliveryThreshold);
    const isFreeDelivery = thresholdHalalas > 0 && afterDiscount >= thresholdHalalas;

    // Lookup city/district delivery fee from Firestore
    let deliveryHalalas = isFreeDelivery ? 0 : toHalalas(defaultDeliveryFee);
    if (!isFreeDelivery && data.address?.city) {
      const zonesSnap = await tx.get(
        db
          .collection("delivery_zones")
          .where("city_ar", "==", data.address.city.trim())
          .limit(1)
      );
      if (!zonesSnap.empty) {
        deliveryHalalas = toHalalas(Number(zonesSnap.docs[0].data().fee ?? defaultDeliveryFee));
      }
    }

    const codHalalas = paymentMethod === "cod" ? toHalalas(codFee) : 0;
    const taxableHalalas = afterDiscount + deliveryHalalas + codHalalas;
    const vatHalalas = calculateVatHalalas(
      taxableHalalas,
      vatRate,
      pricesIncludeVat
    );
    const totalHalalas = pricesIncludeVat
      ? taxableHalalas
      : taxableHalalas + vatHalalas;

    if (paymentMethod === "cod" && fromHalalas(totalHalalas) > codMax) {
      throw new HttpsError(
        "failed-precondition",
        `COD maximum order limit is ${codMax} SAR.`
      );
    }

    // Sequential order number (#SA-1001, #SA-1002, ...)
    const counterSnap = await tx.get(counterRef);
    const nextNum = counterSnap.exists
      ? Number(counterSnap.data()?.next || 1001)
      : 1001;
    tx.set(counterRef, { next: nextNum + 1 }, { merge: true });
    const orderNumber = `#SA-${nextNum}`;

    const nowDate = new Date();
    const zatcaQrBase64 = generateZatcaQrBase64({
      sellerName: "سُنَّة الأراك",
      vatNumber,
      timestampIso: nowDate.toISOString(),
      totalWithVat: fromHalalas(totalHalalas),
      vatAmount: fromHalalas(vatHalalas),
    });

    const lat = Number(data.address?.lat ?? 24.7136);
    const lng = Number(data.address?.lng ?? 46.6753);
    const googleMapsUrl =
      data.address?.googleMapsUrl ||
      `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`;

    const orderRef = db.collection("orders").doc();
    const orderDoc = {
      orderNumber,
      userId: uid,
      customerName: (data.customerName || "").trim(),
      customerPhone: (data.customerPhone || "").trim(),
      customerEmail: (data.customerEmail || "").trim().toLowerCase(),
      idempotencyKey,
      items: verifiedItems,
      subtotal: fromHalalas(subtotalHalalas),
      discount: fromHalalas(discountHalalas),
      couponCode: appliedCouponCode,
      deliveryFee: fromHalalas(deliveryHalalas),
      codFee: fromHalalas(codHalalas),
      vatRate,
      pricesIncludeVat,
      vatAmount: fromHalalas(vatHalalas),
      total: fromHalalas(totalHalalas),
      paymentMethod,
      paymentStatus: paymentMethod === "cod" ? "cod_pending" : "pending",
      status: "received",
      address: {
        city: (data.address?.city || "").trim(),
        district: (data.address?.district || "").trim(),
        street: (data.address?.street || "").trim(),
        buildingNotes: (data.address?.buildingNotes || "").trim(),
        lat,
        lng,
        googleMapsUrl,
      },
      zatcaQrBase64,
      notificationsDispatched: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    tx.set(orderRef, orderDoc);
    tx.set(idempRef, { orderId: orderRef.id, createdAt: nowDate.toISOString() });

    // Update CRM user stats
    const userRef = db.collection("users").doc(uid);
    tx.set(
      userRef,
      {
        name: orderDoc.customerName,
        phone: orderDoc.customerPhone,
        email: orderDoc.customerEmail,
        orderCount: admin.firestore.FieldValue.increment(1),
        totalSpent: admin.firestore.FieldValue.increment(orderDoc.total),
      },
      { merge: true }
    );

    return {
      orderId: orderRef.id,
      order: { ...orderDoc, createdAt: nowDate.toISOString() },
    };
  });

  return result;
});

/**
 * 2) Payment Session Creation (Moyasar / Tap)
 */
export const createPaymentSession = onCall(async (request) => {
  if (!request.auth?.uid) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }
  const { orderId, method } = request.data as {
    orderId: string;
    method: string;
  };
  const orderSnap = await db.collection("orders").doc(orderId).get();
  if (!orderSnap.exists) {
    throw new HttpsError("not-found", "Order not found.");
  }
  const order = orderSnap.data()!;
  if (order.userId !== request.auth.uid) {
    throw new HttpsError("permission-denied", "Access denied.");
  }

  const provider = (process.env.PAYMENT_PROVIDER || "moyasar").toLowerCase();
  const amountHalalas = toHalalas(Number(order.total));
  const callbackUrl =
    process.env.PAYMENT_CALLBACK_URL || "https://sunnah-al-arak.web.app/done";

  if (provider === "tap") {
    const tapKey = process.env.TAP_SECRET_KEY;
    if (!tapKey) {
      throw new HttpsError("failed-precondition", "TAP_SECRET_KEY missing.");
    }
    const res = await fetch("https://api.tap.company/v2/charges", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${tapKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        amount: fromHalalas(amountHalalas),
        currency: "SAR",
        metadata: { orderId, orderNumber: order.orderNumber },
        customer: {
          first_name: order.customerName,
          email: order.customerEmail,
          phone: { country_code: "966", number: order.customerPhone },
        },
        source: { id: method === "apple_pay" ? "src_apple_pay" : "src_all" },
        redirect: { url: callbackUrl },
      }),
    });
    const payload = (await res.json()) as { id?: string; transaction?: { url?: string } };
    return { paymentRef: payload.id, paymentUrl: payload.transaction?.url };
  }

  // Moyasar Invoice API (supports Mada, Apple Pay, Visa, MasterCard)
  const moyasarKey = process.env.MOYASAR_SECRET_KEY;
  if (!moyasarKey) {
    throw new HttpsError("failed-precondition", "MOYASAR_SECRET_KEY missing.");
  }
  const basicAuth = Buffer.from(`${moyasarKey}:`).toString("base64");
  const res = await fetch("https://api.moyasar.com/v1/invoices", {
    method: "POST",
    headers: {
      Authorization: `Basic ${basicAuth}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      amount: amountHalalas,
      currency: "SAR",
      description: `Sunnah Al-Arak Order ${order.orderNumber}`,
      callback_url: callbackUrl,
      metadata: { orderId, orderNumber: order.orderNumber },
    }),
  });
  const payload = (await res.json()) as { id?: string; url?: string };
  return { paymentRef: payload.id, paymentUrl: payload.url };
});

/**
 * 3) Official Payment Webhook (ONLY place allowed to mark online orders `paid`)
 */
export const paymentWebhook = onRequest(async (req, res) => {
  if (req.method !== "POST") {
    res.status(405).send("Method Not Allowed");
    return;
  }

  const secret =
    process.env.MOYASAR_WEBHOOK_SECRET || process.env.TAP_WEBHOOK_SECRET || "";
  const incomingToken = String(
    req.headers["x-webhook-secret"] || req.headers["hashstring"] || ""
  );
  if (secret && incomingToken) {
    const secretBuf = Buffer.from(secret);
    const tokenBuf = Buffer.from(incomingToken);
    const valid =
      secretBuf.length === tokenBuf.length &&
      crypto.timingSafeEqual(secretBuf, tokenBuf);
    if (!valid) {
      res.status(401).send("Invalid signature");
      return;
    }
  } else if (secret) {
    res.status(401).send("Missing signature");
    return;
  }

  const body = req.body as Record<string, unknown>;
  const data = (body.data as Record<string, unknown>) || body;
  const metadata = (data.metadata as Record<string, unknown>) || {};
  const orderId = String(metadata.orderId || "");
  const status = String(data.status || "").toLowerCase();
  const paymentRef = String(data.id || "");

  if (!orderId) {
    res.status(400).send("Missing orderId");
    return;
  }

  const isPaid = ["paid", "captured", "succeeded"].includes(status);
  if (isPaid) {
    await db.collection("orders").doc(orderId).update({
      paymentStatus: "paid",
      paymentRef,
      paidAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  } else if (["failed", "declined", "void"].includes(status)) {
    await db.collection("orders").doc(orderId).update({
      paymentStatus: "failed",
      paymentRef,
    });
  }

  res.status(200).json({ received: true });
});

async function dispatchOrderNotifications(
  orderId: string,
  orderData: FirebaseFirestore.DocumentData
): Promise<void> {
  if (orderData.notificationsDispatched === true) return;

  const settingsSnap = await db.collection("settings").doc("store").get();
  const settings = settingsSnap.data() || {};
  const adminWhatsapp = String(settings.adminWhatsapp || ADMIN_DEFAULT_WHATSAPP);
  const adminEmail = String(settings.adminEmail || ADMIN_DEFAULT_EMAIL);

  const notifData: OrderNotificationData = {
    orderNumber: String(orderData.orderNumber || "#SA-"),
    customerName: String(orderData.customerName || ""),
    customerPhone: String(orderData.customerPhone || ""),
    customerEmail: String(orderData.customerEmail || ""),
    city: String(orderData.address?.city || ""),
    district: String(orderData.address?.district || ""),
    street: String(orderData.address?.street || ""),
    googleMapsUrl: String(orderData.address?.googleMapsUrl || ""),
    items: Array.isArray(orderData.items) ? orderData.items : [],
    subtotal: Number(orderData.subtotal || 0),
    discount: Number(orderData.discount || 0),
    deliveryFee: Number(orderData.deliveryFee || 0),
    codFee: Number(orderData.codFee || 0),
    vatAmount: Number(orderData.vatAmount || 0),
    total: Number(orderData.total || 0),
    paymentMethod: String(orderData.paymentMethod || "cod"),
    paymentStatus: String(orderData.paymentStatus || "cod_pending"),
  };

  // Mark dispatched early to guarantee at-most-once execution
  await db.collection("orders").doc(orderId).update({
    notificationsDispatched: true,
  });

  // Execute all 3 channels simultaneously in parallel
  const [waRes] = await Promise.allSettled([
    sendAdminWhatsappAlert(adminWhatsapp, notifData),
    sendOrderEmails(adminEmail, notifData),
    sendAdminNewOrderPush({
      orderNumber: notifData.orderNumber,
      customerName: notifData.customerName,
      total: notifData.total,
    }),
  ]);

  await db.collection("notification_logs").add({
    orderId,
    orderNumber: notifData.orderNumber,
    whatsapp: waRes.status === "fulfilled" ? waRes.value : String(waRes.reason),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
}

/**
 * 4) Firestore Trigger: Instant 3-channel notifications for confirmed COD orders
 */
export const onOrderCreated = onDocumentCreated(
  "orders/{orderId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;
    const data = snap.data();
    // COD orders dispatch immediately; online orders dispatch once Webhook confirms `paid`
    if (data.paymentMethod === "cod" || data.paymentStatus === "paid") {
      await dispatchOrderNotifications(event.params.orderId, data);
    }
  }
);

/**
 * 5) Firestore Trigger:
 *    - Dispatches 3-channel alerts once online payment webhook marks order `paid`
 *    - Restores stock automatically when order is `cancelled`
 *    - Sends FCM push to customer on every status update
 *    - Sends Email automatically when status becomes `out_for_delivery`
 */
export const onOrderStatusUpdated = onDocumentUpdated(
  "orders/{orderId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    // A) Payment just confirmed by official Webhook
    if (before.paymentStatus !== "paid" && after.paymentStatus === "paid") {
      await dispatchOrderNotifications(event.params.orderId, after);
    }

    // B) Status changed
    if (before.status !== after.status) {
      const newStatus = String(after.status);

      // Restore stock automatically on cancellation
      if (newStatus === "cancelled" && Array.isArray(after.items)) {
        const batch = db.batch();
        for (const item of after.items) {
          const pRef = db.collection("products").doc(String(item.productId));
          batch.update(pRef, {
            stock: admin.firestore.FieldValue.increment(Number(item.quantity || 0)),
          });
        }
        await batch.commit();
      }

      // Send FCM push to customer tokens
      const userSnap = await db.collection("users").doc(String(after.userId)).get();
      const tokens = (userSnap.data()?.fcmTokens as string[]) || [];
      const tasks: Promise<unknown>[] = [
        sendCustomerStatusPush({
          tokens,
          orderNumber: String(after.orderNumber),
          statusLabelAr: STATUS_LABELS_AR[newStatus] || newStatus,
        }),
      ];

      // Automatic email when status switches to `out_for_delivery`
      if (newStatus === "out_for_delivery") {
        tasks.push(
          sendOutForDeliveryEmail({
            orderNumber: String(after.orderNumber || ""),
            customerName: String(after.customerName || ""),
            customerPhone: String(after.customerPhone || ""),
            customerEmail: String(after.customerEmail || ""),
            city: String(after.address?.city || ""),
            district: String(after.address?.district || ""),
            street: String(after.address?.street || ""),
            googleMapsUrl: String(after.address?.googleMapsUrl || ""),
            items: Array.isArray(after.items) ? after.items : [],
            subtotal: Number(after.subtotal || 0),
            discount: Number(after.discount || 0),
            deliveryFee: Number(after.deliveryFee || 0),
            codFee: Number(after.codFee || 0),
            vatAmount: Number(after.vatAmount || 0),
            total: Number(after.total || 0),
            paymentMethod: String(after.paymentMethod || "cod"),
            paymentStatus: String(after.paymentStatus || "cod_pending"),
          })
        );
      }

      await Promise.allSettled(tasks);
    }
  }
);

/**
 * 6) Admin-Only Bulk Marketing Broadcast (Push Notification + Email Broadcast)
 */
export const sendMarketingBroadcast = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError("unauthenticated", "Authentication required.");
  }

  const emailClaim = String(request.auth?.token?.email || "").toLowerCase();
  const userSnap = await db.collection("users").doc(uid).get();
  const isAdmin =
    (emailClaim === ADMIN_DEFAULT_EMAIL &&
      request.auth?.token?.email_verified === true) ||
    userSnap.data()?.role === "admin";

  if (!isAdmin) {
    throw new HttpsError("permission-denied", "Admin access required.");
  }

  const { title, body, imageUrl } = request.data as {
    title?: string;
    body?: string;
    imageUrl?: string;
  };
  if (!title?.trim() || !body?.trim()) {
    throw new HttpsError("invalid-argument", "Title and body are required.");
  }

  const usersSnap = await db.collection("users").get();
  const emails = usersSnap.docs
    .map((d) => String(d.data().email || "").trim())
    .filter((e) => e.includes("@"));

  const [pushRes, emailRes] = await Promise.allSettled([
    sendBroadcastPush({
      title: title.trim(),
      body: body.trim(),
      imageUrl: imageUrl?.trim(),
    }),
    sendBroadcastEmail({
      emails,
      title: title.trim(),
      body: body.trim(),
      imageUrl: imageUrl?.trim(),
    }),
  ]);

  await db.collection("broadcasts").add({
    title: title.trim(),
    body: body.trim(),
    imageUrl: imageUrl?.trim() || "",
    recipientEmailCount: emails.length,
    pushStatus: pushRes.status,
    emailStatus: emailRes.status,
    sentBy: uid,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return {
    success: true,
    emailsQueued: emails.length,
    pushSent: pushRes.status === "fulfilled",
  };
});
