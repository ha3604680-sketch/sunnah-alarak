import { normalizeSaudiWhatsapp } from "../utils/money";

export interface OrderNotificationData {
  orderNumber: string;
  customerName: string;
  customerPhone: string;
  customerEmail: string;
  city: string;
  district: string;
  street: string;
  googleMapsUrl: string;
  items: Array<{
    name_ar: string;
    quantity: number;
    unitPrice: number;
    lineTotal: number;
  }>;
  subtotal: number;
  discount: number;
  deliveryFee: number;
  codFee: number;
  vatAmount: number;
  total: number;
  paymentMethod: string;
  paymentStatus: string;
}

export function formatAdminOrderWhatsappMessage(
  order: OrderNotificationData
): string {
  const customerWa = normalizeSaudiWhatsapp(order.customerPhone);
  const itemsLines = order.items
    .map(
      (i) =>
        `• ${i.name_ar} × ${i.quantity} — ${i.unitPrice.toFixed(2)} ر.س (الإجمالي: ${i.lineTotal.toFixed(2)} ر.س)`
    )
    .join("\n");

  const payLabel =
    order.paymentMethod === "cod"
      ? "دفع عند الاستلام"
      : order.paymentStatus === "paid"
      ? `مدفوع إلكترونياً (${order.paymentMethod.toUpperCase()})`
      : `بانتظار تأكيد الدفع (${order.paymentMethod.toUpperCase()})`;

  return [
    `🔔 طلب جديد في متجر سُنَّة الأراك (${order.orderNumber})`,
    "",
    `👤 بيانات العميل:`,
    `الاسم: ${order.customerName}`,
    `الجوال: ${order.customerPhone}`,
    `واتساب مباشر: https://wa.me/${customerWa}`,
    "",
    `📍 الموقع:`,
    `${order.city} - ${order.district}${order.street ? ` - ${order.street}` : ""}`,
    `خرائط جوجل: ${order.googleMapsUrl}`,
    "",
    `🛒 المنتجات:`,
    itemsLines,
    "",
    `💰 الملخص المالي:`,
    `المجموع الفرعي: ${order.subtotal.toFixed(2)} ر.س`,
    order.discount > 0 ? `الخصم: -${order.discount.toFixed(2)} ر.س` : null,
    `التوصيل: ${order.deliveryFee.toFixed(2)} ر.س`,
    order.codFee > 0 ? `رسوم COD: ${order.codFee.toFixed(2)} ر.س` : null,
    `ضريبة القيمة المضافة: ${order.vatAmount.toFixed(2)} ر.س`,
    `الإجمالي المستحق: ${order.total.toFixed(2)} ر.س`,
    `طريقة الدفع: ${payLabel}`,
  ]
    .filter((line): line is string => line !== null)
    .join("\n");
}

/**
 * Sends instant WhatsApp notification to Admin (`0511595902` by default)
 * using either Ultramsg API or Meta WhatsApp Cloud API.
 */
export async function sendAdminWhatsappAlert(
  adminPhone: string,
  order: OrderNotificationData
): Promise<{ sent: boolean; provider: string; error?: string }> {
  const provider = (process.env.WHATSAPP_PROVIDER || "ultramsg").toLowerCase();
  const to = normalizeSaudiWhatsapp(adminPhone || "0511595902");
  const body = formatAdminOrderWhatsappMessage(order);

  try {
    if (provider === "meta") {
      const phoneId = process.env.META_WA_PHONE_NUMBER_ID;
      const accessToken = process.env.META_WA_ACCESS_TOKEN;
      if (!phoneId || !accessToken) {
        return { sent: false, provider, error: "META_WA credentials missing" };
      }
      const res = await fetch(
        `https://graph.facebook.com/v21.0/${phoneId}/messages`,
        {
          method: "POST",
          headers: {
            Authorization: `Bearer ${accessToken}`,
            "Content-Type": "application/json",
          },
          body: JSON.stringify({
            messaging_product: "whatsapp",
            to,
            type: "text",
            text: { body },
          }),
        }
      );
      if (!res.ok) {
        const text = await res.text();
        return { sent: false, provider, error: `Meta API ${res.status}: ${text}` };
      }
      return { sent: true, provider };
    }

    // Default: Ultramsg
    const instanceId = process.env.ULTRAMSG_INSTANCE_ID;
    const token = process.env.ULTRAMSG_TOKEN;
    if (!instanceId || !token) {
      return { sent: false, provider, error: "ULTRAMSG credentials missing" };
    }
    const res = await fetch(
      `https://api.ultramsg.com/${instanceId}/messages/chat`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          token,
          to: `+${to}`,
          body,
        }),
      }
    );
    if (!res.ok) {
      const text = await res.text();
      return { sent: false, provider, error: `Ultramsg ${res.status}: ${text}` };
    }
    return { sent: true, provider };
  } catch (err) {
    return { sent: false, provider, error: String(err) };
  }
}
