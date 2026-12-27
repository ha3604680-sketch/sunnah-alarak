import nodemailer from "nodemailer";
import { Resend } from "resend";
import { OrderNotificationData } from "./whatsapp";

function buildOrderHtml(
  order: OrderNotificationData,
  heading: string,
  subtitle: string
): string {
  const rows = order.items
    .map(
      (item) => `
      <tr>
        <td style="padding:8px;border:1px solid #E5D9B6;">${item.name_ar}</td>
        <td style="padding:8px;border:1px solid #E5D9B6;text-align:center;">${item.quantity}</td>
        <td style="padding:8px;border:1px solid #E5D9B6;text-align:center;">${item.unitPrice.toFixed(2)} ر.س</td>
        <td style="padding:8px;border:1px solid #E5D9B6;text-align:center;">${item.lineTotal.toFixed(2)} ر.س</td>
      </tr>`
    )
    .join("");

  return `
  <div dir="rtl" style="font-family:Tahoma,Arial,sans-serif;background:#FAF7F0;padding:24px;color:#1E2421;">
    <div style="max-width:620px;margin:0 auto;background:#FFFFFF;border:1px solid #E5D9B6;border-radius:12px;overflow:hidden;">
      <div style="background:#114B32;color:#FFFFFF;padding:20px;">
        <h2 style="margin:0;">${heading}</h2>
        <p style="margin:6px 0 0;color:#E5D9B6;">${subtitle}</p>
      </div>
      <div style="padding:20px;">
        <p><strong>رقم الطلب:</strong> ${order.orderNumber}</p>
        <p><strong>العميل:</strong> ${order.customerName} (${order.customerPhone})</p>
        <p><strong>الموقع:</strong> ${order.city} - ${order.district} ${
    order.googleMapsUrl
      ? `<a href="${order.googleMapsUrl}" style="color:#114B32;">[خرائط جوجل]</a>`
      : ""
  }</p>
        <table style="width:100%;border-collapse:collapse;margin:16px 0;">
          <thead>
            <tr style="background:#E6EFEA;">
              <th style="padding:8px;border:1px solid #E5D9B6;">الصنف</th>
              <th style="padding:8px;border:1px solid #E5D9B6;">الكمية</th>
              <th style="padding:8px;border:1px solid #E5D9B6;">السعر</th>
              <th style="padding:8px;border:1px solid #E5D9B6;">الإجمالي</th>
            </tr>
          </thead>
          <tbody>${rows}</tbody>
        </table>
        <p>المجموع الفرعي: <strong>${order.subtotal.toFixed(2)} ر.س</strong></p>
        ${
          order.discount > 0
            ? `<p style="color:#C0392B;">الخصم: <strong>-${order.discount.toFixed(2)} ر.س</strong></p>`
            : ""
        }
        <p>التوصيل: <strong>${order.deliveryFee.toFixed(2)} ر.س</strong></p>
        ${
          order.codFee > 0
            ? `<p>رسوم الدفع عند الاستلام: <strong>${order.codFee.toFixed(2)} ر.س</strong></p>`
            : ""
        }
        <p>ضريبة القيمة المضافة: <strong>${order.vatAmount.toFixed(2)} ر.س</strong></p>
        <h3 style="color:#114B32;border-top:2px solid #E5D9B6;padding-top:10px;">
          الإجمالي المستحق: ${order.total.toFixed(2)} ر.س
        </h3>
      </div>
    </div>
  </div>`;
}

export async function sendEmail(params: {
  to: string | string[];
  subject: string;
  html: string;
}): Promise<{ sent: boolean; provider: string; error?: string }> {
  const provider = (process.env.EMAIL_PROVIDER || "resend").toLowerCase();
  const from =
    process.env.EMAIL_FROM || "Sunnah Al-Arak <h0541164191@gmail.com>";
  const recipients = Array.isArray(params.to) ? params.to : [params.to];
  const valid = recipients.filter((e) => e && e.includes("@"));
  if (valid.length === 0) {
    return { sent: false, provider, error: "No valid recipients" };
  }

  try {
    if (provider === "smtp") {
      const host = process.env.SMTP_HOST || "smtp.gmail.com";
      const port = Number(process.env.SMTP_PORT || 465);
      const user = process.env.SMTP_USER;
      const pass = process.env.SMTP_PASS;
      if (!user || !pass) {
        return { sent: false, provider, error: "SMTP credentials missing" };
      }
      const transporter = nodemailer.createTransport({
        host,
        port,
        secure: port === 465,
        auth: { user, pass },
      });
      await transporter.sendMail({
        from,
        bcc: valid.length > 1 ? valid : undefined,
        to: valid.length === 1 ? valid[0] : from,
        subject: params.subject,
        html: params.html,
      });
      return { sent: true, provider };
    }

    const apiKey = process.env.RESEND_API_KEY;
    if (!apiKey) {
      return { sent: false, provider, error: "RESEND_API_KEY missing" };
    }
    const resend = new Resend(apiKey);
    await resend.emails.send({
      from,
      to: valid.length === 1 ? valid : [from],
      bcc: valid.length > 1 ? valid : undefined,
      subject: params.subject,
      html: params.html,
    });
    return { sent: true, provider };
  } catch (err) {
    return { sent: false, provider, error: String(err) };
  }
}

export async function sendOrderEmails(
  adminEmail: string,
  order: OrderNotificationData
): Promise<void> {
  const adminHtml = buildOrderHtml(
    order,
    `طلب جديد في سُنَّة الأراك (${order.orderNumber})`,
    "نسخة فورية للإدارة تتضمن كامل تفاصيل الفاتورة والموقع"
  );

  const tasks: Promise<unknown>[] = [
    sendEmail({
      to: adminEmail || "h0541164191@gmail.com",
      subject: `🔔 طلب جديد ${order.orderNumber} - سُنَّة الأراك`,
      html: adminHtml,
    }),
  ];

  if (order.customerEmail && order.customerEmail.includes("@")) {
    const customerHtml = buildOrderHtml(
      order,
      `شكراً لطلبك من سُنَّة الأراك`,
      `تم استلام طلبك رقم ${order.orderNumber} وجاري تجهيزه بعناية`
    );
    tasks.push(
      sendEmail({
        to: order.customerEmail,
        subject: `تأكيد طلبك ${order.orderNumber} - سُنَّة الأراك`,
        html: customerHtml,
      })
    );
  }

  await Promise.allSettled(tasks);
}

export async function sendOutForDeliveryEmail(
  order: OrderNotificationData
): Promise<void> {
  if (!order.customerEmail || !order.customerEmail.includes("@")) return;
  const html = buildOrderHtml(
    order,
    `طلبك في طريقه إليك! (${order.orderNumber})`,
    "خرج طلبك مع المندوب الآن — يُنصح بحفظ السواك مبرداً عند 16°م فور الاستلام"
  );
  await sendEmail({
    to: order.customerEmail,
    subject: `🚚 خرج طلبك ${order.orderNumber} للتوصيل - سُنَّة الأراك`,
    html,
  });
}

export async function sendBroadcastEmail(params: {
  emails: string[];
  title: string;
  body: string;
  imageUrl?: string;
}): Promise<{ sent: boolean; provider: string; error?: string }> {
  const imageHtml = params.imageUrl
    ? `<img src="${params.imageUrl}" style="max-width:100%;border-radius:8px;margin-bottom:16px;" />`
    : "";
  const html = `
  <div dir="rtl" style="font-family:Tahoma,Arial,sans-serif;background:#FAF7F0;padding:24px;">
    <div style="max-width:600px;margin:0 auto;background:#FFFFFF;border:1px solid #E5D9B6;border-radius:12px;overflow:hidden;">
      <div style="background:#114B32;color:#FFFFFF;padding:18px;">
        <h2 style="margin:0;">سُنَّة الأراك | ${params.title}</h2>
      </div>
      <div style="padding:20px;line-height:1.7;">
        ${imageHtml}
        <p>${params.body.replace(/\n/g, "<br/>")}</p>
      </div>
    </div>
  </div>`;
  return sendEmail({
    to: params.emails,
    subject: `${params.title} - سُنَّة الأراك`,
    html,
  });
}
